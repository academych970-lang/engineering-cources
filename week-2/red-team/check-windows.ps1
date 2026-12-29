# Red team (Breaker) - CIS Controls v8 check for Windows
# Only reads settings, does not change anything.
# Run as Administrator:
#   powershell -ExecutionPolicy Bypass -File .\check-windows.ps1
#
# Server / DC:   4.4, 4.7, 5.2, 7.3
# Workstation:   4.5, 4.7, 10.1
#
# Week 2 Session B: the results are also saved as a risk register (CSV)
# next to the script: risk-register-<COMPUTERNAME>.csv

$script:pass = 0
$script:fail = 0
$script:rows = @()

# what each control protects against and how to fix it (for the CSV)
$riskInfo = @{
    "4.4"  = @{ Risk = "Server can be reached on any open port from the network"; Fix = "Turn on Windows Firewall for all profiles and block inbound by default" }
    "4.5"  = @{ Risk = "Workstation can be reached on any open port from the network"; Fix = "Turn on Windows Firewall for all profiles and block inbound by default" }
    "4.7"  = @{ Risk = "Attacker can log in with a well-known default account (Administrator, Guest)"; Fix = "Disable the Guest account; disable or rename the built-in Administrator account" }
    "5.2"  = @{ Risk = "Short passwords can be guessed or cracked"; Fix = "Set minimum password length to 14 (net accounts /minpwlen:14 or GPO)" }
    "7.3"  = @{ Risk = "Known vulnerabilities stay open because updates are not installed"; Fix = "GPO: Configure Automatic Updates = Enabled (NoAutoUpdate = 0); with option 4 set install day to every day" }
    "10.1" = @{ Risk = "Malware can run without being detected"; Fix = "Turn on Microsoft Defender with real-time protection" }
}

function Show-Result($id, $name, $ok, $reason) {
    # save one row for the risk register
    $script:rows += [PSCustomObject]@{
        "Risk description"           = $riskInfo[$id].Risk
        "Control type (CIS)"         = "CIS $id - $name"
        "Has the test failed"        = if ($ok) { "FALSE" } else { "TRUE" }
        "Risk Resolvement Direction" = "Reduce"
        "Mitigation"                 = $riskInfo[$id].Fix
        "Evidence of the output"     = "$env:COMPUTERNAME | $reason"
    }

    if ($ok) {
        Write-Host "[PASS] CIS $id - $name" -ForegroundColor Green
        $script:pass++
    } else {
        Write-Host "[FAIL] CIS $id - $name" -ForegroundColor Red
        $script:fail++
    }
    if ($reason) { Write-Host "       $reason" }
}

# need admin, otherwise some checks can't read the settings
$me = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Please run this script as Administrator." -ForegroundColor Yellow
    exit 1
}

# ProductType: 1 = workstation, 2 = domain controller, 3 = server
$os = Get-CimInstance Win32_OperatingSystem
$isDC = $os.ProductType -eq 2
$isServer = $os.ProductType -ne 1

Write-Host "Computer: $env:COMPUTERNAME"
Write-Host "OS: $($os.Caption)"
if ($isDC) { Write-Host "Role: Domain Controller" }
elseif ($isServer) { Write-Host "Role: Server" }
else { Write-Host "Role: Workstation" }
Write-Host ""


# ---------- 4.4 / 4.5 Firewall ----------
# CIS Windows 11 Benchmark 9.1.1 / 9.2.1 / 9.3.1: Firewall state = On (Domain, Private, Public)
# CIS Controls 4.5: default-deny, so inbound must not be allowed by default
# -PolicyStore ActiveStore = the real state that is in effect (local settings + GPO together).
# Without it we would only see the local settings, and a firewall turned off by GPO
# would still show as ON (false negative).
function Test-Firewall($id, $name) {
    try {
        $profiles = Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop
    } catch {
        Show-Result $id $name $false "Could not read firewall settings"
        return
    }
    $off = $profiles | Where-Object { $_.Enabled -ne $true }
    $allowIn = $profiles | Where-Object { $_.DefaultInboundAction -eq 'Allow' }

    if ($off) {
        Show-Result $id $name $false "Firewall is OFF for: $(($off.Name) -join ', ')"
    } elseif ($allowIn) {
        Show-Result $id $name $false "Inbound is allowed by default for: $(($allowIn.Name) -join ', ')"
    } else {
        Show-Result $id $name $true "All profiles are on, inbound is blocked by default"
    }
}


