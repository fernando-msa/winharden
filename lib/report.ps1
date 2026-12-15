# winharden - geracao de relatorio HTML

function ConvertTo-WhHtml {
    param([string] $Text)
    if ($null -eq $Text) { return '' }
    return $Text.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
}

function Write-WinHardenHtml {
    param(
        [Parameter(Mandatory)] $Results,
        [Parameter(Mandatory)] $Score,
        [string] $Target = 'Unknown',
        [Parameter(Mandatory)] [string] $Path
    )

    $pass = @($Results | Where-Object { $_.Status -eq 'PASS' }).Count
    $fail = @($Results | Where-Object { $_.Status -eq 'FAIL' }).Count
    $na   = @($Results | Where-Object { $_.Status -eq 'NA' }).Count
    $generated = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'

    $rows = foreach ($r in $Results) {
        $cls = switch ($r.Status) {
            'PASS' { 'pass' } 'FAIL' { 'fail' } 'NA' { 'na' } default { 'err' }
        }
        $title = ConvertTo-WhHtml $r.Title
        $mitre = ConvertTo-WhHtml $r.Mitre
        "<tr><td class='mono'>$($r.Id)</td><td>$title</td><td>$($r.CisRef)</td><td>L$($r.Level)</td><td class='mono'>$mitre</td><td>$($r.IsoRef)</td><td><span class='pill $cls'>$($r.Status)</span></td></tr>"
    }
    $rowsHtml = $rows -join "`n"

    $html = @"
<!doctype html>
<html lang="pt-br">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>winharden - relatorio CIS</title>
<link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2024%2024'%3E%3Cpath%20fill='%231f6feb'%20d='M12%202l8%203v6c0%205-3.4%208.7-8%2011-4.6-2.3-8-6-8-11V5l8-3z'/%3E%3C/svg%3E">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font:14px/1.5 system-ui,Segoe UI,Roboto,sans-serif; background:#0d1117; color:#e6edf3; }
  header { padding:20px 28px; border-bottom:1px solid #21262d; }
  h1 { margin:0; font-size:20px; } h1 span { opacity:.6; font-weight:400; }
  .sub { margin:4px 0 0; color:#8b949e; }
  .score { font-size:40px; font-weight:700; margin:16px 0 4px; }
  .counts { color:#8b949e; }
  main { padding:24px 28px; }
  table { width:100%; border-collapse:collapse; font-variant-numeric:tabular-nums; }
  th,td { text-align:left; padding:8px 10px; border-bottom:1px solid #21262d; vertical-align:top; }
  th { color:#8b949e; font-weight:600; font-size:12px; text-transform:uppercase; letter-spacing:.04em; }
  td.mono { font-family:ui-monospace,SFMono-Regular,Consolas,monospace; }
  .pill { padding:2px 8px; border-radius:999px; font-size:12px; font-weight:600; }
  .pass { background:#132d1b; color:#3fb950; }
  .fail { background:#2d1517; color:#f85149; }
  .na   { background:#21262d; color:#8b949e; }
  .err  { background:#3a2d12; color:#d29922; }
  footer { padding:16px 28px; color:#6e7681; border-top:1px solid #21262d; }
</style>
</head>
<body>
<header>
  <h1>winharden <span>- relatorio de conformidade CIS</span></h1>
  <p class="sub">Alvo: $Target &middot; Gerado em $generated</p>
  <div class="score">$Score%</div>
  <div class="counts">$pass conformes &middot; $fail nao conformes &middot; $na nao aplicaveis</div>
</header>
<main>
  <table>
    <thead><tr>
      <th>ID</th><th>Controle</th><th>CIS</th><th>Nivel</th><th>ATT&amp;CK</th><th>ISO 27001</th><th>Status</th>
    </tr></thead>
    <tbody>
$rowsHtml
    </tbody>
  </table>
</main>
<footer>winharden &middot; auditoria somente-leitura &middot; nao e certificado oficial CIS</footer>
</body>
</html>
"@

    $html | Out-File -FilePath $Path -Encoding utf8
}
