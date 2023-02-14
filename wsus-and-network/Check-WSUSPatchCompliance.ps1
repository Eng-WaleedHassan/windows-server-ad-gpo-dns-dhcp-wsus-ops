<#
.SYNOPSIS
    Exports Windows Server WSUS patch compliance and identifies servers needing reboot or failing updates.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [string]$WsusServer = "localhost",
    [int]$Port = 8530,
    [string]$OutputCsv = "./reports/wsus-compliance.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module UpdateServices -ErrorAction Stop
$wsus = Get-WsusServer -Name $WsusServer -PortNumber $Port
$scope = New-Object Microsoft.UpdateServices.Administration.ComputerTargetScope
$summaries = $wsus.GetSummariesPerComputerTarget((New-Object Microsoft.UpdateServices.Administration.UpdateScope), $scope)

$rows = foreach ($s in $summaries) {
    $comp = $wsus.GetComputerTarget($s.ComputerTargetId)
    [PSCustomObject]@{
        ComputerName   = $comp.FullDomainName
        IPAddress      = $comp.IPAddress
        LastReported   = $comp.LastReportedStatusTime
        NeededCount    = $s.NotInstalledCount + $s.DownloadedCount
        FailedCount    = $s.FailedCount
        PendingReboot  = $s.InstalledPendingRebootCount
        ComplianceFlag = if ($s.FailedCount -gt 0 -or $s.NotInstalledCount -gt 5) { 'NON_COMPLIANT' } else { 'COMPLIANT' }
    }
}

$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}
$rows | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "WSUS compliance exported to $OutputCsv (Servers: $(@($rows).Count))"
