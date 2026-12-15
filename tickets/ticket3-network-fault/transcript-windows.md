# Windows Diagnostic Transcript (lab02-win11 — CMD)

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| ipconfig /all | IPv4, subnet mask, gateway, DNS | 192.168.240.130, gateway 192.168.240.2, DNS 192.168.240.2 | DHCP settings on Ethernet0 look complete |
| route print | 0.0.0.0 default route via 192.168.240.2 | 0.0.0.0 route via 192.168.240.2 present | Routing table has a valid default gateway |
| ping 192.168.240.2 | Reply from gateway | 4 sent, 4 received, 0% loss | Gateway is reachable |
| ping 8.8.8.8 | Reply from 8.8.8.8 | 4 sent, 4 received, 0% loss | External internet IP is reachable |
| ping google.com | DNS resolution and reply | Resolved 142.251.13.102, 4 received, 0% loss | Dead end: checked internet and DNS first, both work normally |
| ping 192.168.240.129 | Reply from lab01-ubuntu | 4 sent, 4 received, 0% loss (~1 ms) | Both VMs can reach each other on the subnet |
| net view \\192.168.240.129 | List of shared folders on 192.168.240.129 | System error 53 has occurred. The network path was not found. | lab01-ubuntu has no accessible SMB share path |
| net share | Shared folders on lab02-win11 | C$, E$, IPC$, ADMIN$ | Only default admin shares exist; no shared folder for the intern |
| sc query lanmanserver netsh advfirewall show allprofiles state | Service and firewall status | ERROR: Invalid Option | Dead end: accidentally typed two commands on one line instead of running them separately |
| net view | List of computers in workgroup | System error 6118 has occurred. The list of servers for this workgroup is not currently available. | Workgroup network discovery list is unavailable |
| dir C:\Users\student | Check if a local share folder exists | Only standard folders (Desktop, Documents, Downloads, etc.) | No custom shared folder under C:\Users\student |
| net use | Mapped network drives | There are no entries in the list. | No shared folder is currently mapped on Windows |
| sc query lanmanserver | lanmanserver service status | STATE : 4 RUNNING | Local Windows file-sharing (Server) service is running |
| netsh advfirewall show allprofiles state | Firewall profile states | Domain, Private, and Public all State ON | Windows Firewall is turned on for all profiles |
