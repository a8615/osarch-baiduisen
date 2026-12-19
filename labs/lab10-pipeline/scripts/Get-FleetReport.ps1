#Requires -Version 7.0
param(
    [string]$StaffPath     = (Join-Path $PSScriptRoot '../input/staff.csv'),
    [string]$InventoryPath = (Join-Path $PSScriptRoot '../input/inventory.csv'),
    [string]$OutDir        = (Join-Path $PSScriptRoot '../output')
)

if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
if (-not (Test-Path $StaffPath))     { throw "Staff list not found: $StaffPath" }
if (-not (Test-Path $InventoryPath)) { throw "Inventory not found: $InventoryPath" }

# Step 1 - live machine data
if ($IsWindows) {
    $os   = Get-CimInstance Win32_OperatingSystem
    $cs   = Get-CimInstance Win32_ComputerSystem
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
    $me = [PSCustomObject]@{
        Hostname   = $env:COMPUTERNAME
        OS         = "$($os.Caption) $($os.Version)"
        MemoryGB   = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
        FreeDiskGB = [math]::Round($disk.FreeSpace / 1GB, 1)
        UptimeDays = [math]::Round((Get-Uptime).TotalDays, 1)
        LastUser   = $cs.UserName
    }
} else {
    $rootDisk = Get-PSDrive -PSProvider FileSystem | Select-Object -First 1
    $me = [PSCustomObject]@{
        Hostname   = [Environment]::MachineName
        OS         = [Environment]::OSVersion.VersionString
        MemoryGB   = 0
        FreeDiskGB = [math]::Round($rootDisk.Free / 1GB, 1)
        UptimeDays = [math]::Round((Get-Uptime).TotalDays, 1)
        LastUser   = [Environment]::UserName
    }
}

# Step 2 - load
$staffRaw     = @(Import-Csv $StaffPath)
$inventoryRaw = @(Import-Csv $InventoryPath)
$rowsIn       = $staffRaw.Count

# Step 3 - clean
$deptMap = @{
    'it'='IT'; 'i.t.'='IT'; 'information technology'='IT'
    'finance'='Finance'; 'fin'='Finance'
    'hr'='HR'; 'human resources'='HR'
    'sales'='Sales'
    'logistics'='Logistics'
}
$formats = [string[]]('yyyy-MM-dd', 'dd.MM.yyyy')
$culture = [Globalization.CultureInfo]::InvariantCulture

$cleaned = foreach ($row in $staffRaw) {
    $issues = @()
    $empId    = if ($null -ne $row.EmployeeId)  { $row.EmployeeId.Trim() }  else { '' }
    $fullName = if ($null -ne $row.FullName)     { $row.FullName.Trim() }    else { '' }
    $deptRaw  = if ($null -ne $row.Department)   { $row.Department.Trim() }  else { '' }
    $email    = if ($null -ne $row.Email)        { $row.Email.Trim().ToLower() } else { '' }
    $hostRaw  = if ($null -ne $row.Hostname)     { $row.Hostname.Trim() }    else { '' }
    $dateRaw  = if ($null -ne $row.HireDate)     { $row.HireDate.Trim() }    else { '' }

    if (-not $empId)    { $issues += 'no EmployeeId' }
    if (-not $fullName) { $issues += 'no FullName' }
    if (-not $deptRaw)  { $issues += 'no Department' }
    if (-not $dateRaw)  { $issues += 'no HireDate' }
    if (-not $hostRaw)  { $issues += 'no Hostname' }

    $dept = $null
    if ($deptRaw) {
        $dept = $deptMap[$deptRaw]
        if (-not $dept) { $issues += "unknown department '$deptRaw'" }
    }

    $hire = $null
    if ($dateRaw) {
        $parsed = [datetime]::MinValue
        if ([datetime]::TryParseExact($dateRaw, $formats, $culture,
                [Globalization.DateTimeStyles]::None, [ref]$parsed)) {
            $hire = $parsed.ToString('yyyy-MM-dd')
        } else {
            $issues += "bad date '$dateRaw'"
        }
    }

    [PSCustomObject]@{
        EmployeeId = $empId
        FullName   = $fullName
        Department = $dept
        Email      = $email
        Hostname   = $hostRaw
        HireDate   = $hire
        Status     = if ($issues.Count -gt 0) { 'FLAGGED' } else { 'OK' }
        Issue      = ($issues -join '; ')
    }
}

$unique = $cleaned | Group-Object EmployeeId | ForEach-Object { $_.Group[0] }
$dupesRemoved = $cleaned.Count - $unique.Count

