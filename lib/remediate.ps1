# winharden - camada de remediacao (v0.2)
# Aplica correcoes APENAS com -Apply. Antes de cada mudanca, captura o estado
# atual e gera um rollback.ps1 para reverter.

function Set-RegDword {
    param([string] $Path, [string] $Name, [int] $Value)
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType DWord -Force | Out-Null
}

function Set-RegString {
    param([string] $Path, [string] $Name, [string] $Value)
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType String -Force | Out-Null
}

function Get-RegRestoreLine {
    # Devolve uma linha PowerShell que restaura o estado atual do valor.
    param([string] $Path, [string] $Name)
    $cur = $null
    try { $cur = (Get-ItemProperty -Path $Path -Name $Name -ErrorAction Stop).$Name } catch { $cur = $null }
    if ($null -eq $cur) {
        return "Remove-ItemProperty -Path `"$Path`" -Name `"$Name`" -ErrorAction SilentlyContinue"
    }
    return "Set-ItemProperty -Path `"$Path`" -Name `"$Name`" -Value `"$cur`""
}

function Invoke-WinHardenRemediation {
    param(
        [Parameter(Mandatory)] $Controls,
        [Parameter(Mandatory)] $Results,
        [switch] $WhatIf,
        [Parameter(Mandatory)] [string] $BackupDir
    )
    $byId = @{}
    foreach ($c in $Controls) { $byId[$c.Id] = $c }

    $rollback = @()
    $rollback += "# winharden rollback - gerado em $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    $rollback += "# Execute como administrador para reverter as alteracoes aplicadas."
    $rollback += "`$ErrorActionPreference = 'Continue'"

    $applied = 0
    $skipped = 0
    foreach ($r in @($Results | Where-Object { $_.Status -eq 'FAIL' })) {
        $c = $byId[$r.Id]
        if (-not $c -or -not $c.Remediate) {
            Write-Host ("  [SKIP]    {0} - sem remediacao automatica" -f $r.Id) -ForegroundColor DarkGray
            $skipped++
            continue
        }
        if ($WhatIf) {
            Write-Host ("  [WHATIF]  {0} - {1}" -f $r.Id, $r.Title) -ForegroundColor Yellow
            continue
        }
        $lines = @()
        if ($c.Backup) {
            try { $lines = @(& $c.Backup) } catch { $lines = @() }
        }
        if ($lines.Count -gt 0) {
            $rollback += ""
            $rollback += ("# {0} - {1}" -f $r.Id, $r.Title)
            $rollback += $lines
        }
        try {
            & $c.Remediate
            Write-Host ("  [APLICADO] {0} - {1}" -f $r.Id, $r.Title) -ForegroundColor Green
            $applied++
        } catch {
            Write-Host ("  [ERRO]    {0}: {1}" -f $r.Id, $_.Exception.Message) -ForegroundColor Red
        }
    }

    if (-not $WhatIf -and $applied -gt 0) {
        if (-not (Test-Path $BackupDir)) { New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null }
        $rbPath = Join-Path $BackupDir 'rollback.ps1'
        $rollback | Out-File -FilePath $rbPath -Encoding utf8
        Write-Host ''
        Write-Host ("Rollback gerado: {0}" -f $rbPath) -ForegroundColor Cyan
    }

    return [pscustomobject]@{ Applied = $applied; Skipped = $skipped }
}
