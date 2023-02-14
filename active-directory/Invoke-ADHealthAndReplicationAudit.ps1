<#
.SYNOPSIS
    Performs a comprehensive health check across all Active Directory Domain Controllers.
.DESCRIPTION
    Verifies DC reachability, critical AD services (NTDS, DNS, DFSR, Netlogon, KDC),
    FSMO role holders, and replication failure counts using Get-ADReplicationFailure.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [string]$OutputJson = "./reports/ad-health.json"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module ActiveDirectory -ErrorAction Stop

$forest = Get-ADForest
$domain = Get-ADDomain
$dcs = Get-ADDomainController -Filter *
$criticalServices = @('NTDS', 'DNS', 'DFSR', 'Netlogon', 'KDC', 'W32Time')

$dcResults = foreach ($dc in $dcs) {
    $reachable = Test-Connection -ComputerName $dc.HostName -Count 1 -Quiet
    $stoppedServices = @()

    if ($reachable) {
        $svcList = Get-Service -ComputerName $dc.HostName -Name $criticalServices -ErrorAction SilentlyContinue
        $stoppedServices = @($svcList | Where-Object { $_.Status -ne 'Running' } | Select-Object -ExpandProperty Name)
    }

    $repFailures = @(Get-ADReplicationFailure -Target $dc.HostName -ErrorAction SilentlyContinue)

    [PSCustomObject]@{
        HostName            = $dc.HostName
        Site                = $dc.Site
        IPv4Address         = $dc.IPv4Address
        OperatingSystem     = $dc.OperatingSystem
        IsGlobalCatalog     = $dc.IsGlobalCatalog
        Reachable           = $reachable
        StoppedServices     = $stoppedServices
        ReplicationFailures = $repFailures.Count
        Status              = if (-not $reachable -or $stoppedServices.Count -gt 0 -or $repFailures.Count -gt 0) { 'CRITICAL' } else { 'HEALTHY' }
    }
}

$report = [PSCustomObject]@{
    GeneratedUtc = (Get-Date).ToUniversalTime().ToString('o')
    ForestName   = $forest.Name
    DomainMode   = $domain.DomainMode.ToString()
    FSMORoles    = [PSCustomObject]@{
        SchemaMaster         = $forest.SchemaMaster
        DomainNamingMaster   = $forest.DomainNamingMaster
        PDCEmulator          = $domain.PDCEmulator
        RIDMaster            = $domain.RIDMaster
        InfrastructureMaster = $domain.InfrastructureMaster
    }
    DomainControllers = $dcResults
}

$outDir = Split-Path -Path $OutputJson -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$report | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputJson -Encoding UTF8
Write-Output "AD Health audit written to $OutputJson (DCs checked: $(@($dcResults).Count))"
