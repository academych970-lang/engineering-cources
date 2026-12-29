# Red team scripts – CIS Controls v8

The scripts only read the settings, they don't change anything.

| Script | Machine | Controls |
|---|---|---|
| `check-windows.ps1` | Windows Server / DC | 4.4, 4.7, 5.2, 7.3 |
| `check-windows.ps1` | Windows workstation | 4.5, 4.7, 10.1 |
| `check-linux.sh` | Linux server | 4.4 |

The Windows script finds out by itself if it runs on a server or a workstation.

## How to run

Windows (PowerShell as Administrator):
```powershell
powershell -ExecutionPolicy Bypass -File .\check-windows.ps1
```

Linux:
```bash
sudo bash check-linux.sh
```

## What is checked
- 4.4 / 4.5 Firewall: all profiles (Domain, Private, Public) are on (CIS Windows 11 Benchmark 9.1.1, 9.2.1, 9.3.1) and inbound is not allowed by default. It reads the active state (local + GPO), not only local settings. On Linux: ufw active with deny incoming, or firewalld, or nftables/iptables with drop policy.
- 4.7 Default accounts: Guest (SID ...-501) is disabled (CIS Windows 11 Benchmark 2.3.1.1), and the built-in Administrator (SID ...-500) is disabled or at least renamed (2.3.1.3). Accounts are found by SID, because renaming doesn't change the SID. On a DC it looks in Active Directory.
- 5.2 Passwords: minimum password length is 14 or more (CIS Windows 11 Benchmark 1.1.4). On a DC it reads the Default Domain Policy.
- 7.3 Updates: Windows Update service is not disabled and 'Configure Automatic Updates' is Enabled (NoAutoUpdate = 0). If option 4 is used, install day must be 0 (every day). Based on CIS Windows 11 Benchmark 18.10.94.2.1 and 18.10.94.2.2.
- 10.1 Anti-malware: Defender is on with real-time protection (or another active antivirus). In the Windows 11 benchmark section 18.10.42 is intentionally blank (Defender settings moved to the separate CIS Microsoft Defender Antivirus Benchmark), so this follows CIS Control 10.1 directly.

## Risk register (Week 2 Session B)
Every run also writes a CSV file next to the script:
`risk-register-<computer name>.csv`

Columns:
| Column | Meaning |
|---|---|
| Risk description | What can go wrong if the control is missing |
| Control type (CIS) | Which CIS safeguard is checked |
| Has the test failed | TRUE = FAIL, FALSE = PASS |
| Risk Resolvement Direction | Reduce / Transfer / Avoid / Accept |
| Mitigation | How to fix it |
| Evidence of the output | Computer name and what the script found |

The CSV files from my lab are in [results](results/).

## My results (2026-12-28)
| Machine | Result |
|---|---|
| Windows 11 Pro workstation (DESKTOP-JN13LJD) | 3 PASS, 0 FAIL (4.5, 4.7, 10.1) |
| Ubuntu 26.04 server (linuxserver) | 4.4 FAIL: no active firewall (ufw is installed but not enabled by default) |
