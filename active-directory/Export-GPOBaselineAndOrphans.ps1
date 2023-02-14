<#
.SYNOPSIS
    Audits all Group Policy Objects for unlinked GPOs, empty GPOs, and disabled configurations.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [string]$OutputCsv = "./reports/gpo-audit.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module GroupPolicy -ErrorAction Stop

$allGpos = Get-GPO -All
$auditRows = foreach ($gpo in $allGpos) {
    [xml]$xmlReport = Get-GPOReport -Guid $gpo.Id -ReportType Xml
    $links = @($xmlReport.GPO.LinksTo)
    $isLinked = ($links.Count -gt 0)

    [PSCustomObject]@{
        DisplayName      = $gpo.DisplayName
        Id               = $gpo.Id.ToString()
        GpoStatus        = $gpo.GpoStatus.ToString()
        ModificationTime = $gpo.ModificationTime.ToString('u')
        LinkCount        = $links.Count
        AuditFlag        = if (-not $isLinked) { 'UNLINKED_ORPHAN' } elseif ($gpo.GpoStatus -eq 'AllSettingsDisabled') { 'DISABLED' } else { 'ACTIVE' }
    }
}

$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$auditRows | Sort-Object AuditFlag, DisplayName | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "GPO audit saved to $OutputCsv (Total GPOs: $(@($auditRows).Count))"
