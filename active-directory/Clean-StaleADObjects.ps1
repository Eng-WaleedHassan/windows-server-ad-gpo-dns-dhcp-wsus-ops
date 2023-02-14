<#
.SYNOPSIS
    Identifies (and optionally disables) stale AD computer and user objects inactive beyond a threshold.
.DESCRIPTION
    Safe by default: runs in reporting mode unless -DisableAccounts is explicitly passed with -Confirm/$WhatIf.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [int]$InactiveDays = 90,
    [string]$ExportCsv = "./reports/stale-ad-computers.csv",
    [switch]$DisableAccounts
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module ActiveDirectory -ErrorAction Stop

$cutoff = (Get-Date).AddDays(-$InactiveDays)
$staleComputers = Get-ADComputer -Filter { Enabled -eq $true -and LastLogonDate -lt $cutoff } -Properties LastLogonDate, OperatingSystem, Description

$results = foreach ($comp in $staleComputers) {
    $actionTaken = 'ReportOnly'
    if ($DisableAccounts -and $PSCmdlet.ShouldProcess($comp.Name, "Disable stale AD computer object")) {
        Disable-ADAccount -Identity $comp.DistinguishedName
        $actionTaken = 'Disabled'
    }
    [PSCustomObject]@{
        Name            = $comp.Name
        OperatingSystem = $comp.OperatingSystem
        LastLogonDate   = $comp.LastLogonDate
        ActionTaken     = $actionTaken
    }
}

$outDir = Split-Path -Path $ExportCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$results | Export-Csv -Path $ExportCsv -NoTypeInformation -Encoding UTF8
Write-Output "Processed $(@($results).Count) stale computer accounts -> $ExportCsv"
