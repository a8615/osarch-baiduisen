<#
.SYNOPSIS
    Cleans the HR staff export and builds a report by department.
.DESCRIPTION
    Removes duplicates by email, normalises department names and dates,
    flags records with empty required fields.
.PARAMETER InputPath
    Path to the source CSV.
.PARAMETER OutputDir
    Directory for staff-clean.csv and staff-report.html.
.EXAMPLE
    .\Build-StaffReport.ps1 -InputPath .\input\staff-raw.csv -OutputDir .\output
#>
param(
    [Parameter(Mandatory)][string]$InputPath,
    [Parameter(Mandatory)][string]$OutputDir
)

if (-not (Test-Path $InputPath)) {
    [Console]::Error.WriteLine("Input file not found: $InputPath")
    exit 1
}

if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

function Normalize-Department {
    param([string]$dept)
    $d = ($dept -as [string]).Trim().ToLower()
    switch -Regex ($d) {
        '^(it|i\.t\.|information technology)$' { return 'Information Technology' }
        '^(hr|human resources)$'              { return 'Human Resources' }
        '^(ops|operations)$'                  { return 'Operations' }
        '^(fin|finance)$'                     { return 'Finance' }
        '^(sales)$'                           { return 'Sales' }
        default {
            if (-not $d) { return '' }
            return (Get-Culture).TextInfo.ToTitleCase($d)
        }
    }
}

function Normalize-Date {
    param([string]$dateStr)
    $s = ($dateStr -as [string]).Trim()
    if (-not $s) { return '' }
    $formats = @('dd.MM.yyyy','d.M.yyyy','yyyy-MM-dd','M/d/yyyy','MM/dd/yyyy','d/M/yyyy','dd/MM/yyyy')
    $dt = [datetime]::MinValue
    if ([datetime]::TryParseExact($s, $formats, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$dt)) {
        return $dt.ToString('yyyy-MM-dd')
    }
    if ([datetime]::TryParse($s, [ref]$dt)) {
        return $dt.ToString('yyyy-MM-dd')
    }
    return $s
}

function Normalize-Name {
    param([string]$name)
    $n = ($name -as [string]).Trim()
    if (-not $n) { return '' }
    $parts = $n -split '\s+'
    $out = foreach ($p in $parts) {
        if ($p.Length -gt 0) {
            $p.Substring(0,1).ToUpper() + $p.Substring(1).ToLower()
        }
    }
    return ($out -join ' ')
}

$raw = Import-Csv -Path $InputPath -Encoding UTF8
$rowsIn = $raw.Count
$seenEmails = @{}
$cleanList = @()
$flaggedList = @()

foreach ($row in $raw) {
    $id     = ($row.EmployeeID -as [string]).Trim()
    $name   = Normalize-Name $row.FullName
    $email  = ($row.Email -as [string]).Trim().ToLower()
    $dept   = Normalize-Department $row.Department
    $pos    = ($row.Position -as [string]).Trim()
    $date   = Normalize-Date $row.HireDate
    $salary = ($row.Salary -as [string]).Trim()

    $isEmailValid = $email -match '^[^@\s]+@[^@\s]+\.[^@\s]+$'
    $isSalaryValid = $salary -match '^\d+(\.\d+)?$'

    if (-not $id -or -not $name -or -not $email -or -not $isEmailValid -or -not $dept -or -not $pos -or -not $date -or -not $isSalaryValid) {
        $flaggedList += [PSCustomObject]@{
            EmployeeID = $id
            FullName   = $name
            Email      = $email
            Department = $dept
            Position   = $pos
            HireDate   = $date
            Salary     = $salary
            Reason     = "Missing/invalid required field"
        }
        continue
    }

    if ($seenEmails.ContainsKey($email)) {
        continue
    }
    $seenEmails[$email] = $true

    $cleanList += [PSCustomObject]@{
        EmployeeID = $id
        FullName   = $name
        Email      = $email
        Department = $dept
        Position   = $pos
        HireDate   = $date
        Salary     = $salary
    }
}

$duplicatesRemoved = $rowsIn - $cleanList.Count - $flaggedList.Count
$cleanCsvPath = Join-Path $OutputDir 'staff-clean.csv'
$cleanList | Export-Csv -Path $cleanCsvPath -NoTypeInformation -Encoding UTF8

$grouped = $cleanList | Group-Object Department | Sort-Object Name
$totalCount = $cleanList.Count
$totalSalary = ($cleanList | Measure-Object -Property Salary -Sum).Sum
if (-not $totalSalary) { $totalSalary = 0 }

$htmlLines = @()
$htmlLines += '<!DOCTYPE html>'
$htmlLines += '<html><head><meta charset="utf-8"><title>Staff Report</title>'
$htmlLines += '<style>body{font-family:Arial,sans-serif;margin:20px}table{border-collapse:collapse;margin-bottom:20px}th,td{border:1px solid #ccc;padding:6px 10px;text-align:left}th{background:#f4f4f4}h2{margin-top:24px}</style></head><body>'
$htmlLines += '<h1>Staff Report by Department</h1>'
$htmlLines += "<p>Total employees: $totalCount | Total salary: $totalSalary</p>"

foreach ($g in $grouped) {
    $groupSalary = ($g.Group | Measure-Object -Property Salary -Sum).Sum
    $htmlLines += "<h2>" + $g.Name + " (" + $g.Count + " employees) - Total salary: " + $groupSalary + "</h2>"
    $htmlLines += '<table><tr><th>EmployeeID</th><th>FullName</th><th>Email</th><th>Position</th><th>HireDate</th><th>Salary</th></tr>'
    foreach ($item in $g.Group) {
        $htmlLines += "<tr><td>$($item.EmployeeID)</td><td>$($item.FullName)</td><td>$($item.Email)</td><td>$($item.Position)</td><td>$($item.HireDate)</td><td>$($item.Salary)</td></tr>"
    }
    $htmlLines += '</table>'
}

$htmlLines += '</body></html>'
$htmlPath = Join-Path $OutputDir 'staff-report.html'
$htmlLines | Set-Content -Path $htmlPath -Encoding UTF8

Write-Host "Summary: rows_in=$rowsIn, duplicates_removed=$duplicatesRemoved, flagged_unrepairable=$($flaggedList.Count), clean_exported=$($cleanList.Count)"