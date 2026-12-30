# Ticket 4 — HR staff report script

## 1. What was asked
> From: Aliya B. HR
> Subject: staff list
>
> Attached is our staff list. I need it by department with totals, and some people are in there twice I think. Also the names look strange in some places. Could you just clean it up? We will need this every month from now on.

## 2. What was actually needed
- Clear rules for missing or broken required fields instead of silently dropping rows or guessing values.
- Strict date parsing across mixed formats with TryParseExact and CultureInfo.InvariantCulture.
- Deduplication by email after validation is documented, and UTF-8 stays intact for Cyrillic and Kazakh letters both in raw files and when opened in Excel.
- A clear error message on stderr and a non-zero exit code when the input file is missing.

## 3. What I did
- Set up Build-StaffReport.ps1 to take input and output paths as parameters with comment-based help so it can run as a repeatable monthly tool.
- Imported input/staff-raw.csv and checked required fields, hire dates, departments, and salaries.
- Removed 5 duplicate records by email and flagged 4 unrepairable rows into output/staff-flagged.csv, including row 1042 with 31.02.2023.
- Updated Export-Csv for staff-clean.csv and staff-flagged.csv (lines 133–134) to use utf8BOM in PowerShell 7.7.1, exporting 38 clean rows with 18690000 total salary.
- Built the department-level HTML report at output/staff-report.html and printed the summary counts to the console.

## 4. Evidence
- evidence/get-help-output.txt shows the full Get-Help output without local machine paths.
- evidence/missing-file-error.txt shows the missing-file message and EXIT:1.
- evidence/run-on-another-machine.txt holds the verified output from a second machine.
- output/staff-clean.csv, output/staff-report.html, and output/staff-flagged.csv are the generated outputs.

## 5. Decisions and what I would do differently
- Decisions: Standardized on PowerShell 7.7.1 for local verification, switched CSV exports to UTF-8 with BOM for Excel compatibility, kept Import-Csv and HTML generation unchanged, and used process-scoped Bypass during testing rather than changing system-wide execution policy.
- Next iteration: Tighten name cleanup for multi-part names and keep a short note on Excel column-delimiter import steps if users need multi-column editing rather than quick viewing.
