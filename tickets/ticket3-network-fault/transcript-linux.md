# Linux Diagnostic Transcript (lab01-ubuntu — bash)

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| ip addr | ens33 up with an IPv4 address | ens33 UP, inet 192.168.240.129/24 | Network interface is up and got a DHCP address |
| ip route | Default route through gateway | default via 192.168.240.2 dev ens33 | Default gateway is configured properly |
| ping -c 3 192.168.240.2 | Reply from gateway | 3 packets received, 0% packet loss (~2 ms) | Local gateway is reachable |
| ping -c 3 8.8.8.8 | Reply from external IP | 3 packets received, 0% packet loss (~156 ms avg) | Outbound IP routing works |
| ping -c 3 google.com | Domain resolves and replies | Resolved 142.251.13.102, 3 received, 0% loss | Dead end: DNS and internet both work fine, so the ticket's "internet broken" claim was a false lead |
| sudo ufw status | Firewall status | Status: inactive | Local firewall is not blocking anything |
| ss -tulpn \| grep -E "445\|139" | SMB service listening on 445 or 139 | Empty output (nothing listening) | Ubuntu is not listening for Windows file sharing connections |
| sudo systemctl status smbd | Samba service status | Unit smbd.service could not be found. | Samba (smbd) is not installed on lab01-ubuntu, so it cannot serve a shared folder |
