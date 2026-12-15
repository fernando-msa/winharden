@{
    Id = 'WH-NET-002'
    Title = 'Assinatura SMB exigida (servidor)'
    CisRef = 'CIS 2.3.9.2'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1557')
    IsoRef = 'A.8.24'
    Rationale = 'Assinatura SMB obrigatoria protege contra man-in-the-middle/relay.'
    Check = {
        $v = Get-RegValueOrNull -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters' -Name 'RequireSecuritySignature'
        if ($null -eq $v) { return $false }
        return ($v -eq 1)
    }
    RemediationHint = 'Set-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters RequireSecuritySignature 1'
}
