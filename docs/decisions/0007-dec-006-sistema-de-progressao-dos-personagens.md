# 0007 — DEC-006: Sistema de Progressão dos Personagens

- **Status:** Accepted *(decisão de produto aprovada integralmente pelo usuário; parâmetros operacionais não definidos listados na Seção 10 permanecem pendentes)*
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Data:** 2026-12-10
- **Documentos Afetados:** `docs/GDD.md` (§4.1–§4.3, §21.5), `docs/DEVELOPMENT_ROADMAP.md` (§12 Fase 8 `COM-007`, §9 Fase 5 `NPC-010`, §22 e Fases 2, 3, 4, 5, 7, 8, 9, 10, 14, 15), `docs/TECHNICAL_DESIGN.md` (§1, §10.1, §12.3, §23), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md` *(referência cruzada)*, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md` *(referência cruzada)*, `docs/decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md` *(referência cruzada)*, `docs/decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md` *(referência cruzada)*, `docs/decisions/0006-dec-005-grupos-e-parties-temporarias.md` *(referência cruzada)*, `docs/prototypes/PROTO-001-hybrid-world-simulation.md` *(referência cruzada)*, `README.md`
- **Escopo de Substituição do TDD (se aplicável):** Atualiza `docs/TECHNICAL_DESIGN.md` §1, §12.3 e §23 promovendo o modelo híbrido de progressão de *alternativa recomendada / decisão pendente (`DEC-006`)* para **decisão de produto aprovada**, estabelecendo requisitos arquiteturais de modularidade, separação de domínios (atributos, habilidades, personalidade, potencial e evolução independente de NPCs companheiros) e autoridade exclusiva do servidor. Não fixa fórmulas numéricas, escalas, curvas de experiência nem estruturas de dados prematuras, e não altera `DEC-001`–`DEC-005`.

---

## 1. Identificação e Status da Decisão

- **Decisão de Produto:** `DEC-006` — Sistema de Progressão dos Personagens.
- **ADR:** `0007`.
- **Status:** **Accepted** *(aprovada integralmente pelo usuário em `2026-12-10`)*.
- **Natureza:** Decisão oficial de produto e diretriz arquitetural de alto nível; **não** representa implementação de código nem aprovação de fórmulas ou parâmetros numéricos pendentes.

---

## 2. Contexto e Problema

### Contexto

O projeto é um RPG multiplayer híbrido de mundo vivo no Roblox, no qual jornadas individuais persistentes coexistem com simulação autônoma do mundo e cooperação social. Cinco decisões fundacionais já foram formalizadas:

- **`DEC-001` ([`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md)):** evolução contínua do mundo sem jogadores conectados.
- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** modelo misto de colapso e recuperação regional.
- **`DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md)):** propriedades, negócios e renda passiva com operação autônoma e manutenção periódica.
- **`DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)):** facções globais permanentes (liderança máxima NPC) e organizações permanentes criadas por jogadores.
- **`DEC-005` ([`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md)):** grupos e parties temporárias (limite padrão de 6 jogadores, formação manual sem matchmaking automático, sem histórico próprio da party, salvaguardas de bens individuais).

Na harmonização documental anterior (`CONT-004`), o modelo híbrido de progressão em `docs/GDD.md` (§4.3 e §21.5) e `docs/TECHNICAL_DESIGN.md` (§12.3) constava como recomendação provisória sujeita à aprovação formal de `DEC-006`.

### Problema

Definir o modelo oficial de progressão dos personagens e companheiros NPC de modo a equilibrar:

1. Identidade inicial, raça, personalidade e potencial individual sem prender o personagem a uma classe tradicional permanentemente rígida.
2. Jornadas prolongadas e ritmo lento de evolução, preservando valor real ao tempo de jornada sem tornar personagens antigos invencíveis.
3. Combinação coerente entre níveis/experiência, uso/treinamento de habilidades, acontecimentos raros e desenvolvimento de longo prazo (domínio, prestígio, influência e legado).
4. Evolução individual preservada em atividades multiplayer e autonomia real de progressão dos NPCs companheiros.

---

## 3. Objetivos

1. Formalizar o modelo híbrido de progressão aprovado pelo usuário em todos os seus sete eixos operacionais.
2. Registrar integralmente as **oito diretrizes fundamentais** como princípios obrigatórios para futuras decisões técnicas e de balanceamento.
3. Estabelecer as implicações arquiteturais de modularidade, separação de responsabilidades e autoridade do servidor sem antecipar fórmulas, estruturas de dados ou implementação.
4. Delimitar rigorosamente os **11 parâmetros operacionais ainda pendentes**, impedindo a invenção de valores numéricos ou regras não aprovadas.

