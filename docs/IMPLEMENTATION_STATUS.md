# IMPLEMENTATION_STATUS — Estado Oficial de Implementação

**Projeto:** `rpg-universo` (RPG Multiplayer de Mundo Vivo — Roblox)  
**Última atualização:** 2026-12-10  
**Referências oficiais:** [`docs/GDD.md`](./GDD.md) (v2.0) · [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) (v1.0) · [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (v1.7) · [`docs/decisions/README.md`](./decisions/README.md)

---

## 1. Fase Atual

- **Fase em curso:** **Fase 0 — Infraestrutura de Desenvolvimento e Harmonização Documental**
- **Status operacional:** Preparação técnica local validada e documentação base harmonizada; **Fase 1 não iniciada**, aguardando revisão e autorização explícita do usuário.
- **Código de gameplay implementado:** **Nenhum** (apenas [ProjectInfo.luau](../src/ReplicatedStorage/Config/ProjectInfo.luau) como metadado mínimo de infraestrutura da Fase 0).

---

## 2. Fases Concluídas e Parciais

### Fase 0 — Infraestrutura de Desenvolvimento (`EM REVISÃO / PARCIAL NO GIT-GITHUB`)

| ID | Tarefa (Roadmap §4) | Status Oficial | Observação |
| --- | --- | --- | --- |
| `INF-001` | Configuração do VS Code / Antigravity IDE | `TESTADO` | Extensões instaladas, `.vscode/settings.json`, `.luaurc` e `luau-lsp 1.70.1` validados. |
| `INF-002` | Ferramentas Roblox | `TESTADO` | Rokit `1.2.0`, Rojo `7.7.1`, Wally `0.3.2`, StyLua `2.6.0`, Selene `0.33.0`, Lune `0.11.2` instalados e validados. |
| `INF-003` | Estrutura inicial | `TESTADO` | Infraestrutura provisória de bootstrap criada e validada com `rojo build`; migração para estrutura definitiva do TDD planejada para Fase 1+. |
| `INF-004` | Git | `EM DESENVOLVIMENTO` | Inicializado na branch `main` com `.gitignore` validado e identidade configurada pelo usuário; **commit inicial e branch `develop` aguardam autorização**. |
| `INF-005` | GitHub | `NÃO INICIADO` | `gh` CLI ausente; criação de repositório privado, proteção de branch e `push` **aguardam autorização explícita**. |
| `INF-006` | Pipeline de validação | `TESTADO` *(local)* / `IMPLEMENTADO` *(CI)* | Validações locais `100%` aprovadas; workflows `validate.yml` e `build.yml` válidos em YAML, aguardando execução remota no GitHub Actions após push autorizado. |
| `INF-007` | Regras para agentes | `TESTADO` | `AGENTS.md`, `GEMINI.md`, `docs/decisions/README.md` e relatórios de compatibilidade/harmonização criados e padronizados. |

*(Nenhuma fase de gameplay — Fases 1 a 16 — foi iniciada ou concluída.)*

---

## 3. Fases Pendentes

| Fase | Nome | Status Oficial | Dependências Principais |
| --- | --- | --- | --- |
| **1** | Fundação arquitetural (`ARC-001`–`ARC-007`) | `NÃO INICIADO` | Aprovação da Fase 0 e autorização explícita do usuário |
| **2** | Dados e persistência (`DAT-001`–`DAT-007`) | `NÃO INICIADO` | Fase 1 + `docs/DATA_MODEL.md` + avaliação de `ProfileStore` |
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
| [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) | `v1.7` — Harmonizado + ADRs 0002–0007 | Nível 3 — Arquitetura técnica geral |
| [`docs/decisions/README.md`](./decisions/README.md) | Ativo — Índice único (ADRs `0001`–`0007`) | Nível 4 — ADRs aprovados (substituem o TDD apenas no escopo documentado) |
| [`docs/prototypes/PROTO-001-hybrid-world-simulation.md`](./prototypes/PROTO-001-hybrid-world-simulation.md) | Especificado — Aguardando execução | Especificação do protótipo da simulação híbrida (`DEC-001`) |
| [`AGENTS.md`](../AGENTS.md) e [`GEMINI.md`](../GEMINI.md) | Harmonizados | Governança permanente e fluxo padronizado (5 macrofases / 15 passos) |
| [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md) | Harmonizado | Estrutura provisória da Fase 0 e plano de migração para Fase 1+ |
| [`docs/DEVELOPMENT_RULES.md`](./DEVELOPMENT_RULES.md) | Ativo | Branches, commits, padrões Luau e portões de qualidade |
| [`docs/DEPENDENCIES.md`](./DEPENDENCIES.md) | Ativo | Toolchain Rokit e política Wally (sem Knit) |
| [`docs/TEST_STRATEGY.md`](./TEST_STRATEGY.md) | Ativo | Separação Lune vs. Roblox Studio |
| [`docs/ASSET_PIPELINE.md`](./ASSET_PIPELINE.md) | Ativo | Fluxo, formatos, licenças e diagnóstico de ferramentas de assets |
| [`docs/SECURITY.md`](./SECURITY.md) | Ativo | Segredos, GitHub Secrets, Open Cloud futura e ações bloqueadas |
| [`docs/ENVIRONMENT_SETUP_REPORT.md`](./ENVIRONMENT_SETUP_REPORT.md) | Concluído | Relatório auditável da Fase 0 |
| [`docs/DOCUMENTATION_COMPATIBILITY_REPORT.md`](./DOCUMENTATION_COMPATIBILITY_REPORT.md) | Atualizado | Diagnóstico de compatibilidade e contradições |
| [`docs/DOCUMENTATION_HARMONIZATION_REPORT.md`](./DOCUMENTATION_HARMONIZATION_REPORT.md) | Concluído | Registro final da harmonização documental |

---

## 5. Decisões Aprovadas

1. **[ADR 0001](./decisions/0001-toolchain-rokit-e-fundacao-fase-0.md):** adoção do Rokit `1.2.0` com toolchain fixada (`rojo@7.7.1`, `wally@0.3.2`, `stylua@2.6.0`, `selene@0.33.0`, `lune@0.11.2`) e proibição de Knit como framework central.
2. **[ADR 0002 — `DEC-001`](./decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md) (Rev. 1.1):** aprovação formal pelo usuário de que o mundo continua evoluindo sem jogadores conectados (economia, eventos regionais, organizações e evolução macro de NPCs), com diretriz arquitetural recomendada de simulação híbrida em 3 níveis **sujeita à validação empírica via [`PROTO-001`](./prototypes/PROTO-001-hybrid-world-simulation.md)**.
3. **[ADR 0003 — `DEC-002`](./decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md):** aprovação formal pelo usuário do **modelo misto de colapso e recuperação regional** (coexistência de regiões recuperáveis e regiões/cidades centrais elegíveis para destruição ou transformação histórica permanente por eventos narrativos importantes, com continuidade garantida das jornadas individuais e sem alterar `DEC-001`; implicações técnicas, seleção de localidades e protótipos permanecem pendentes).
4. **[ADR 0004 — `DEC-003`](./decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md):** aprovação formal pelo usuário de **propriedades, negócios e renda passiva com operação autônoma e manutenção periódica** (geração de renda inclusive offline sem obrigação de login diário nem perda integral automática do patrimônio, integrada à economia dinâmica e à `DEC-002`; 13 pendências operacionais, detalhes de trocas/leilões/contratos e hipóteses de protótipo permanecem abertos).
5. **[ADR 0005 — `DEC-004`](./decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) (Rev. 1.1):** aprovação formal pelo usuário de **facções globais permanentes (liderança máxima NPC), organizações criadas por jogadores (afiliadas e independentes), autoridade coletiva delimitada, consequências proporcionais de mudança de facção, conflitos (inclusive intra-facção), patrimônio coletivo separado do particular (`DEC-003`) e ciclos de vida de organizações e facções globais (`DEC-001`/`DEC-002`)**; 10 pendências operacionais e hipóteses de protótipo permanecem abertos.
6. **[ADR 0006 — `DEC-005`](./decisions/0006-dec-005-grupos-e-parties-temporarias.md) (Rev. 1.1):** aprovação formal pelo usuário de **grupos e parties temporárias** (limite padrão de 6 jogadores, expansível em atividades especiais, NPCs companheiros fora da cota, formação exclusivamente manual por convite ou solicitação sem sistema de matchmaking automático, 1 party por jogador, liderança com sucessão e cargos auxiliares, votação de expulsão por maioria simples sem o alvo, tolerância para desconexão involuntária, confirmação individual para dungeons, distribuição/sorteio de recompensas e inventário coletivo opcional com salvaguardas estritas de bens individuais, sem sistema próprio de histórico de atividades da party, funções de combate opcionais e fundação formal não automática de organização); 12 parâmetros operacionais permanecem pendentes.
7. **[ADR 0007 — `DEC-006`](./decisions/0007-dec-006-sistema-de-progressao-dos-personagens.md):** aprovação formal pelo usuário do **sistema de progressão dos personagens** (progressão híbrida multidimensional com nível geral coexistindo com atributos/árvores, habilidades/domínio, personalidade e potencial individual; ritmo lento sem limite numérico tradicional mas com limites práticos e raciais; liberdade sem classes permanentes, redistribuição controlada, desenvolvimento passivo consolidável, perdas excepcionais justificadas, recompensas multiplayer por contribuição, evolução independente de NPCs companheiros e as 8 diretrizes fundamentais obrigatórias); 11 parâmetros operacionais permanecem pendentes *(decisão documental aprovada — sistema ainda não implementado)*.
8. **Diretrizes de harmonização documental aprovadas pelo usuário (2026-12-08):**
   - `CONT-001`: hierarquia oficial `GDD → Roadmap → TDD → ADRs aprovados (substituindo o TDD somente no escopo documentado) → Código → Relatórios`, com ciclo de vida formal de ADRs.
   - `CONT-002`: isolamento estrito de slots no `PlayerProfile` (`Account` separado de `Slots[SlotId]`) com regras de leitura, gravação, carregamento, salvamento e concorrência.
   - `CONT-003`: estrutura do TDD §4 adotada como arquitetura definitiva para a Fase 1+, com estrutura atual da Fase 0 classificada como bootstrap provisório e plano de migração explícito.
   - `CONT-004`: reclassificação de `DEC-001`, `DEC-002` e `DEC-006` no TDD como alternativas recomendadas / pendentes até aprovação explícita.
   - `DIV-001` a `DIV-006`: matriz macroetapas GDD × fases Roadmap, revisão de dependências do Vertical Slice, índice único `docs/decisions/README.md`, detalhamento técnico de monetização (§18), cobertura de organizações/ciclo ambiental/morte contextual, consistência de `Services/Persistence/` e fluxo de entrega unificado (5 macrofases / 15 passos).

*(Nenhum ADR adicional foi criado ou aprovado automaticamente.)*

---

## 6. Decisões Pendentes

### 6.1. Decisões de Produto e Design (`GDD §21` e `Roadmap §22` — 14 Pendentes)

- **Prioridade alta (3 pendentes; `DEC-001`–`DEC-006` aprovadas via ADRs `0002`–`0007`):** `DEC-007` (consequências exatas da morte — Fases 8/9), `DEC-008` (catálogo inicial e raridades — Fase 3), `DEC-009` (escala do universo no lançamento — Fases 6/12).
- **Prioridade intermediária (11 pendentes):** `DEC-010` (biologia/envelhecimento das raças — Fase 3), `DEC-011` (parâmetros operacionais e políticos de organizações de jogadores — Fase 10), `DEC-012` (romance/família/relações avançadas — Fases 5/10), `DEC-013` (morte permanente/afastamento de companheiros — Fases 5/10), `DEC-014` (construção e propriedades de jogadores — Fases 10/11), `DEC-015` (frequência/duração de eventos globais e ciclo ambiental — Fases 6/16), `DEC-016` (quantidade de finais — Fase 7), `DEC-017` (pós-campanha — Fases 7/16), `DEC-018` (regras de PvP/guerras — Fases 8/10), `DEC-019` (comunicação/ferramentas sociais — Fase 10), `DEC-020` (idiomas/localização — Fases 14/15).
- **Pendências operacionais abertas derivadas de `DEC-003` (`ADR 0004` §5.4):** quantidade máxima de propriedades, limites por slot vs. conta, preços, fórmulas de lucro, frequência/penalidades de manutenção, venda/transferência, negócios compartilhados, contratação de NPCs, categorias definitivas, regras de falência, proteção/compensação após `DEC-002`, monetização associada e detalhamento de trocas diretas/leilões/contratos de transporte.
- **Pendências operacionais abertas derivadas de `DEC-004` (`ADR 0005` §5.4):** mudança de afiliação de organizações, custos/requisitos/limites de criação, estrutura definitiva de cargos, critérios de promoção/destituição, regras detalhadas de guerra/conquista territorial, proteção/ocupação/recuperação de propriedades, consequências específicas de deserção/traição, regras de dissolução/fusão/sucessão, relação entre organizações independentes e facções globais, e limites de autoridade de jogadores em cargos estratégicos.
- **Pendências operacionais abertas derivadas de `DEC-005` (`ADR 0006` §8):** fórmulas de distribuição de recompensas, elegibilidade para sorteios, definição de maioria simples (quórum/desempate/prazo), duração da tolerância de reconexão, distância de alertas de separação, critérios de sucessão de liderança, regras detalhadas de remoção em atividades, permissões específicas de inventário coletivo, regras de fundação de organizações, fórmulas de sinergia/bônus de combate, limites específicos por atividade especial e duração/gravidade de abandono.
- **Pendências operacionais abertas derivadas de `DEC-006` (`ADR 0007` §10):** fórmulas de experiência e evolução, quantidade/definição definitiva dos atributos, escalas/valores/limites numéricos, pontos distribuíveis por nível, estrutura definitiva das árvores de especialização, nomes/quantidade dos estágios de domínio, custos/recursos de redistribuição, probabilidades de acontecimentos extraordinários, fórmulas de recompensa multiplayer, frequência/intensidade das perdas de progressão e fórmulas de evolução dos NPCs companheiros.

### 6.2. Decisões Técnicas Dependentes de Protótipo / Avaliação (`TDD §23` + `Roadmap §6`)

- Framework comportamental de NPCs (ex.: Utility AI); parâmetros técnicos e validação em escala da simulação híbrida em 3 níveis e simulação econômica offline (`DEC-001` aprovada via ADR 0002, implementação sujeita a [`PROTO-001`](./prototypes/PROTO-001-hybrid-world-simulation.md)); estratégia técnica de variantes geográficas, redirecionamento de NPCs/missões/rotas e eventos globais transformadores para localidades permanentemente colapsáveis (`DEC-002` aprovada via ADR 0003); modelo de apuração *lazy* limitada de renda passiva/problemas operacionais offline, representação espacial multiplayer de propriedades e equilíbrio anti-inflacionário (`DEC-003` aprovada via ADR 0004); consistência distribuída de patrimônio coletivo, controle territorial, sedes defensivas e resolução multi-servidor de guerras/cisões (`DEC-004` aprovada via ADR 0005); consistência concorrente de inventário coletivo, sorteio de saque, tolerância de reconexão e limites por atividade especial de parties (`DEC-005` aprovada via ADR 0006 com limite padrão de 6 jogadores); parâmetros numéricos, curvas de experiência, escalas de limites práticos/raciais, árvores definitivas de atributos, estágios de domínio, custos de redistribuição e cadência de evolução independente de companheiros (`DEC-006` aprovada via ADR 0007; 11 parâmetros operacionais pendentes); modelo definitivo de memória de NPCs; dimensões com geometria não euclidiana simulada; estratégia de instanciamento de dungeons; distribuição e deduplicação de eventos globais; armazenamento/particionamento do histórico narrativo; limites de NPCs ativos/benchmarks; estratégia de replicação de estados complexos; avaliação de `ProfileStore` para perfis individuais (Fase 2).

---

## 7. Bloqueios Atuais

1. **Autorização explícita do usuário** para encerrar formalmente a Fase 0 e autorizar o início da **Fase 1** (ou da Entrega 3 — `docs/DATA_MODEL.md`).
2. **Versionamento inicial (Git/GitHub):** realização do primeiro commit em `main`, criação da branch `develop` e eventual configuração autorizada do repositório privado no GitHub para executar os workflows de CI (`validate.yml` e `build.yml`) em ambiente remoto.
3. **Validação interativa opcional no Roblox Studio:** teste ao vivo da conexão `rojo serve default.project.json` com uma sessão vazia do Roblox Studio (sem publicar).
4. **Decisões `DEC-007`–`DEC-020` e protótipos TDD §23 (`PROTO-001` etc.):** não bloqueiam a Fase 1, mas bloqueiam a implementação definitiva das fases específicas listadas na Seção 3.

---

## 8. Próximo Passo Autorizado

- **Aguardando autorização explícita do usuário.**
- **Próximos passos recomendados (na ordem do Roadmap §28):**
  1. Revisar [`docs/DOCUMENTATION_HARMONIZATION_REPORT.md`](./DOCUMENTATION_HARMONIZATION_REPORT.md) e aprovar a harmonização documental.
  2. Autorizar o commit inicial da Fase 0 em `main`, criação da branch `develop` e (se desejado) conexão ao repositório privado no GitHub.
  3. Autorizar a **Entrega 3 (`docs/DATA_MODEL.md`)** e/ou o início da **Fase 1 — Fundação Arquitetural (`ARC-001`–`ARC-007`)**, incluindo a migração física controlada da estrutura de bootstrap para a estrutura do TDD §4.
