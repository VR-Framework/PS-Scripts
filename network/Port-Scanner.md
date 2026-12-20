# PowerShell built-in port scanner

TCP connect scans using only built-in PowerShell, for Windows machines with no nmap. Change the IPs and port ranges to fit.

Source: [SANS, "Pen Test Poster: White Board - PowerShell - Built-in Port Scanner!"](https://www.sans.org/blog/pen-test-poster-white-board-powershell-built-in-port-scanner) (Matthew Toussain, March 8, 2017).

## One host, ports 1 to 1024

```powershell
1..1024 | % {echo ((new-object Net.Sockets.TcpClient).Connect("10.0.0.100",$_)) "Port $_ is open!"} 2>$null
```

## One port across hosts .1 to .20 (PowerShell 4.0 or later)

```powershell
foreach ($ip in 1..20) {Test-NetConnection -Port 80 -InformationLevel "Detailed" 192.168.1.$ip}
```

## Selected ports across hosts .1 to .20 (fast)

```powershell
1..20 | % { $a = $_; write-host "------"; write-host "10.0.0.$a"; 22,53,80,445 | % {echo ((new-object Net.Sockets.TcpClient).Connect("10.0.0.$a",$_)) "Port $_ is open!"} 2>$null}
```

## All ports 1 to 1024 across hosts .1 to .20 (slow)

```powershell
1..20 | % { $a = $_; 1..1024 | % {echo ((new-object Net.Sockets.TcpClient).Connect("10.0.0.$a",$_)) "Port $_ is open!"} 2>$null}
```

## Web ports across a whole /24 (.1 to .254)

```powershell
1..254 | % { $a = $_; write-host "------"; write-host "192.168.0.$a"; 80,443 | % {echo ((new-object Net.Sockets.TcpClient).Connect("192.168.0.$a",$_)) "Port $_ is open!"} 2>$null}
```

## Only specific hosts (list the last octets)

```powershell
1,3,4,9,12 | % { $a = $_; write-host "------"; write-host "10.0.0.$a"; 80,443 | % {echo ((new-object Net.Sockets.TcpClient).Connect("10.0.0.$a",$_)) "Port $_ is open!"} 2>$null}
```

## Notes

- Closed or filtered ports can each take about 20 seconds to time out, so keep port lists short when scanning many hosts.
- Only scan networks you own or have written permission to test.
