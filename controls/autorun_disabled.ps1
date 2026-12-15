@{
    Id = 'WH-END-001'
    Title = 'AutoRun/AutoPlay desabilitado em todas as unidades'
    CisRef = 'CIS 18.9.8.x'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1091')
    IsoRef = 'A.8.7'
    Rationale = 'AutoRun e vetor de malware via midia removivel.'
    Check = {
        $v = Get-RegValueOrNull -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'NoDriveTypeAutoRun'
        if ($null -eq $v) { return $false }
        return ($v -eq 255)
    }
    Backup = { @(Get-RegRestoreLine -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'NoDriveTypeAutoRun') }
    Remediate = { Set-RegDword -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'NoDriveTypeAutoRun' -Value 255 }
    RemediationHint = 'NoDriveTypeAutoRun = 255'
}
