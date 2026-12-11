# Lab 9 — The help-system scavenger hunt

Pair:                     Driver first half:
Machine:
Date: 12.12.2026

## What I did
I answered 15 questions using only the built-in PowerShell help system. For each question, I recorded the answer and the sequence of help commands (the path) that led me there. Then, I redid three of them in CMD to compare the help systems.

*(Here are the 15 questions, answers, and paths)*

### Q1
Answer: Stop-Service cmdlet, using the -Force parameter.
Path: 
1. Get-Command *service*
2. Get-Command *Service -Parameter * (Error: parameter ambiguous)
3. Get-Help Stop-Service -Parameter * (Found -Force)
4. Verified with Stop-Service -Name "Spooler" -Force -WhatIf

### Q2
Answer: Get-Command -Noun Process
Path: 
1. Get-Help Get-Command -Parameter * (Found -Noun)
2. Verified with Get-Command -Noun Process

### Q3
Answer: -Recurse makes it go into subfolders, and -Depth limits the levels.
Path: 
1. Get-Help Get-ChildItem -Parameter * (Found -Recurse and -Depth)
2. Verified with Get-ChildItem -Recurse -Depth 1

### Q4
Answer: Get-ChildItem -Attributes Hidden
Path: 
1. Get-Help Get-ChildItem -Parameter * (Found -Attributes)
2. Verified with Get-ChildItem -Attributes Hidden

### Q5
Answer: Where-Object, ForEach-Object, Sort-Object
Path: 
1. Get-Alias ?
2. Get-Alias %
3. Get-Alias sort
4. Verified alias by using Get-Process | ? { $_.CPU -gt 10 }

### Q6
Answer: Get-Content cmdlet, using the -Tail parameter.
Path: 
1. Get-Command *content* (Found Get-Content)
2. Get-Help Get-Content -Parameter * (Found -Tail)
3. Verified with Get-Content C:\Windows\System32\drivers\etc\hosts -Tail 2

### Q7
Answer: about_Comparison_Operators, -ceq
Path: Get-Help about_Comparison_Operators -> Found -ceq -> Verified with "A" -ceq "a"

### Q8
Answer: WorkingSet
Path: Get-Process | Get-Member -> Looked through Properties -> Found WorkingSet -> Verified with Get-Process | Select-Object Name, WorkingSet -First 5

### Q9
Answer: Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 -Property Name, CPU
Path: Used Get-Help Sort-Object -Examples and Get-Help Select-Object -Examples to build the pipeline.

### Q10
Answer: Test-NetConnection cmdlet, -Port parameter.
Path: Get-Command *port* -> Get-Help Test-NetConnection -Parameter * (Found -Port) -> Verified with Test-NetConnection -ComputerName google.com -Port 80

### Q11
Answer: Import-Csv cmdlet, -Delimiter parameter.
Path: Get-Command *csv* -> Get-Help Import-Csv -Parameter * (Found -Delimiter)

### Q12
Answer: Current policies from Get-ExecutionPolicy -List, documented in about_Execution_Policies.
Path: Get-ExecutionPolicy -List -> Get-Help about_Execution_Policies

### Q13
Answer: Get-WinEvent cmdlet, using the -MaxEvents parameter.
Path: Get-Command *event* -> Get-Help Get-EventLog -Parameter * (Error: command deprecated) -> Get-Help Get-WinEvent -Parameter * (Found -MaxEvents) -> Verified with Get-WinEvent -LogName System -MaxEvents 20

### Q14
Answer: System.DateTime object, using the AddDays() method.
Path: Get-Date | Get-Member (Found TypeName and AddDays method) -> Verified with (Get-Date).AddDays(30)

### Q15
Answer: The -WhatIf parameter. It is documented in about_CommonParameters.
Path: Get-Help Stop-Service -Parameter * (saw -WhatIf) -> Get-Help about_CommonParameters (confirmed it's a common parameter).



## Result
I successfully found the answers to all 15 questions using only the built-in help system. The CMD comparison was completed for three specific questions.

CMD Comparison:
I chose Q1 (stopping service), Q7 (comparison operators), and Q13 (event logs) to compare with CMD.
Finding the answers in CMD was significantly harder. 
For Q1, running sc stop /? gives a static, unstructured block of text. It does not clearly explain how to force-stop a service if other services depend on it (there is no direct equivalent to PowerShell's -Force with a clear explanation). 
For Q7, running if /? shows a very rigid syntax, but it lacks any explanation of case-sensitivity, and there are no wildcard or regex matches like PowerShell's -like or -match. 
For Q13, running wevtutil /? provides a terse list of commands, but no examples on how to limit the query to the latest 20 events.

Conclusion: 
CMD made it harder to find the answers because its help system is just a static manual of switches. It lacks examples, conceptual topics (like about_), and object-based exploration (like Get-Member). PowerShell's help system is structured, allowing users to discover parameters systematically.
## What did not work the first time
- When I tried to find parameters for Stop-Service, I accidentally typed Get-Command *Service -Parameter *. It gave an error because -Parameter is not a valid parameter for Get-Command. I realized I needed to use Get-Help Stop-Service -Parameter * instead.
- When I tried to use Get-EventLog for Q13, the command was missing/deprecated in PowerShell 7. I checked Get-Command *event*, found Get-WinEvent, and used its -MaxEvents parameter instead.

## Evidence
* evidence/cmd-equivalents.txt — Contains the raw help text outputs from CMD for Q1, Q7, and Q13 to support the comparison above

