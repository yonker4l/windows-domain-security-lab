<#
.SYNOPSIS
    Creates the E Corp OU tree and the AGDLP role/resource groups.
.DESCRIPTION
    TYPE: CHANGES SYSTEM - creates OUs and security groups in Active Directory.
    Idempotent: OUs and groups that already exist are skipped, so a re-run is safe.
    Creates:
      OU=ECORP with Departments (Finance, HR, IT, Sales), Groups, Workstations,
      AdminAccounts, ServiceAccounts, TestAccounts, Disabled.
      Global role groups  GG-<Dept>-Staff
      Domain local groups DL-FinanceShare-RW, DL-FinanceShare-R
      Global group        helpdesk (delegated password resets - delegate in ADUC)
      Nesting (AGDLP)     GG-Finance-Staff -> DL-FinanceShare-RW, GG-IT-Staff -> helpdesk
.PARAMETER DomainDN
    Distinguished name of the domain.
.EXAMPLE
    .\New-EcorpOUs.ps1 -WhatIf
    Shows what would be created. Run this first.
.EXAMPLE
    .\New-EcorpOUs.ps1 -Verbose
.NOTES
    PowerShell 5.1. Requires the ActiveDirectory module (DC01 or RSAT). Run as a Domain Admin.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$DomainDN = 'DC=evilcorp,DC=internal'
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$root = "OU=ECORP,$DomainDN"
$created = 0; $skipped = 0

# --- 1. OUs (parents before children) ---------------------------------------
$ous = @(
    @{ Name = 'ECORP';           Path = $DomainDN },
    @{ Name = 'Departments';     Path = $root },
    @{ Name = 'Finance';         Path = "OU=Departments,$root" },
    @{ Name = 'HR';              Path = "OU=Departments,$root" },
    @{ Name = 'IT';              Path = "OU=Departments,$root" },
    @{ Name = 'Sales';           Path = "OU=Departments,$root" },
    @{ Name = 'Groups';          Path = $root },
    @{ Name = 'Workstations';    Path = $root },
    @{ Name = 'AdminAccounts';   Path = $root },
    @{ Name = 'ServiceAccounts'; Path = $root },
    @{ Name = 'TestAccounts';    Path = $root },
    @{ Name = 'Disabled';        Path = $root }
)

foreach ($ou in $ous) {
    $dn = "OU=$($ou.Name),$($ou.Path)"
    if (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$dn'" -ErrorAction SilentlyContinue) {
        Write-Verbose "Exists, skipping: $dn"; $skipped++; continue
    }
    if ($PSCmdlet.ShouldProcess($dn, 'Create OU')) {
        New-ADOrganizationalUnit -Name $ou.Name -Path $ou.Path -ProtectedFromAccidentalDeletion $true
        Write-Host "Created OU     $dn"; $created++
    }
}

# --- 2. Groups ---------------------------------------------------------------
$groupPath = "OU=Groups,$root"
$groups = @(
    @{ Name = 'GG-Finance-Staff';   Scope = 'Global';      Desc = 'Role: Finance department staff' },
    @{ Name = 'GG-HR-Staff';        Scope = 'Global';      Desc = 'Role: HR department staff' },
    @{ Name = 'GG-IT-Staff';        Scope = 'Global';      Desc = 'Role: IT department staff' },
    @{ Name = 'GG-Sales-Staff';     Scope = 'Global';      Desc = 'Role: Sales department staff' },
    @{ Name = 'DL-FinanceShare-RW'; Scope = 'DomainLocal'; Desc = 'Resource: \\DC01\Finance modify' },
    @{ Name = 'DL-FinanceShare-R';  Scope = 'DomainLocal'; Desc = 'Resource: \\DC01\Finance read only' },
    @{ Name = 'helpdesk';           Scope = 'Global';      Desc = 'Delegated: reset passwords in OU=Departments' }
)

foreach ($g in $groups) {
    if (Get-ADGroup -Filter "SamAccountName -eq '$($g.Name)'" -ErrorAction SilentlyContinue) {
        Write-Verbose "Exists, skipping: $($g.Name)"; $skipped++; continue
    }
    if ($PSCmdlet.ShouldProcess($g.Name, "Create $($g.Scope) security group in $groupPath")) {
        New-ADGroup -Name $g.Name -SamAccountName $g.Name -GroupScope $g.Scope `
            -GroupCategory Security -Path $groupPath -Description $g.Desc
        Write-Host "Created group  $($g.Name) ($($g.Scope))"; $created++
    }
}

# --- 3. AGDLP nesting ---------------------------------------------------------
$nesting = @(
    @{ Parent = 'DL-FinanceShare-RW'; Member = 'GG-Finance-Staff' },
    @{ Parent = 'helpdesk';           Member = 'GG-IT-Staff' }
)

foreach ($n in $nesting) {
    try {
        $current = @(Get-ADGroupMember -Identity $n.Parent | Select-Object -ExpandProperty SamAccountName)
    }
    catch {
        Write-Verbose "Group $($n.Parent) not found (expected under -WhatIf)."; continue
    }
    if ($current -contains $n.Member) { Write-Verbose "Already nested: $($n.Member) in $($n.Parent)"; continue }
    if ($PSCmdlet.ShouldProcess("$($n.Member) -> $($n.Parent)", 'Add group member')) {
        Add-ADGroupMember -Identity $n.Parent -Members $n.Member
        Write-Host "Nested         $($n.Member) -> $($n.Parent)"; $created++
    }
}

[pscustomobject]@{ Created = $created; Skipped = $skipped }
