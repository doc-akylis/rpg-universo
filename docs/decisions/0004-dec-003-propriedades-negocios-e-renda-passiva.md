# 0004 — DEC-003: Propriedades, Negócios e Renda Passiva dos Jogadores

- **Status:** Aceita *(decisão de produto aprovada pelo usuário para propriedades, negócios, renda passiva e operação autônoma com manutenção periódica; implicações técnicas, hipóteses de protótipo e parâmetros econômicos/operacionais permanecem pendentes)*
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Data:** 2026-12-08
- **Documentos Afetados:** `docs/GDD.md` (§10.5, §10.8, §21), `docs/DEVELOPMENT_ROADMAP.md` (§22 e Fases 2, 5, 6, 7, 10, 11, 12, 14, 15), `docs/TECHNICAL_DESIGN.md` (§15.6, §23), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md` *(referência cruzada)*, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md` *(referência cruzada)*, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md`
- **Escopo de Substituição do TDD (se aplicável):** Complementa `docs/TECHNICAL_DESIGN.md` (§15.6 e §23) incorporando os requisitos de produto aprovados da `DEC-003`, suas implicações arquiteturais e pendências técnicas. Preserva integralmente `DEC-001` (`ADR 0002`) e `DEC-002` (`ADR 0003`), sem transformar recomendações ou pendências em regras técnicas fechadas.

---

## 1. Contexto

O projeto é um RPG multiplayer de mundo aberto no Roblox cuja economia dinâmica permite aos jogadores atuar como agentes econômicos além do combate (`docs/GDD.md` §10.5). Duas decisões fundacionais de mundo já foram aprovadas e formalizadas:

- **`DEC-001` ([`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md), Rev. 1.1.1):** o mundo continua evoluindo mesmo quando nenhum jogador está conectado.
- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** modelo misto de colapso e recuperação regional, permitindo tanto recuperação quanto transformações históricas permanentes.

Em `2026-12-08`, o usuário aprovou explicitamente a direção de produto da **`DEC-003`**: os jogadores poderão comprar propriedades e possuir negócios que geram renda passiva, operando de forma autônoma (inclusive offline) com atividades e missões periódicas de manutenção.

> **Diretriz estrita de propriedade intelectual:** a referência ao ciclo de propriedades e negócios do GTA Online é puramente conceitual quanto ao ritmo de posse, geração passiva e manutenção contextualizada. É expressamente proibido copiar sistemas específicos, nomes, conteúdos, estruturas ou propriedade intelectual de terceiros (`docs/GDD.md` §3.6).

---

## 2. Problema

Como estruturar a posse de propriedades, a administração de negócios e a geração de renda passiva de forma que:

1. Valorize o investimento patrimonial e ofereça progressão econômica acessível sem transformar o RPG em um simulador empresarial complexo.
2. Permita operação contínua offline (coerente com `DEC-001`) sem exigir login diário nem destruir o patrimônio em ausências prolongadas.
3. Integre os negócios à economia regional dinâmica e às transformações permanentes do mundo (`DEC-002`).
4. Respeite a segurança econômica autoritativa no servidor, o controle de inflação e os limites técnicos de execução e persistência da plataforma Roblox.

---

## 3. Alternativas

### Alternativa A — Economia sem propriedades nem renda passiva
- *Descrição:* participação econômica dos jogadores limitada a coleta, fabricação e trocas manuais ativas.
- *Prós:* menor superfície de persistência e menor pressão sobre emissão monetária.
- *Contras:* **rejeitada** por restringir a fantasia de investimento, patrimônio e influência duradoura no mundo vivo.

### Alternativa B — Simulador empresarial complexo com microgestão contínua ou cobrança diária
- *Descrição:* gestão granular de folhas salariais, contabilidade complexa, login diário obrigatório e perda rápida do negócio por inatividade.
- *Prós:* profundidade de simulação gerencial.
- *Contras:* **rejeitada** pelo usuário por descaracterizar o foco do RPG, criar burocracia excessiva e punir injustamente jogadores que fiquem ausentes.

### Alternativa C — Propriedades e negócios acessíveis com operação autônoma, renda passiva offline e manutenção periódica contextualizada *(Aprovada pelo usuário em `DEC-003`)*
- *Descrição:* jogadores adquirem propriedades e negócios simples de gerenciar que continuam produzindo renda mesmo offline; problemas operacionais podem se acumular reduzindo a produtividade e são resolvidos por meio de missões e atividades periódicas variadas, sem login diário obrigatório nem perda integral automática do patrimônio.
- *Prós:* alinha-se ao pilar de Mundo Vivo (`DEC-001`), incentiva participação ativa sem burocracia, integra-se à narrativa/economia regional e respeita o tempo do jogador.
- *Contras:* exige controle rigoroso anti-inflação e anti-duplicação no servidor, cálculo *catch-up* limitado para períodos offline e alinhamento cuidadoso com destruições regionais (`DEC-002`).

