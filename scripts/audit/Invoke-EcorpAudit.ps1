<#
.SYNOPSIS
    Read-only security configuration audit for the E Corp lab (10 checks). Writes CSV + Markdown.
.DESCRIPTION
    TYPE: READ-ONLY - reads configuration only; changes nothing. The only writes are the two
    output files (and the output folder if it doesn't exist).
    Host checks H1-H6 run on every host. Domain checks D1-D4 run only on a domain controller
    (reported as N/A elsewhere so before/after tables line up).
    Domain checks use ADSI (no RSAT/ActiveDirectory module needed).
    H1-H3 need an elevated session; without elevation they report ERROR.
.PARAMETER OutputPath
    Folder for <Phase>-19-<host>-audit.csv and .md (e.g. \\VBOXSVR\evidence\p4).
.PARAMETER Phase
    p4 (baseline) or p6 (re-assessment). Used in file names.
.PARAMETER MaxLockoutThreshold
    Highest acceptable lockout threshold (0 always fails).
.PARAMETER MinPasswordLength
    Lowest acceptable minimum password length.
.PARAMETER ApprovedAdminPattern
    Regex for approved privileged account names.
.PARAMETER ApprovedAdminAccounts
    Exact names also allowed in Domain Admins (break-glass).
.EXAMPLE
    .\Invoke-EcorpAudit.ps1 -OutputPath \\VBOXSVR\evidence\p4 -Phase p4
.NOTES
    PowerShell 5.1. Version 1.1.2. NetBIOS check parses English ipconfig output.
    Controls column lists NIST SP 800-53 IDs only. 1.1.2 dropped the CIS placeholder column; the Phase 4 and Phase 6 outputs were produced with 1.1.1 and carry it.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$OutputPath,
    [ValidatePattern('^p\d$')][string]$Phase = 'p4',
    [ValidateRange(1, 10)][int]$MaxLockoutThreshold = 5,
    [ValidateRange(8, 64)][int]$MinPasswordLength = 14,
    [string]$ApprovedAdminPattern = '^adm-',
    [string[]]$ApprovedAdminAccounts = @('Administrator')
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$ScriptVersion = '1.1.2'

$hostName = $env:COMPUTERNAME
$cs       = Get-CimInstance -ClassName Win32_ComputerSystem
$isDC     = ($cs.DomainRole -ge 4)          # 4 = backup DC, 5 = primary DC
$role     = if ($isDC) { 'DomainController' } else { 'Member' }
$isAdmin  = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
                [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { Write-Warning 'Not elevated: H1-H3 will report ERROR. Re-run as administrator.' }

$results = New-Object System.Collections.Generic.List[object]

function Add-Result {
    param([string]$Id, [string]$Check, [string]$Scope, [string]$Expected, [string]$Actual,
          [string]$Result, [string]$Controls)
    $results.Add([pscustomobject]@{
        Phase = $Phase; Host = $hostName; Role = $role; Id = $Id; Check = $Check; Scope = $Scope
        Expected = $Expected; Actual = $Actual; Result = $Result; Controls = $Controls
        Time = (Get-Date).ToString('s')
    })
}

function Invoke-Check {
    param([string]$Id, [string]$Check, [string]$Scope, [string]$Expected, [string]$Controls, [scriptblock]$Test)
    try {
        $r = & $Test                               # must return @{ Actual = ...; Pass = $true/$false }
        $res = 'FAIL'; if ($r.Pass) { $res = 'PASS' }
        Add-Result $Id $Check $Scope $Expected ([string]$r.Actual) $res $Controls
    }
    catch {
        Add-Result $Id $Check $Scope $Expected ("ERROR: " + $_.Exception.Message) 'ERROR' $Controls
    }
}

function Get-LdapSearcher([string]$Filter, [string]$SearchRoot) {
    $ds = New-Object System.DirectoryServices.DirectorySearcher
    if ($SearchRoot) { $ds.SearchRoot = New-Object System.DirectoryServices.DirectoryEntry("LDAP://$SearchRoot") }
    $ds.Filter = $Filter
    return $ds
}

function Get-GroupMemberNames([string]$GroupSam) {
    $ds = Get-LdapSearcher "(&(objectCategory=group)(sAMAccountName=$GroupSam))" $null
    [void]$ds.PropertiesToLoad.Add('member')
    $g = $ds.FindOne()
    if ($null -eq $g) { throw "Group not found: $GroupSam" }
    $names = @()
    foreach ($dn in $g.Properties['member']) {
        $e = New-Object System.DirectoryServices.DirectoryEntry("LDAP://$dn")
        $names += [string]$e.Properties['sAMAccountName'][0]
    }
    return $names                                  # direct members only (nested groups not expanded); callers wrap in @()
}

# ===================== HOST CHECKS (every host) =====================

Invoke-Check 'H1' 'SMBv1 server protocol disabled' 'Host' 'EnableSMB1Protocol = False' 'NIST CM-7' {
    $cfg = Get-SmbServerConfiguration
    $feature = 'unknown'
    try { $feature = [string](Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol).State } catch { $feature = 'n/a' }
    @{ Actual = "EnableSMB1Protocol=$($cfg.EnableSMB1Protocol); SMB1Protocol feature=$feature"
       Pass   = (-not $cfg.EnableSMB1Protocol) }
}

Invoke-Check 'H2' 'SMB server signing required' 'Host' 'RequireSecuritySignature = True' 'NIST SC-8' {
    $cfg = Get-SmbServerConfiguration
    @{ Actual = "RequireSecuritySignature=$($cfg.RequireSecuritySignature); EnableSecuritySignature=$($cfg.EnableSecuritySignature)"
       Pass   = [bool]$cfg.RequireSecuritySignature }
}

Invoke-Check 'H3' 'No share open to Everyone/Anonymous' 'Host' 'None (NETLOGON/SYSVOL Read allowed)' 'NIST AC-3, AC-6' {
    $bad = @()
    $shares = @(Get-SmbShare | Where-Object { -not $_.Special })
    foreach ($s in $shares) {
        $aces = @(Get-SmbShareAccess -Name $s.Name | Where-Object {
            $_.AccessControlType -eq 'Allow' -and ($_.AccountName -eq 'Everyone' -or $_.AccountName -like '*ANONYMOUS LOGON')
        })
        foreach ($a in $aces) {
            $byDesign = (@('NETLOGON', 'SYSVOL') -contains $s.Name) -and ([string]$a.AccessRight -eq 'Read')
            if (-not $byDesign) { $bad += "$($s.Name):$($a.AccountName):$($a.AccessRight)" }
        }
    }
    $actual = 'none'; if ($bad.Count -gt 0) { $actual = $bad -join '; ' }
    @{ Actual = "Shares checked=$($shares.Count); open=$actual"; Pass = ($bad.Count -eq 0) }
}

Invoke-Check 'H4' 'LLMNR disabled by policy' 'Host' 'EnableMulticast = 0' 'NIST CM-7' {
    $key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient'
    $value = $null
    if (Test-Path $key) {
        $p = Get-ItemProperty -Path $key
        if ($p.PSObject.Properties.Name -contains 'EnableMulticast') { $value = $p.EnableMulticast }
    }
    $shown = 'not set (LLMNR on by default)'; if ($null -ne $value) { $shown = [string]$value }
    @{ Actual = "EnableMulticast=$shown"; Pass = ($null -ne $value -and [int]$value -eq 0) }
}

Invoke-Check 'H5' 'NetBIOS over TCP/IP disabled (effective)' 'Host' 'All adapters: Disabled' 'NIST CM-7' {
    $states = @(ipconfig /all | Select-String -Pattern 'NetBIOS over Tcpip' |
        ForEach-Object { ($_.Line -split ':', 2)[1].Trim() })
    $wmi = @(Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=true' |
        ForEach-Object { "TcpipNetbiosOptions=$($_.TcpipNetbiosOptions)" })
    $allOff = ($states.Count -gt 0) -and (@($states | Where-Object { $_ -ne 'Disabled' }).Count -eq 0)
    @{ Actual = "ipconfig=$($states -join ','); WMI=$($wmi -join ',')"; Pass = $allOff }
}

Invoke-Check 'H6' 'Windows LAPS in place' 'Host' 'DC: schema extended | WS: BackupDirectory=2 (AD)' 'NIST IA-5, AC-2' {
    if ($isDC) {
        $schemaNC = [string]([ADSI]'LDAP://RootDSE').Properties['schemaNamingContext'][0]
        $ds = Get-LdapSearcher '(lDAPDisplayName=msLAPS-PasswordExpirationTime)' $schemaNC
        $found = ($null -ne $ds.FindOne())
        @{ Actual = "Schema attribute msLAPS-PasswordExpirationTime present=$found"; Pass = $found }
    }
    else {
        # Microsoft Learn: GPO policy root = ...\Windows\CurrentVersion\Policies\LAPS; CSP/Intune root = ...\Policies\LAPS
        $keys = @('HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\LAPS', 'HKLM:\Software\Microsoft\Policies\LAPS')
        $key = $keys | Where-Object { Test-Path $_ } | Select-Object -First 1
        $bd = $null; $acct = 'n/a'
        if ($key) {
            $p = Get-ItemProperty -Path $key
            if ($p.PSObject.Properties.Name -contains 'BackupDirectory') { $bd = $p.BackupDirectory }
            if ($p.PSObject.Properties.Name -contains 'AdministratorAccountName') { $acct = $p.AdministratorAccountName }
        }
        $shown = 'not configured'; if ($null -ne $bd) { $shown = [string]$bd }
        @{ Actual = "BackupDirectory=$shown; ManagedAccount=$acct"; Pass = ($null -ne $bd -and [int]$bd -eq 2) }
    }
}

# ===================== DOMAIN CHECKS (DC only) =====================

$domainChecks = @(
    @{ Id = 'D1'; Check = 'Account lockout threshold set';      Expected = "1..$MaxLockoutThreshold";              Controls = 'NIST AC-7' },
    @{ Id = 'D2'; Check = 'Minimum password length';            Expected = ">= $MinPasswordLength";                Controls = 'NIST IA-5(1)' },
    @{ Id = 'D3'; Check = 'Domain Admins = approved only';      Expected = "Administrator + $ApprovedAdminPattern"; Controls = 'NIST AC-6(5), AC-2' },
    @{ Id = 'D4'; Check = 'Admin accounts in Protected Users';  Expected = 'Every adm-* DA in Protected Users';     Controls = 'NIST AC-6(5), IA-5' }
)

if (-not $isDC) {
    foreach ($d in $domainChecks) { Add-Result $d.Id $d.Check 'Domain' $d.Expected 'Runs on DC01 only' 'N/A' $d.Controls }
}
else {
    $domain = $null
    try {
        $domainDN = [string]([ADSI]'LDAP://RootDSE').Properties['defaultNamingContext'][0]
        $domain   = New-Object System.DirectoryServices.DirectoryEntry("LDAP://$domainDN")
    }
    catch { Write-Warning "Cannot bind to AD: $($_.Exception.Message) - D1-D4 will report ERROR." }

    Invoke-Check 'D1' $domainChecks[0].Check 'Domain' $domainChecks[0].Expected $domainChecks[0].Controls {
        if ($null -eq $domain) { throw 'Not bound to AD' }
        $t = [int]$domain.Properties['lockoutThreshold'][0]
        @{ Actual = "lockoutThreshold=$t"; Pass = ($t -ge 1 -and $t -le $MaxLockoutThreshold) }
    }
    Invoke-Check 'D2' $domainChecks[1].Check 'Domain' $domainChecks[1].Expected $domainChecks[1].Controls {
        if ($null -eq $domain) { throw 'Not bound to AD' }
        $m = [int]$domain.Properties['minPwdLength'][0]
        @{ Actual = "minPwdLength=$m"; Pass = ($m -ge $MinPasswordLength) }
    }
    Invoke-Check 'D3' $domainChecks[2].Check 'Domain' $domainChecks[2].Expected $domainChecks[2].Controls {
        $members = @(Get-GroupMemberNames 'Domain Admins')
        $unapproved = @($members | Where-Object { ($ApprovedAdminAccounts -notcontains $_) -and ($_ -notmatch $ApprovedAdminPattern) })
        $u = 'none'; if ($unapproved.Count -gt 0) { $u = $unapproved -join ',' }
        @{ Actual = "members=$($members -join ','); unapproved=$u"; Pass = ($unapproved.Count -eq 0) }
    }
    Invoke-Check 'D4' $domainChecks[3].Check 'Domain' $domainChecks[3].Expected $domainChecks[3].Controls {
        $admins    = @(Get-GroupMemberNames 'Domain Admins' | Where-Object { $_ -match $ApprovedAdminPattern })
        $protected = @(Get-GroupMemberNames 'Protected Users')
        $missing   = @($admins | Where-Object { $protected -notcontains $_ })
        $m = 'none'; if ($missing.Count -gt 0) { $m = $missing -join ',' }
        @{ Actual = "adm accounts=$(@($admins).Count); not protected=$m"
           Pass   = ($admins.Count -gt 0 -and $missing.Count -eq 0) }
    }
}

# ===================== OUTPUT =====================

if (-not (Test-Path $OutputPath)) { New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null }
$baseName = '{0}-19-{1}-audit' -f $Phase, $hostName.ToLower()
$csvFile  = Join-Path $OutputPath "$baseName.csv"
$mdFile   = Join-Path $OutputPath "$baseName.md"

$results | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8

$applicable = @($results | Where-Object { $_.Result -ne 'N/A' })
$passCount  = @($applicable | Where-Object { $_.Result -eq 'PASS' }).Count
$md = New-Object System.Collections.Generic.List[string]
$md.Add("# Audit $Phase - $hostName ($role)")
$md.Add('')
$md.Add("- Run: $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')) by $env:USERDOMAIN\$env:USERNAME (elevated: $isAdmin)")
$md.Add("- Script: Invoke-EcorpAudit.ps1 v$ScriptVersion (read-only)")
$md.Add("- Result: **$passCount / $($applicable.Count) PASS**")
$md.Add('')
$md.Add('| ID | Check | Expected | Actual | Result | Controls |')
$md.Add('|---|---|---|---|---|---|')
foreach ($r in $results) {
    $cells = @($r.Id, $r.Check, $r.Expected, $r.Actual, $r.Result, $r.Controls) | ForEach-Object { ([string]$_) -replace '\|', '\|' }
    $md.Add('| ' + ($cells -join ' | ') + ' |')
}
$md | Set-Content -Path $mdFile -Encoding UTF8

$results | Format-Table Id, Result, Check, Actual -AutoSize -Wrap
Write-Host "PASS $passCount / $($applicable.Count)  ->  $csvFile ; $mdFile"
