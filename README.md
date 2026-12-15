# rpg-universo

Infraestrutura base de desenvolvimento para o **RPG Multiplayer de Mundo Vivo (Roblox)**, preparada na **Fase 0** para engenharia modular, tipada, testável, segura e auditável com auxílio de IA.

> **Estado atual:** Fase 0 — Infraestrutura de bootstrap pronta e planejamento de produto consolidado (`GDD.md` v2.0, `DEVELOPMENT_ROADMAP.md` v1.0, `TECHNICAL_DESIGN.md` v1.8, `ADR 0001`–`0021` cobrindo todas as `DEC-001`–`DEC-020`, `AGENTS.md`, `GEMINI.md` e `IMPLEMENTATION_STATUS.md`). Aguardando revisão final e autorização explícita do usuário para iniciar a Fase 1. Nenhuma mecânica de gameplay foi implementada.

---

## Stack e Ferramentas

As versões da toolchain são fixadas e reproduzíveis via [`rokit.toml`](./rokit.toml):

| Ferramenta | Versão fixada | Finalidade |
| --- | --- | --- |
| **Rokit** | `1.2.0` | Gerenciamento reproduzível da toolchain Roblox |
| **Rojo** | `7.7.1` | Sincronização com Roblox Studio e build `.rbxlx` |
| **Wally** | `0.3.2` | Gerenciamento de dependências Luau (`wally.toml`) |
| **StyLua** | `2.6.0` | Formatação padronizada de código Luau (`.stylua.toml`) |
| **Selene** | `0.33.0` | Análise estática de Luau/Roblox (`selene.toml`) |
| **Lune** | `0.11.2` | Runtime Luau standalone para scripts auxiliares e testes fora do Studio |

---

## Estrutura do Repositório

```text
rpg-universo/
├── .github/workflows/    # Pipelines de CI (validate.yml, build.yml)
├── .vscode/              # Configurações e recomendações de extensões (Antigravity IDE / VS Code)
├── docs/                 # Documentação técnica, governança, segurança e ADRs
│   └── decisions/        # Architecture Decision Records (ADRs)
├── src/                  # Estrutura provisória de bootstrap da Fase 0 (arquitetura definitiva da Fase 1+ em docs/TECHNICAL_DESIGN.md §4)
│   ├── ReplicatedStorage/
│   ├── ServerScriptService/
│   ├── ServerStorage/
│   └── StarterPlayer/
├── assets/               # Fontes e organização do pipeline de assets
├── tests/                # Testes (unitários em Lune, integração e cenários)
├── tools/                # Scripts de validação, geração e automação
├── default.project.json  # Mapeamento do DataModel no Rojo
├── rokit.toml            # Versões fixadas das ferramentas CLI
├── wally.toml            # Manifesto de dependências Luau
├── selene.toml           # Regras de análise estática
├── .stylua.toml          # Regras de formatação Luau
├── .luaurc               # Modo estrito do analisador Luau
├── AGENTS.md             # Diretrizes permanentes para agentes de IA
└── GEMINI.md             # Diretrizes operacionais para Antigravity / Gemini
```

---

## Comandos Principais

```powershell
# 1. Instalar a toolchain fixada
rokit install

# 2. Verificar formatação Luau
stylua --check src tools tests

# 3. Executar análise estática
selene src tools tests

# 4. Validar estrutura, configurações, arquivos proibidos e segredos
lune run tools/validation/validate_repo.luau

# 5. Executar testes smoke fora do Roblox Studio
lune run tests/unit/environment_smoke.luau

# 6. Gerar build local do Rojo (.rbxlx descartável em build/)
New-Item -ItemType Directory -Path build -Force | Out-Null
rojo build default.project.json --output build/rpg-universo.rbxlx

# 7. Gerar sourcemap para o Luau Language Server
rojo sourcemap default.project.json --output sourcemap.json

# 8. Iniciar sincronização local com Roblox Studio (somente sessão de teste)
rojo serve default.project.json
```

---

## Documentação Essencial

- [`AGENTS.md`](./AGENTS.md) e [`GEMINI.md`](./GEMINI.md) — Governança, hierarquia documental e fluxo oficial padronizado para agentes de IA.
- [`docs/GDD.md`](./docs/GDD.md) — Game Design Document v2.0 (visão, pilares, sistemas e diretrizes inegociáveis).
- [`docs/DEVELOPMENT_ROADMAP.md`](./docs/DEVELOPMENT_ROADMAP.md) — Roadmap Mestre v1.0 (17 Fases `0`–`16`, correspondência com macroetapas do GDD, Vertical Slice e todas as `DEC-001`–`DEC-020` aprovadas com pendências operacionais registradas).
- [`docs/TECHNICAL_DESIGN.md`](./docs/TECHNICAL_DESIGN.md) — Technical Design Document v1.8 (arquitetura definitiva da Fase 1+, `DEC-001`–`DEC-020` / ADRs `0002`–`0021`, isolamento de slots, monetização, cobertura de serviços e decisões técnicas que exigem protótipo).
- [`docs/decisions/README.md`](./docs/decisions/README.md) — Índice único de ADRs (`0001`–`0021`, cobrindo `DEC-001`–`DEC-020`) e ciclo de vida de decisões arquiteturais.
- [`docs/prototypes/PROTO-001-hybrid-world-simulation.md`](./docs/prototypes/PROTO-001-hybrid-world-simulation.md) — Especificação do protótipo da simulação híbrida do mundo sem jogadores (`DEC-001`).
- [`docs/IMPLEMENTATION_STATUS.md`](./docs/IMPLEMENTATION_STATUS.md) — Estado consolidado de fases, documentos, decisões aprovadas/pendentes, bloqueios e próximo passo autorizado.
- [`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md) — Infraestrutura provisória da Fase 0 e plano de migração para a arquitetura da Fase 1+.
- [`docs/DEVELOPMENT_RULES.md`](./docs/DEVELOPMENT_RULES.md) — Fluxo Git, branches, revisão e critérios de qualidade.
- [`docs/DEPENDENCIES.md`](./docs/DEPENDENCIES.md) — Política de avaliação e registro de dependências.
- [`docs/TEST_STRATEGY.md`](./docs/TEST_STRATEGY.md) — Estratégia de testes (Lune vs. Roblox Studio).
- [`docs/ASSET_PIPELINE.md`](./docs/ASSET_PIPELINE.md) — Fluxo de produção, validação e licenciamento de assets.
- [`docs/SECURITY.md`](./docs/SECURITY.md) — Credenciais, GitHub Secrets, Open Cloud e ações restritas.
- [`docs/ENVIRONMENT_SETUP_REPORT.md`](./docs/ENVIRONMENT_SETUP_REPORT.md) — Relatório auditável da Fase 0 com evidências.
- [`docs/DOCUMENTATION_COMPATIBILITY_REPORT.md`](./docs/DOCUMENTATION_COMPATIBILITY_REPORT.md) — Auditoria de compatibilidade e contradições (GDD × Roadmap × TDD).
- [`docs/DOCUMENTATION_HARMONIZATION_REPORT.md`](./docs/DOCUMENTATION_HARMONIZATION_REPORT.md) — Relatório final de harmonização documental e resolução de `CONT-001`–`CONT-004` e `DIV-001`–`DIV-006`.
- [`docs/AUDIT_REMEDIATION_REPORT.md`](./docs/AUDIT_REMEDIATION_REPORT.md) — Relatório de remediação pós-auditoria independente (`ACH-001`–`ACH-004`).
