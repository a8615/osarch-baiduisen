<#
.SYNOPSIS
  Small admin tool: Disk, Users, Check, NewUser.
.DESCRIPTION
  Without -Action shows a menu. With -Action runs one entry and exits.
.PARAMETER Action
  Disk, Users, Check or NewUser.
.PARAMETER UserName
  The account name for Check or NewUser.
.EXAMPLE
  .\tool.ps1 -Action Disk
.EXAMPLE
  .\tool.ps1 -Action Check -UserName dabenova
.EXAMPLE
  .\tool.ps1 -Action NewUser -UserName dabenova
#>
[CmdletBinding()]
param(
  [string]$Action,
  [string]$UserName
)
$ErrorActionPreference = 'Stop'

function Show-Usage {
  Write-Host "usage: tool.ps1 -Action <Disk|Users|Check|NewUser> [-UserName <name>]"
}
function Test-ValidUser([string]$u) {
  return ($u -cmatch '^[a-z][a-z0-9]{2,15}$')
}
function Require-UserName {
  if ([string]::IsNullOrWhiteSpace($UserName)) {
    [Console]::Error.WriteLine("tool.ps1: give a user name, for example: .\tool.ps1 -Action Check -UserName dabenova")
    exit 2
  }
  if (-not (Test-ValidUser $UserName)) {
    [Console]::Error.WriteLine("tool.ps1: user name must be 3-16 lowercase letters or digits, got '$UserName'")
    exit 2
  }
}
function Read-MenuChoice {
  Write-Host "1) Disk  2) Users  3) Check  4) NewUser  q) Quit"
  $c = Read-Host "Choose"
  switch ($c) {
    '1' { return @{ Action='Disk' } }
    '2' { return @{ Action='Users' } }
    '3' { return @{ Action='Check'; UserName=(Read-Host "User name") } }
    '4' { return @{ Action='NewUser'; UserName=(Read-Host "User name") } }
    default { Show-Usage; exit 2 }
  }
}

if (-not $Action) {
  $m = Read-MenuChoice
  $Action = $m.Action
  if ($m.ContainsKey('UserName')) { $UserName = $m.UserName }
}

switch ($Action) {
  'Disk' {
    Get-PSDrive -PSProvider FileSystem | Select-Object Name, Used, Free | Format-Table -AutoSize
  }
  'Users' {
    quser
  }
  'Check' {
    Require-UserName
    net user $UserName
  }
  'NewUser' {
    Require-UserName
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $p = New-Object Security.Principal.WindowsPrincipal($id)
    if (-not $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
      [Console]::Error.WriteLine("tool.ps1: must be run as Administrator")
      exit 2
    }
    if (Get-LocalUser -Name $UserName -ErrorAction SilentlyContinue) {
      [Console]::Error.WriteLine("tool.ps1: account '$UserName' already exists - nothing changed.")
      exit 3
    }
    if (-not (Get-LocalGroup staff -ErrorAction SilentlyContinue)) {
      New-LocalGroup staff | Out-Null
    }
    $pw = Read-Host -AsSecureString "Password for $UserName"
    New-LocalUser -Name $UserName -Password $pw | Out-Null
    $usersGroup = (Get-LocalGroup -SID 'S-1-5-32-545').Name
    Add-LocalGroupMember -Group $usersGroup -Member $UserName
    Add-LocalGroupMember -Group staff -Member $UserName
    net user $UserName /logonpasswordchg:yes | Out-Null
  }
  default {
    [Console]::Error.WriteLine("tool.ps1: '$Action' is not an entry. Use Disk, Users, Check or NewUser.")
    exit 2
  }
}
