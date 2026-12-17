# Windows transcript (lab02-win11, CMD)

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| ipconfig /all | IPv4, mask, gateway, DNS | 192.168.240.130/24, gw 192.168.240.2, DNS 192.168.240.2, DHCP yes | Network config is complete |
| route print | default route 0.0.0.0 | 0.0.0.0 0.0.0.0 192.168.240.2 present | Default route ok |
| ping 192.168.240.2 | reply | 4 received, 0% loss | Gateway reachable |
| ping 8.8.8.8 | reply | 4 received, 0% loss | Internet routing works |
| ping google.com | DNS and reply | resolved 142.251.13.113, 0% loss | Dead end: internet and DNS work, not a general outage |
| ping 192.168.240.129 | reply from Ubuntu | 4 received, 0% loss, ~1 ms | Subnet connectivity ok |
| net view \\192.168.240.129 | list shares on Ubuntu | System error 53 has occurred. The network path was not found. | No accessible SMB path on Ubuntu |
| net share | user shares | only C$, E$, IPC$, ADMIN$ | No custom shared folder for intern |
| sc query lanmanserver netsh advfirewall show allprofiles state | service/firewall status | ERROR: Invalid Option | Dead end: I accidentally pasted two commands on one line |
| net view | list computers in workgroup | System error 6118 ... list of servers ... not currently available | Workgroup list unavailable |
| dir C:\Users\student | is there a local share folder | only standard folders (Desktop, Documents, Downloads...) | No custom share folder |
| net use | mapped drives | There are no entries in the list. | Nothing mapped on Windows |
| sc query lanmanserver | Server service | STATE : 4 RUNNING | Windows file sharing service is running |
| netsh advfirewall show allprofiles state | firewall state | Domain/Private/Public all ON | Firewall is on for all profiles |
| nslookup fileserver | resolve internal server | Non-existent domain | No fileserver DNS record |
| nslookup share | resolve share host | DNS request timed out | Dead end: "share" isn't a valid DNS name |
