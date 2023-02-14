<#
.SYNOPSIS
    Audits Active Directory for high-impact security weaknesses: Kerberoastable users,
    unconstrained delegation, non-expiring privileged passwords, and krbtgt password age.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param([string]$OutputJson = "./reports/ad-security-posture.json")

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory -ErrorAction Stop

$krbtgt = Get-ADUser -Identity krbtgt -Properties PasswordLastSet
$kerberoastable = Get-ADUser -Filter { ServicePrincipalName -like "*" -and Enabled -eq $true } -Properties ServicePrincipalName |
    Where-Object { $_.SamAccountName -ne 'krbtgt' } | Select-Object SamAccountName, DistinguishedName

$unconstrained = Get-ADComputer -Filter { TrustedForDelegation -eq $true -and PrimaryGroupID -ne 516 } |
    Select-Object Name, OperatingSystem

$domainAdmins = Get-ADGroupMember -Identity "Domain Admins" -Recursive | ForEach-Object {
    Get-ADUser -Identity $_.SamAccountName -Properties PasswordNeverExpires, LastLogonDate -ErrorAction SilentlyContinue
} | Select-Object SamAccountName, Enabled, PasswordNeverExpires, LastLogonDate

$report = [PSCustomObject]@{
    GeneratedUtc                 = (Get-Date).ToUniversalTime().ToString('o')
    KrbtgtPasswordAgeDays        = [math]::Round(((Get-Date) - $krbtgt.PasswordLastSet).TotalDays, 0)
    KerberoastableUserCount      = @($kerberoastable).Count
    KerberoastableUsers          = @($kerberoastable)
    UnconstrainedDelegationCount = @($unconstrained).Count
    UnconstrainedDelegationHosts = @($unconstrained)
    DomainAdmins                 = @($domainAdmins)
}

$outDir = Split-Path -Path $OutputJson -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$report | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputJson -Encoding UTF8
Write-Output "AD Security Posture saved to $OutputJson (krbtgt age: $($report.KrbtgtPasswordAgeDays) days)"