---

## 4. Alternativas Consideradas

*(As possibilidades não aprovadas abaixo representam apenas enquadramentos conceituais analisados com base na documentação pré-existente do projeto — `docs/GDD.md` §4.3 e §21.5; `docs/TECHNICAL_DESIGN.md` §12.3 — e **não** correspondem a decisões, votações ou discussões históricas adicionais do usuário.)*

- **Possibilidade conceitual analisada (não aprovada) — Progressão centrada exclusivamente em experiência de combate e classes fixas:** incompatível com o escopo já estabelecido no GDD (§4.3), que exige caminhos de desenvolvimento fora do combate e liberdade evolutiva além do arquétipo inicial.
- **Decisão efetivamente aprovada pelo usuário (`DEC-006`) — Progressão híbrida multidimensional:** combina níveis/experiência, utilização/treinamento de habilidades e experiências significativas, com ritmo lento, limites práticos/raciais, liberdade de especialização sem classes permanentes, potencial individual e evolução independente de NPCs companheiros, regida pelas oito diretrizes fundamentais (Seção 7).

---

## 5. Decisão Aprovada (`DEC-006`)

O usuário aprovou integralmente o **Sistema de Progressão dos Personagens**, estruturado em **sete eixos obrigatórios** (Seção 6) e regido por **oito diretrizes fundamentais** (Seção 7).

---

## 6. Regras e Princípios Estabelecidos

### 6.1. Modelo geral de progressão
1. **Progressão híbrida**, combinando níveis e experiência, utilização e treinamento de habilidades, e acontecimentos e experiências significativas.
2. **Nível geral coexistindo** com a evolução individual de atributos e habilidades.
3. **Ausência de limite máximo numérico tradicional**, porém com **limites práticos de desenvolvimento**.
4. **Ritmo de progressão lento**, valorizando jornadas prolongadas.
5. **Vantagens permanentes de trajetória:** personagens antigos podem conservar vantagens permanentes de trajetória, conhecimento, experiência, domínio e conquistas; o sistema **não** deve garantir que personagens novos alcancem integralmente personagens antigos.

### 6.2. Atributos e potencial individual
1. **Evolução híbrida de atributos:** combina desenvolvimento natural e distribuição de pontos.
2. **Árvores de especialização** para atributos.
3. **Características e limites raciais:** cada raça possui características e limites próprios de desenvolvimento.
4. **Superação por esforço e condições:** personagens inicialmente inferiores podem superar outros mediante esforço e condições específicas.
5. **Potencial individual:** cada personagem possui potencial individual de crescimento.
6. **Alteração extraordinária do potencial:** acontecimentos raros podem alterar o potencial individual do personagem.

### 6.3. Habilidades e técnicas
1. **Múltiplas fontes de aquisição:** habilidades e técnicas podem ser adquiridas por treinamento, utilização, mestres, livros, descobertas e acontecimentos.
2. **Estágios definidos de domínio** para evolução das habilidades.
3. **Transformações significativas:** habilidades podem passar por transformações significativas ao longo da jornada.
4. **Habilidades exclusivas ou extremamente raras:** podem existir habilidades exclusivas ou raríssimas associadas a personagens, linhagens, acontecimentos e descobertas.
5. **Habilidades incompatíveis:** o aprendizado de habilidades incompatíveis com a natureza original do personagem é possível, mas pode gerar dificuldades e consequências.
6. **Perda, bloqueio ou alteração de habilidades:** pode ocorrer em condições específicas, como pactos, maldições e transformações físicas *(exemplos conceituais)*.

### 6.4. Personalidade e experiências
1. **Influência direta da personalidade:** a personalidade influencia diretamente compatibilidades e desenvolvimento do personagem.
2. **Desbloqueio por experiências significativas:** experiências marcantes podem desbloquear atributos, habilidades e caminhos de evolução.
3. **Desenvolvimento passivo com consolidação:** o desenvolvimento passivo decorrente da rotina é possível, mas precisa ser consolidado pelo jogador.
4. **Transformações profundas de identidade:** a identidade e a personalidade do personagem podem sofrer transformações profundas ao longo da jornada.

