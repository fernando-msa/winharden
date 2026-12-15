@{
    Id = 'WH-END-002'
    Title = 'Antivirus/EDR registrado no Security Center'
    CisRef = 'CIS 18.x (endpoint protection)'
    Level = 1
    AppliesTo = @('Win11')
    Mitre = @('T1562.001')
    IsoRef = 'A.8.7'
    Rationale = 'Deve haver uma solucao de protecao de endpoint ativa (ex.: WithSecure).'
    Check = {
        try {
            $av = Get-CimInstance -Namespace 'root/SecurityCenter2' -ClassName AntiVirusProduct -ErrorAction Stop
            return ([bool]$av)
        } catch { return 'N/A' }
    }
    RemediationHint = 'Instalar/ativar a solucao de endpoint corporativa (nao automatizavel).'
}
