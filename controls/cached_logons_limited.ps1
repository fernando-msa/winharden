@{
    Id = 'WH-ACC-003'
    Title = 'Numero de logons em cache limitado (<= 4)'
    CisRef = 'CIS 2.3.7.5'
    Level = 2
    AppliesTo = @('Win11','Server')
    Mitre = @('T1003')
    IsoRef = 'A.8.5'
    Rationale = 'Menos credenciais em cache reduzem risco de roubo offline.'
    Check = {
        $v = Get-RegValueOrNull -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' -Name 'CachedLogonsCount'
        if ($null -eq $v) { return 'N/A' }
        return ([int]$v -le 4)
    }
    RemediationHint = 'Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" CachedLogonsCount 4'
}
