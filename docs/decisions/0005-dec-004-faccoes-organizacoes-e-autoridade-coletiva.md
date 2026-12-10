# 0005 — DEC-004: Facções, Organizações e Autoridade Coletiva

- **Status:** Aceita *(decisão de produto aprovada pelo usuário; implicações arquiteturais, hipóteses de protótipo e 10 pendências operacionais listadas na Seção 5.4 permanecem abertas)*
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Data:** 2026-12-09 *(Revisão 1.1 em 2026-12-09)*
- **Documentos Afetados:** `docs/GDD.md` (§9, §21), `docs/DEVELOPMENT_ROADMAP.md` (§3.1, §22 e Fases 2, 5, 6, 7, 8, 10, 11, 12, 14, 15, 16), `docs/TECHNICAL_DESIGN.md` (§6.4, §10.6, §14.4–§14.5, §15.6, §23), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md` *(referência cruzada)*, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md` *(referência cruzada)*, `docs/decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md` *(referência cruzada)*, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md`
- **Escopo de Substituição do TDD (se aplicável):** Complementa `docs/TECHNICAL_DESIGN.md` (§6.4, §10.6, §14.5 e §23) incorporando os requisitos aprovados da `DEC-004` e suas implicações arquiteturais. Preserva integralmente `DEC-001` (`ADR 0002`), `DEC-002` (`ADR 0003`) e `DEC-003` (`ADR 0004`), sem converter hipóteses técnicas ou exemplos em mecânicas definitivas.

---

## 1. Contexto

O universo do RPG multiplayer foi concebido com organizações e facções atuando como forças políticas, econômicas, militares, religiosas e culturais vivas (`docs/GDD.md` §9). Três decisões fundacionais já foram aprovadas e formalizadas:

- **`DEC-001` ([`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md), Rev. 1.1.2):** o mundo continua evoluindo mesmo sem jogadores conectados.
- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** modelo misto de colapso e recuperação regional, permitindo tanto recuperação quanto transformações históricas permanentes.
- **`DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md)):** propriedades, negócios e renda passiva dos jogadores com operação autônoma e manutenção periódica.

Em `2026-12-09`, o usuário aprovou explicitamente a decisão de produto **`DEC-004` — Facções, Organizações e Autoridade Coletiva**, definindo como facções globais permanentes, organizações criadas por jogadores, filiação individual, liderança, conflitos, patrimônio coletivo/territorial e ciclos de vida coexistem no universo.

---

## 2. Problema

Definir o modelo político-organizacional do universo multiplayer de modo a conciliar:

1. **Autonomia institucional do mundo vivo (`DEC-001`):** facções globais precisam existir, decidir e agir mesmo quando não há jogadores online.
2. **Agência coletiva significativa dos jogadores:** jogadores precisam poder criar organizações permanentes (afiliadas ou independentes), conquistar cargos estratégicos, disputar territórios/recursos e moldar a política do mundo.
3. **Proteção da autonomia individual e do patrimônio particular (`DEC-003`):** a autoridade administrativa de uma organização não pode permitir controle arbitrário sobre personagens, decisões individuais, inventários ou bens particulares dos membros.
4. **Resiliência institucional e peso histórico (`DEC-002`):** organizações e facções devem atravessar ascensão, crises, recuperação, divisões e eventuais transformações históricas sem dissoluções automáticas arbitrárias por perdas isoladas.

---

## 3. Alternativas

### Alternativa A — Somente facções globais controladas por NPCs (sem organizações de jogadores)
- *Prós:* menor complexidade social e de governança multiplayer.
- *Contras:* **rejeitada** por limitar a agência coletiva dos jogadores, guildas/clãs e disputas estratégicas organizadas.

### Alternativa B — Liderança máxima das facções globais entregue diretamente a jogadores
- *Prós:* poder político máximo para jogadores de topo.
- *Contras:* **rejeitada** pelo risco de paralisia institucional quando líderes ficam offline, captura monopolista de facções inteiras e conflito direto com a autonomia contínua da `DEC-001`.

### Alternativa C — Sistema dual: facções globais permanentes com liderança máxima de NPCs + organizações de jogadores (afiliadas ou independentes) com autoridade coletiva delimitada *(Aprovada pelo usuário em `DEC-004`)*
- *Prós:* garante continuidade institucional das facções globais mesmo sem jogadores online, oferece participação estratégica relevante aos jogadores, permite organizações afiliadas e independentes equilibradas contextualmente e separa rigorosamente patrimônio coletivo do patrimônio pessoal (`DEC-003`).
- *Contras:* exige modelagem cuidadosa de relações diplomáticas multi-nível (inclusive conflitos intra-facção), persistência compartilhada consistente e salvaguardas contra abuso administrativo.

---

## 4. Decisão — Requisitos de Produto Aprovados (`DEC-004`)

### 4.1. Facções globais permanentes
O mundo possuirá facções globais permanentes que existem independentemente dos jogadores, dotadas de:
- Lideranças e hierarquias próprias compostas por NPCs.
- Objetivos políticos, econômicos, militares e territoriais.
- Recrutamento de NPCs e jogadores.
- Disputas por influência, recursos e territórios.
- Alianças, rivalidades, conflitos e guerras.
- Capacidade de tomar decisões e agir mesmo sem jogadores online (`DEC-001`).

Facções globais não dependem exclusivamente dos jogadores para funcionar ou entrar em conflito.

### 4.2. Organizações criadas por jogadores
Jogadores poderão criar organizações permanentes (como guildas, clãs e grupos organizados) em duas modalidades:
- **Organizações afiliadas** a uma facção global.
- **Organizações independentes**, sem vínculo com facções globais.

Organizações independentes terão vantagens e desvantagens contextuais e **não** devem ser consideradas necessariamente inferiores às afiliadas.

### 4.3. Formas de participação individual
Um personagem poderá:
- Filiar-se diretamente a uma facção global, sem integrar uma organização de jogadores.
- Participar de uma organização afiliada.
- Participar de uma organização independente.

A filiação principal poderá mudar durante a jornada. A troca de facção poderá produzir consequências severas conforme posição, responsabilidades, reputação e histórico anterior. Facções poderão recrutar jogadores, disputar integrantes de outras facções e tentar recuperar antigos membros.

#### 4.3.1. Consequências proporcionais da saída, deserção ou mudança de facção

As consequências da saída, deserção ou mudança de facção são proporcionais à posição e relevância do personagem, incluindo os seguintes exemplos aprovados:

1. **Membro comum:** pode perder benefícios, confiança e reputação dentro da facção.
2. **Membro influente:** pode sofrer perseguição política, perder aliados ou ter suas ações investigadas.
3. **Comandante ou autoridade importante:** pode ser considerado traidor, provocar disputas internas ou até desencadear conflitos.
4. **Líder de uma organização afiliada:** sua saída pode afetar toda a organização e seus integrantes.

**Regras obrigatórias de interpretação:**
- Os exemplos acima representam **consequências possíveis**, não punições automáticas.
- A gravidade depende da posição, das responsabilidades, do histórico, da influência e das circunstâncias da saída.
- **Sair voluntariamente**, **ser expulso**, **desertar durante uma guerra** ou **romper politicamente** com a facção são situações distintas e devem ser tratadas de forma contextual.
- Esta diretriz **não** determina fórmulas, probabilidades, custos ou punições definitivas *(mantidos pendentes na Seção 5.4, item 7)*.
- Deve-se preservar a autonomia do jogador e evitar consequências arbitrárias ou irreversíveis sem justificativa narrativa.

### 4.4. Autoridade dos jogadores nas facções globais
Jogadores poderão conquistar cargos importantes e participar de decisões estratégicas, políticas, econômicas e militares. Entretanto, **a liderança máxima das facções globais permanecerá com NPCs**, assegurando continuidade institucional e autonomia mesmo com zero jogadores online.

### 4.5. Autonomia administrativa das organizações
Organizações criadas por jogadores poderão estabelecer hierarquias e cargos, distribuir responsabilidades, definir regras internas, criar critérios de recrutamento/promoção, organizar atividades/operações e nomear representantes para relações externas.

**Limite inviolável:** essa autoridade **não concede controle arbitrário** sobre os personagens dos integrantes, suas decisões individuais, inventários ou patrimônio particular.

### 4.6. Conflitos entre organizações
Organizações poderão declarar guerras, formar alianças, estabelecer rivalidades e disputar territórios e recursos — **inclusive entre organizações vinculadas à mesma facção global**. Tais disputas devem produzir consequências políticas e diplomáticas para as facções envolvidas.

### 4.7. Patrimônio coletivo, território e integração com `DEC-003`
Organizações poderão possuir, desenvolver, melhorar, defender, perder e conquistar sedes, instalações, propriedades, territórios sob controle/influência e estruturas defensivas/estratégicas.

**Separação obrigatória:** distinguir rigorosamente **patrimônio coletivo da organização** de **patrimônio particular dos integrantes** (propriedades, negócios e renda passiva da `DEC-003`). A perda de uma sede ou território da organização **não implica perda automática dos bens pessoais dos membros**.

### 4.8. Ciclo de vida das organizações
Organizações poderão crescer, prosperar, entrar em decadência, recuperar influência ou desaparecer. Antes da dissolução definitiva, devem existir possibilidades conceituais de **recuperação, reorganização, sucessão de liderança, fusão com outra organização e dissolução definitiva**. A perda isolada de território, liderança ou integrantes **não** deve provocar dissolução automática.

### 4.9. Ciclo de vida das facções globais
Facções globais poderão passar por transformações históricas profundas: **decadência, divisões internas, golpes e disputas pelo poder, rupturas políticas e desaparecimento em grandes acontecimentos históricos**, em total compatibilidade com `DEC-001` (evolução autônoma offline) e `DEC-002` (modelo misto de colapso e recuperação regional).

---

## 5. Integração com Decisões Anteriores e Separação Rigorosa de Escopo

### 5.1. Matriz de integração (`DEC-001` × `DEC-002` × `DEC-003` × `DEC-004`)

| Decisão Integrada | Relação com `DEC-004` |
| --- | --- |
| **`DEC-001` (`ADR 0002`)** — Evolução sem jogadores | Facções globais mantêm liderança máxima NPC para continuar tomando decisões políticas, econômicas e militares em épocas reduzidas/históricas sem depender de jogadores online; transformações históricas ou dissoluções nunca podem ser disparadas por falhas técnicas offline. |
| **`DEC-002` (`ADR 0003`)** — Colapso e recuperação regional | Destruições permanentes de cidades ou crises regionais impactam territórios, sedes, influência, alianças e sobrevivência de facções globais e organizações; golpes, cisões ou desaparecimento de facções globais integram a memória histórica compartilhada. |
| **`DEC-003` (`ADR 0004`)** — Propriedades e negócios | Separação estrita entre **patrimônio particular** (propriedades/negócios individuais de `DEC-003`) e **patrimônio coletivo** (sedes, instalações e territórios organizacionais de `DEC-004`), garantindo que perdas coletivas não confisquem automaticamente bens pessoais. |

### 5.2. Implicações arquiteturais *(orientações técnicas — não são contratos de implementação aprovados)*
- **Separação de domínios (sem abstrações prematuras):**
  - `World Service` (`World/Organizations/`): facções globais permanentes, lideranças NPC, controle territorial, diplomacia inter-facções, eventos políticos e evolução offline (`DEC-001`).
  - `Social Service`: organizações criadas por jogadores (modalidade afiliada ou independente), hierarquia interna, cargos, representantes externos, ciclo de vida organizacional (sucessão, fusão, reorganização, dissolução) e relações entre organizações.
  - `Economy Service`: isolamento estrito entre tesouraria/patrimônio coletivo da organização e saldos/propriedades pessoais (`DEC-003`), com transações autoritativas idempotentes no servidor.
  - `Persistence Service`: estado compartilhado multi-servidor de facções globais, organizações e controle territorial armazenado em chaves próprias, completamente isolado de `PlayerProfile.Slots[SlotId]` (onde fica apenas o vínculo de filiação, cargo, reputação e histórico do personagem).
  - `NPC Service`, `Quest Service` e `Event Service`: lideranças NPC e memória/reputação de deserção ou traição; missões políticas/diplomáticas/territoriais; propagação consistente de guerras, alianças, golpes e mudanças de controle territorial.

### 5.3. Hipóteses técnicas que exigem protótipo
- Consistência distribuída de patrimônio coletivo, cargos e controle territorial sob concorrência multi-servidor (sem transações ACID multi-chave em `DataStoreService`).
- Propagação e reconciliação de estados de guerra, alianças e cisões entre servidores ativos (`DataStoreService` + `MemoryStoreService` + `MessagingService`).
- Representação espacial/territorial de sedes e estruturas defensivas de organizações compatível com `StreamingEnabled` e múltiplos servidores.
- Evolução macro offline de objetivos e disputas de facções globais dentro dos limites de CPU/cotas de `PROTO-001`.

### 5.4. Pendências preservadas *(NÃO decididas automaticamente na `DEC-004`)*
Os 10 pontos abaixo permanecem explicitamente **pendentes de aprovação futura**:

1. Regras específicas para mudança de afiliação de organizações.
2. Custos, requisitos e limites de criação de organizações.
3. Quantidade e estrutura definitiva de cargos.
4. Critérios de promoção e destituição.
5. Regras detalhadas de guerra e conquista territorial.
6. Proteção, ocupação e recuperação de propriedades (coletivas e individuais).
7. Consequências específicas de deserção e traição.
8. Regras de dissolução, fusão e sucessão.
9. Relação detalhada entre organizações independentes e facções globais.
10. Limites de autoridade de jogadores em cargos estratégicos dentro de facções globais.

> **Nota de rastreabilidade (`DEC-004` / Party / `DEC-011`):** na tabela inicial do Roadmap (§22), o rótulo `DEC-004` correspondia provisoriamente ao *limite de integrantes da party* e `DEC-011` à *criação de organizações por jogadores*. Com a formalização oficial de `DEC-004` neste ADR para **Facções, Organizações e Autoridade Coletiva**: (a) o **limite padrão de integrantes da party (6 jogadores) e as regras de parties temporárias foram posteriormente formalizados em `DEC-005` ([`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md))**; e (b) **`DEC-011` permanece PENDENTE** (junto a todas `DEC-006`–`DEC-020`) cobrindo os parâmetros operacionais e políticos ainda abertos das organizações de jogadores listados acima.

