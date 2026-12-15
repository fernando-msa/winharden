<div align="center">

# 🛡️ winharden

### CIS-based hardening & audit toolkit for Windows (PowerShell)

Audita e aplica controles de segurança do **CIS Benchmark** em **Windows 11** e **Windows Server** — com segurança em primeiro lugar.

![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=flat-square&logo=powershell&logoColor=white)
![Windows](https://img.shields.io/badge/Windows%2011%20%7C%20Server-0078D6?style=flat-square&logo=windows&logoColor=white)
![CIS](https://img.shields.io/badge/CIS%20Benchmark-L1%20%7C%20L2-1f6feb?style=flat-square)
![ISO 27001](https://img.shields.io/badge/ISO%2027001-mapped-10b981?style=flat-square)
![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)

</div>

---

## O que é

**winharden** é um toolkit em PowerShell que **audita** uma máquina Windows contra os controles do **CIS Benchmark** (Windows 11 e Windows Server), gera um **relatório de conformidade** e, quando autorizado, **aplica as correções** (remediação) de forma controlada e reversível.

É o par defensivo do pipeline de detecção: enquanto um SIEM *detecta* o que já aconteceu, o winharden atua **antes** — reduzindo a superfície de ataque (o lado *Protect* do NIST CSF).

> **Não é** um produto certificado pelo CIS. É uma implementação **inspirada no CIS Benchmark**, para estudo, laboratório e uso interno, sempre validada contra o documento oficial antes de aplicar em produção.

---

## Segurança em primeiro lugar

Remediação altera o sistema, então o design assume ambientes de produção (incl. hospitalar) desde o primeiro dia:

- **Auditoria é o padrão.** Rodar sem argumentos só lê e reporta — **nunca** altera nada.
- **Remediação exige `-Apply` explícito.** Sem essa flag, nada é modificado.
- **`-WhatIf` em tudo.** Mostra exatamente o que seria alterado, sem alterar.
- **Backup e rollback.** Antes de aplicar, o estado atual (registro, política de segurança, auditoria) é exportado para `backups\<timestamp>\`, com um `rollback.ps1` gerado para reverter.
- **Idempotente.** Reaplicar não quebra nada; um controle já conforme é pulado.
- **Granular.** Rodar por perfil (**CIS Level 1 / Level 2**), por categoria, ou por IDs de controle específicos; qualquer controle pode ser excluído.
- **Sem surpresas de BitLocker.** Dado o alto giro de máquinas do parque, controles de criptografia de disco ficam **desligados por padrão** (opt-in).

---

## Como funciona

```
┌──────────────┐   ┌───────────────────────────┐   ┌────────────────────┐
│ Controles    │   │ Engine winharden          │   │ Saída              │
│ (dados):     │──▶│ 1. Detecta alvo (11/Server)│──▶│ Relatorio HTML     │
│ id, CIS ref, │   │ 2. Roda os checks (Audit) │   │ Relatorio JSON     │
│ check,       │   │ 3. Score de conformidade  │   │ (consumivel por    │
│ remediate,   │   │ 4. (-Apply) backup +      │   │  um SIEM/postura)  │
│ rollback,    │   │    remedia os que falharam│   │ backups\<ts>\      │
│ iso_ref      │   │    + gera rollback        │   │  + rollback.ps1    │
└──────────────┘   └───────────────────────────┘   └────────────────────┘
```

Cada **controle** é um objeto de dados com: `Id`, título, referência CIS, `AppliesTo` (Win11/Server), `Level` (1/2), um bloco **check** (lê o estado), um bloco **remediate** (corrige) e um bloco **rollback**. Adicionar um controle novo é adicionar um arquivo — o engine não muda.

---

## Alinhamento

| Framework | Papel no winharden |
|---|---|
| **CIS Benchmark** (Win 11 / Server, L1 e L2) | Fonte dos controles e do que "conforme" significa |
| **MITRE ATT&CK** | Cada controle aponta a(s) técnica(s) que mitiga |
| **ISO/IEC 27001 (Anexo A)** | Mapeamento para a cláusula correspondente — útil pra evidência de auditoria |

---

## Uso

```powershell
# AUDITORIA (padrao, nao altera nada) — gera relatorio HTML + JSON
.\winharden.ps1

# auditar so o perfil Level 1, alvo detectado automaticamente
.\winharden.ps1 -Profile L1

# ver o que a remediacao FARIA, sem aplicar
.\winharden.ps1 -Apply -WhatIf

# APLICAR as correcoes dos controles que falharam (faz backup antes)
.\winharden.ps1 -Apply -Profile L1

# reverter a ultima aplicacao
.\backups\<timestamp>\rollback.ps1
```

---

## Estrutura

```
winharden.ps1              # entrada: -Apply, -WhatIf, -Profile L1|L2, -Target, -Only/-Exclude
controls/
  ├── win-common/*.ps1     # controles comuns (Win 11 + Server)
  ├── win11/*.ps1          # especificos de endpoint
  └── server/*.ps1         # especificos de servidor
lib/
  ├── engine.ps1           # roda checks, score, orquestra remediacao
  ├── backup.ps1           # exporta estado + gera rollback
  └── report.ps1           # relatorio HTML + JSON
reports/                   # saida dos relatorios
backups/                   # snapshots + rollback por execucao
tests/                     # testes Pester
```

---

## Roadmap

- [ ] **v0.1 — Núcleo de auditoria.** Engine + formato de controle + 10–15 controles comuns (contas, UAC, SMBv1, RDP, serviços, auditpol) + relatório HTML/JSON.
- [ ] **v0.2 — Remediação segura.** `-Apply`, `-WhatIf`, backup e `rollback.ps1`.
- [ ] **v0.3 — Perfis e alvos.** Separação Level 1/2 e Win 11 vs Server; `-Only`/`-Exclude`.
- [ ] **v0.4 — Mapeamentos.** CIS ref + MITRE ATT&CK + ISO 27001 em cada controle, no relatório.
- [ ] **v1.0 — Cobertura.** Conjunto amplo de controles L1 e exportação de postura para consumo por SIEM.

---

## Status

🚧 **Planejamento.** Projeto pessoal de estudo e portfólio em hardening/segurança defensiva.

## Licença

MIT — veja [LICENSE](LICENSE).

---

<div align="center">
<i>Harden first. Detect what's left.</i>
</div>
