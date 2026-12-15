@{
    Id = 'WH-ACC-004'
    Title = 'Bloqueio por inatividade (<= 900s)'
    CisRef = 'CIS 2.3.7.3'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1078')
    IsoRef = 'A.8.1'
    Rationale = 'Estacoes desbloqueadas sem uso sao risco fisico, critico em hospital.'
    Check = {
        $v = Get-RegValueOrNull -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'InactivityTimeoutSecs'
        if ($null -eq $v) { return $false }
        return ($v -gt 0 -and $v -le 900)
    }
    Backup = { @(Get-RegRestoreLine -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'InactivityTimeoutSecs') }
    Remediate = { Set-RegDword -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'InactivityTimeoutSecs' -Value 900 }
    RemediationHint = 'InactivityTimeoutSecs = 900'
}