### 6.5. Especialização e liberdade de desenvolvimento
1. **Versatilidade vs. especialização:** o desenvolvimento em várias áreas é permitido, mas a especialização oferece vantagens significativas.
2. **Arquétipos flexíveis:** arquétipos iniciais podem evoluir ou ser abandonados.
3. **Sem classes tradicionais obrigatoriamente permanentes:** não existem classes fixas imutáveis que aprisionem o personagem.
4. **Mudança de especialização:** permitida mediante custos, treinamento e consequências.
5. **Redistribuição controlada:** a redistribuição de atributos e habilidades é permitida sob condições ou mediante recursos específicos.

### 6.6. Equilíbrio e desenvolvimento de longo prazo
1. **Diferenças expressivas de poder são permitidas** no universo.
2. **Compensação tática e contextual:** estratégia, domínio, compatibilidade e circunstâncias podem compensar desvantagens de poder bruto.
3. **Progressão de longo prazo multidimensional:** inclui domínio, prestígio, influência e legado — não apenas aumento de poder de combate.
4. **Títulos e reconhecimento:** são contextuais e regionais.
5. **Perdas de progressão:** são possíveis, inclusive permanentes, em situações excepcionais justificadas narrativa e mecanicamente.

### 6.7. Progressão multiplayer e NPCs companheiros
1. **Evolução individual preservada:** em atividades cooperativas (incluindo parties — `DEC-005`), a evolução individual de cada personagem é preservada.
2. **Recompensas proporcionais:** ajustadas conforme participação e contribuição.
3. **Progressão independente de NPCs companheiros:** companheiros NPC possuem progressão própria e independente.
4. **Autonomia evolutiva dos companheiros:** companheiros podem desenvolver atributos, habilidades, objetivos e especializações, e tomar decisões autônomas relacionadas à própria evolução.
5. **Sem nivelamento automático obrigatório ao jogador:** NPCs companheiros **não** precisam acompanhar automaticamente o poder do jogador.

---

## 7. Oito Diretrizes Fundamentais (Princípios Obrigatórios)

As oito diretrizes abaixo são princípios obrigatórios para todas as decisões futuras relacionadas à progressão:

1. **O nível geral representa uma dimensão da evolução, não o poder absoluto.**
2. **Atributos, habilidades, domínio, personalidade e potencial são dimensões distintas, mas interligadas.**
3. **Raça e identidade inicial influenciam as possibilidades, sem determinar completamente a trajetória.**
4. **A evolução extraordinária deve ser rara e conquistada por experiências significativas.**
5. **Especialização oferece eficiência e profundidade, enquanto versatilidade oferece adaptabilidade.**
6. **O tempo de jornada deve gerar vantagens reais, mas não transformar personagens antigos em adversários invencíveis.**
7. **Perdas permanentes precisam ser excepcionais, justificadas e coerentes com a narrativa.**
8. **NPCs companheiros devem possuir progressão independente e não precisam acompanhar automaticamente o poder do jogador.**

---

## 8. Impactos Arquiteturais e no Produto

### Impactos no Produto
- Consolida a identidade do RPG como experiência de longo prazo, na qual história vivida, personalidade, maestria técnica e reputação contextual pesam tanto quanto números brutos.
- Harmoniza-se diretamente com `DEC-001`–`DEC-005`: rotinas e experiências no mundo vivo (`DEC-001`), consequências de colapso regional (`DEC-002`), jornadas econômicas/patrimoniais (`DEC-003`), prestígio/influência em facções e organizações (`DEC-004`) e progresso individual em atividades cooperativas com parties (`DEC-005`).

### Impactos Arquiteturais (Alinhados ao TDD §12.3)
- **Arquitetura modular de progressão (`Progression Service` como conceito lógico / proposta arquitetural provisória):** a `DEC-006` exige uma arquitetura modular, mas **não** define uma estrutura técnica obrigatória de serviços ou módulos nem impõe que toda a progressão seja implementada em um único serviço. A referência a `Progression Service` no TDD deve ser entendida apenas como conceito lógico provisório para coordenação de domínio, sem antecipar fronteiras definitivas de módulos, interfaces ou responsabilidades técnicas.
- **Separação explícita de dimensões:** atributos, habilidades/estágios de domínio, personalidade, potencial individual e evolução autônoma de NPCs companheiros devem ser tratados como dimensões distintas, porém interligadas; a definição técnica concreta de quais serviços ou módulos hospedarão cada responsabilidade e suas interfaces ficará reservada às etapas de design técnico correspondentes.
- **Autoridade exclusiva do servidor:** todo cálculo, concessão, consolidação de desenvolvimento passivo, redistribuição, desbloqueio extraordinário, bloqueio/perda de habilidades e distribuição de recompensas multiplayer deve ser validado e aplicado exclusivamente no servidor, sem confiança no cliente.
- **Isolamento por slot (`Persistence Service` — `CONT-002`):** toda evolução, potencial, domínio, títulos contextuais e histórico de conquistas pertencem estritamente a `PlayerProfile.Slots[SlotId]` (e o estado de companheiros NPC às suas respectivas estruturas persistentes), preservando integridade e auditabilidade.
- **Sem engenharia prematura:** fórmulas matemáticas, árvores concretas de especialização e schemas definitivos de dados ficam reservados para a especificação da Fase 2 (`DATA_MODEL.md`) e Fase 8 (`COMBAT_DESIGN.md` / `COM-007`), após definição dos parâmetros pendentes.