---

## 4. Decisão — Requisitos de Produto Aprovados (`DEC-003`)

### 4.1. Propriedades e negócios
- Jogadores podem comprar e possuir propriedades e administrar negócios próprios.
- Negócios podem pertencer a categorias distintas compatíveis com o universo (exemplos conceituais: lojas, estalagens, oficinas, propriedades rurais, transportadoras — **exemplos ilustrativos, não uma lista definitiva de conteúdo**).
- O sistema deve ser acessível e relativamente simples, **não** devendo se transformar em um simulador empresarial complexo.

### 4.2. Renda passiva
- Propriedades e negócios podem gerar renda ao longo do tempo, inclusive enquanto o proprietário estiver offline.
- A produção respeita o estado operacional do negócio.
- Problemas operacionais podem reduzir a produtividade.
- O jogador deve dispor de atividades e missões de manutenção para preservar ou recuperar a produtividade.

### 4.3. Manutenção e missões
- Atividades de manutenção podem envolver, conceitualmente: reposição de mercadorias e recursos, resolução de problemas com fornecedores, proteção de entregas e rotas comerciais, reparos e recuperação de infraestrutura, atendimento a encomendas especiais e resolução de problemas operacionais *(exemplos conceituais, não o conjunto definitivo de missões)*.
- As missões devem possuir variedade e contexto narrativo, evitando tarefas excessivamente repetitivas.

### 4.4. Operação autônoma offline
- Negócios continuam funcionando e gerando renda enquanto o proprietário está offline.
- Problemas operacionais podem se acumular e reduzir a produtividade.
- A manutenção permite recuperar a operação.
- **Ausências prolongadas não devem provocar perda automática e integral do patrimônio.**
- **Não deve existir obrigação de login diário.**
- O cálculo de rendimentos e problemas acumulados deve respeitar limites técnicos de execução e persistência.

### 4.5. Integração com a economia mundial e `DEC-002`
- Negócios conectam-se diretamente à economia dinâmica do mundo: oferta e demanda regional, disponibilidade de recursos, rotas comerciais, bloqueios e crises, destruição ou recuperação de cidades (`DEC-002`), segurança regional, atuação de NPCs e organizações, e variação econômica em períodos sem jogadores (`DEC-001`).
- A destruição permanente de uma cidade ou região (`DEC-002`) pode afetar negócios nela localizados, respeitando a continuidade das jornadas dos jogadores. Regras específicas de proteção, realocação, compensação ou perda permanecem **pendentes**.

### 4.6. Princípios de design obrigatórios
- Valorizar o investimento e o patrimônio do jogador.
- Oferecer renda passiva sem eliminar a necessidade de participação ativa.
- Permitir progressão econômica gradual.
- Evitar tarefas diárias obrigatórias e administração manual excessiva.
- Evitar que a ausência do jogador destrua seu patrimônio.
- Oferecer atividades de manutenção interessantes e contextualizadas.
- Integrar-se ao universo narrativo e à economia compartilhada.

---

## 5. Separação Rigorosa de Escopo

### 5.1. Requisitos de produto aprovados
Todos os requisitos e princípios listados na Seção 4 (`4.1` a `4.6`).

### 5.2. Implicações arquiteturais *(orientações técnicas ainda não convertidas em contratos fechados)*
- **Autoridade exclusiva no servidor (`Economy Service` + `Persistence Service`):** compra de propriedades, apuração de rendimentos acumulados, resgate de saldo, aplicação de problemas operacionais e conclusão de missões de manutenção são validados exclusivamente no servidor, com transações idempotentes (`TransactionId`) e proteção contra duplicação (`TDD §15.2`, `§15.5`, `§19.1`).
- **Apuração *lazy* e limitada para operação offline (alinhada a `ADR 0002`):** negócios de jogadores offline **não** mantêm servidores ou loops contínuos em execução. A apuração de renda acumulada e de problemas operacionais ocorre sob demanda (na conexão, consulta ou resgate) a partir do último checkpoint persistido (`LastSettledAt`) cruzado com os resumos de épocas regionais (`World Service` / `Economy Service`), com limites rígidos de horizonte, CPU e armazenamento.
- **Fronteira de persistência (`CONT-002`):** os dados de propriedade, estado operacional e rendimentos pendentes respeitarão o isolamento de perfis/slots definido no `TDD §16.1–16.2`, aguardando a decisão pendente sobre se o limite/posse será por personagem/slot ou por conta.
- **Integração entre serviços por contratos (sem serviços redundantes prematuros):**
  - `Economy Service`: transações, renda passiva, emissão/controle inflacionário e condições de mercado regional.
  - `World Service`: estado da região, segurança, crises recuperáveis e destruições permanentes (`DEC-002`).
  - `Quest Service`: geração e resolução de missões de manutenção contextualizadas.
  - `NPC Service`: fornecedores, clientes, rotas e eventuais interações de manutenção.
  - `Social Service`: sincronização/permissões multiplayer caso negócios compartilhados sejam aprovados futuramente.
