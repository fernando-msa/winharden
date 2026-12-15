@{
    Id = 'WH-LOG-001'
    Title = 'PowerShell Script Block Logging habilitado'
    CisRef = 'CIS 18.9.100.1'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1059.001')
    IsoRef = 'A.8.15'
    Rationale = 'Registra o conteudo dos scripts, essencial para investigacao.'
    Check = {
        $v = Get-RegValueOrNull -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging' -Name 'EnableScriptBlockLogging'
        if ($null -eq $v) { return $false }
        return ($v -eq 1)
    }
    Backup = { @(Get-RegRestoreLine -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging' -Name 'EnableScriptBlockLogging') }
    Remediate = { Set-RegDword -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging' -Name 'EnableScriptBlockLogging' -Value 1 }
    RemediationHint = 'EnableScriptBlockLogging = 1'
}
