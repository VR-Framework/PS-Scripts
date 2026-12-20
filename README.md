# PS-Scripts

PowerShell scripts and one-liners I use in the field for home network and Windows checks. Everything here has been run and confirmed to work on Windows.

## What's here

| File | What it does |
| --- | --- |
| [network/Port-Scanner.md](network/Port-Scanner.md) | TCP port scan one-liners using only built-in PowerShell (no nmap needed). From SANS. |
| [network/Ping-Sweep-OS-Guess.ps1](network/Ping-Sweep-OS-Guess.ps1) | Pings a /24 and guesses each live host's OS from its TTL. Saves live IPs to `scan_results.txt`. |
| [wifi/Show-Saved-WiFi-Passwords.ps1](wifi/Show-Saved-WiFi-Passwords.ps1) | Lists Wi-Fi profiles saved on a Windows machine with their passwords. Run as admin. |
| [files/MasterSearch.ps1](files/MasterSearch.ps1) | Menu-driven file finder: search a drive or folder by name or file type within a date range (by Date modified), with optional CSV export to the Desktop. Read-only. |

### MasterSearch time frames

| Enter | Finds files modified |
| --- | --- |
| `L90` | In the last 90 days (any number works: `L30`, `L365`) |
| `20251201-NOW` | From Dec 1, 2025 up to now |
| `B-20251130` | On or before Nov 30, 2025 |
| `20250101-20251130` | Between two dates, both days included |
| `SBT` | Any date ("since the beginning of time") |

## Running a script

Windows blocks scripts downloaded from the internet. Unblock the file once:

```powershell
Unblock-File .\network\Ping-Sweep-OS-Guess.ps1
```

If PowerShell says running scripts is disabled, run it one time without changing your policy:

```powershell
powershell -ExecutionPolicy Bypass -File .\network\Ping-Sweep-OS-Guess.ps1
```

The one-liners in `Port-Scanner.md` can be pasted straight into a PowerShell window.

## Use responsibly

Only run these on machines and networks you own, or where you have written permission. Scanning someone else's network without permission can be illegal.

## Author

Ryan Veltman, [Silent Sentinel Consulting](https://silentsentinelconsulting.com/). Port scanner one-liners are credited to SANS in their file.