---

## 6. Justificativa

O modelo dual preserva o mundo vivo autônomo mesmo sem jogadores (liderança máxima NPC nas facções globais), entrega agência coletiva real e duradoura (organizações afiliadas e independentes, guerras, alianças, sedes e territórios) e blinda a experiência individual contra abuso administrativo ou perda arbitrária de patrimônio pessoal.

---

## 7. Consequências

### Positivas
- Cria um ecossistema político vivo capaz de gerar histórias emergentes tanto em escala de facções globais quanto entre guildas/clãs de jogadores.
- Permite conflitos internos e diplomacia rica sem quebrar a continuidade institucional quando jogadores ficam offline.
- Integra-se organicamente a `DEC-001`, `DEC-002` e `DEC-003` com fronteiras claras entre patrimônio coletivo e particular.

### Trade-offs e Riscos
- **Complexidade de diplomacia e permissões:** conflitos intra-facção e cargos estratégicos exigem regras claras futuras para evitar griefing ou exploração política.
- **Persistência compartilhada sob concorrência:** tesouraria coletiva, sedes e controle territorial exigem controle otimista rigoroso e auditoria server-side.
- **Escopo de conteúdo territorial:** sedes e estruturas defensivas impactam o planejamento de mapas e ativos (Fase 12).

---

