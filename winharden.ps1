<#
.SYNOPSIS
  winharden - auditoria de hardening CIS para Windows 11 e Windows Server.

.DESCRIPTION
  v0.1: SOMENTE AUDITORIA (leitura). Nao altera nada no sistema.
  Roda os controles, calcula a conformidade e gera relatorio HTML + JSON.
  A remediacao (-Apply) chega na v0.2.

.EXAMPLE
  .\winharden.ps1
  .\winharden.ps1 -Profile L1
  .\winharden.ps1 -Only WH-NET-001,WH-ACC-001
#>
[CmdletBinding()]
param(
    [ValidateSet('L1', 'L2', 'All')] [string] $Profile = 'All',
    [ValidateSet('Win11', 'Server', 'Auto')] [string] $Target = 'Auto',
    [string[]] $Only,
    [string[]] $Exclude,
    [string] $ReportDir = "$PSScriptRoot\reports",
    [switch] $NoOpen
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\lib\engine.ps1"
. "$PSScriptRoot\lib\report.ps1"

$resolvedTarget = if ($Target -eq 'Auto') { Get-WinHardenTarget } else { $Target }
$levels = switch ($Profile) {
    'L1'  { @(1) }
    'L2'  { @(1, 2) }
    default { @(1, 2) }
}

$controls = Import-WinHardenControls -Path "$PSScriptRoot\controls"
$results = Invoke-WinHardenAudit -Controls $controls -Target $resolvedTarget -Levels $levels -Only $Only -Exclude $Exclude
$score = Get-ComplianceScore -Results $results

Write-Host ''
Write-Host 'winharden - auditoria CIS (somente leitura)' -ForegroundColor Cyan
Write-Host ("Alvo: {0}  |  Perfil: {1}  |  Controles: {2}" -f $resolvedTarget, $Profile, $results.Count)
Write-Host ''
foreach ($r in $results) {
    $color = switch ($r.Status) {
        'PASS'  { 'Green' }
        'FAIL'  { 'Red' }
        'NA'    { 'DarkGray' }
        default { 'Yellow' }
    }
    Write-Host ("  [{0}] {1}  {2}" -f $r.Status, $r.Id, $r.Title) -ForegroundColor $color
}
Write-Host ''
Write-Host ("Conformidade: {0}%" -f $score) -ForegroundColor Cyan

if (-not (Test-Path $ReportDir)) { New-Item -ItemType Directory -Path $ReportDir -Force | Out-Null }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$htmlPath = Join-Path $ReportDir "winharden-$stamp.html"
$jsonPath = Join-Path $ReportDir "winharden-$stamp.json"

Write-WinHardenHtml -Results $results -Score $score -Target $resolvedTarget -Path $htmlPath
$results | ConvertTo-Json -Depth 5 | Out-File -FilePath $jsonPath -Encoding utf8

Write-Host ''
Write-Host ("Relatorio HTML: {0}" -f $htmlPath)
Write-Host ("Relatorio JSON: {0}" -f $jsonPath)
if (-not $NoOpen) {
    try { Start-Process $htmlPath } catch { }
}