# ---------- 4.7 Default accounts ----------
# CIS Controls 4.7: disable default accounts or make them unusable
# CIS Windows 11 Benchmark 2.3.1.1: 'Accounts: Guest account status' = Disabled (default is Disabled)
# CIS Windows 11 Benchmark 2.3.1.3: rename the built-in Administrator account
# So: Guest (SID -501) must be disabled, and the built-in Administrator (SID -500)
# must be disabled OR at least renamed.
# We look for the accounts by SID, not by name, because the SID never changes.
# a DC has no local account database, so there we read the accounts from AD
function Test-DefaultAccounts {
    $id = "4.7"; $name = "Default accounts are managed"
    try {
        if ($isDC) {
            # a DC has no local users, so we look in Active Directory
            Import-Module ActiveDirectory -ErrorAction Stop
            $admin = Get-ADUser -Filter * -ErrorAction Stop | Where-Object { $_.SID.Value -like '*-500' }
            $guest = Get-ADUser -Filter * -ErrorAction Stop | Where-Object { $_.SID.Value -like '*-501' }
        } else {
            $admin = Get-LocalUser -ErrorAction Stop | Where-Object { $_.SID.Value -like '*-500' }
            $guest = Get-LocalUser -ErrorAction Stop | Where-Object { $_.SID.Value -like '*-501' }
        }
    } catch {
        Show-Result $id $name $false "Could not read user accounts: $($_.Exception.Message)"
        return
    }

    $problems = @()
    $notes = @()
    if ($guest -and $guest.Enabled) { $problems += "Guest '$($guest.Name)' is enabled" }
    if ($admin -and $admin.Enabled) {
        if ($admin.Name -eq 'Administrator') {
            $problems += "built-in Administrator is enabled and not renamed"
        } else {
            $notes += "built-in Administrator is renamed to '$($admin.Name)' (still enabled)"
        }
    }

    if ($problems.Count -eq 0) {
        $msg = "Guest is disabled"
        if ($notes) { $msg += "; " + ($notes -join '; ') } else { $msg += "; built-in Administrator is disabled" }
        Show-Result $id $name $true $msg
    } else {
        Show-Result $id $name $false ($problems -join '; ')
    }
}


# ---------- 5.2 Password policy ----------
# CIS Controls 5.2: at least 14 characters when there is no MFA
# CIS Windows 11 Benchmark 1.1.4: 'Minimum password length' = 14 or more
#   default: 0 on a stand-alone workstation, 7 on a domain member
#   on a domain it must be set in the Default Domain Policy (that's why we read it from AD on a DC)
function Test-PasswordPolicy {
    $id = "5.2"; $name = "Password policy (min length 14)"
    $minLen = $null
    try {
        if ($isDC) {
            Import-Module ActiveDirectory -ErrorAction Stop
            $minLen = (Get-ADDefaultDomainPasswordPolicy -ErrorAction Stop).MinPasswordLength
        } else {
            # export local security policy to a temp file and read it
            $tmp = Join-Path $env:TEMP "secpol_check.cfg"
            secedit /export /cfg $tmp /quiet | Out-Null
            $line = Select-String -Path $tmp -Pattern '^MinimumPasswordLength' | Select-Object -First 1
            if ($line) { $minLen = [int](($line.Line -split '=')[1].Trim()) }
            Remove-Item $tmp -ErrorAction SilentlyContinue
        }
    } catch {
        Show-Result $id $name $false "Could not read password policy: $($_.Exception.Message)"
        return
    }

    if ($null -eq $minLen) {
        Show-Result $id $name $false "Minimum password length is not set"
    } elseif ($minLen -ge 14) {
        Show-Result $id $name $true "Minimum password length is $minLen"
    } else {
        Show-Result $id $name $false "Minimum password length is $minLen (needs 14 or more)"
    }
}


