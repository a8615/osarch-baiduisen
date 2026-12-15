# Ticket 3 — "The intern cannot see the shared folder"

## 1. What was asked

> From: Madina S. (Accounts)
> Subject: internet not working on the new machines
>
> The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting.

## 2. What was actually needed

- What was left out: The email did not give the names or IP addresses of the two new machines, the network path of the shared folder (like \\server\share), which computer is supposed to host that folder, or what exact error message the intern saw.
- Where the request was wrong: Madina wrote that "the internet is broken," but both VMs actually had working internet and DNS. The real issue was only with reaching a shared folder over the local network, not with the internet connection itself.
- What I would have asked Madina: I would have asked which folder path she was trying to open, which machine hosts it, and what error popped up on the intern's screen.
- What I assumed instead: Since no server path was mentioned, I worked with the two lab VMs assigned to this ticket (lab01-ubuntu at 192.168.240.129 and lab02-win11 at 192.168.240.130) and checked if either of them was sharing a folder or blocking SMB connections on the local subnet.

## 3. What I did

- Started on lab01-ubuntu using bash and checked ip addr, ip route, and ping to the gateway (192.168.240.2), 8.8.8.8, and google.com. Everything replied with 0% packet loss, so the internet was fine.
- Checked if lab01-ubuntu was hosting any file share using sudo ufw status, ss -tulpn, and sudo systemctl status smbd. ufw was inactive, nothing was listening on ports 445 or 139, and smbd was not even installed.
- Moved to lab02-win11 using CMD and checked ipconfig /all, route print, and ping to the gateway, 8.8.8.8, google.com, and 192.168.240.129. Again, basic connectivity and DNS worked fine.
- Checked file sharing on lab02-win11 with net view \\192.168.240.129, net view, net share, net use, sc query lanmanserver, and netsh advfirewall show allprofiles state. lanmanserver was running, net share only showed default admin shares (C$, E$, IPC$, ADMIN$), net use was empty, and net view \\192.168.240.129 failed with System error 53 (The network path was not found).
- Saved the full diagnostic logs in transcript-linux.md and transcript-windows.md, and wrote the plain-language explanation for Madina in explanation.md.

### Note for Madina (3 sentences)

The new computers actually have working internet, so the problem is not a broken internet connection. The intern cannot open the shared folder because there is no shared folder active on the network machine (lab01-ubuntu has no file-sharing service running, and no network folder is connected on the Windows machine). Once the shared folder is set up and shared on the network with the right access permissions, the new machines will be able to open it for reporting.

### Which shell made the search easier

bash made checking things faster because commands like ip addr, ip route, and ss -tulpn | grep -E "445|139" give short, clean output and let me filter lines right away. CMD felt slower because commands like ipconfig /all and route print print a lot of extra text, though net view and net share were useful for seeing Windows share error codes directly.

## 4. Evidence

- transcript-linux.md — 4-column diagnostic table from lab01-ubuntu (bash).
- transcript-windows.md — 4-column diagnostic table from lab02-win11 (CMD), including dead ends.
- explanation.md — 3-sentence non-technical explanation for Madina.
- evidence/ — screenshots of the terminal outputs from both VMs.

## 5. What I would do differently
 Next time I would check the file-sharing service and shared folder path first instead of spending time pinging 8.8.8.8 and google.com when the user specifically mentioned a shared folder problem.
- On CMD, I would make sure to run one command per line — I accidentally pasted sc query lanmanserver and netsh on the same line once and wasted time reading the syntax error.
