# Lab 9 — The help-system scavenger hunt

Pair: Driver first half
Machine: PowerShell 7.x
Date: 12.12.2026

## What I did

I answered 15 questions using only the built-in PowerShell help system. For each question, I recorded the answer and the sequence of help commands that led me there. Then, I redid three of them in CMD to compare the help systems.

### Q1
Answer: Stop-Service cmdlet, using the -Force parameter.
Path: Get-Command *service* -> Get-Command *Service -Parameter * (error) -> Get-Help Stop-Service -Parameter * -> Stop-Service -Name "Spooler" -Force -WhatIf

### Q2
Answer: Get-Command -Noun Process
Path: Get-Help Get-Command -Parameter * -> Get-Command -Noun Process

### Q3
Answer: -Recurse makes it go into subfolders, and -Depth limits the levels.
Path: Get-Help Get-ChildItem -Parameter * -> Get-ChildItem -Recurse -Depth 1

### Q4
Answer: Get-ChildItem -Attributes Hidden
Path: Get-Help Get-ChildItem -Parameter * -> Get-ChildItem -Attributes Hidden

### Q5
Answer: Where-Object, ForEach-Object, Sort-Object
Path: Get-Alias ? -> Get-Alias % -> Get-Alias sort -> Get-Process | ? { $_.CPU -gt 10 }

### Q6
Answer: Get-Content cmdlet, using the -Tail parameter.
Path: Get-Command *content* -> Get-Help Get-Content -Parameter * -> Get-Content C:\Windows\System32\drivers\etc\hosts -Tail 2

### Q7
Answer: about_Comparison_Operators, -ceq
Path: Get-Help about_* -> Get-Help about_Comparison_Operators -> "A" -ceq "a"

### Q8
Answer: WorkingSet
Path: Get-Process | Get-Member -> Get-Process | Select-Object Name, WorkingSet -First 5

### Q9
Answer: Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 -Property Name, CPU
Path: Get-Help Sort-Object -Examples -> Get-Help Select-Object -Examples -> Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 -Property Name, CPU

### Q10
Answer: Test-NetConnection cmdlet, -Port parameter.
Path: Get-Command *port* -> Get-Command *Connection* -> Get-Help Test-NetConnection -Parameter * -> Test-NetConnection -ComputerName google.com -Port 80

### Q11
Answer: Import-Csv cmdlet, -Delimiter parameter.
Path: Get-Command *csv* -> Get-Help Import-Csv -Examples -> Get-Help Import-Csv -Parameter Delimiter

### Q12
Answer: Current execution policies on my machine from Get-ExecutionPolicy -List: MachinePolicy=Undefined, UserPolicy=Undefined, Process=Undefined, CurrentUser=Undefined, LocalMachine=RemoteSigned. Scopes are documented in about_Scopes.
Path: Get-ExecutionPolicy -List -> Get-Help about_* -> Get-Help about_Scopes

### Q13
Answer: Get-WinEvent cmdlet, using the -MaxEvents parameter.
Path: Get-Command *event* -> Get-Help Get-EventLog -Parameter * (not in PS7) -> Get-Help Get-WinEvent -Parameter * -> Get-WinEvent -LogName System -MaxEvents 20

### Q14
Answer: System.DateTime object, using the AddDays() method.
Path: Get-Date | Get-Member -> (Get-Date).AddDays(30)

### Q15
Answer: The -WhatIf parameter. It is documented in about_CommonParameters.
Path: Get-Help Stop-Service -Parameter * -> Get-Help about_CommonParameters


## Result
In CMD, finding what I needed took more trial and error. For Q1, I ran sc stop /? and got syntax error 123 right away, and sc /? only gave a plain list of options without explaining how dependent services are handled. For Q7, if /? showed basic comparisons and /I for ignoring case, but there was no -ceq or pattern matching like -like and -match, and no topic pages to read up on. For Q13, wevtutil /? pointed to qe for querying events, so I had to check wevtutil qe /? next to see how to filter and limit results, with no examples to follow.

Overall, CMD was harder because its help text is short and mostly just lists switches without examples or background explanations. I got stuck most on Q1 in CMD when sc stop /? errored out, and on Q13 where PowerShell 7 didn't have Get-EventLog so I had to find Get-WinEvent, while CMD needed extra steps through wevtutil and wevtutil qe /?. PowerShell took more commands to narrow down at first, but Get-Command, Get-Help -Parameter, Get-Member, and about_* made it easier to track down the exact answer once I knew where to look.

## What did not work the first time

- For Q1, I typed Get-Command *Service -Parameter * by mistake and got an error because -Parameter is for Get-Help, not Get-Command.
- For Q13, I tried Get-EventLog first, which wasn't in PowerShell 7, so I searched Get-Command *event* instead and switched to Get-WinEvent.

## Evidence

- evidence/cmd-equivalents.txt: raw CMD help outputs I saved for Q1, Q7, and Q13.


