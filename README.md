<div align="center">

# 🛡️ winharden

### CIS-based hardening & audit toolkit for Windows (PowerShell)

Audita (e, a partir da v0.2, aplica) controles de segurança do **CIS Benchmark** em **Windows 11** e **Windows Server** — com segurança em primeiro lugar.

![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=flat-square&logo=powershell&logoColor=white)
![Windows](https://img.shields.io/badge/Windows%2011%20%7C%20Server-0078D6?style=flat-square&logo=windows&logoColor=white)
![CIS](https://img.shields.io/badge/CIS%20Benchmark-L1%20%7C%20L2-1f6feb?style=flat-square)
![ISO 27001](https://img.shields.io/badge/ISO%2027001-mapped-10b981?style=flat-square)
![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)

</div>

---

## O que é

**winharden** audita uma máquina Windows contra controles do **CIS Benchmark** (Windows 11 e Server), gera um **relatório de conformidade** (HTML + JSON) e, quando autorizado, aplica as correções de forma controlada e reversível.

É o par defensivo do [Corvo](https://github.com/fernando-msa/corvo): enquanto o Corvo *detecta* o que já aconteceu, o winharden atua **antes**, reduzindo a superfície de ataque (o lado *Protect* do NIST CSF).

> **Não é** um produto certificado pelo CIS. É uma implementação **inspirada no CIS Benchmark**, para estudo e uso interno, a ser validada contra o documento oficial antes de aplicar em produção.

---

## Segurança em primeiro lugar

- **Auditoria é o padrão.** Sem `-Apply`, o winharden **só lê e reporta — nunca altera nada**.
- **Remediação exige `-Apply` explícito**, com **`-WhatIf`** para prévia e **backup + `rollback.ps1`** antes de qualquer mudança.
- **Granular.** Rodar por perfil (**CIS Level 1 / Level 2**) ou por IDs de controle (`-Only` / `-Exclude`).
- **Sem BitLocker por padrão.** Dado o alto giro de máquinas do parque, criptografia de disco fica fora (opt-in no futuro).

---

## Como rodar (Windows)

Pré-requisito: Windows PowerShell 5.1 (já vem no Windows) ou PowerShell 7+.

```powershell
# AUDITORIA completa (nao altera nada) -> gera e abre o relatorio HTML
.\winharden.ps1

# so o perfil Level 1
.\winharden.ps1 -Profile L1

# apenas alguns controles
.\winharden.ps1 -Only WH-NET-001,WH-ACC-001

# sem abrir o navegador
.\winharden.ps1 -NoOpen
```

No Windows, o atalho **`auditar.cmd`** faz a auditoria por você (já com a ExecutionPolicy contornada só para esta execução).

### Remediação (v0.2)

```powershell
# PREVIA: mostra o que seria alterado, sem alterar nada
.\winharden.ps1 -Apply -WhatIf

# APLICA as correcoes dos controles reprovados (faz backup + rollback antes)
.\winharden.ps1 -Apply

# reverter a ultima aplicacao
.\backups\<timestamp>\rollback.ps1
```

A remediação só mexe nos controles **reprovados**, gera um `rollback.ps1` em `backups\<timestamp>\` **antes** de qualquer mudança, e é idempotente. Controles sem remediação automática (ex.: presença de antivírus) são apenas reportados.

---

## Como funciona

Cada **controle** é um arquivo em `controls/` que devolve um objeto com: `Id`, título, referência **CIS**, `Level` (1/2), `AppliesTo` (Win11/Server), **MITRE ATT&CK**, **ISO 27001** e um bloco **Check** (somente leitura). O engine filtra por alvo/perfil, roda os checks, calcula a conformidade e gera o relatório. Adicionar um controle é adicionar um arquivo — o engine não muda.

```
winharden.ps1            # entrada (v0.1: auditoria)
lib/
  ├── engine.ps1         # carrega controles, roda checks, score
  └── report.ps1         # relatorio HTML + JSON
controls/*.ps1           # um arquivo por controle (check somente-leitura)
reports/                 # saida dos relatorios
```

---

## Controles (v0.1)

| ID | Controle | CIS | ATT&CK |
|---|---|---|---|
| WH-NET-001 | SMBv1 desabilitado | 18.4.3 | T1210 |
| WH-NET-002 | Assinatura SMB exigida | 2.3.9.2 | T1557 |
| WH-NET-003 | LLMNR desabilitado | 18.5.4.2 | T1557.001 |
| WH-NET-004 | Firewall ativo (todos os perfis) | 9.1–9.3 | T1562.004 |
| WH-ACC-001 | UAC habilitado | 2.3.17.1 | T1548.002 |
| WH-ACC-002 | Conta Guest desabilitada | 2.3.1.1 | T1078.001 |
| WH-ACC-003 | Logons em cache limitados | 2.3.7.5 | T1003 |
| WH-ACC-004 | Bloqueio por inatividade | 2.3.7.3 | T1078 |
| WH-RDP-001 | RDP exige NLA | 18.10.57… | T1021.001 |
| WH-END-001 | AutoRun/AutoPlay desabilitado | 18.9.8 | T1091 |
| WH-END-002 | Antivírus/EDR registrado | — | T1562.001 |
| WH-LOG-001 | PowerShell Script Block Logging | 18.9.100.1 | T1059.001 |

---

## Roadmap

- [x] **v0.1 — Núcleo de auditoria.** Engine + formato de controle + 12 controles comuns + relatório HTML/JSON.
- [x] **v0.2 — Remediação segura.** `-Apply`, `-WhatIf`, backup e `rollback.ps1` por execução.
- [ ] **v0.3 — Perfis e alvos.** Mais controles L1/L2, específicos de Win 11 vs Server.
- [ ] **v0.4 — Mapeamentos no relatório.** CIS + MITRE + ISO 27001 detalhados; exportação de postura para consumo por SIEM.

---

## Status

🚧 **v0.2 — auditoria + remediação segura.** Projeto pessoal de estudo e portfólio em hardening/segurança defensiva.

## Licença

MIT — veja [LICENSE](LICENSE).

---

<div align="center">
<i>Harden first. Detect what's left.</i>
</div>
