@{
    Id = 'WH-NET-001'
    Title = 'SMBv1 desabilitado (servidor)'
    CisRef = 'CIS 18.4.3'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1210')
    IsoRef = 'A.8.20'
    Rationale = 'SMBv1 e um protocolo legado e inseguro (vetor do EternalBlue/WannaCry).'
    Check = {
        try {
            $c = Get-SmbServerConfiguration -ErrorAction Stop
            return (-not $c.EnableSMB1Protocol)
        } catch { return 'N/A' }
    }
    Backup = { @('Set-SmbServerConfiguration -EnableSMB1Protocol $true -Force') }
    Remediate = { Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force }
    RemediationHint = 'Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force'
}
