# DOCUMENTATION_HARMONIZATION_REPORT — Relatório Final de Harmonização Documental

**Projeto:** `rpg-universo` (RPG Multiplayer de Mundo Vivo — Roblox)  
**Data:** 2026-12-08  
**Escopo:** Harmonização documental e arquitetural exclusiva da Fase 0 (resolução de `CONT-001`–`CONT-004` e `DIV-001`–`DIV-006`)  
**Backup pré-harmonização (fora do repositório):** `C:\Users\akylis\.gemini\antigravity\brain\ce7f6122-621a-409f-b38d-9388a4baf9ab\scratch\pre-harmonization-backup`

---

## 1. Arquivos Criados e Modificados

### Arquivos criados (2)
- [`docs/IMPLEMENTATION_STATUS.md`](./IMPLEMENTATION_STATUS.md) — painel consolidado de fases, documentos vigentes, decisões aprovadas, decisões pendentes, bloqueios e próximo passo autorizado.
- [`docs/DOCUMENTATION_HARMONIZATION_REPORT.md`](./DOCUMENTATION_HARMONIZATION_REPORT.md) — este relatório final de harmonização.

### Arquivos modificados (9)
- [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (`v1.0` → `v1.1`)
- [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md)
- [`docs/GDD.md`](./GDD.md) *(apenas 1 nota mínima de consistência em §8.4 sem alterar regras de produto)*
- [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md)
- [`docs/decisions/README.md`](./decisions/README.md)
- [`docs/DOCUMENTATION_COMPATIBILITY_REPORT.md`](./DOCUMENTATION_COMPATIBILITY_REPORT.md)
- [`AGENTS.md`](../AGENTS.md)
- [`GEMINI.md`](../GEMINI.md)
- [`README.md`](../README.md)

### Arquivos preservados sem alterações
- `src/` (nenhum arquivo modificado, nenhum diretório criado ou removido), `tests/`, `tools/`, `default.project.json`, `rokit.toml`, `wally.toml`, `selene.toml`, `.stylua.toml`, `.luaurc`, `.github/workflows/*`, `docs/DEVELOPMENT_RULES.md`, `docs/DEPENDENCIES.md`, `docs/TEST_STRATEGY.md`, `docs/ASSET_PIPELINE.md`, `docs/SECURITY.md`, `docs/ENVIRONMENT_SETUP_REPORT.md`, `docs/decisions/0001-toolchain-rokit-e-fundacao-fase-0.md`.

---

## 2. Resumo das Alterações Realizadas

1. **Hierarquia documental e ciclo de vida de ADRs (`CONT-001`):** unificados em `TECHNICAL_DESIGN.md`, `AGENTS.md`, `GEMINI.md`, `DEVELOPMENT_ROADMAP.md` e `docs/decisions/README.md`.
2. **Isolamento estrito de slots (`CONT-002`):** reestruturado `PlayerProfile` em `TECHNICAL_DESIGN.md` §16.1 (`AccountData`/`AccountEntitlements`/`AccountSettings` separados de `Slots[SlotId]: SlotJourneyState`) com 5 regras obrigatórias de isolamento em §16.2.
3. **Estrutura definitiva vs. bootstrap (`CONT-003`):** `TECHNICAL_DESIGN.md` §4/§4.1, `docs/ARCHITECTURE.md` e `README.md` distinguem explicitamente a estrutura provisória da Fase 0 da arquitetura definitiva da Fase 1+, com tabela de diretórios mantidos, movidos, renomeados (nenhum) e removidos quando vazios na Fase 1.
4. **Reclassificação de decisões pendentes (`CONT-004`):** `DEC-001`, `DEC-002` e `DEC-006` reclassificadas no TDD (§1, §10.1–10.2, §10.5, §12.3, §23) como *alternativa recomendada / proposta arquitetural / decisão pendente* (e nota de consistência em `GDD.md` §8.4).
5. **Matriz macroetapas × fases e Vertical Slice (`DIV-001`):** adicionada matriz completa `8 macroetapas GDD (§18) × 17 Fases Roadmap (§3)` em `DEVELOPMENT_ROADMAP.md` §3.1 e detalhadas todas as dependências obrigatórias do Vertical Slice em `DEVELOPMENT_ROADMAP.md` §23 e `TECHNICAL_DESIGN.md` §25.1.
6. **Padronização de `docs/decisions/` (`DIV-002`):** removida referência a `DECISIONS.md` em `DEVELOPMENT_ROADMAP.md` §21; criado índice único em `docs/decisions/README.md` com ID, título, status, responsável, data e documentos afetados (sem inventar ADRs aprovados).
7. **Monetização técnica (`DIV-003`):** complementada `TECHNICAL_DESIGN.md` §18 (§18.1–§18.3) com moeda premium, conversão unidirecional controlada de Robux, validação server-side, idempotência via `PurchaseId`/`ProcessReceipt`, proteção contra duplicidade, auditoria de transações e separação entre slots, cosméticos e moeda interna.
8. **Sistemas não representados (`DIV-004`):** definidas e justificadas as responsabilidades de Organizações/Facções (`World/Organizations/` no `World Service` + guildas de jogadores no `Social Service`), Ciclo Ambiental (`World/EnvironmentCycle/` no `World Service`) e Morte Contextual (`Combat/DeathResolver` no `Combat Service` emitindo `PlayerDied` com delegação por contratos).
9. **Consistência de `Persistence Service` (`DIV-005`):** incluído explicitamente `ServerScriptService/Services/Persistence/` no diagrama TDD §4 e clarificada a fronteira entre `Services/Persistence/` (orquestração de domínio) e `Infrastructure/` (adaptadores técnicos).
10. **Fluxo de entrega unificado (`DIV-006`):** padronizado em **5 macrofases e 15 passos** (`Planejamento`, `Implementação`, `Validação`, `Revisão`, `Encerramento`) de forma idêntica em `AGENTS.md` §3, `GEMINI.md` §4, `DEVELOPMENT_ROADMAP.md` §26 e `TECHNICAL_DESIGN.md` §22.

---

## 3. Resolução Individual — Contradições (`CONT-001` a `CONT-004`)

| ID | Problema Original | Resolução Aplicada | Documentos Atualizados |
| --- | --- | --- | --- |
| **`CONT-001`** | Inversão de precedência entre TDD e ADRs (`TDD > ADRs` no TDD §1.1 vs. `ADRs > TDD` em `AGENTS.md`/`GEMINI.md`). | Adotada a hierarquia oficial de 6 níveis: `1. GDD → 2. Roadmap → 3. TDD → 4. ADRs aprovados (substituindo o TDD somente no escopo explicitamente documentado) → 5. Código → 6. Relatórios`, com ciclo de vida completo (`Proposta`, `Em Revisão`, `Aceita`, `Rejeitada`, `Substituída por NNNN`). | `TECHNICAL_DESIGN.md` §1.1, `AGENTS.md` §1/§4, `GEMINI.md` §2/§5, `DEVELOPMENT_ROADMAP.md` §29, `docs/decisions/README.md` |
| **`CONT-002`** | `PlayerProfile` no TDD §16.1 posicionava `Inventory`, `Progression`, `Relationships`, `Discoveries`, `JourneyHistory` e `Achievements` fora de `Slots`, violando o isolamento de jornadas do GDD. | `PlayerProfile` refatorado conceitualmente separando `Account` (`AccountSettings`, `AccountEntitlements`, `AccountAchievements`) de `Slots: { [string]: SlotJourneyState }` (contendo `Identity`, `Attributes`, `Personality`, `Skills`, `Inventory`, `Progression`, `Relationships`, `Reputation`, `Discoveries`, `Quests`, `JourneyHistory`, `SlotAchievements`, `EquippedCosmetics`) e adicionadas 5 regras explícitas de isolamento (leitura, gravação, carregamento/troca, salvamento e concorrência). | `TECHNICAL_DESIGN.md` §16.1 e §16.2 |
| **`CONT-003`** | Desalinhamento entre diretórios criados na Fase 0 (`ReplicatedStorage/Config`, 11 pastas diretas em `ServerScriptService`) e a arquitetura do TDD §4 (`Shared/Config`, `Services/*`, sem pastas vazias antecipadas). | Estrutura do TDD §4 formalizada como referência definitiva da Fase 1+; estrutura atual da Fase 0 documentada como bootstrap provisório; publicada tabela completa classificando cada pasta existente como **Mantida**, **Movida**, **Renomeada** *(nenhuma)* ou **Removida (vazia/obsoleta na Fase 1)**; migração física adiada para a Fase 1 sem criar pastas vazias agora. | `TECHNICAL_DESIGN.md` §4 e §4.1, `docs/ARCHITECTURE.md` §2 e §3, `README.md` |
| **`CONT-004`** | Decisões pendentes `DEC-001`, `DEC-002` e `DEC-006` descritas afirmativamente no TDD como se já fossem fechadas. | Todas as referências no TDD (§1, §10.1–10.2, §10.5, §12.3, §23) reclassificadas explicitamente como **alternativa recomendada / proposta arquitetural / decisão pendente** (e dependente de protótipo no caso de `DEC-001`); adicionada nota de consistência em `GDD.md` §8.4 vinculando `DEC-002` à Seção 21. | `TECHNICAL_DESIGN.md` §1/§10/§12/§23, `docs/GDD.md` §8.4, `docs/IMPLEMENTATION_STATUS.md` |

---

## 4. Resolução Individual — Divergências (`DIV-001` a `DIV-006`)

| ID | Problema Original | Resolução Aplicada | Documentos Atualizados |
| --- | --- | --- | --- |
| **`DIV-001`** | Falta de mapeamento entre as 8 macroetapas do GDD (§18) e as 17 fases do Roadmap (§3), além de dependências incompletas no Vertical Slice (§23). | Criada matriz completa `8 macroetapas GDD × 17 Fases Roadmap` (Roadmap §3.1) e revisado o Vertical Slice (Roadmap §23 + TDD §25.1) explicitando dependência obrigatória de Fases 0–8 + subconjuntos mínimos das Fases 9 (`DUN-001`/`DUN-002`), 10 (2 jogadores + 1 consequência compartilhada), 12 e 14, proibindo conclusão antecipada. | `DEVELOPMENT_ROADMAP.md` §3.1 e §23, `TECHNICAL_DESIGN.md` §25.1 |
| **`DIV-002`** | Conflito entre `DECISIONS.md` (Roadmap §21) e `docs/decisions/` (Roadmap §22, TDD §4, Fase 0) e listas divergentes de `docs/`. | Padronizado `docs/decisions/` com índice único em `docs/decisions/README.md` (ID, título, status, responsável, data e documentos afetados), contendo apenas ADR `0001` (sem inventar novos ADRs aprovados); lista de `docs/` harmonizada em TDD §4 e Roadmap §21. | `docs/decisions/README.md`, `DEVELOPMENT_ROADMAP.md` §21, `TECHNICAL_DESIGN.md` §4 |
| **`DIV-003`** | TDD §18 omitia contratos técnicos de moeda premium, conversão de Robux e detalhamento de idempotência/duplicidade. | Expandido TDD §18 (§18.1–§18.3) cobrindo separação entre slots, cosméticos, moeda premium e moedas regionais; conversão unidirecional controlada; validação exclusiva server-side (`ProcessReceipt`); idempotência por `PurchaseId`; registro auditável de transações; conformidade `PolicyService` e restrições do distrito recreativo. | `TECHNICAL_DESIGN.md` §18 |
| **`DIV-004`** | Organizações/Facções, Ciclo Ambiental (`WOR-010`) e Morte Contextual (`COM-010`) sem representação clara nos serviços do TDD. | Atribuídos sem abstrações redundantes e com justificativa explícita: `World/Organizations/` (forças do mundo) e `World/EnvironmentCycle/` no `World Service`; guildas de jogadores no `Social Service`; `Combat/DeathResolver` no `Combat Service` emitindo `PlayerDied` com delegação por contratos e preservando `DEC-007`, `DEC-011`, `DEC-013`, `DEC-015`. | `TECHNICAL_DESIGN.md` §3.3, §4, §6.4, §10.6, §12.5 |
| **`DIV-005`** | `Persistence Service` listado em Game Services (TDD §3.3), mas ausente de `ServerScriptService/Services/` no diagrama TDD §4. | Adicionado `ServerScriptService/Services/Persistence/` no diagrama TDD §4 e na tabela §4.1, e explicitada a fronteira entre `Services/Persistence/` (orquestração) e `Infrastructure/` (adaptadores de baixo nível) em TDD §3.3, §6.6 e `ARCHITECTURE.md` §3–§4. | `TECHNICAL_DESIGN.md` §3.3, §4, §4.1, §6.6, `docs/ARCHITECTURE.md` §3–§4 |
| **`DIV-006`** | Contagem divergente do fluxo de entrega (`AGENTS.md`: 13 passos; Roadmap §26: 15 passos; TDD §22: 16 passos). | Unificado em **5 macrofases e 15 passos** (`Planejamento`, `Implementação`, `Validação`, `Revisão`, `Encerramento`) idênticos nos quatro documentos de governança. | `AGENTS.md` §3, `GEMINI.md` §4, `DEVELOPMENT_ROADMAP.md` §26, `TECHNICAL_DESIGN.md` §22 |

---

## 5. Decisões que Continuam Pendentes

Nenhuma decisão pendente foi convertida em definitiva durante esta harmonização:

- **20 decisões de produto/design (`DEC-001` a `DEC-020`):** preservadas integralmente como **PENDENTES** (incluindo `DEC-001`, `DEC-002` e `DEC-006`, cujas recomendações técnicas no TDD estão claramente rotuladas como alternativas recomendadas / pendentes).
- **11 decisões técnicas dependentes de protótipo ou avaliação:** todas as 10 hipóteses listadas no TDD §23 (framework comportamental/Utility AI, simulação fora de regiões ativas, modelo definitivo de memória de NPCs, dimensões não euclidianas simuladas, instanciamento de dungeons, distribuição de eventos globais, armazenamento do histórico narrativo, limites de NPCs ativos/benchmarks, limite de participantes em party, replicação de estados complexos) mais a avaliação de `ProfileStore` na Fase 2 (Roadmap §6).

---

## 6. Problemas Não Resolvidos e Justificativas

Nenhum conflito documental listado em `DOCUMENTATION_COMPATIBILITY_REPORT.md` permaneceu sem resolução documental. Os itens abaixo permanecem abertos **por design e limite explícito da Fase 0**:

1. **Migração física de `src/` para a estrutura do TDD §4:** mantida pendente para a **Fase 1** (para não criar pastas/serviços vazios nem antecipar a Fase 1).
2. **Commit inicial, branch `develop`, criação de repositório remoto e execução remota dos workflows CI (`INF-004`, `INF-005`, `INF-006`):** não executados porque commit, push e configuração de remoto GitHub são explicitamente proibidos sem autorização específica do usuário.
3. **Resolução definitiva das decisões `DEC-001`–`DEC-020` e protótipos do TDD §23:** exige aprovação formal do usuário e/ou protótipos empíricos nas respectivas fases do Roadmap.
4. **Criação de documentos técnicos futuros (`DATA_MODEL.md`, `NETWORKING.md`, `PERSISTENCE.md`, `PERFORMANCE.md`, `API_INTEGRATIONS.md` e documentos especializados de design do Roadmap §21):** reservados para as entregas e fases correspondentes (ex.: Entrega 3 — `DATA_MODEL.md`).

---

## 7. Resultado das Validações (Seção 8)

| # | Validação | Status | Evidência |
| --- | --- | --- | --- |
| 1 | Links e referências entre documentos Markdown | **PASSOU** | Verificação automatizada em todos os 18 arquivos `.md` do repositório (0 links quebrados após criação deste relatório). |
| 2 | IDs das fases (`0`–`16`) e features do Roadmap | **PASSOU** | 142 IDs de features verificados, 0 duplicados; Fases `0`–`16` consistentes entre Roadmap §3, TDD §25 e `IMPLEMENTATION_STATUS.md`. |
| 3 | Consistência de `DEC-001` a `DEC-020` | **PASSOU** | Todas as 20 entradas presentes e coerentes em Roadmap §22, `DOCUMENTATION_COMPATIBILITY_REPORT.md` e `IMPLEMENTATION_STATUS.md`, nenhuma convertida em aprovada. |
| 4 | Consistência da hierarquia documental | **PASSOU** | Todos os 5 documentos de governança (`TECHNICAL_DESIGN.md`, `AGENTS.md`, `GEMINI.md`, `DEVELOPMENT_ROADMAP.md`, `docs/decisions/README.md`) adotam a hierarquia unificada sem resíduos da ordem anterior. |
| 5 | Isolamento dos slots (`PlayerProfile`) | **PASSOU** | Campos exclusivos de jornada (`Identity`, `Inventory`, `Progression`, `Relationships`, `Discoveries`, `JourneyHistory`, `SlotAchievements`) isolados em `SlotJourneyState`, zero vazamento na raiz de `PlayerProfile`, e 5 regras explícitas presentes em TDD §16.2. |
| 6 | Dependências do Vertical Slice | **PASSOU** | Dependências obrigatórias (Fases 0–8 + subconjuntos mínimos das Fases 9, 10, 12 e 14) e regra de bloqueio de conclusão presentes em Roadmap §23, TDD §25.1 e `IMPLEMENTATION_STATUS.md`. |
| 7 | Referências a diretórios e ausência de módulos vazios novos | **PASSOU** | `DECISIONS.md` removido; `Services/Persistence/` consistente; plano de migração `CONT-003` presente; contagem de diretórios em `src/` inalterada (`19`) e único arquivo `.luau` em `src/` continua sendo `ProjectInfo.luau`. |
| 8 | `lune run tools/validation/validate_repo.luau` (+ smoke tests) | **PASSOU** | `[OK]` (`exit 0`); `environment_smoke.luau` `4/4` aprovados (`exit 0`). |
| 9 | `stylua --check src tools tests` | **PASSOU** | `exit 0`. |
| 10 | `selene validate-config` e `selene src tools tests` | **PASSOU** | `0 errors, 0 warnings, 0 parse errors` (`exit 0`). |
| 11 | `rojo build default.project.json --output build/rpg-universo.rbxlx` | **PASSOU** | `Built project to rpg-universo.rbxlx` (`exit 0`). |

---

## 8. Comparação do Estado Inicial e Final

| Arquivo | Antes (Bytes / Linhas / SHA-256 prefixo) | Depois (Bytes / Linhas / SHA-256 prefixo) | Situação |
| --- | --- | --- | --- |
| `README.md` | `5.242` B / `96` L / `EE6A3052D9C89681` | `5.835` B / `99` L / `BE19F05B89A874FF` | Atualizado |
| `AGENTS.md` | `8.322` B / `130` L / `6FF4521E46A1E205` | `10.026` B / `145` L / `416E611F9EB64BE8` | Atualizado |
| `GEMINI.md` | `4.271` B / `80` L / `7CBEE8678032B51B` | `5.186` B / `68` L / `E0E5B6FB5817140D` | Atualizado |
| `docs/GDD.md` | `49.121` B / `1.526` L / `DDB20B0B88595CCB` | `49.354` B / `1.528` L / `07A042EBCC95A82E` | Nota mínima (§8.4) |
| `docs/DEVELOPMENT_ROADMAP.md` | `48.364` B / `2.029` L / `DD4E838480B7B0E8` | `55.196` B / `2.074` L / `DBE57FF350CB5FC8` | Harmonizado |
| `docs/TECHNICAL_DESIGN.md` | `35.064` B / `1.338` L / `E94525EBAF644E5E` | `56.496` B / `1.457` L / `079E40C97536D10F` | Harmonizado (`v1.1`) |
| `docs/ARCHITECTURE.md` | `4.006` B / `70` L / `342A544F7AA6764C` | `6.561` B / `77` L / `4A0B23911B82468D` | Harmonizado |
| `docs/DOCUMENTATION_COMPATIBILITY_REPORT.md` | `18.750` B / `179` L / `F01627BBEA79662E` | `21.017` B / `197` L / `BCA89550562B99E1` | Quadro de resolução adicionado |
| `docs/decisions/README.md` | `1.752` B / `52` L / `D3471BB3663B4C13` | `4.677` B / `86` L / `B792B217E2E2FEA8` | Índice único + ciclo ADR |
| `docs/IMPLEMENTATION_STATUS.md` | *(inexistente)* | `11.744` B / `122` L / `436FF4972543C72F` | Criado |
| `docs/DOCUMENTATION_HARMONIZATION_REPORT.md` | *(inexistente)* | *(este arquivo)* | Criado |
| `docs/DEVELOPMENT_RULES.md` | `2.933` B / `55` L / `E573CA2910EFD5FA` | `2.933` B / `55` L / `E573CA2910EFD5FA` | Inalterado |
| `docs/decisions/0001-toolchain-rokit-e-fundacao-fase-0.md` | `3.350` B / `47` L / `526117511DEE068F` | `3.350` B / `47` L / `526117511DEE068F` | Inalterado |

---

## 9. Confirmação de Cumprimento dos Limites Obrigatórios

- **Fase 1 não iniciada.**
- **Nenhum código ou mecânica de gameplay implementado** (`src/` contém exclusivamente `ProjectInfo.luau` da Fase 0).
- **Nenhum módulo, serviço ou diretório vazio adicional criado.**
- **Nenhuma ferramenta adicional instalada.**
- **Nenhuma publicação no Roblox nem conexão automática ao Roblox Studio.**
- **Nenhum remoto GitHub configurado; nenhum `git commit` ou `git push` executado.**
- **Nenhuma decisão de produto alterada sem autorização explícita do usuário.**

Aguardando revisão e autorização explícita do usuário para os próximos passos (commit da Fase 0 / Entrega 3 / início da Fase 1).
