@{
    Id = 'WH-ACC-002'
    Title = 'Conta Convidado (Guest) desabilitada'
    CisRef = 'CIS 2.3.1.1'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1078.001')
    IsoRef = 'A.8.2'
    Rationale = 'A conta Guest permite acesso anonimo e deve ficar desabilitada.'
    Check = {
        try {
            $g = Get-LocalUser -Name 'Guest' -ErrorAction Stop
            return (-not $g.Enabled)
        } catch { return 'N/A' }
    }
    Backup = { @('Enable-LocalUser -Name Guest') }
    Remediate = { Disable-LocalUser -Name 'Guest' }
    RemediationHint = 'Disable-LocalUser -Name Guest'
}
