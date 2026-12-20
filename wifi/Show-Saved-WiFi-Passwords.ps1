# Show-Saved-WiFi-Passwords.ps1
# Lists every Wi-Fi profile saved on this Windows machine with its password in plain text.
#
# Use it on your own machine, or a client's with their permission, to show what malware or anyone
# at the keyboard could pull in a few seconds. It also helps when you've lost track of a Wi-Fi password.
#
# Notes:
# - Run from an admin PowerShell window. Profiles saved for all users won't show their keys otherwise.
# - English-language Windows only: it looks for the words "Key Content".
# - Open networks have no saved key, so they won't appear in the list.
# - On a client job, don't copy their passwords into notes or reports. Record only how many networks
#   were saved and which ones were weak or reused.

(netsh wlan show profiles) | Select-String "\:(.+)$"| %{$name=$_.Matches.Groups[1].Value.Trim();$_}|%{(netsh wlan show profile name="$name" key=clear)} | Select-String "Key Content\W+\:(.+)$" | %{$pass=$_.Matches.Groups[1].Value.Trim();$_} | %{[PSCustomObject]@{PROFILE_NAME=$name;PASSWORD=$pass }} | Format-Table -AutoSize
