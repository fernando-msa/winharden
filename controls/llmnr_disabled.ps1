@{
    Id = 'WH-NET-003'
    Title = 'LLMNR desabilitado'
    CisRef = 'CIS 18.5.4.2'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1557.001')
    IsoRef = 'A.8.20'
    Rationale = 'LLMNR permite spoofing/captura de credenciais (Responder).'
    Check = {
        $v = Get-RegValueOrNull -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient' -Name 'EnableMulticast'
        if ($null -eq $v) { return $false }
        return ($v -eq 0)
    }
    Backup = { @(Get-RegRestoreLine -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient' -Name 'EnableMulticast') }
    Remediate = { Set-RegDword -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient' -Name 'EnableMulticast' -Value 0 }
    RemediationHint = 'EnableMulticast = 0'
}
