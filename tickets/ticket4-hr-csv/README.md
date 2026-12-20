# Ticket 4 — HR staff report script

## 1. What was asked

> Attached is our staff list. I need it by department with totals, and some people are in there twice I think. Also the names look strange in some places. Could you just clean it up? We will need this every month from now on.

## 2. What was actually needed

The request left out a lot of details that we had to assume:

- HR said "some people are in there twice I think" but didn't say what counts as a duplicate. I assumed duplicate means same Email, case-insensitive. Because EmployeeID repeats too (like 1001 and 1011), so if we dedup by ID we might drop different people.
- Department names are messy: FIN, I.T., ops, hr, SALES. HR didn't give a standard list. I assumed we should map them to Operations, Finance, Sales, Information Technology and Human Resources.
- Dates are mixed formats (dd.mm.yyyy, yyyy-mm-dd, m/d/yyyy). HR didn't say what format they want. I assumed yyyy-MM-dd.
- "Names look strange" probably means mixed case (Russian uppercase/lowercase). I didn't fully fix name casing, only trimmed spaces.
- Some rows are empty or missing required fields (like EmployeeID 1041). HR said "just clean it up" but didn't say what to do with bad rows. I assumed we flag them as unrepairable and count them, not silently delete them.
- "by department with totals" is not clear. I assumed total = count + total salary per department.
- I would have asked HR: which field defines a duplicate, what the official department names are, what date format they need, and what to do with rows missing data.

## 3. What I did

I wrote Build-StaffReport.ps1. It takes InputPath and OutputDir as parameters, so there are no hardcoded local paths. It has comment-based help. If input file is missing it prints a clear error and exits with code 1.

The script reads the raw CSV, trims fields, normalizes department names and dates, removes duplicates by email, and flags rows with missing required fields. At the end it prints a summary: rows in, duplicates removed, flagged rows, clean exported. It writes staff-clean.csv and staff-report.html grouped by department.

## 4. Evidence

- evidence/get-help-output.txt
- evidence/missing-file-error.txt
- evidence/run-on-another-machine.txt

## 5. What I would do differently

I would ask HR more questions before writing the script instead of assuming. For example, I assumed duplicate is by Email, but maybe HR wants EmployeeID. Also I would handle Russian name capitalization more properly and add a check for invalid salary/date values so they get flagged too.