# ---------- 7.3 Automatic OS updates ----------
# CIS Windows 11 Benchmark:
#   18.10.94.2.1  'Configure Automatic Updates' = Enabled   -> registry NoAutoUpdate = 0
#   18.10.94.2.2  'Scheduled install day' = 0 (every day)  -> registry ScheduledInstallDay = 0
#                 (only counts if option 4 "auto download and schedule install" is chosen)
# Also the Windows Update service must not be disabled.
function Test-AutoUpdates {
    $id = "7.3"; $name = "Automatic OS updates"
    $svc = Get-Service -Name wuauserv -ErrorAction SilentlyContinue
    if (-not $svc) {
        Show-Result $id $name $false "Windows Update service not found"
        return
    }
    if ($svc.StartType -eq 'Disabled') {
        Show-Result $id $name $false "Windows Update service is disabled"
        return
    }

    $au = Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' -ErrorAction SilentlyContinue
    if ($null -eq $au -or $null -eq $au.NoAutoUpdate) {
        Show-Result $id $name $false "'Configure Automatic Updates' policy is not configured (NoAutoUpdate missing)"
    } elseif ($au.NoAutoUpdate -ne 0) {
        Show-Result $id $name $false "Automatic updates are turned off by policy (NoAutoUpdate = $($au.NoAutoUpdate))"
    } elseif ($au.AUOptions -eq 4 -and $au.ScheduledInstallDay -ne 0) {
        Show-Result $id $name $false "Option 4 is used but install day is not every day (ScheduledInstallDay = $($au.ScheduledInstallDay))"
    } else {
        Show-Result $id $name $true "Policy is enabled (NoAutoUpdate = 0, AUOptions = $($au.AUOptions))"
    }
}


# ---------- 10.1 Anti-malware ----------
# CIS Controls 10.1: deploy and maintain anti-malware software on all assets
# CIS Windows 11 Benchmark 18.10.42 is intentionally blank: Defender settings were moved
# to a separate "CIS Microsoft Defender Antivirus Benchmark". So here the check follows
# the CIS Control itself:
# Defender (or another antivirus) must be on, with real-time protection.
# Get-MpComputerStatus shows the real running state, not only the policy.
function Test-AntiMalware {
    $id = "10.1"; $name = "Anti-malware is running"
    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        if ($mp.AntivirusEnabled -and $mp.RealTimeProtectionEnabled) {
            Show-Result $id $name $true "Defender is on, real-time protection is on"
        } elseif (-not $mp.AntivirusEnabled) {
            Show-Result $id $name $false "Defender antivirus is off"
        } else {
            Show-Result $id $name $false "Defender real-time protection is off"
        }
        return
    } catch {
        # no Defender, maybe there is another antivirus (only works on workstations)
    }

    $av = Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue
    # productState: if bit 0x1000 is set, the product is enabled
    $active = $av | Where-Object { ($_.productState -band 0x1000) -ne 0 }
    if ($active) {
        Show-Result $id $name $true "Active antivirus: $(($active.displayName) -join ', ')"
    } else {
        Show-Result $id $name $false "No active antivirus found"
    }
}


# ---------- run ----------
if ($isServer) {
    Test-Firewall "4.4" "Firewall on server"
    Test-DefaultAccounts
    Test-PasswordPolicy
    Test-AutoUpdates
} else {
    Test-Firewall "4.5" "Firewall on end-user device"
    Test-DefaultAccounts
    Test-AntiMalware
}

Write-Host ""
Write-Host "Result: $script:pass PASS, $script:fail FAIL"

# write the risk register next to the script
$csv = Join-Path $PSScriptRoot "risk-register-$env:COMPUTERNAME.csv"
$script:rows | Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8
Write-Host "Risk register saved to: $csv"