# Step 4 - join
$machines = @($inventoryRaw) + $me
$byHost = @{}
foreach ($m in $machines) { if ($m.Hostname) { $byHost[$m.Hostname.Trim()] = $m } }$joined = foreach ($person in $unique) {
    $m = $null
    if ($person.Hostname) { $m = $byHost[$person.Hostname] }
    $status = $person.Status
    $issue  = $person.Issue
    if (-not $m) {
        if ($status -eq 'OK') { $status = 'FLAGGED' }
        $issue = if ($issue) { "$issue; no machine report" } else { 'no machine report' }
    }
    [PSCustomObject]@{
        EmployeeId = $person.EmployeeId
        FullName   = $person.FullName
        Department = $person.Department
        Email      = $person.Email
        Hostname   = $person.Hostname
        HireDate   = $person.HireDate
        OS         = if ($m) { $m.OS } else { $null }
        MemoryGB   = if ($m) { [double]$m.MemoryGB } else { $null }
        FreeDiskGB = if ($m) { [double]$m.FreeDiskGB } else { $null }
        UptimeDays = if ($m) { [double]$m.UptimeDays } else { $null }
        Status     = $status
        Issue      = $issue
    }
}

$staffHosts = @($joined | Where-Object { $_.Hostname } | ForEach-Object { $_.Hostname })
$orphans = @($machines | Where-Object { $_.Hostname -and ($staffHosts -notcontains $_.Hostname.Trim()) })

$needsAttention = @($joined | Where-Object {
    $_.Status -eq 'OK' -and (
        ($null -ne $_.FreeDiskGB -and $_.FreeDiskGB -lt 10) -or
        ($null -ne $_.UptimeDays -and $_.UptimeDays -gt 30)
    )
})
$flagged = @($joined | Where-Object Status -eq 'FLAGGED')
$okCount = @($joined | Where-Object Status -eq 'OK').Count

# Step 5 - export
$csvPath = Join-Path $OutDir 'fleet-clean.csv'
$joined | Select-Object EmployeeId, FullName, Department, Email, Hostname, HireDate, OS, MemoryGB, FreeDiskGB, UptimeDays, Status, Issue |
    Export-Csv $csvPath -NoTypeInformation -Encoding utf8BOM

$summary = @"
<h1>Fleet Report</h1>
<table>
<tr><td>Rows in</td><td>$rowsIn</td></tr>
<tr><td>Duplicates removed</td><td>$dupesRemoved</td></tr>
<tr><td>Rows flagged</td><td>$($flagged.Count)</td></tr>
<tr><td>Rows OK</td><td>$okCount</td></tr>
<tr><td>Check</td><td>$rowsIn = $okCount + $($flagged.Count) + $dupesRemoved</td></tr>
</table>
"@

$parts = @($summary)
foreach ($g in ($joined | Group-Object Department | Sort-Object Name)) {
    $heading = "<h2>$($g.Name) ($($g.Count))</h2>"
    $parts += $g.Group | Sort-Object FullName |
        ConvertTo-Html -Fragment -Property EmployeeId, FullName, Hostname, OS, FreeDiskGB, Status, Issue -PreContent $heading
}
$parts += '<h2>Needs attention</h2>'
if ($needsAttention.Count -gt 0) {
    $parts += $needsAttention | ConvertTo-Html -Fragment -Property FullName, Hostname, FreeDiskGB, UptimeDays
} else { $parts += '<p>None.</p>' }

$parts += '<h2>Machines with no owner</h2>'
if ($orphans.Count -gt 0) {
    $parts += $orphans | ConvertTo-Html -Fragment -Property Hostname, OS, FreeDiskGB, UptimeDays
} else { $parts += '<p>None.</p>' }

$parts += '<h2>Flagged rows</h2>'
if ($flagged.Count -gt 0) {
    $parts += $flagged | ConvertTo-Html -Fragment -Property EmployeeId, FullName, Department, Hostname, Status, Issue
} else { $parts += '<p>None.</p>' }

$css = '<style>body{font-family:sans-serif;margin:20px} td,th{border:1px solid #ccc;padding:4px 8px;text-align:left} table{border-collapse:collapse;margin:10px 0}</style>'
$htmlPath = Join-Path $OutDir 'fleet-report.html'
ConvertTo-Html -Title 'Fleet report' -Head $css -Body ($parts -join "`n") | Out-File $htmlPath -Encoding utf8

Write-Host "Rows in: $rowsIn | Duplicates removed: $dupesRemoved | Flagged: $($flagged.Count) | OK: $okCount"
Write-Host "Check: $rowsIn = $okCount + $($flagged.Count) + $dupesRemoved"
Write-Host "CSV written to $csvPath"
Write-Host "HTML written to $htmlPath"
