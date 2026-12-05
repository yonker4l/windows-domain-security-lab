<#
.SYNOPSIS
    Creates the two lab-only accounts: svc-nessus (scanner) and lab.lockouttest (burst target).
.DESCRIPTION
    TYPE: CHANGES SYSTEM - creates two AD user accounts.
    svc-nessus      OU=ServiceAccounts, created DISABLED, no group memberships.
                    Enabled and added to the DC's built-in Administrators only during a
                    credentialed scan window (BUILD-GUIDE 4.7), then reverted.
    lab.lockouttest OU=TestAccounts, enabled, no group memberships beyond Domain Users.
                    The ONLY account Invoke-FailedLogonBurst.ps1 will target.
    Each password is prompted (Read-Host -AsSecureString). Existing accounts are skipped.
.PARAMETER DomainDN
    Distinguished name of the domain.
.PARAMETER UpnSuffix
    UPN suffix.
.EXAMPLE
    .\New-EcorpLabAccounts.ps1 -WhatIf
.NOTES
    PowerShell 5.1. Requires the ActiveDirectory module. Run after New-EcorpOUs.ps1.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$DomainDN  = 'DC=evilcorp,DC=internal',
    [string]$UpnSuffix = 'evilcorp.internal'
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$accounts = @(
    @{ Sam = 'svc-nessus';      OU = "OU=ServiceAccounts,OU=ECORP,$DomainDN"; Enabled = $false
       Desc = 'Nessus credentialed scans. Disabled except during approved scan windows.' },
    @{ Sam = 'lab.lockouttest'; OU = "OU=TestAccounts,OU=ECORP,$DomainDN";    Enabled = $true
       Desc = 'Lab test account: only target of the failed-logon burst test.' }
)

foreach ($a in $accounts) {
    if (Get-ADUser -Filter "SamAccountName -eq '$($a.Sam)'" -ErrorAction SilentlyContinue) {
        Write-Warning "SKIP $($a.Sam) - already exists"; continue
    }
    if ($PSCmdlet.ShouldProcess($a.Sam, "Create in $($a.OU) (Enabled=$($a.Enabled))")) {
        $pw = Read-Host -AsSecureString -Prompt "Password for $($a.Sam) (store it in your password manager)"
        New-ADUser -Name $a.Sam -SamAccountName $a.Sam -UserPrincipalName "$($a.Sam)@$UpnSuffix" `
            -Path $a.OU -AccountPassword $pw -Enabled $a.Enabled -Description $a.Desc `
            -PasswordNeverExpires $true -CannotChangePassword $true
        Write-Host "Created $($a.Sam) (Enabled=$($a.Enabled))"
    }
}

Get-ADUser -Filter "SamAccountName -eq 'svc-nessus' -or SamAccountName -eq 'lab.lockouttest'" -Properties MemberOf, Description |
    Select-Object SamAccountName, Enabled, @{ n = 'Groups'; e = { @($_.MemberOf).Count } }, DistinguishedName
