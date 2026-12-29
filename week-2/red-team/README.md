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
- 4.4 / 4.5 Firewall: all profiles (Domain, Private, Public) are on and inbound is not allowed by default. On Linux: ufw active with deny incoming, or firewalld, or nftables/iptables with drop policy.
- 4.7 Default accounts: built-in Administrator (SID ...-500) and Guest (SID ...-501) are disabled. On a DC it looks in Active Directory.
- 5.2 Passwords: minimum password length is 14 or more.
- 7.3 Updates: Windows Update service is not disabled and the policy installs updates automatically (AUOptions = 4).
- 10.1 Anti-malware: Defender is on with real-time protection (or another active antivirus).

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
