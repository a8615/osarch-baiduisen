# Linux transcript (lab01-ubuntu, bash)

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| ip addr | ens33 has an IP | ens33 UP, inet 192.168.240.129/24 | Interface up, DHCP worked |
| ip route | default route via gateway | default via 192.168.240.2 dev ens33 | Gateway configured ok |
| ping -c 3 192.168.240.2 | reply from gateway | 3 received, 0% loss, ~2 ms | Gateway reachable |
| ping -c 3 8.8.8.8 | reply from external IP | 3 received, 0% loss | Outbound routing works |
| ping -c 3 google.com | DNS resolves and replies | resolved, 0% loss | Dead end: internet and DNS are fine, so "internet broken" was wrong |
| sudo ufw status | firewall state | Status: inactive | Firewall not blocking |
| ss -tulpn \| grep -E "445\|139" | something listening for SMB | empty output | Ubuntu isn't listening on SMB ports |
| sudo systemctl status smbd | Samba service status | Unit smbd.service could not be found | Samba is not installed, so Ubuntu can't serve a share |
| ip -6 route | IPv6 route | fe80::/64 dev ens33 | No global IPv6 route; not relevant here |
| cat /etc/hosts | host mappings | 127.0.0.1 localhost, 127.0.1.1 lab1 | No file-server name in hosts |
| sudo cat /etc/netplan/00-installer-config.yaml | netplan config | dhcp4: true, dhcp6: true, ens33 | Netplan is default DHCP, no hidden static fault |
| ping -c 4 192.168.240.130 | reply from Win11 VM | 4 received, 0% loss | Both VMs can ping each other |
| sudo netplan apply | apply config | no output | Config applies with no error |
| dpkg -l \| grep samba | is samba installed | no samba package found | Confirms Samba absent |
