# IMPLEMENTATION_STATUS — Estado Oficial de Implementação

**Projeto:** `rpg-universo` (RPG Multiplayer de Mundo Vivo — Roblox)  
**Última atualização:** 2026-12-16 *(Fase 1 — Fundação Arquitetural **CONCLUÍDA / APROVADA** após revisão completa e validação integrada no Roblox Studio pelo usuário; `ARC-001`–`ARC-007` aprovadas; pronto para commit/push autorizado e Entrega 3 / Fase 2)*  
**Repositório GitHub:** https://github.com/doc-akylis/rpg-universo *(público · branch principal `main` · commit inicial publicado `2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`)*  
**Referências oficiais:** [`docs/GDD.md`](./GDD.md) (v2.0) · [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) (v1.0) · [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (v1.8) · [`docs/decisions/README.md`](./decisions/README.md) (ADRs `0001`–`0021`)

---

## 1. Fase Atual

- **Fase em curso:** **Fase 1 — Fundação Arquitetural (`CONCLUÍDA / APROVADA`)** — pronta para transição controlada à **Entrega 3 (`docs/DATA_MODEL.md`) / Fase 2** mediante autorização explícita *(Fase 0 concluída na infraestrutura base, com pendência residual de proteção da branch `main` em `INF-005`)*
- **Status operacional:** Preparação técnica local, documentação base harmonizada, **todas as 20 decisões de produto (`DEC-001`–`DEC-020`) formalizadas (`ADRs 0001`–`0021`)**, repositório público no GitHub (`doc-akylis/rpg-universo`), commit inicial em `main` (`2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`), pipelines remotos de CI (`Validate` e `Build`) executados com sucesso e **Fase 1 (`ARC-001`–`ARC-007`) 100% revisada, testada no Roblox Studio e aprovada**:
  - `ARC-001` a `ARC-007`: **`APROVADO`** (validadas localmente via StyLua, Selene `0 errors / 0 warnings`, `validate_repo.luau`, 8 suítes unitárias em Lune `57/57`, `rojo build`, inspeção do `.rbxlx`, revisão de código/diff e **validação prática integrada no Roblox Studio pelo usuário**; nota transparente: `ARC-003` validada na inicialização/`Remotes` sem troca de mensagens de gameplay porque ainda não existem endpoints de gameplay).
  - **Fase 2 em diante:** permanecem **`NÃO INICIADO`**. *(Aprovação documental de produto não significa implementação concluída.)*
- **Código de gameplay implementado:** **Nenhum** (apenas infraestrutura e fundação arquitetural da Fase 1: [ProjectInfo.luau](../src/ReplicatedStorage/Config/ProjectInfo.luau), [SharedConfig.luau](../src/ReplicatedStorage/Shared/Config/SharedConfig.luau), [NetworkContracts.luau](../src/ReplicatedStorage/Shared/Contracts/NetworkContracts.luau), [ServerConfigDefinitions.luau](../src/ServerStorage/ServerOnlyData/ServerConfigDefinitions.luau), [ServerConfig.luau](../src/ServerScriptService/Core/ServerConfig.luau), [Logger.luau](../src/ServerScriptService/Core/Logger.luau), [DevDiagnostics.luau](../src/ServerScriptService/Core/DevDiagnostics.luau), [SecurityGuard.luau](../src/ServerScriptService/Core/SecurityGuard.luau), [GameCore.luau](../src/ServerScriptService/Core/GameCore.luau), [EventBus.luau](../src/ServerScriptService/Core/EventBus.luau), [NetworkServer.luau](../src/ServerScriptService/Core/NetworkServer.luau), [RobloxNetworkTransport.luau](../src/ServerScriptService/Core/RobloxNetworkTransport.luau), [ServerBootstrap.server.luau](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau), [NetworkClient.luau](../src/StarterPlayer/StarterPlayerScripts/Controllers/NetworkClient.luau) e [RobloxClientNetworkTransport.luau](../src/StarterPlayer/StarterPlayerScripts/Controllers/RobloxClientNetworkTransport.luau)). As validações automatizadas em Lune e no GitHub Actions cobrem **exclusivamente infraestrutura, módulos puros, formatação, lint, segurança e build Rojo**, não substituindo testes reais no runtime do Roblox Studio.

---

## 2. Fases Concluídas e Parciais

### Fase 0 — Infraestrutura de Desenvolvimento (`CONCLUÍDA NA INFRAESTRUTURA BASE / AGUARDANDO PROTEÇÃO DE BRANCH`)

| ID | Tarefa (Roadmap §4) | Status Oficial | Observação |
| --- | --- | --- | --- |
| `INF-001` | Configuração do VS Code / Antigravity IDE | `TESTADO` | Extensões instaladas, `.vscode/settings.json`, `.luaurc` e `luau-lsp 1.70.1` validados. |
| `INF-002` | Ferramentas Roblox | `TESTADO` | Rokit `1.2.0`, Rojo `7.7.1`, Wally `0.3.2`, StyLua `2.6.0`, Selene `0.33.0`, Lune `0.11.2` instalados e validados. |
| `INF-003` | Estrutura inicial | `TESTADO` | Infraestrutura provisória de bootstrap criada e validada com `rojo build`; migração para estrutura definitiva do TDD planejada para Fase 1+. |
| `INF-004` | Git | `TESTADO` | Inicializado na branch `main`, `.gitignore` validado, remote `origin` apontando para `https://github.com/doc-akylis/rpg-universo.git` e commit inicial publicado (`2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`). Branch `develop` ainda não criada (prevista para etapa posterior). |
| `INF-005` | GitHub | `EM DESENVOLVIMENTO` | Repositório público `https://github.com/doc-akylis/rpg-universo` criado, branch `main` publicada e sincronizada com `origin/main`. **Proteção da branch `main` ainda desabilitada (`protected: false`, `rulesets: 0`)** — configuração recomendada documentada em [`docs/SECURITY.md`](./SECURITY.md) e [`docs/AUDIT_REMEDIATION_REPORT.md`](./AUDIT_REMEDIATION_REPORT.md), aguardando ativação autorizada. |
| `INF-006` | Pipeline de validação | `TESTADO` *(infraestrutura local e CI remoto)* | Validações locais e workflows remotos no GitHub Actions executados com sucesso para `2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`: **`Validate`** (run `48614791531`, check `Format, Lint, Structure, Security & Lune Tests` — `success`) e **`Build`** (run `48614791424`, check `Validate & Build Rojo Place (.rbxlx)` — `success`, artefato `.rbxlx` gerado e validado). Workflow local `validate.yml` expandido para incluir todas as suítes Lune da Fase 1. **Não executa testes no runtime Roblox Studio nem testes de gameplay.** |
| `INF-007` | Regras para agentes | `TESTADO` | `AGENTS.md`, `GEMINI.md`, `docs/decisions/README.md` (ADRs `0001`–`0021`) e relatórios de auditoria/harmonização criados e padronizados. |

### Fase 1 — Fundação Arquitetural (`CONCLUÍDA / APROVADA`)

| ID | Tarefa (Roadmap §5) | Status Oficial | Observação |
| --- | --- | --- | --- |
| `ARC-001` | Estrutura modular | `APROVADO` | Fronteiras, dependências, contratos e prevenção de ciclos documentados em [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md), revisados e aprovados. |
| `ARC-002` | Game Core | `APROVADO` | Núcleo executável ([`Core/GameCore.luau`](../src/ServerScriptService/Core/GameCore.luau), [`Bootstrap/ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau)), cópia profunda congelada de `Config`, proteção de reporter e testes unitários em Lune ([`tests/unit/game_core.luau`](../tests/unit/game_core.luau), `12/12`) validados, revisados e aprovados após validação no Roblox Studio. |
| `ARC-003` | Comunicação cliente-servidor | `APROVADO` | Infraestrutura completa ([`NetworkContracts.luau`](../src/ReplicatedStorage/Shared/Contracts/NetworkContracts.luau), [`NetworkServer.luau`](../src/ServerScriptService/Core/NetworkServer.luau), [`RobloxNetworkTransport.luau`](../src/ServerScriptService/Core/RobloxNetworkTransport.luau), [`NetworkClient.luau`](../src/StarterPlayer/StarterPlayerScripts/Controllers/NetworkClient.luau) e [`RobloxClientNetworkTransport.luau`](../src/StarterPlayer/StarterPlayerScripts/Controllers/RobloxClientNetworkTransport.luau)), integrada ao `GameCore`, `Logger` e `SecurityGuard`, documentada em [`docs/NETWORKING.md`](./NETWORKING.md) e validada em Lune (`8/8`) e no Studio (inicialização e `ReplicatedStorage/Remotes`; troca de mensagens de gameplay ocorrerá na Fase 2+). |
| `ARC-004` | Sistema de eventos interno | `APROVADO` | Barramento interno síncrono em memória ([`Core/EventBus.luau`](../src/ServerScriptService/Core/EventBus.luau)), integrado ao `GameCore` e `Logger` em [`ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau), documentado em [`docs/EVENTS.md`](./EVENTS.md), validado em Lune (`8/8`) e no Roblox Studio pelo usuário. |
| `ARC-005` | Configuração | `APROVADO` | Configuração centralizada por ambiente (`Development`, `Test`, `Production` com resolução fail-safe), feature flags tipadas com consulta clara e proteção profunda contra mutação implementadas em [`SharedConfig.luau`](../src/ReplicatedStorage/Shared/Config/SharedConfig.luau), [`ServerConfigDefinitions.luau`](../src/ServerStorage/ServerOnlyData/ServerConfigDefinitions.luau) (server-only fora de `ReplicatedStorage`) e [`ServerConfig.luau`](../src/ServerScriptService/Core/ServerConfig.luau), integradas ao `ServerBootstrap` e `GameCore` e documentadas em [`docs/CONFIGURATION.md`](./CONFIGURATION.md). Validada em Lune (`6/6`), Selene, StyLua, `rojo build` e no Roblox Studio (`Environment=Development`, `IsStudio=true`, separação no Explorador e `SharedConfig` congelada no Cliente `Frozen: true MutationBlocked: true`). |
| `ARC-006` | Logging e diagnóstico | `APROVADO` | Logs estruturados imutáveis, 5 níveis de severidade, contexto de erros, sanitização automática de campos sensíveis, rastreamento de operações (`StartOperation`/`TraceOperation`) e ferramenta de diagnóstico server-only bloqueada em `Production` implementados em [`Logger.luau`](../src/ServerScriptService/Core/Logger.luau) e [`DevDiagnostics.luau`](../src/ServerScriptService/Core/DevDiagnostics.luau), integrados a `ServerConfig`, `GameCore`, `EventBus`, `NetworkServer` e `ServerBootstrap`, e documentados em [`docs/LOGGING.md`](./LOGGING.md). Validada em Lune (`6/6`), Selene, StyLua, `rojo build` e no Roblox Studio (saída estruturada `ServerBoot` `DurationMs=0.192`, `DiagnosticsEnabled=true` e `ServerShutdown` sem erros). |
| `ARC-007` | Segurança inicial | `APROVADO` | Guarda autoritativo server-side ([`SecurityGuard.luau`](../src/ServerScriptService/Core/SecurityGuard.luau)) com `default-deny`, resolução server-only de papéis/permissões (com suporte seguro a `UserId < 0` de Local Server apenas em `Development` + Studio), titularidade, bloqueio de campos autoritativos, validação de estado (`ValidateState`), lock anti-reentrância, rate limit global configurável e auditoria estruturada integrado ao [`NetworkServer.luau`](../src/ServerScriptService/Core/NetworkServer.luau), [`DevDiagnostics.luau`](../src/ServerScriptService/Core/DevDiagnostics.luau) e [`ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau); checagem estática de separação cliente/servidor em [`validate_repo.luau`](../tools/validation/validate_repo.luau) e documentada em [`docs/SECURITY.md`](./SECURITY.md) (§7). Validada em Lune (`6/6`), Selene, StyLua, `rojo build` e no Roblox Studio (`DefaultDenyEnabled=true` e separação confirmada). |

*(Todas as fases de gameplay — Fases 2 a 16 — permanecem `NÃO INICIADO`.)*

---

## 3. Fases Pendentes

| Fase | Nome | Status Oficial | Dependências Principais |
| --- | --- | --- | --- |
| **1** | Fundação arquitetural (`ARC-001`–`ARC-007`) | `APROVADO` | Concluída: `ARC-001`–`ARC-007` revisadas, validadas em Lune/Selene/StyLua/Rojo e testadas no Roblox Studio pelo usuário |
| **2** | Dados e persistência (`DAT-001`–`DAT-007`) | `NÃO INICIADO` | Conclusão/aprovação da Fase 1 + `docs/DATA_MODEL.md` + avaliação de `ProfileStore` |
| **3** | Motor de personagens (`CHAR-001`–`CHAR-009`) | `NÃO INICIADO` | Fase 2 + `ADR 0007` (`DEC-006`) + `DEC-008`, `DEC-010` |
| **4** | Motor de personalidade (`PER-001`–`PER-006`) | `NÃO INICIADO` | Fase 3 + `ADR 0007` (`DEC-006`) |
| **5** | Motor de NPCs e simulação social (`NPC-001`–`NPC-010`) | `NÃO INICIADO` | Fase 4 + protótipos TDD §23 + `ADR 0007` (`DEC-006`) + `DEC-012`, `DEC-013` |
| **6** | Motor do mundo e consequências (`WOR-001`–`WOR-010`) | `NÃO INICIADO` | Fase 5 + `ADR 0002` (`DEC-001`) + `PROTO-001` + `ADR 0003` (`DEC-002`) + `ADR 0005` (`DEC-004`) + `DEC-009`, `DEC-015` |
| **7** | Missões e narrativa emergente (`QST-001`–`QST-007`) | `NÃO INICIADO` | Fase 6 + `ADR 0007` (`DEC-006`) + `DEC-016`, `DEC-017` |
| **8** | Combate e progressão (`COM-001`–`COM-010`) | `NÃO INICIADO` | Fases 3 e 4 + `ADR 0007` (`DEC-006` — 11 parâmetros pendentes) + `DEC-007`, `DEC-018` |
| **9** | Dungeons e dimensões (`DUN-001`–`DUN-010`) | `NÃO INICIADO` | Fases 6 e 8 + protótipos TDD §23 + `DEC-007` |
| **10** | Multiplayer e sistemas sociais (`MUL-001`–`MUL-008`) | `NÃO INICIADO` | Fases 5, 6 e 8 + `ADR 0005` (`DEC-004`) + `ADR 0006` (`DEC-005` — 12 parâmetros pendentes) + `DEC-011`, `DEC-012`, `DEC-013`, `DEC-014`, `DEC-018`, `DEC-019` |
| **Marco** | **Vertical Slice (Primeira Versão Jogável)** | `NÃO INICIADO` | Fases 0–8 + subconjuntos mínimos das Fases 9 (`DUN-001`/`DUN-002`), 10 (2 jogadores + 1 consequência compartilhada), 12 e 14 |
| **11** | Economia global (`ECO-001`–`ECO-011`) | `NÃO INICIADO` | Fases 2, 6 e 10 + `ADR 0004` (`DEC-003` aprovada; 13 pendências operacionais abertas) + `DEC-014` |
| **12** | Produção de conteúdo e assets (`ART-001`–`ART-010`) | `NÃO INICIADO` | Direção artística + `DEC-009` *(paralelizável com fases técnicas)* |
| **13** | Monetização (`MON-001`–`MON-006`) | `NÃO INICIADO` | Fases 2 e 11 + `MONETIZATION_DESIGN.md` + conformidade Roblox |
| **14** | Experiência, acessibilidade, otimização e segurança (`UX-*`, `PERF-*`, `SEC-*`) | `NÃO INICIADO` | Fases 1–13 + `DEC-020` |
| **15** | Testes, beta e lançamento (`REL-001`–`REL-009`) | `NÃO INICIADO` | Fases 1–14 + `DEC-020` |
| **16** | Operação e expansão (`LIVE-001`–`LIVE-006`) | `NÃO INICIADO` | Fase 15 + `DEC-015`, `DEC-017` |

---

## 4. Documentos Oficiais Vigentes

| Documento | Versão / Estado | Papel na Hierarquia |
| --- | --- | --- |
| [`docs/GDD.md`](./GDD.md) | `v2.0` — Integrado | Nível 1 — Visão, regras e requisitos do produto |
| [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) | `v1.0` — Harmonizado | Nível 2 — Fases, prioridades, dependências e entregáveis |
| [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) | `v1.8` — Harmonizado + ADRs 0002–0021 | Nível 3 — Arquitetura técnica geral |
| [`docs/decisions/README.md`](./decisions/README.md) | Ativo — Índice único (ADRs `0001`–`0021`) | Nível 4 — ADRs aprovados (substituem o TDD apenas no escopo documentado) |
| [`docs/prototypes/PROTO-001-hybrid-world-simulation.md`](./prototypes/PROTO-001-hybrid-world-simulation.md) | Especificado — Aguardando execução | Especificação do protótipo da simulação híbrida (`DEC-001`) |
| [`AGENTS.md`](../AGENTS.md) e [`GEMINI.md`](../GEMINI.md) | Harmonizados | Governança permanente e fluxo padronizado (5 macrofases / 15 passos) |
| [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md) | Harmonizado (`ARC-001` aprovada) | Estrutura provisória da Fase 0, migração e fronteiras modulares da Fase 1+ |
| [`docs/NETWORKING.md`](./NETWORKING.md) | Ativo (`ARC-003` aprovada; integrada à `ARC-006` e `ARC-007`) | Contratos compartilhados, fluxo cliente-servidor, adaptadores, rate limit e integração com `SecurityGuard` |
| [`docs/EVENTS.md`](./EVENTS.md) | Ativo (`ARC-004` aprovada) | Contratos de eventos internos (TDD §17), ciclo de vida, observador integrado ao `Logger` e limitações de durabilidade |
| [`docs/CONFIGURATION.md`](./CONFIGURATION.md) | Ativo (`ARC-005` aprovada) | Perfis `Development`/`Test`/`Production`, resolução fail-safe, feature flags, fronteira server-only e imutabilidade profunda |
| [`docs/LOGGING.md`](./LOGGING.md) | Ativo (`ARC-006` aprovada) | Logs estruturados, severidades, sanitização, rastreamento de operações e `DevDiagnostics` |
| [`docs/DEVELOPMENT_RULES.md`](./DEVELOPMENT_RULES.md) | Ativo | Branches, commits, padrões Luau e portões de qualidade |
| [`docs/DEPENDENCIES.md`](./DEPENDENCIES.md) | Ativo | Toolchain Rokit e política Wally (sem Knit) |
| [`docs/TEST_STRATEGY.md`](./TEST_STRATEGY.md) | Ativo | Separação Lune vs. Roblox Studio |
| [`docs/ASSET_PIPELINE.md`](./ASSET_PIPELINE.md) | Ativo | Fluxo, formatos, licenças e diagnóstico de ferramentas de assets |
| [`docs/SECURITY.md`](./SECURITY.md) | Ativo (`ARC-007` aprovada) | Segredos, GitHub Secrets, Open Cloud futura, ações bloqueadas e segurança inicial de runtime/fronteiras (`ARC-007`) |
| [`docs/ENVIRONMENT_SETUP_REPORT.md`](./ENVIRONMENT_SETUP_REPORT.md) | Concluído | Relatório auditável da Fase 0 |
| [`docs/DOCUMENTATION_COMPATIBILITY_REPORT.md`](./DOCUMENTATION_COMPATIBILITY_REPORT.md) | Atualizado | Diagnóstico de compatibilidade e contradições |
| [`docs/DOCUMENTATION_HARMONIZATION_REPORT.md`](./DOCUMENTATION_HARMONIZATION_REPORT.md) | Concluído | Registro final da harmonização documental |
| [`docs/AUDIT_REMEDIATION_REPORT.md`](./AUDIT_REMEDIATION_REPORT.md) | Concluído (`2026-12-10`) | Remediação pós-auditoria independente (`ACH-001`–`ACH-004`) |

---

## 5. Decisões Aprovadas

1. **[ADR 0001](./decisions/0001-toolchain-rokit-e-fundacao-fase-0.md):** adoção do Rokit `1.2.0` com toolchain fixada (`rojo@7.7.1`, `wally@0.3.2`, `stylua@2.6.0`, `selene@0.33.0`, `lune@0.11.2`) e proibição de Knit como framework central.
2. **[ADR 0002 — `DEC-001`](./decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md) (Rev. 1.1):** aprovação formal pelo usuário de que o mundo continua evoluindo sem jogadores conectados (economia, eventos regionais, organizações e evolução macro de NPCs), com diretriz arquitetural recomendada de simulação híbrida em 3 níveis **sujeita à validação empírica via [`PROTO-001`](./prototypes/PROTO-001-hybrid-world-simulation.md)**.
3. **[ADR 0003 — `DEC-002`](./decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md):** aprovação formal pelo usuário do **modelo misto de colapso e recuperação regional** (coexistência de regiões recuperáveis e regiões/cidades centrais elegíveis para destruição ou transformação histórica permanente por eventos narrativos importantes, com continuidade garantida das jornadas individuais e sem alterar `DEC-001`; implicações técnicas, seleção de localidades e protótipos permanecem pendentes).
4. **[ADR 0004 — `DEC-003`](./decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md):** aprovação formal pelo usuário de **propriedades, negócios e renda passiva com operação autônoma e manutenção periódica** (geração de renda inclusive offline sem obrigação de login diário nem perda integral automática do patrimônio, integrada à economia dinâmica e à `DEC-002`; 13 pendências operacionais, detalhes de trocas/leilões/contratos e hipóteses de protótipo permanecem abertos).
5. **[ADR 0005 — `DEC-004`](./decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) (Rev. 1.1):** aprovação formal pelo usuário de **facções globais permanentes (liderança máxima NPC), organizações criadas por jogadores (afiliadas e independentes), autoridade coletiva delimitada, consequências proporcionais de mudança de facção, conflitos (inclusive intra-facção), patrimônio coletivo separado do particular (`DEC-003`) e ciclos de vida de organizações e facções globais (`DEC-001`/`DEC-002`)**; 10 pendências operacionais e hipóteses de protótipo permanecem abertos.
6. **[ADR 0006 — `DEC-005`](./decisions/0006-dec-005-grupos-e-parties-temporarias.md) (Rev. 1.1):** aprovação formal pelo usuário de **grupos e parties temporárias** (limite padrão de 6 jogadores, expansível em atividades especiais, NPCs companheiros fora da cota, formação exclusivamente manual por convite ou solicitação sem sistema de matchmaking automático, 1 party por jogador, liderança com sucessão e cargos auxiliares, votação de expulsão por maioria simples sem o alvo, tolerância para desconexão involuntária, confirmação individual para dungeons, distribuição/sorteio de recompensas e inventário coletivo opcional com salvaguardas estritas de bens individuais, sem sistema próprio de histórico de atividades da party, funções de combate opcionais e fundação formal não automática de organização); 12 parâmetros operacionais permanecem pendentes.
7. **[ADR 0007 — `DEC-006`](./decisions/0007-dec-006-sistema-de-progressao-dos-personagens.md):** aprovação formal pelo usuário do **sistema de progressão dos personagens** (progressão híbrida multidimensional e 8 diretrizes fundamentais; refinada por `DEC-013` quanto à evolução independente opcional de companheiros); 11 parâmetros operacionais permanecem pendentes *(sistema não implementado)*.
8. **[ADRs 0008–0021 — `DEC-007` a `DEC-020`](./decisions/README.md) (`2026-12-11`):** aprovação formal pelo usuário das **14 decisões de produto restantes**, encerrando a definição de produto das 20 DECs (`DEC-007` morte contextual/permanente excepcional; `DEC-008` catálogo 21–50 e 5 raridades com exclusividade por conta; `DEC-009` 1 continente + regiões/dimensões e exploração livre sem bloqueio artificial; `DEC-010` envelhecimento/biologia moderadamente distinta; `DEC-011` governança operacional/política de organizações; `DEC-012` romance/família/relações avançadas em conformidade Roblox; `DEC-013` morte/afastamento/resgate e evolução independente opcional de companheiros; `DEC-014` construção física ampla/coletiva separada da gestão `DEC-003`; `DEC-015` ciclo ambiental, clima sistêmico, estações e eventos globais; `DEC-016` finais personalizados composicionais; `DEC-017` continuidade pós-campanha e compartilhamento limitado sem violar `CONT-002`; `DEC-018` PvP contextual, duelos, criminalidade e guerras persistentes; `DEC-019` 6 canais contextuais, voz Roblox e moderação ampla; `DEC-020` `pt-BR`/`en`/`es` e `i18n` cultural desde a Fase 1). **Nenhum desses sistemas foi implementado.**
9. **Diretrizes de harmonização documental aprovadas pelo usuário (2026-12-08):**
   - `CONT-001`: hierarquia oficial `GDD → Roadmap → TDD → ADRs aprovados (substituindo o TDD somente no escopo documentado) → Código → Relatórios`, com ciclo de vida formal de ADRs.
   - `CONT-002`: isolamento estrito de slots no `PlayerProfile` (`Account` separado de `Slots[SlotId]`) com regras de leitura, gravação, carregamento, salvamento e concorrência.
   - `CONT-003`: estrutura do TDD §4 adotada como arquitetura definitiva para a Fase 1+, com estrutura atual da Fase 0 classificada como bootstrap provisório e plano de migração explícito.
   - `CONT-004`: reclassificação de `DEC-001`, `DEC-002` e `DEC-006` no TDD como alternativas recomendadas / pendentes até aprovação explícita.
   - `DIV-001` a `DIV-006`: matriz macroetapas GDD × fases Roadmap, revisão de dependências do Vertical Slice, índice único `docs/decisions/README.md`, detalhamento técnico de monetização (§18), cobertura de organizações/ciclo ambiental/morte contextual, consistência de `Services/Persistence/` e fluxo de entrega unificado (5 macrofases / 15 passos).

*(Nenhum ADR adicional foi criado ou aprovado automaticamente.)*

---

## 6. Decisões Pendentes

### 6.1. Decisões de Produto (`GDD §21` e `Roadmap §22` — `20/20 APROVADAS`) e Pendências Operacionais Abertas

- **Decisões de produto `DEC-001` a `DEC-020`:** **todas as 20 aprovadas** (`ADR 0002`–`ADR 0021`), sujeitas à validação fina pelo usuário de **3 pontos de ambiguidade/refinamento** registrados em `DEC-010` (`1-c` × `3-a`), `DEC-011` (alcance de "totalmente desvinculadas" para organizações independentes) e `DEC-013` (escopo por slot vs. por companheiro da preferência de evolução independente), além da questão de design sobre eventuais variantes/personagens alternativos (`DEC-008`) e lista fechada de recursos compartilháveis entre jornadas (`DEC-017`).
- **Pendências operacionais abertas derivadas de `DEC-003` (`ADR 0004` §5.4):** quantidade máxima de propriedades, limites por slot vs. conta, preços, fórmulas de lucro, frequência/penalidades de manutenção, venda/transferência, negócios compartilhados, contratação de NPCs, categorias definitivas, regras de falência, proteção/compensação após `DEC-002`, monetização associada e detalhamento de trocas diretas/leilões/contratos de transporte.
- **Pendências operacionais abertas derivadas de `DEC-004` (`ADR 0005` §5.4) e `DEC-011` (`ADR 0012` §11):** custos/requisitos/limites de criação, estrutura definitiva de cargos e funções obrigatórias, quóruns de oficiais para fusão/dissolução, fórmulas de sucessão, mudança de afiliação, guerra/conquista territorial, deserção/traição, alcance de desvinculação de independentes e limites de cargos estratégicos.
- **Pendências operacionais abertas derivadas de `DEC-005` (`ADR 0006` §8):** fórmulas de distribuição de recompensas, elegibilidade para sorteios, definição de maioria simples (quórum/desempate/prazo), duração da tolerância de reconexão, distância de alertas de separação, critérios de sucessão de liderança, regras detalhadas de remoção em atividades, permissões específicas de inventário coletivo, regras de fundação de organizações, fórmulas de sinergia/bônus de combate, limites específicos por atividade especial e duração/gravidade de abandono.
- **Pendências operacionais abertas derivadas de `DEC-006` (`ADR 0007` §10):** fórmulas de experiência e evolução, quantidade/definição definitiva dos atributos, escalas/valores/limites numéricos, pontos distribuíveis por nível, estrutura definitiva das árvores de especialização, nomes/quantidade dos estágios de domínio, custos/recursos de redistribuição, probabilidades de acontecimentos extraordinários, fórmulas de recompensa multiplayer, frequência/intensidade das perdas de progressão e fórmulas de evolução dos NPCs companheiros.
- **Pendências operacionais abertas derivadas de `DEC-007` a `DEC-020` (`ADR 0008`–`0021` §11):** probabilidades/percentuais/fórmulas de morte e recuperação (`DEC-007`); taxas e pesos de raridade/catálogo (`DEC-008`); quantidades exatas de regiões/dimensões e calendário (`DEC-009`); taxas etárias/expectativas numéricas por raça (`DEC-010`); regras detalhadas de casamento/descendentes/afinidade (`DEC-012`); probabilidades de morte/resgate e frequência de evolução de companheiros (`DEC-013`); catálogo de materiais/limites/custos construtivos (`DEC-014`); durações de dia/estações e frequências de eventos (`DEC-015`); matriz editorial de finais (`DEC-016`); lista/limites de recursos compartilháveis pós-campanha (`DEC-017`); zonas seguras, fórmulas de criminalidade e regras detalhadas de guerra (`DEC-018`); rate limits e políticas de retenção de moderação (`DEC-019`); glossário inicial e calendário de novos idiomas (`DEC-020`).

### 6.2. Decisões Técnicas Dependentes de Protótipo / Avaliação (`TDD §23` + `Roadmap §6`)

- Todas as hipóteses técnicas e protótipos listados em [`docs/TECHNICAL_DESIGN.md` §23](./TECHNICAL_DESIGN.md) permanecem pendentes de validação antes da implementação definitiva (incluindo `PROTO-001`, Utility AI, serialização/streaming de construções `DEC-014`, dimensões não euclidianas `DEC-009`, consistência multi-servidor de organizações/guerras/eventos/chat, compactação do histórico narrativo `DEC-016` e avaliação de `ProfileStore` na Fase 2).

---

## 7. Bloqueios Atuais

1. **Publicação Git/GitHub das entregas locais da Fase 1 (`ARC-005`–`ARC-007`):** commit/push pendentes de configuração de identidade Git local (`user.name`/`user.email`) e confirmação de destino de branch pelo usuário.
2. **Proteção da branch `main` no GitHub (`ACH-004`):** atualmente `protected: false` (`rulesets: 0`); ativação da proteção de branch/ruleset e eventual criação futura da branch `develop` aguardam autorização do responsável.
3. **Validação interativa no Roblox Studio (resumo da Fase 1):**
   - `ARC-002`–`ARC-007`: todas validadas no Roblox Studio pelo usuário (boot integrado `[Development][DEBUG/INFO][ServerBootstrap][op=ServerBoot][trace=trace-1]` com `CoreState=Running`, `ServicesCount=2`, `DefaultDenyEnabled=true`, `DiagnosticsEnabled=true`, `DurationMs=0.192`, `SharedConfig` congelada no Cliente `Frozen: true MutationBlocked: true`, `ReplicatedStorage/Remotes` e separação no Explorador confirmadas, e `ServerShutdown` sem erros; troca de mensagens de gameplay será validada quando os primeiros endpoints de domínio existirem na Fase 2+).
4. **Pendências operacionais, ambiguidades pontuais (`DEC-010`, `DEC-011`, `DEC-013`) e protótipos TDD §23 (`PROTO-001` etc.):** permanecem abertas para as fases correspondentes.

---

## 8. Próximo Passo Autorizado

- **Fase 1 (`ARC-001`–`ARC-007`) concluída e aprovada.**
- **Próximos passos recomendados:**
  1. Concluir commit local e eventual `git push` autorizado da Fase 1 (`ARC-005`–`ARC-007`) e ativar a proteção da branch `main` no GitHub (`ACH-004`) / definir criação da branch `develop`.
  2. Mediante autorização explícita do usuário, iniciar a **Entrega 3 (`docs/DATA_MODEL.md`) + avaliação técnica de `ProfileStore` vs. solução dedicada** como pré-requisito da **Fase 2 — Dados e Persistência (`DAT-001`–`DAT-007`)**.
- **Não iniciar a Fase 2** sem autorização explícita do usuário.
