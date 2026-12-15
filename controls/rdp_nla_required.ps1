@{
    Id = 'WH-RDP-001'
    Title = 'RDP exige NLA (Network Level Authentication)'
    CisRef = 'CIS 18.10.57.3.9.1'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1021.001')
    IsoRef = 'A.8.5'
    Rationale = 'NLA exige autenticacao antes da sessao, reduzindo exposicao do RDP.'
    Check = {
        $deny = Get-RegValueOrNull -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name 'fDenyTSConnections'
        if ($null -eq $deny -or $deny -eq 1) { return 'N/A' }
        $nla = Get-RegValueOrNull -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name 'UserAuthentication'
        if ($null -eq $nla) { return $false }
        return ($nla -eq 1)
    }
    Backup = { @(Get-RegRestoreLine -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name 'UserAuthentication') }
    Remediate = { Set-RegDword -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name 'UserAuthentication' -Value 1 }
    RemediationHint = 'UserAuthentication = 1'
}