- **Segurança e equilíbrio econômico:** todo rendimento passivo resgatado passa pelos controles de emissão monetária, auditoria de transações e detecção de anomalias (`TDD §15.5`, `§19.3`).

### 5.3. Hipóteses técnicas que exigem protótipo
- Modelo de apuração *lazy* e limitada (*bounded catch-up*) de rendimentos e problemas operacionais cruzando histórico econômico regional (`DEC-001` / `PROTO-001`) sem crescimento ilimitado de payload ou CPU após longas ausências.
- Estratégia de representação física/espacial multiplayer para propriedades de múltiplos jogadores em um mesmo servidor (ex.: lotes no mundo aberto vs. interiores instanciados compatíveis com `StreamingEnabled`).
- Calibração macroeconômica entre emissão de renda passiva offline e sumidouros de moeda para conter inflação sem punir jogadores ausentes (simulação econômica nas Fases 11 e 15).
- Protocolo idempotente de resgate de renda e atualização de estado operacional resistente a reconexões concorrentes e gravações com resultado desconhecido (*indeterminate writes*).

### 5.4. Pendências preservadas *(NÃO decididas automaticamente na `DEC-003`)*
Os 13 pontos abaixo permanecem explicitamente **pendentes de aprovação futura** e não podem ser assumidos ou fixados em código:

1. Quantidade máxima de propriedades.
2. Limites por personagem/slot ou por conta.
3. Preços de aquisição.
4. Rendimentos e fórmulas de lucro.
5. Frequência de manutenção.
6. Penalidades por problemas operacionais (e piso de produtividade).
7. Possibilidade de venda ou transferência de propriedades.
8. Possibilidade de negócios compartilhados (party, guilda ou sócios).
9. Contratação de NPCs (funcionários, gerentes, escoltas).
10. Categorias definitivas de negócios.
11. Regras de falência.
12. Proteção, realocação ou compensação após destruição permanente de cidades (`DEC-002`).
13. Monetização relacionada a propriedades *(respeitando integralmente o princípio anti-pay-to-win do GDD §14.1)*.

*(Nota de rastreabilidade adicional: regras detalhadas de **trocas diretas entre jogadores, leilões e contratos de transporte** — citadas em `GDD §21.3` — continuam sujeitas à especificação detalhada em `ECONOMY_DESIGN.md` antes da Fase 11; construção física/edição de propriedades por jogadores segue pendente em **`DEC-014`**; `DEC-004` foi formalizada em [`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) e `DEC-005` em [`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md); todas as decisões **`DEC-006` a `DEC-020`** permanecem integralmente pendentes.)*

---

## 6. Justificativa

Formalizar propriedades e negócios com operação autônoma e manutenção periódica equilibra progressão patrimonial de longo prazo, engajamento narrativo e respeito ao tempo do jogador, aproveitando diretamente a evolução offline (`DEC-001`) e o peso histórico das transformações regionais (`DEC-002`) sem introduzir microgestão punitiva ou dependência de login diário.

---

## 7. Consequências

### Positivas
- Cria um eixo de progressão econômico-patrimonial acessível para jogadores focados em comércio, exploração ou narrativa, além de combate.
- Gera gancho orgânico para missões variadas e conectadas à situação real das regiões e rotas comerciais.
- Evita abandono por fadiga de tarefas diárias obrigatórias ou perda injusta após ausências.