---

## 9. Consequências, Riscos e Salvaguardas

### Consequências Positivas
- Recompensa jornadas diversificadas (combate, exploração, comércio, diplomacia, narrativa) sem forçar um único caminho de evolução.
- Sustenta retenção orgânica de longo prazo por meio de domínio, prestígio, legado e acontecimentos raros, sem depender de inflação numérica infinita.
- Reforça a sensação de mundo vivo ao dar evolução e decisões próprias aos NPCs companheiros.

### Riscos e Consequências Negativas
- **Complexidade de balanceamento sem teto numérico rígido:** ausência de nível máximo tradicional exige limites práticos bem calibrados (ex.: retornos decrescentes, limites raciais/práticos e compensação tática) para impedir que veteranos se tornem matematicamente invencíveis (Diretriz 6).
- **Risco de frustração em perdas permanentes:** perdas permanentes mal sinalizadas ou aplicadas por falhas técnicas podem comprometer a confiança do jogador.
- **Exploração de desenvolvimento passivo e redistribuição:** rotinas passivas e redistribuições exigem validação estrita no servidor para prevenir *farming* automatizado ou abuso competitivo.
- **Complexidade de interação entre sistemas:** múltiplas dimensões (atributos, habilidades, personalidade, potencial, compatibilidade) aumentam o acoplamento caso não haja separação modular rigorosa.

### Salvaguardas Obrigatórias
- **Excepcionalidade de perdas permanentes (Diretriz 7):** perdas permanentes só podem ocorrer em situações excepcionais, justificadas narrativa e mecanicamente, nunca por falhas técnicas ou punições arbitrárias.
- **Consolidação explícita pelo jogador:** desenvolvimento passivo decorrente de rotina não gera saltos automáticos descontrolados; exige consolidação pelo jogador sob validação do servidor.
- **Vantagens reais sem invencibilidade (Diretriz 6):** diferenças de poder são permitidas, mas estratégia, domínio, compatibilidade e circunstâncias devem continuar capazes de compensar desvantagens.
- **Autoridade do servidor e integridade de slot:** nenhuma alteração de atributo, habilidade, potencial ou recompensa é aceita com base em estado reportado pelo cliente.

---

## 10. Parâmetros Operacionais Ainda Não Definidos (Pendentes)

Os **11 parâmetros abaixo** permanecem explicitamente **pendentes de definição futura** e **não** devem ser inventados nem tratados como definidos:

1. Fórmulas de experiência e evolução.
2. Quantidade e definição definitiva dos atributos.
3. Escalas, valores e limites numéricos (incluindo limites práticos e raciais).
4. Quantidade de pontos distribuíveis por nível.
5. Estrutura definitiva das árvores de especialização de atributos.
6. Nomes e quantidade dos estágios de domínio de habilidades.
7. Custos, condições e recursos específicos de mudança de especialização e redistribuição.
8. Probabilidades e gatilhos exatos de acontecimentos extraordinários que alteram potencial ou desbloqueiam habilidades raras.
9. Fórmulas de cálculo e ajuste de recompensa multiplayer por participação e contribuição.
10. Frequência, critérios e intensidade exata das perdas de progressão (temporárias ou permanentes).
11. Fórmulas e cadência de evolução dos NPCs companheiros.

*(Exemplos mencionados nesta decisão — como pactos, maldições e transformações físicas — têm caráter estritamente conceitual e não constituem lista fechada nem requisitos definitivos de conteúdo.)*

---

## 11. Impactos no Roadmap

Sem alterar o status de execução nem criar novas fases, a `DEC-006` impacta diretamente:

