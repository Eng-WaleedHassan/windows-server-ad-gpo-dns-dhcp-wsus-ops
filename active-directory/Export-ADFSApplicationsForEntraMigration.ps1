<#
.SYNOPSIS
    Exports all AD FS Relying Party Trusts to CSV to plan a zero-downtime migration to Microsoft Entra ID.
#>
[CmdletBinding()]
param([string]$OutputCsv = "./reports/adfs-relying-parties.csv")

Import-Module ADFS -ErrorAction Stop
$rps = Get-AdfsRelyingPartyTrust | ForEach-Object {
    [PSCustomObject]@{
        Name               = $_.Name
        Enabled            = $_.Enabled
        Identifier         = ($_.Identifier -join '; ')
        ProtocolProfile    = $_.ProtocolProfile
        SamlEndpointCount  = @($_.SamlEndpoints).Count
        WSFedEndpoint      = $_.WSFedEndpoint
    }
}
$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$rps | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "Exported $(@($rps).Count) AD FS relying party trusts -> $OutputCsv"