## 8. Impacto no Roadmap e Sistemas Afetados

| Fase do Roadmap | Áreas / Tarefas Afetadas | Impacto da `DEC-004` |
| --- | --- | --- |
| **Fase 2 — Dados e Persistência** | `DAT-003`, `DAT-005`, `DAT-006`, `DAT-007` | Persistência compartilhada de facções globais, organizações de jogadores, patrimônio coletivo e território, estritamente isolada dos perfis individuais (`Slots`). |
| **Fase 5 — Motor de NPCs** | `NPC-001`, `NPC-004`, `NPC-005`, `NPC-006`, `NPC-009` | Lideranças NPC de facções globais, recrutamento, memória de deserção/traição e reputação organizacional. |
| **Fase 6 — Motor do Mundo *(Co-Principal)*** | `WOR-004`, `WOR-005`, `WOR-006`, `WOR-007`, `WOR-008` | Facções globais permanentes (`World/Organizations/`), evolução autônoma offline (`DEC-001`), golpes, cisões, rupturas, controle territorial e integração com `DEC-002`. |
| **Fase 7 — Missões e Narrativa** | `QST-003`, `QST-004`, `QST-005`, `QST-006`, `QST-007` | Missões políticas/diplomáticas/faccionais, consequências de troca de facção e registro histórico na avaliação divina. |
| **Fase 8 — Combate e Progressão** | `COM-009`, `COM-010` | Enquadramento futuro de conflitos e guerras entre organizações *(regras detalhadas pendentes em `DEC-018` e `DEC-007`)*. |
| **Fase 10 — Multiplayer e Social *(Co-Principal)*** | `MUL-004`, `MUL-006`, `MUL-007`, `MUL-008` | Organizações criadas por jogadores (afiliadas e independentes), hierarquia interna, autonomia administrativa delimitada, alianças, rivalidades, guerras (inclusive intra-facção) e ciclo de vida organizacional. |
| **Fase 11 — Economia Global** | `ECO-001`, `ECO-006`, `ECO-008`, `ECO-009`, `ECO-010`, `ECO-011` | Patrimônio coletivo de organizações separado do patrimônio individual (`DEC-003`), disputas por recursos e impacto de guerras/alianças nas rotas comerciais. |
| **Fase 12 — Produção de Conteúdo e Assets** | `ART-004`, `ART-008`, `ART-009` | Identidade visual de facções, sedes, instalações estratégicas/defensivas e interfaces de gestão organizacional. |
| **Fases 14, 15 e 16** | `PERF-002`, `SEC-001`, `SEC-002`, `SEC-003`, `REL-004`, `LIVE-002`, `LIVE-003` | Segurança contra abuso de cargos/patrimônio coletivo, moderação social, testes multi-servidor e expansão de facções/arcos políticos. |

---

## 9. Histórico de Revisões

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-09 | Formalização inicial da decisão de produto `DEC-004` (Facções, Organizações e Autoridade Coletiva). |
| `1.1` | 2026-12-09 | Adicionada a subseção `4.3.1` documentando os quatro exemplos aprovados de consequências proporcionais da saída, deserção ou mudança de facção (membro comum, membro influente, comandante/autoridade importante e líder de organização afiliada) e suas cinco regras obrigatórias de interpretação contextual, sem definir fórmulas ou punições automáticas. |
