@{
    Id = 'WH-ACC-001'
    Title = 'UAC (Controle de Conta de Usuario) habilitado'
    CisRef = 'CIS 2.3.17.1'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1548.002')
    IsoRef = 'A.8.2'
    Rationale = 'UAC limita a elevacao silenciosa de privilegios.'
    Check = {
        $v = Get-RegValueOrNull -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'EnableLUA'
        if ($null -eq $v) { return $false }
        return ($v -eq 1)
    }
    Backup = { @(Get-RegRestoreLine -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'EnableLUA') }
    Remediate = { Set-RegDword -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'EnableLUA' -Value 1 }
    RemediationHint = 'EnableLUA = 1 (requer reinicio)'
}
