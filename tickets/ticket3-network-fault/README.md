# Ticket 3 — “The intern cannot see the shared folder”

## 1. What was asked

> From: Madina S. (Accounts)
> Subject: internet not working on the new machines
>
> The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting.

## 2. What was actually needed

At first I just followed the email and checked if the internet was down. It wasn't. Both VMs could ping the gateway and 8.8.8.8 and google.com. So the email was misleading — the problem is not internet access, it's about the shared folder itself.

What Madina didn't give us: the actual path of the shared folder (like \\server\share), which computer is supposed to host it, or what error the intern sees. She also said it worked on Friday, which is weird because when I checked lab01-ubuntu, Samba wasn't even installed, and lab02-win11 only had the default admin shares. So either there was another file server that isn't in this lab, or the sharing service got removed/stopped somehow.

If I could ask her something, I would ask for the exact folder path and the machine name. Since I couldn't, I just assumed the folder should be reachable from the two VMs on the 192.168.240.0/24 subnet, and checked both for SMB.

## 3. What I did

On lab01-ubuntu (bash):
- checked ip addr and ip route — ens33 was up with 192.168.240.129/24 and default route via 192.168.240.2.
- pinged 192.168.240.2, 8.8.8.8, and google.com. All 0% loss, so internet + DNS work.
- checked sudo ufw status — inactive.
- checked if anything was listening on SMB ports with ss -tulpn | grep -E "445|139" — nothing.
- checked sudo systemctl status smbd — unit not found. So no Samba installed.
- also checked netplan config (/etc/netplan/00-installer-config.yaml) — just default DHCP, nothing broken.
- tried sudo netplan apply — no errors. So Ubuntu network config itself is fine.

On lab02-win11 (CMD):
- ipconfig /all and route print — got 192.168.240.130/24, gateway 192.168.240.2, default route present. DNS 192.168.240.2.
- pinged gateway, 8.8.8.8, google.com, and 192.168.240.129 — all worked.
- tried net view \\192.168.240.129 — got System error 53 has occurred. The network path was not found.
- net share — only C$, E$, IPC$, ADMIN$. No user shared folder.
- net use — empty, no mapped drives.
- sc query lanmanserver — RUNNING (so Windows file sharing service itself is on).
- netsh advfirewall show allprofiles state — all ON.
- checked dir C:\Users\student — no custom share folder there either.

So what I found: the network itself is working on both machines. There's just no shared folder actually being served on either machine. lab01 has no Samba, lab02 only has admin shares and nothing mapped.

I saved the full command tables in transcript-linux.md and transcript-windows.md, and screenshots in evidence/. I also wrote the 3-sentence explanation in explanation.md.

### Note for Madina (3 sentences)

The new computers actually have working internet, so the internet is not broken. The intern cannot open the shared folder because there is no shared folder currently active on the network machines, Ubuntu has no file-sharing service running, and the Windows machine has no network folder connected. Once the folder is actually shared from the right host with the correct permissions, the new computers will be able to open it.

### Which shell was easier

I thought bash was a bit easier for checking the network. ip addr and ip route give short output and I could pipe ss into grep right away. CMD works but ipconfig /all and route print dump a lot of text, though net view and net share were actually useful because the error codes told me directly it was an SMB path problem.

## 4. Evidence

- transcript-linux.md — my four-column table from lab01-ubuntu
- transcript-windows.md — my four-column table from lab02-win11, including my dead ends
- explanation.md — the 3-sentence explanation
- evidence/ — screenshots from both VMs
 ## 5. What I would do differently

- I spent too long pinging 8.8.8.8 and google.com first. Next time I'd check the file-sharing service / actual share path first since the user was talking about a shared folder, not general internet.
- I once typed sc query lanmanserver and netsh ... on the same line in CMD and got a syntax error. I should run one command at a time.