- **Fase 2 — Dados e Persistência (`DAT-003`, `DAT-005`):** suporte modular no modelo de dados do slot para separar nível geral, atributos, habilidades/domínio, personalidade, potencial individual, títulos regionais e evolução independente de companheiros.
- **Fase 3 — Motor de Personagens (`CHAR-001`–`CHAR-009`):** integração entre características/limites raciais, arquétipos iniciais flexíveis (não permanentes) e potencial individual de crescimento.
- **Fase 4 — Motor de Personalidade (`PER-001`–`PER-006`):** influência direta da personalidade sobre compatibilidades e caminhos de evolução, além de suporte a transformações profundas de identidade.
- **Fase 5 — Motor de NPCs e Simulação Social (`NPC-001`, `NPC-003`, `NPC-009`, `NPC-010`):** progressão própria e autônoma de NPCs companheiros (sem nivelamento automático obrigatório ao jogador) e reconhecimento/títulos contextuais e regionais.
- **Fase 7 — Missões e Narrativa Emergente (`QST-001`, `QST-004`, `QST-006`):** experiências significativas e acontecimentos raros capazes de desbloquear caminhos, alterar potencial ou gerar consequências extraordinárias.
- **Fase 8 — Combate e Progressão — Fase Principal (`COM-001`, `COM-002`, `COM-004`, `COM-007`, `COM-008`, `COM-009`, `COM-010`):** núcleo do sistema de progressão híbrida (`COM-007`), compatibilidade e estágios de domínio de habilidades (`COM-002`), compensação estratégica/tática frente a diferenças de poder, e interface com morte contextual (`COM-010` / `DEC-007`) e PvP (`COM-009` / `DEC-018`).
- **Fase 9 — Dungeons e Dimensões (`DUN-001`, `DUN-009`):** desafios e descobertas que alimentam domínio, experiências marcantes e recompensas ajustadas por contribuição.
- **Fase 10 — Multiplayer e Sistemas Sociais (`MUL-001`, `MUL-003`, `MUL-004`, `MUL-006`):** preservação da evolução individual em parties (`DEC-005`), ajuste de recompensas por participação/contribuição e prestígio/influência em organizações (`DEC-004`).
- **Fases 14 e 15 — Experiência, Segurança e Testes (`UX-001`, `SEC-001`, `SEC-002`, `REL-002`, `REL-004`):** validação server-side contra exploits de rotina passiva/redistribuição e verificação de equilíbrio de longo prazo.

---

## 12. Referências Cruzadas

- **Hierarquia documental:** [`docs/GDD.md`](../GDD.md) (§4.1–§4.3, §21.5) · [`docs/DEVELOPMENT_ROADMAP.md`](../DEVELOPMENT_ROADMAP.md) (§9 `NPC-010`, §12 `COM-007`, §22) · [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) (§1, §10.1, §12.3, §23) · [`docs/IMPLEMENTATION_STATUS.md`](../IMPLEMENTATION_STATUS.md)
- **ADRs relacionados:**
  - [`ADR 0002` — `DEC-001`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md) *(evolução contínua do mundo)*
  - [`ADR 0003` — `DEC-002`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md) *(colapso/recuperação regional e marcos históricos)*
  - [`ADR 0004` — `DEC-003`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md) *(progressão patrimonial e econômica)*
  - [`ADR 0005` — `DEC-004`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) *(prestígio, influência e organizações)*
  - [`ADR 0006` — `DEC-005`](./0006-dec-005-grupos-e-parties-temporarias.md) *(evolução individual e recompensas por contribuição em parties)*
- **Decisões relacionadas ainda pendentes:** `DEC-007` (consequências exatas da morte), `DEC-008` (catálogo e raridade de personagens iniciais), `DEC-010` (biologia/envelhecimento das raças), `DEC-013` (morte permanente/afastamento de companheiros), `DEC-018` (regras de PvP, guerras e recompensas).

---

## 13. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-10 | Formalização inicial da decisão de produto `DEC-006` (Sistema de Progressão dos Personagens), consolidando os sete eixos aprovados, as oito diretrizes fundamentais, as implicações arquiteturais, salvaguardas, impactos no roadmap e os 11 parâmetros operacionais pendentes. |
| `1.1` | 2026-12-10 | Ajustes documentais de precisão: (1) qualificação de `Progression Service` como conceito lógico / proposta arquitetural provisória sem impor implementação em serviço único nem antecipar módulos/interfaces definitivas; (2) refinamento da Seção 4 (Alternativas Consideradas) diferenciando claramente possibilidades conceituais analisadas da decisão efetivamente aprovada. |
