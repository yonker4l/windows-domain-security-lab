<#
.SYNOPSIS
    Generates a controlled burst of failed domain authentications against lab.lockouttest.
.DESCRIPTION
    TYPE: CHANGES STATE - each attempt increments badPwdCount on the DC; with a lockout policy
    in place it WILL lock lab.lockouttest. It changes no configuration.
    Safety limits (all enforced in code):
      - Target is fixed to lab.lockouttest (ValidateSet) - no other account can be passed.
      - Refuses to run unless this computer is joined to evilcorp.internal.
      - Refuses if the target has any group membership beyond Domain Users or adminCount=1.
      - 1-20 attempts, 1-60 s apart. Wrong passwords are random GUID strings, never real guesses.
    Method: System.DirectoryServices.AccountManagement PrincipalContext.ValidateCredentials
    (Negotiate - authenticates against the DC, not an interactive logon on this machine).
    Writes a per-attempt CSV and a summary TXT with the exact time window for Splunk.
.PARAMETER SamAccountName
    Always lab.lockouttest.
.PARAMETER Attempts
    Number of failed attempts (1-20). Guide uses 8.
.PARAMETER DelaySeconds
    Pause between attempts (1-60). Guide uses 2.
.PARAMETER OutputPath
    Evidence folder, e.g. \\VBOXSVR\evidence\p4
.PARAMETER Phase
    p4 or p6 (file names).
.EXAMPLE
    .\Invoke-FailedLogonBurst.ps1 -SamAccountName lab.lockouttest -Attempts 8 -DelaySeconds 2 -OutputPath \\VBOXSVR\evidence\p4 -Phase p4
.NOTES
    PowerShell 5.1. Run on WS01 as a standard domain user (mkhan). No admin rights needed.
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [ValidateSet('lab.lockouttest')][string]$SamAccountName = 'lab.lockouttest',
    [ValidateRange(1, 20)][int]$Attempts = 8,
    [ValidateRange(1, 60)][int]$DelaySeconds = 2,
    [Parameter(Mandatory)][string]$OutputPath,
    [ValidatePattern('^p\d$')][string]$Phase = 'p4',
    [string]$Domain = 'evilcorp.internal'
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.DirectoryServices.AccountManagement

# --- Guard 1: right domain ---------------------------------------------------------
$joined = (Get-CimInstance Win32_ComputerSystem).Domain
if ($joined -ne $Domain) { throw "Refusing: this computer is joined to '$joined', not '$Domain'." }

# --- Guard 2: target is an unprivileged test account ---------------------------------
function Get-TargetState {
    $ds = New-Object System.DirectoryServices.DirectorySearcher
    $ds.Filter = "(&(objectCategory=person)(objectClass=user)(sAMAccountName=$SamAccountName))"
    foreach ($p in 'memberOf', 'adminCount', 'badPwdCount', 'lockoutTime', 'badPasswordTime', 'distinguishedName') {
        [void]$ds.PropertiesToLoad.Add($p)
    }
    $r = $ds.FindOne()
    if ($null -eq $r) { throw "Account $SamAccountName not found." }
    $lockout = 0; if ($r.Properties['lockouttime'].Count -gt 0) { $lockout = [int64]$r.Properties['lockouttime'][0] }
    $bad     = 0; if ($r.Properties['badpwdcount'].Count -gt 0) { $bad = [int]$r.Properties['badpwdcount'][0] }
    $admin   = 0; if ($r.Properties['admincount'].Count -gt 0) { $admin = [int]$r.Properties['admincount'][0] }
    [pscustomobject]@{
        DistinguishedName = [string]$r.Properties['distinguishedname'][0]
        Groups            = $r.Properties['memberof'].Count
        AdminCount        = $admin
        BadPwdCount       = $bad
        LockedOut         = ($lockout -gt 0)
    }
}

$before = Get-TargetState
if ($before.Groups -gt 0 -or $before.AdminCount -eq 1) {
    throw "Refusing: $SamAccountName has group memberships or adminCount=1. It must be an unprivileged test account."
}
if ($before.DistinguishedName -notlike '*OU=TestAccounts,*') { throw "Refusing: $SamAccountName is not in OU=TestAccounts." }

if (-not $PSCmdlet.ShouldProcess($SamAccountName, "Send $Attempts failed authentications ($DelaySeconds s apart)")) { return }

# --- Burst --------------------------------------------------------------------------------
if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$stamp   = Get-Date -Format 'yyyyMMdd-HHmmss'
$csvFile = Join-Path $OutputPath ("{0}-burst-{1}-{2}.csv" -f $Phase, $env:COMPUTERNAME.ToLower(), $stamp)
$txtFile = Join-Path $OutputPath ("{0}-burst-{1}-{2}-summary.txt" -f $Phase, $env:COMPUTERNAME.ToLower(), $stamp)

$ctx  = New-Object System.DirectoryServices.AccountManagement.PrincipalContext(
            [System.DirectoryServices.AccountManagement.ContextType]::Domain, $Domain)
$rows = New-Object System.Collections.Generic.List[object]
$start = Get-Date

for ($i = 1; $i -le $Attempts; $i++) {
    $wrong  = 'Wrong-' + [guid]::NewGuid().ToString('N')     # never a real password guess
    $result = 'unknown'
    try   { $result = [string]$ctx.ValidateCredentials($SamAccountName, $wrong) }
    catch { $result = 'Exception: ' + $_.Exception.Message }
    $rows.Add([pscustomobject]@{ Time = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss.fff zzz'); Attempt = $i; Account = $SamAccountName; Result = $result })
    Write-Host ("[{0}] attempt {1}/{2}: {3}" -f (Get-Date -Format 'HH:mm:ss'), $i, $Attempts, $result)
    if ($i -lt $Attempts) { Start-Sleep -Seconds $DelaySeconds }
}

$end = Get-Date
$ctx.Dispose()
$after = Get-TargetState

$rows | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8
@(
    "Phase:          $Phase"
    "Source host:    $env:COMPUTERNAME (run as $env:USERDOMAIN\$env:USERNAME)"
    "Target:         $SamAccountName"
    "Attempts:       $Attempts, $DelaySeconds s apart, method PrincipalContext.ValidateCredentials (Negotiate)"
    "Window start:   $($start.ToString('yyyy-MM-dd HH:mm:ss zzz'))"
    "Window end:     $($end.ToString('yyyy-MM-dd HH:mm:ss zzz'))"
    "Before:         LockedOut=$($before.LockedOut) BadPwdCount=$($before.BadPwdCount)"
    "After:          LockedOut=$($after.LockedOut) BadPwdCount=$($after.BadPwdCount)"
    "Splunk search:  earliest=""$($start.AddMinutes(-1).ToString('MM/dd/yyyy:HH:mm:ss'))"" latest=""$($end.AddMinutes(2).ToString('MM/dd/yyyy:HH:mm:ss'))"""
) | Set-Content -Path $txtFile -Encoding UTF8

Get-Content $txtFile
