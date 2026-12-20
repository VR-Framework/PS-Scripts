# PS-Scripts

PowerShell scripts and one-liners I use in the field for home network and Windows checks. Everything here has been run and confirmed to work on Windows.

## What's here

| File | What it does |
| --- | --- |
| [network/Port-Scanner.md](network/Port-Scanner.md) | TCP port scan one-liners using only built-in PowerShell (no nmap needed). From SANS. |
| [network/Ping-Sweep-OS-Guess.ps1](network/Ping-Sweep-OS-Guess.ps1) | Pings a /24 and guesses each live host's OS from its TTL. Saves live IPs to `scan_results.txt`. |
| [wifi/Show-Saved-WiFi-Passwords.ps1](wifi/Show-Saved-WiFi-Passwords.ps1) | Lists Wi-Fi profiles saved on a Windows machine with their passwords. Run as admin. |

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
