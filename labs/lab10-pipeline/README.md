\# Lab 10 — The fleet report



Pair: Aimaral   Driver first half:   Machine: DESKTOP-L90681B  Date: 2026-12-19



\## How to run it



PowerShell 7 required. Run from the scripts folder:



&#x20;   pwsh -ExecutionPolicy Bypass -File .\\Get-FleetReport.ps1



Or from anywhere:



&#x20;   pwsh -ExecutionPolicy Bypass -File C:\\Users\\admin\\Downloads\\osarch-baiduisen-main\\osarch-baiduisen-main\\labs\\lab10-pipeline\\scripts\\Get-FleetReport.ps1



This writes output/fleet-clean.csv and output/fleet-report.html.



\## What was wrong with the input



Before fixing anything I ran read-only checks:



&#x20;   $staff = Import-Csv .\\input\\staff.csv

&#x20;   $staff.Count

&#x20;   25



&#x20;   $staff | Group-Object EmployeeId | Where-Object Count -gt 1

&#x20;   E1007  2

&#x20;   E1015  2



&#x20;   $staff | Group-Object Department -CaseSensitive

&#x20;   13 different spellings (IT, it, I.T., Information Technology, Finance, FIN, finance, HR, Human Resources, Sales, sales, Logistics, and 1 empty)



&#x20;   $staff | Where-Object { \[string]::IsNullOrWhiteSpace($\_.EmployeeId) -or \[string]::IsNullOrWhiteSpace($\_.Department) -or \[string]::IsNullOrWhiteSpace($\_.HireDate) -or \[string]::IsNullOrWhiteSpace($\_.Hostname) }

&#x20;   E1014 (no Hostname), E1016 (no EmployeeId), E1017 (no Department)



&#x20;   $staff | Where-Object HireDate -notmatch '^\\d{4}-\\d{2}-\\d{2}$'

&#x20;   E1003 15.03.2020, E1009 01.07.2021, E1011 03/04/2023, E1020 22.11.2019



&#x20;   $staff | Where-Object { $\_.Department -ne $\_.Department.Trim() }

&#x20;   E1006 " finance ", E1011 " sales "



&#x20;   $staff | Where-Object { $\_.Email -cne $\_.Email.ToLower() }

&#x20;   E1009 A.Tulegenova@INNOTECH.KZ



What the script does about each:



\- Duplicates: trim first, then keep the first row of each EmployeeId. 2 rows removed.

\- Departments: lookup hashtable maps all spellings to IT / Finance / HR / Sales / Logistics. Empty or unknown -> flagged, not guessed.

\- Empty required fields: kept in output with Status = FLAGGED and reason in Issue.

\- Dates: TryParseExact accepts yyyy-MM-dd and dd.MM.yyyy only, outputs yyyy-MM-dd. E1011 03/04/2023 could be 3 April or 4 March so it is flagged, not guessed.

\- Spaces and email case: trimmed and lowercased.



\## What I did



1\. Collected live machine data (hostname, OS, memory, free disk, uptime, user) with Get-CimInstance and built a PSCustomObject with the same columns as inventory.csv.

2\. Read staff.csv and inventory.csv with Import-Csv.

3\. Cleaned each row: trim, lowercase email, map department, parse date with TryParseExact. Rows with problems kept and marked FLAGGED with Issue.

4\. Removed duplicate EmployeeId after normalising (kept first).

5\. Joined staff to machines on Hostname using a hashtable. Missing machine -> flagged "no machine report".

6\. Found machines with no owner and machines needing attention (FreeDiskGB < 10 or UptimeDays > 30, cast to \[double] first).

7\. Exported CSV with Export-Csv and HTML with ConvertTo-Html -Fragment per section.

8\. Ran the script from $HOME to confirm $PSScriptRoot paths work.



&#x20;   pwsh -ExecutionPolicy Bypass -File ...\\scripts\\Get-FleetReport.ps1

&#x20;   Rows in: 25 | Duplicates removed: 2 | Flagged: 6 | OK: 17

&#x20;   Check: 25 = 17 + 6 + 2



\## Result



\- Rows in: 25

\- Duplicates removed: 2

\- Rows flagged: 6

\- Rows OK: 17

\- Check: 25 = 17 + 6 + 2



Outputs:

\- output/fleet-clean.csv (3270 bytes)

\- output/fleet-report.html (7027 bytes)



\## What did not work the first time



1\. Running the script from another folder failed: relative path .\\input\\staff.csv was looked up from the current folder instead of the script folder. Fixed by building all paths from $PSScriptRoot.

2\. PowerShell refused to run .\\Get-FleetReport.ps1: "File is not digitally signed". Fixed by running with pwsh -ExecutionPolicy Bypass -File.

3\. 03/04/2023 parsed differently depending on regional settings. Switched to TryParseExact with fixed formats and flagged ambiguous dates instead of trusting \[datetime].

4\. Pasting a long here-string into PowerShell broke because of backticks; ended up editing README in notepad instead.



\## Evidence

\- output/fleet-clean.csv — clean data, flagged rows included

\- output/fleet-report.html — grouped report, needs attention, orphan machines, flagged rows

