<#
.SYNOPSIS
  winharden - auditoria e remediacao de hardening CIS para Windows 11 e Server.

.DESCRIPTION
  Sem -Apply: SOMENTE AUDITORIA (leitura). Nao altera nada.
  Com -Apply: remedia os controles reprovados, gerando backup + rollback.ps1 antes.
  Com -Apply -WhatIf: mostra o que seria alterado, sem alterar.

.EXAMPLE
  .\winharden.ps1                      # auditoria
  .\winharden.ps1 -Profile L1          # auditoria perfil L1
  .\winharden.ps1 -Apply -WhatIf       # previa da remediacao
  .\winharden.ps1 -Apply               # aplica (faz backup antes)
#>
[CmdletBinding()]
param(
    [ValidateSet('L1', 'L2', 'All')] [string] $Profile = 'All',
    [ValidateSet('Win11', 'Server', 'Auto')] [string] $Target = 'Auto',
    [string[]] $Only,
    [string[]] $Exclude,
    [switch] $Apply,
    [switch] $WhatIf,
    [string] $ReportDir = "$PSScriptRoot\reports",
    [string] $BackupRoot = "$PSScriptRoot\backups",
    [switch] $NoOpen
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\lib\engine.ps1"
. "$PSScriptRoot\lib\report.ps1"
. "$PSScriptRoot\lib\remediate.ps1"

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
$mode = if ($Apply) { if ($WhatIf) { 'remediacao (WhatIf)' } else { 'remediacao' } } else { 'auditoria (somente leitura)' }
Write-Host ("winharden - {0}" -f $mode) -ForegroundColor Cyan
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

# --- Remediacao (apenas com -Apply) ---
if ($Apply) {
    $stampR = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backupDir = Join-Path $BackupRoot $stampR
    Write-Host ''
    Write-Host 'Remediacao dos controles reprovados:' -ForegroundColor Cyan
    $summary = Invoke-WinHardenRemediation -Controls $controls -Results $results -WhatIf:$WhatIf -BackupDir $backupDir
    Write-Host ''
    if ($WhatIf) {
        Write-Host 'Modo WhatIf: nada foi alterado.' -ForegroundColor Yellow
    } else {
        Write-Host ("Aplicados: {0}  |  Ignorados (sem remediacao): {1}" -f $summary.Applied, $summary.Skipped)
        if ($summary.Applied -gt 0) {
            Write-Host ("Para reverter: {0}\rollback.ps1" -f $backupDir) -ForegroundColor Cyan
        }
    }
}

# --- Relatorio ---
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
