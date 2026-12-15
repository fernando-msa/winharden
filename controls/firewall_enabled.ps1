@{
    Id = 'WH-NET-004'
    Title = 'Windows Firewall ativo em todos os perfis'
    CisRef = 'CIS 9.1-9.3'
    Level = 1
    AppliesTo = @('Win11','Server')
    Mitre = @('T1562.004')
    IsoRef = 'A.8.20'
    Rationale = 'O firewall deve estar ativo nos perfis Domain, Private e Public.'
    Check = {
        try {
            $p = Get-NetFirewallProfile -ErrorAction Stop
            return (-not ($p | Where-Object { -not $_.Enabled }))
        } catch { return 'N/A' }
    }
    Backup = {
        $lines = @()
        try {
            Get-NetFirewallProfile -ErrorAction Stop | Where-Object { -not $_.Enabled } | ForEach-Object {
                $lines += ("Set-NetFirewallProfile -Name '{0}' -Enabled False" -f $_.Name)
            }
        } catch { }
        return $lines
    }
    Remediate = { Set-NetFirewallProfile -All -Enabled True }
    RemediationHint = 'Set-NetFirewallProfile -All -Enabled True'
}
