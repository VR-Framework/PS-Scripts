# Ping-Sweep-OS-Guess.ps1
# Pings each address in 192.168.0.1-254 once and guesses the OS from the TTL in the reply:
#   64 or less = Linux, Unix, or macOS; 65 to 128 = Windows; over 128 = usually a router, switch, or printer.
# Live IPs are also written to scan_results.txt in the current folder.
#
# Notes:
# - Change "192.168.0" to your subnet.
# - Windows blocks ping by default, so Windows machines that don't reply can still be live.
#   Confirm them with the port scanner (see Port-Scanner.md).
# - TTL is only a rough guess. Admins can change it, and every router hop lowers it by one.
# - Only scan networks you own or have written permission to test.

1..254 | % { $ip = "192.168.0.$_"; $r = ping -n 1 -w 100 $ip | Select-String 'TTL=(\d+)'; if ($r) { $ttl = [int]$r.Matches[0].Groups[1].Value; $os = if ($ttl -le 64) {'Linux/Unix'} elseif ($ttl -le 128) {'Windows'} else {'Network device'}; Write-Host "$ip TTL=$ttl OS guess: $os"; $ip >> scan_results.txt } }

# Several subnets (192.168.0.x through 192.168.10.x, slow). Remove the # to use instead:
# 0..10 | % { $a = $_; 1..254 | % { $ip = "192.168.$a.$_"; $r = ping -n 1 -w 100 $ip | Select-String 'TTL=(\d+)'; if ($r) { $ttl = [int]$r.Matches[0].Groups[1].Value; $os = if ($ttl -le 64) {'Linux/Unix'} elseif ($ttl -le 128) {'Windows'} else {'Network device'}; Write-Host "$ip TTL=$ttl OS guess: $os"; $ip >> scan_results.txt } } }
