<#
.SYNOPSIS
    Creates a clean Tier-0 / Tier-1 / Tier-2 Organizational Unit structure for privileged access isolation.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param()

Import-Module ActiveDirectory -ErrorAction Stop
$rootDn = (Get-ADDomain).DistinguishedName

$tiers = @{
    'Tier0-Admin'        = @('Accounts', 'Groups', 'PAWs', 'Servers')
    'Tier1-Servers'      = @('Application', 'Database', 'Virtualization', 'ServiceAccounts')
    'Tier2-Workstations' = @('Corporate-Laptops', 'Kiosks', 'Users')
}

foreach ($top in $tiers.Keys) {
    $topDn = "OU=$top,$rootDn"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$topDn'" -ErrorAction SilentlyContinue)) {
        if ($PSCmdlet.ShouldProcess($topDn, "Create Top-Level Tier OU")) {
            New-ADOrganizationalUnit -Name $top -Path $rootDn -ProtectedFromAccidentalDeletion $true
        }
    }
    foreach ($sub in $tiers[$top]) {
        $subDn = "OU=$sub,$topDn"
        if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$subDn'" -ErrorAction SilentlyContinue)) {
            if ($PSCmdlet.ShouldProcess($subDn, "Create Child Tier OU")) {
                New-ADOrganizationalUnit -Name $sub -Path $topDn -ProtectedFromAccidentalDeletion $true
            }
        }
    }
}
