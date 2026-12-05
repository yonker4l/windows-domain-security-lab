<#
.SYNOPSIS
    Bulk-creates E Corp users from a CSV into department OUs and role groups.
.DESCRIPTION
    TYPE: CHANGES SYSTEM - creates AD user accounts and adds them to GG-<Dept>-Staff.
    Pass 1 creates accounts (temporary password, must change at next logon).
    Pass 2 sets the Manager attribute once every account exists.
    Bad rows (blank fields, unknown department, duplicate SamAccountName, missing OU)
    are logged and skipped; the batch always completes. A -WhatIf rehearsal also writes
    its run log (rows marked WhatIf).
    The temporary password is prompted once (Read-Host -AsSecureString) and never logged.
.PARAMETER CsvPath
    CSV with columns FirstName,LastName,SamAccountName,Department,Title,Manager.
.PARAMETER DomainDN
    Distinguished name of the domain.
.PARAMETER UpnSuffix
    UPN suffix for new accounts.
.PARAMETER LogDirectory
    Folder for the CSV run log (outside the repo).
.EXAMPLE
    .\New-EcorpUsers.ps1 -CsvPath C:\Lab\data\users.csv -WhatIf
.EXAMPLE
    .\New-EcorpUsers.ps1 -CsvPath C:\Lab\data\users.csv
.NOTES
    PowerShell 5.1. Requires the ActiveDirectory module. Run New-EcorpOUs.ps1 first.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Leaf })][string]$CsvPath,
    [string]$DomainDN     = 'DC=evilcorp,DC=internal',
    [string]$UpnSuffix    = 'evilcorp.internal',
    [string]$LogDirectory = 'C:\Lab\logs'
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$validDepartments = @('Finance', 'HR', 'IT', 'Sales')
$requiredColumns  = @('FirstName', 'LastName', 'SamAccountName', 'Department', 'Title', 'Manager')

$rows = @(Import-Csv -Path $CsvPath)
if ($rows.Count -eq 0) { throw "CSV is empty: $CsvPath" }
$missing = @($requiredColumns | Where-Object { $rows[0].PSObject.Properties.Name -notcontains $_ })
if ($missing.Count -gt 0) { throw "CSV is missing column(s): $($missing -join ', ')" }

# -WhatIf:$false so a rehearsal still writes its log (the run you most want a record of)
if (-not (Test-Path $LogDirectory)) { New-Item -ItemType Directory -Path $LogDirectory -Force -WhatIf:$false | Out-Null }
$mode = 'run'; if ($WhatIfPreference) { $mode = 'whatif' }
$logFile = Join-Path $LogDirectory ("new-ecorp-users-{0}-{1}.csv" -f (Get-Date -Format 'yyyyMMdd-HHmmss-fff'), $mode)
$log = New-Object System.Collections.Generic.List[object]
function Write-RunLog([string]$Sam, [string]$Action, [string]$Result, [string]$Message) {
    $log.Add([pscustomobject]@{
        Time = (Get-Date).ToString('s'); SamAccountName = $Sam; Action = $Action; Result = $Result; Message = $Message
    })
}

# Prompt only when we will really create accounts
$tempPassword = $null
if (-not $WhatIfPreference) {
    $tempPassword = Read-Host -AsSecureString -Prompt 'Temporary password for ALL new users (they must change it at first logon)'
}

$created = 0; $skipped = 0; $failed = 0

# --- Pass 1: create accounts --------------------------------------------------
foreach ($row in $rows) {
    $sam  = ([string]$row.SamAccountName).Trim().ToLower()
    $dept = ([string]$row.Department).Trim()

    $blank = @('FirstName', 'LastName', 'SamAccountName', 'Department') |
        Where-Object { [string]::IsNullOrWhiteSpace([string]$row.$_) }
    if (@($blank).Count -gt 0) {
        Write-Warning "SKIP '$sam' - blank field(s): $(@($blank) -join ', ')"
        Write-RunLog $sam 'Create' 'Skipped' "Blank: $(@($blank) -join ', ')"; $skipped++; continue
    }
    if ($validDepartments -notcontains $dept) {
        Write-Warning "SKIP $sam - unknown department '$dept'"
        Write-RunLog $sam 'Create' 'Skipped' "Unknown department $dept"; $skipped++; continue
    }
    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Warning "SKIP $sam - already exists"
        Write-RunLog $sam 'Create' 'Skipped' 'Already exists'; $skipped++; continue
    }
    $ou = "OU=$dept,OU=Departments,OU=ECORP,$DomainDN"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ou'" -ErrorAction SilentlyContinue)) {
        Write-Warning "SKIP $sam - OU not found: $ou"
        Write-RunLog $sam 'Create' 'Skipped' "OU not found $ou"; $skipped++; continue
    }

    $displayName = "$($row.FirstName.Trim()) $($row.LastName.Trim())"
    $group = "GG-$dept-Staff"
    try {
        if ($PSCmdlet.ShouldProcess("$sam ($displayName)", "Create user in $ou and add to $group")) {
            New-ADUser -Name $displayName -DisplayName $displayName `
                -GivenName $row.FirstName.Trim() -Surname $row.LastName.Trim() `
                -SamAccountName $sam -UserPrincipalName "$sam@$UpnSuffix" `
                -Title ([string]$row.Title).Trim() -Department $dept -Company 'E Corp' `
                -Path $ou -AccountPassword $tempPassword -ChangePasswordAtLogon $true -Enabled $true
            Add-ADGroupMember -Identity $group -Members $sam
            Write-Host "OK    $sam -> $dept / $group"
            Write-RunLog $sam 'Create' 'Created' "$ou; $group"; $created++
        }
        else { Write-RunLog $sam 'Create' 'WhatIf' "Would create in $ou; $group" }
    }
    catch {
        Write-Warning "FAIL  $sam - $($_.Exception.Message)"
        Write-RunLog $sam 'Create' 'Failed' $_.Exception.Message; $failed++
        continue   # one bad row never stops the batch
    }
}

# --- Pass 2: managers ------------------------------------------------------------
foreach ($row in $rows) {
    $sam = ([string]$row.SamAccountName).Trim().ToLower()
    $mgr = ([string]$row.Manager).Trim().ToLower()
    if ([string]::IsNullOrWhiteSpace($mgr)) { continue }
    try {
        $userExists = Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue
        $mgrExists  = Get-ADUser -Filter "SamAccountName -eq '$mgr'" -ErrorAction SilentlyContinue
        if (-not $userExists -or -not $mgrExists) { continue }
        if ($PSCmdlet.ShouldProcess($sam, "Set manager to $mgr")) {
            Set-ADUser -Identity $sam -Manager $mgr
            Write-RunLog $sam 'SetManager' 'OK' $mgr
        }
    }
    catch { Write-RunLog $sam 'SetManager' 'Failed' $_.Exception.Message }
}

$log | Export-Csv -Path $logFile -NoTypeInformation -Encoding UTF8 -WhatIf:$false
Write-Host "Run log: $logFile"
[pscustomobject]@{ Created = $created; Skipped = $skipped; Failed = $failed }
