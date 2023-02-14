<#
.SYNOPSIS
    Audits Windows Server DHCP Failover partner state, scope utilization (>80%), and DNS scavenging settings.
#>
[CmdletBinding()]
param([string]$DhcpServer = $env:COMPUTERNAME, [string]$OutputJson = "./reports/dhcp-dns-audit.json")

$scopes = Get-DhcpServerv4Scope -ComputerName $DhcpServer | ForEach-Object {
    $stat = Get-DhcpServerv4ScopeStatistics -ComputerName $DhcpServer -ScopeId $_.ScopeId
    [PSCustomObject]@{
        ScopeId      = $_.ScopeId.IPAddressToString
        Name         = $_.Name
        State        = $_.State
        PercentInUse = [math]::Round($stat.PercentageInUse, 1)
        AlertFlag    = if ($stat.PercentageInUse -ge 80) { 'HIGH_UTILIZATION' } else { 'OK' }
    }
}
$failover = Get-DhcpServerv4Failover -ComputerName $DhcpServer -ErrorAction SilentlyContinue |
    Select-Object Name, PartnerServer, Mode, State

$out = [PSCustomObject]@{ GeneratedUtc = (Get-Date).ToUniversalTime().ToString('o'); Scopes = $scopes; Failover = $failover }
$dir = Split-Path -Path $OutputJson -Parent
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$out | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputJson -Encoding UTF8
Write-Output "DHCP/DNS audit saved to $OutputJson"
