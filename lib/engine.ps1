# winharden - engine de auditoria
# Carrega os controles, roda os checks (somente leitura) e calcula a conformidade.

function Get-WinHardenTarget {
    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        if ($os.ProductType -eq 1) { return 'Win11' } else { return 'Server' }
    } catch {
        return 'Unknown'
    }
}

function Get-RegValueOrNull {
    param(
        [Parameter(Mandatory)] [string] $Path,
        [Parameter(Mandatory)] [string] $Name
    )
    try {
        $item = Get-ItemProperty -Path $Path -Name $Name -ErrorAction Stop
        return $item.$Name
    } catch {
        return $null
    }
}

function Import-WinHardenControls {
    param([Parameter(Mandatory)] [string] $Path)
    $controls = @()
    Get-ChildItem -Path $Path -Filter *.ps1 -Recurse -File |
        Sort-Object FullName |
        ForEach-Object {
            $control = & $_.FullName
            if ($control) { $controls += $control }
        }
    return $controls
}

function Invoke-WinHardenAudit {
    param(
        [Parameter(Mandatory)] $Controls,
        [string] $Target = 'Unknown',
        [int[]] $Levels = @(1, 2),
        [string[]] $Only,
        [string[]] $Exclude
    )
    $results = @()
    foreach ($control in $Controls) {
        if ($Only   -and ($control.Id -notin $Only))    { continue }
        if ($Exclude -and ($control.Id -in $Exclude))   { continue }
        if ($Levels -and ($control.Level -notin $Levels)) { continue }
        if ($control.AppliesTo -and ($Target -ne 'Unknown') -and ($Target -notin $control.AppliesTo)) { continue }

        $status = 'ERROR'
        $detail = ''
        try {
            $outcome = & $control.Check
            if ($outcome -is [string] -and $outcome -eq 'N/A') { $status = 'NA' }
            elseif ($outcome)                                   { $status = 'PASS' }
            else                                                { $status = 'FAIL' }
        } catch {
            $status = 'ERROR'
            $detail = $_.Exception.Message
        }

        $results += [pscustomobject]@{
            Id              = $control.Id
            Title           = $control.Title
            CisRef          = $control.CisRef
            Level           = $control.Level
            Mitre           = (@($control.Mitre) -join ', ')
            IsoRef          = $control.IsoRef
            Status          = $status
            Detail          = $detail
            RemediationHint = $control.RemediationHint
        }
    }
    return $results
}

function Get-ComplianceScore {
    param([Parameter(Mandatory)] $Results)
    $applicable = @($Results | Where-Object { $_.Status -in @('PASS', 'FAIL') })
    if ($applicable.Count -eq 0) { return 0 }
    $passed = @($applicable | Where-Object { $_.Status -eq 'PASS' }).Count
    return [math]::Round(100.0 * $passed / $applicable.Count, 1)
}
