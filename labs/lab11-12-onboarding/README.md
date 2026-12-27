# Lab 11 + 12 — One tool, two shells, Onboarding, twice
Pair: Aimaral Driver first half: Machine:  Date: 2026-12-27
## How to run it

Bash:
- ./scripts/tool.sh (menu)
- ./scripts/tool.sh disk
- ./scripts/tool.sh users
- ./scripts/tool.sh check dabenova
- sudo ./scripts/tool.sh newuser dabenova

PowerShell:
- .\scripts\tool.ps1 (menu)
- .\scripts\tool.ps1 -Action Disk
- .\scripts\tool.ps1 -Action Users
- .\scripts\tool.ps1 -Action Check -UserName dabenova
- .\scripts\tool.ps1 -Action NewUser -UserName dabenova (as Administrator)

## What I did

I wrote one small tool twice: tool.sh in bash and tool.ps1 in PowerShell. Both have the same 4 actions (disk, users, check, newuser) and both show a menu if no argument is given.

I also made bad input fail with one line and exit code 2 instead of a stack trace. For onboarding I checked the user before, ran newuser, checked after, and ran newuser again to see that it refuses with exit 3.

For the schedule part I added entry 1 to cron on Ubuntu and to Task Scheduler on Windows, waited a couple of minutes, saved the task info and log output, then removed the schedule.

## End state

| Item | Linux | Windows | Why |
|---|---|---|---|
| Account | dabenova | dabenova | one named account so actions can be traced to a person |
| Groups | own group + staff | Users + staff | own group is the private primary group; staff is for shared staff files; Users is needed for normal logon |
| Administrator rights | not in sudo | not in Administrators | least privilege, onboarding does not need admin rights |
| Home directory | /home/dabenova, mode 750 | created at first logon | private home: owner can read/write/enter, group read/enter, others nothing |
| Password | set by me, must be changed at first login | same | temporary password should not stay after first login |

## Result

Before: dabenova did not exist on either system.

Linux after:
- id dabenova shows uid=1001(dabenova) gid=1001(dabenova) groups=1001(dabenova),50(staff)
- /home/dabenova is drwxr-x--- (750)
- sudo chage -l dabenova shows password must be changed
- second sudo ./scripts/tool.sh newuser dabenova prints already exists and exits 3

Windows after:
- net user dabenova shows local groups *staff and *Пользователи (Users on Russian Windows)
- account is not in Administrators
- second .\scripts\tool.ps1 -Action NewUser -UserName dabenova prints already exists and exits 3

Bad input on both: one useful line and exit 2.

## Which shell was easier

- Disk: bash df -h was easier, one command and readable columns. In PowerShell Get-PSDrive needed Format-Table to look okay and it showed raw bytes.
- Users: bash who was simpler, just one line per session. quser on Windows only showed the interactive session and needed more reading.
- Check: bash id printed the user and groups on one line, easy. net user printed a lot of localized fields so it was harder to find groups.
- NewUser: both took several commands. Bash needed useradd, passwd, chage. PowerShell needed New-LocalUser, Add-LocalGroupMember and net user /logonpasswordchg:yes. On Russian Windows I also had to get the Users group by SID because the name was Пользователи.

## What did not work the first time

- At first tool.ps1 took positional arguments and used -match, not -Action/-UserName and -cmatch. Had to rewrite the param block and checks.
- Add-LocalGroupMember -Group Users failed because this Windows is Russian and the group is called Пользователи. I fixed it by resolving the group with SID S-1-5-32-545.
- The scheduled task did not run at first (LastTaskResult 267011). After using Start-ScheduledTask manually it ran with result 0.
- During the first Linux recording the two passwords for passwd did not match, so I deleted the user and recorded the transcript again.

## Evidence

- evidence/session-linux.txt — menu, entries 1–3, bad input, onboarding before/after, second refusal
- evidence/session-windows.txt — same on Windows, also Get-Help .\tool.ps1 -Examples
- evidence/shellcheck.txt — only exit 0
- evidence/scheduled.txt — Linux cron line + disk.log, Windows task info + disk.log
