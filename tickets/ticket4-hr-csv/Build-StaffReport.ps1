<#
.SYNOPSIS
    Cleans the HR staff export and builds a report by department.
.DESCRIPTION
    Removes duplicates by email, normalises department names and dates,
    flags records with missing or invalid required fields, and exports
    staff-clean.csv, staff-flagged.csv, and staff-report.html.
.PARAMETER InputPath
    Path to the source CSV.
.PARAMETER OutputDir
    Directory for output CSVs and staff-report.html.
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

function Try-Normalize-Date {
    param([string]$dateStr)
    $s = ($dateStr -as [string]).Trim()
    if (-not $s) { return $null }
    $formats = @('yyyy-MM-dd','dd.MM.yyyy','d.M.yyyy','MM/dd/yyyy','M/d/yyyy','dd/MM/yyyy','d/M/yyyy')
    $inv= [System.Globalization.CultureInfo]::InvariantCulture
    $styles = [System.Globalization.DateTimeStyles]::None
    $dt = [datetime]::MinValue
    foreach ($fmt in $formats) {
        if ([datetime]::TryParseExact($s, $fmt, $inv, $styles, [ref]$dt)) {
            return $dt.ToString('yyyy-MM-dd')
        }
    }
    return $null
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
$duplicatesRemoved = 0

foreach ($row in $raw) {
    $id     = ($row.EmployeeID -as [string]).Trim()
    $name   = Normalize-Name $row.FullName
    $email  = ($row.Email -as [string]).Trim().ToLower()
    $dept   = Normalize-Department $row.Department
    $pos    = ($row.Position -as [string]).Trim()
    $rawDate= ($row.HireDate -as [string]).Trim()
    $date   = Try-Normalize-Date $rawDate
    $salary = ($row.Salary -as [string]).Trim()

    $reasons = @()
    if (-not $id) { $reasons += 'Missing EmployeeID' }
    if (-not $name) { $reasons += 'Missing FullName' }
    if (-not $email -or ($email -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$')) { $reasons += 'Invalid/Missing Email' }
    if (-not $dept) { $reasons += 'Missing Department' }
    if (-not $pos) { $reasons += 'Missing Position' }
    if (-not $date) { $reasons += "Invalid/Missing HireDate ($rawDate)" }
    if (-not $salary -or ($salary -notmatch '^\d+(\.\d+)?$')) { $reasons += 'Invalid/Missing Salary' }

    if ($reasons.Count -gt 0) {
        $flaggedList += [PSCustomObject]@{
            EmployeeID = $id
            FullName   = $name
            Email      = $email
            Department = $dept
            Position   = $pos
            HireDate   = $rawDate
            Salary     = $salary
            Reason     = ($reasons -join '; ')
        }
        continue
    }

    if ($seenEmails.ContainsKey($email)) {
        $duplicatesRemoved++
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
        Salary     = [decimal]$salary
    }
}

$cleanCsvPath = Join-Path $OutputDir 'staff-clean.csv'
$flaggedCsvPath = Join-Path $OutputDir 'staff-flagged.csv'
$cleanList | Export-Csv -Path $cleanCsvPath -Encoding utf8BOM
$flaggedList | Export-Csv -Path $flaggedCsvPath -Encoding utf8BOM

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
    $deptEsc = [System.Net.WebUtility]::HtmlEncode($g.Name)
    $htmlLines += "<h2>$deptEsc ($($g.Count) employees) - Total salary: $groupSalary</h2>"
    $htmlLines += '<table><tr><th>EmployeeID</th><th>FullName</th><th>Email</th><th>Position</th><th>HireDate</th><th>Salary</th></tr>'
    foreach ($item in $g.Group) {
        $idEsc     = [System.Net.WebUtility]::HtmlEncode($item.EmployeeID)
        $nameEsc   = [System.Net.WebUtility]::HtmlEncode($item.FullName)
        $emailEsc  = [System.Net.WebUtility]::HtmlEncode($item.Email)
        $posEsc    = [System.Net.WebUtility]::HtmlEncode($item.Position)
        $dateEsc   = [System.Net.WebUtility]::HtmlEncode($item.HireDate)
        $salaryEsc = [System.Net.WebUtility]::HtmlEncode([string]$item.Salary)
        $htmlLines += "<tr><td>$idEsc</td><td>$nameEsc</td><td>$emailEsc</td><td>$posEsc</td><td>$dateEsc</td><td>$salaryEsc</td></tr>"
    }
    $htmlLines += '</table>'
}

$htmlLines += '</body></html>'
$htmlPath = Join-Path $OutputDir 'staff-report.html'
$htmlLines | Set-Content -Path $htmlPath -Encoding UTF8

Write-Host "Summary: rows_in=$rowsIn, duplicates_removed=$duplicatesRemoved, flagged_unrepairable=$($flaggedList.Count), clean_exported=$($cleanList.Count)"