### Trade-offs e Riscos
- **Risco inflacionário:** renda passiva acumulada por muitos jogadores offline pode inflar a oferta monetária se não for calibrada com custos operacionais, limites de acúmulo e sumidouros econômicos (Fase 11/15).
- **Risco de exploração / duplicação:** resgate de rendimentos e compra de propriedades são alvos prioritários de exploits, exigindo idempotência rigorosa e auditoria server-side (Fases 2, 11 e 14).
- **Complexidade espacial multiplayer:** necessidade de estratégia limpa para coexistência de propriedades de diferentes jogadores em servidores compartilhados (Fases 10 e 12).
- **Acoplamento com `DEC-002`:** negócios situados em cidades permanentemente colapsáveis demandam definição clara futura sobre proteção/realocação/compensação antes da implementação definitiva.

---

## 8. Impacto no Roadmap e Dependências com Decisões Pendentes

| Fase do Roadmap | Tarefas / Áreas Afetadas | Impacto da `DEC-003` |
| --- | --- | --- |
| **Fase 2 — Dados e Persistência** | `DAT-001`, `DAT-003`, `DAT-004`, `DAT-005`, `DAT-007` | Persistência versionada de propriedades, negócios, estado operacional, `LastSettledAt` e histórico auditável de rendimentos/transações (respeitando isolamento de slots e aguardando definição de limite por slot vs. conta). |
| **Fase 5 — Motor de NPCs** | `NPC-001`, `NPC-004`, `NPC-006`, `NPC-007`, `NPC-009` | NPCs fornecedores, clientes, prestadores e reações reputacionais; contratação de NPCs funcionários permanece pendente. |
| **Fase 6 — Motor do Mundo** | `WOR-004`, `WOR-006`, `WOR-007`, `WOR-008` | Integração do estado regional (crises, segurança, recuperação e destruição `DEC-002`) e evolução offline (`DEC-001`) como insumos para produtividade e eventos operacionais dos negócios. |
| **Fase 7 — Missões e Narrativa** | `QST-001`, `QST-002`, `QST-003`, `QST-004`, `QST-005` | Missões periódicas de manutenção variadas e contextualizadas com soluções alternativas e impacto narrativo/reputacional. |
| **Fase 10 — Multiplayer e Social** | `MUL-004`, `MUL-006` | Sincronização de posse/visualização de propriedades entre jogadores no mesmo servidor; separação entre patrimônio coletivo e particular integrada à `DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)) e proteção de bens individuais em parties integrada à `DEC-005` ([`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md)); eventual compartilhamento de negócios depende de definição futura e de `DEC-011`. |
| **Fase 11 — Economia Global *(FASE PRINCIPAL)*** | `ECO-001`, `ECO-003`, `ECO-004`, `ECO-005`, `ECO-006`, `ECO-007`, `ECO-008`, `ECO-009`, `ECO-010`, `ECO-011` | Núcleo de propriedades/negócios, geração e resgate autoritativo de renda passiva, integração com oferta/demanda, rotas, eventos econômicos, reputação comercial e controle de inflação/duplicação. |
| **Fase 12 — Produção de Conteúdo e Assets** | `ART-004`, `ART-008`, `ART-009` | Planejamento de estabelecimentos, mapas, interiores/variantes e interfaces simples de gestão de negócios. |
| **Fases 14 e 15 — Qualidade, Segurança e Testes** | `UX-001`, `PERF-001`, `PERF-002`, `SEC-001`, `SEC-003`, `REL-002`, `REL-003`, `REL-005` | Prevenção de exploits/duplicação de renda, testes de carga econômica/inflação sob longas ausências, auditoria de transações e acessibilidade de gestão em PC/mobile/gamepad. |

### Dependências explícitas com outras decisões ainda pendentes (`DEC-007`–`DEC-020`)
- **`DEC-011`** (parâmetros operacionais de organizações de jogadores, complementando `DEC-004` / [`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) e `DEC-005` / [`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md)): influencia se haverá negócios compartilhados por grupos/guildas.
- **`DEC-007` e `DEC-013`** (morte de personagens e companheiros): influenciam impactos indiretos em missões perigosas de manutenção/escolta.
- **`DEC-009`** (escala do universo no lançamento): influencia a distribuição geográfica e disponibilidade inicial de propriedades/estabelecimentos.
- **`DEC-014`** (construção e propriedades de jogadores): permanece pendente para definir se jogadores poderão construir/customizar fisicamente propriedades além de adquirir estabelecimentos previstos.
- **`DEC-015`** (frequência e duração de eventos globais): influencia a incidência de crises regionais sobre a produtividade dos negócios.
- **`DEC-018`** (regras de PvP e guerras): influencia se conflitos entre jogadores podem atingir entregas, rotas ou estabelecimentos.
