# 0006 — DEC-005: Grupos e Parties Temporárias

- **Status:** Aceita *(decisão de produto aprovada pelo usuário; parâmetros operacionais não definidos listados na Seção 8 permanecem pendentes)*
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Data:** 2026-12-09
- **Documentos Afetados:** `docs/GDD.md` (§11.5, §21.4), `docs/DEVELOPMENT_ROADMAP.md` (§3.1, §14 Fase 10, §22 e Fases 2, 5, 6, 7, 8, 9, 10, 11, 14, 15), `docs/TECHNICAL_DESIGN.md` (§14.4, §23), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md` *(referência cruzada)*, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md` *(referência cruzada)*, `docs/decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md` *(referência cruzada)*, `docs/decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md` *(referência cruzada)*, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md`
- **Escopo de Substituição do TDD (se aplicável):** Atualiza `docs/TECHNICAL_DESIGN.md` §14.4 e §23 formalizando o limite padrão aprovado de **6 jogadores por party** (substituindo a pendência anterior sobre limite padrão e a recomendação provisória de 5 integrantes do GDD §21.4) e definindo as implicações técnicas de autoridade do servidor e separação entre estado temporário da party e persistência individual. Não altera `DEC-001`–`DEC-004` nem antecipa arquitetura detalhada de implementação.

---

## 1. Contexto

O projeto é um RPG multiplayer híbrido no Roblox que combina jornadas individuais persistentes com cooperação em grupo (`docs/GDD.md` §11.4–§11.5). Quatro decisões fundacionais já foram aprovadas:

- **`DEC-001` ([`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md)):** evolução contínua do mundo sem jogadores conectados.
- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** modelo misto de colapso e recuperação regional.
- **`DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md)):** propriedades, negócios e renda passiva com operação autônoma e manutenção periódica.
- **`DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)):** facções globais permanentes (liderança máxima NPC) e organizações permanentes criadas por jogadores (afiliadas ou independentes).

Em `2026-12-09`, o usuário aprovou integralmente a decisão de produto **`DEC-005` — Grupos e Parties Temporárias**, diferenciando claramente **parties temporárias** (grupos manuais e flexíveis para atividades cooperativas de sessão) de **organizações permanentes de jogadores** e **facções globais permanentes** (`DEC-004`), e substituindo a recomendação provisória anterior de 5 integrantes (`GDD §21.4`) pelo limite padrão aprovado de **6 jogadores**.

---

## 2. Problema

Definir regras claras, seguras e flexíveis para formação, liderança, cooperação, distribuição de recompensas, comunicação, votação de expulsão e encerramento de **parties temporárias**, garantindo simultaneamente:

1. Cooperação livre e manual (sem restrições artificiais por nível/raça/função fixa e sem sistema de matchmaking automático).
2. Continuidade segura da experiência em caso de saída voluntária, remoção, troca de liderança ou desconexão involuntária.
3. Proteção rigorosa de itens individuais, recompensas atribuídas, inventários e patrimônio particular contra abuso de liderança ou votações mal-intencionadas.
4. Integração coerente com NPCs companheiros, facções, organizações permanentes, dungeons, missões e mundo persistente, sem criar acoplamento ou persistência permanente obrigatória para o estado efêmero da party.

---

## 3. Alternativas Avaliadas

- **Alternativa A — Matchmaking automático com restrições rígidas de nível/função fixa:** rejeitada por limitar a liberdade social e de roleplay do mundo aberto.
- **Alternativa B — Grupos informais sem liderança, sem votação e sem salvaguardas de saque/remoção:** rejeitada pelo alto risco de griefing, apropriação indevida de recompensas e desorganização em dungeons.
- **Alternativa C — Parties temporárias manuais com limite padrão de 6 jogadores, liderança com sucessão, votação por maioria simples e salvaguardas obrigatórias *(Aprovada pelo usuário em `DEC-005`)*:** equilibra liberdade cooperativa, organização tática e proteção rigorosa da autonomia e patrimônio individual.

---

## 4. Decisão Aprovada — Regras e Limites (`DEC-005`)

### 4.1. Tamanho e composição
1. Limite padrão de **seis (6) jogadores** por party.
2. O limite pode variar ou ser expandido em atividades especiais, conforme regras específicas dessas atividades.
3. **NPCs companheiros não ocupam vagas** destinadas aos jogadores.
4. Diferenças de nível, raça, poder e características **não impedem** a formação de grupos; o sistema pode apresentar recomendações de compatibilidade sem impor restrições gerais.

### 4.2. Formação e entrada
1. Qualquer jogador pode criar uma party.
2. A entrada pode ocorrer por **convite** ou **solicitação**.
3. Parties podem ser **públicas** ou **privadas**, conforme configuração do líder.
4. O líder pode estabelecer requisitos de entrada livremente, respeitando as regras gerais do jogo e a proteção da autonomia dos jogadores.
5. Jogadores de facções diferentes podem formar parties, mas isso pode gerar consequências políticas e narrativas.

### 4.3. Liderança e cargos
1. O líder pode transferir voluntariamente a liderança.
2. Quando o líder sai, ocorre **sucessão automática** para um integrante elegível.
3. Caso não exista sucessor elegível, a party é **dissolvida**.
4. O líder pode: convidar integrantes; remover integrantes; definir o destino do grupo; solicitar o início de atividades; organizar estratégias e marcações no mapa; definir regras de distribuição de recompensas e saque; encerrar ou dissolver a party; e definir requisitos de entrada.
5. A remoção durante uma atividade é permitida, mas **não pode causar prejuízo artificial** ao jogador removido.
6. Podem existir **cargos funcionais auxiliares** (como estrategista e responsável pelo saque).
7. Esses cargos **não concedem autoridade** sobre personagens, inventários ou patrimônio individual dos integrantes.

### 4.4. Saída, abandono e dissolução
1. Um jogador pode sair voluntariamente de uma party durante uma atividade.
2. A saída pode gerar perda de recompensas ou outras consequências contextuais.
3. Situações críticas podem produzir consequências mais severas, desde que proporcionais e justificadas pela atividade.
4. A party é **dissolvida automaticamente** quando todos os integrantes saem.
5. A saída do líder segue a regra de sucessão automática descrita em 4.3.
6. **Desconexões involuntárias** recebem um período de tolerância para reconexão.
7. Uma desconexão involuntária **não deve ser tratada automaticamente como deserção voluntária**.
8. As regras devem distinguir **abandono deliberado**, **desconexão técnica** e outras situações excepcionais.

### 4.5. Missões, exploração e combate
1. Missões combinam **objetivos coletivos** e **progresso individual**, considerando participação e contribuição.
2. As escolhas de um integrante podem afetar os demais, mas cada personagem pode receber consequências individuais diferentes.
3. A exploração em grupo possui **controle de distância e alertas de separação**.
4. A entrada em dungeons exige **solicitação do líder e confirmação individual** dos integrantes.
5. A morte pode retirar temporariamente o jogador da atividade.
6. As consequências gerais da morte permanecem subordinadas ao sistema próprio de morte do personagem *(ainda sujeito a `DEC-007`)*.
7. O sistema cooperativo pode oferecer **sinergias entre habilidades compatíveis**.
8. As possibilidades cooperativas podem evoluir conforme a convivência entre personagens.

### 4.6. Recompensas, saque e inventário coletivo
1. A distribuição de recompensas pode ser configurada conforme a atividade.
2. O líder da party define as regras de distribuição das recompensas.
3. Itens raros utilizam **sorteio automático** entre integrantes elegíveis.
4. A possibilidade de um integrante obter um item destinado a outro depende do tipo de item e das regras de saque aplicáveis.
5. Pode existir **inventário coletivo** para itens de missão e recursos compartilhados.
6. O inventário coletivo deve possuir **controle de acesso e permissões**.

### 4.7. Comunicação e organização
A party deve prever:
- Chat exclusivo.
- Marcadores no mapa.
- Sinalização de inimigos e objetivos.
- Comandos e marcações táticas.
- Painel de informações dos integrantes.

**Restrição:** **A party não possui sistema próprio de histórico de atividades.**

**Distinção obrigatória de escopo:**
- **Histórico operacional da party:** não previsto.
- **Registro de eventos importantes no mundo persistente:** permitido quando previsto por outras decisões aprovadas (`DEC-001`, `DEC-002`).
- **Histórico individual do personagem:** continua sujeito às regras próprias do sistema de personagem.

### 4.8. Funções de combate
1. Funções de combate são **opcionais**.
2. Podem existir funções como atacante, defensor, suporte, curandeiro, controlador e explorador *(exemplos conceituais)*.
3. Podem existir bônus de sinergia associados às funções.
4. Nenhum jogador deve ser obrigado a escolher uma função fixa para participar de uma party.

### 4.9. Organizações, reputação e mundo persistente
1. Integrantes de organizações diferentes podem formar parties.
2. Relações entre organizações podem produzir conflitos e consequências políticas (`DEC-004`).
3. A reputação pode receber efeitos coletivos e individuais.
4. Apenas eventos específicos e relevantes podem deixar marcas permanentes no mundo (`DEC-001` e `DEC-002`).
5. Uma party pode servir como **núcleo inicial para a fundação de uma organização permanente**.
6. A fundação exige requisitos e um processo formal *(pendente)*.
7. Uma party **não se transforma automaticamente** em organização.
8. Incompatibilidades narrativas entre personagens não impedem necessariamente a formação do grupo, mas podem gerar conflitos e consequências.

### 4.10. Expulsão e participação simultânea
1. A expulsão de um integrante pode ser decidida por **votação**.
2. O critério aprovado é **maioria simples** *(sem definir ainda quórum, desempate, prazo ou mínimo de votos)*.
3. O **integrante alvo não participa** da votação sobre a própria expulsão.
4. A votação **não pode ser usada** para apropriação de itens, recompensas ou patrimônio individual.
5. Cada jogador pode participar de **apenas uma party por vez**.
6. **Não haverá sistema de matchmaking automático no escopo da DEC-005. A formação de parties ocorrerá manualmente, por convite ou solicitação de entrada.**

---

## 5. Salvaguardas Obrigatórias e Limites de Interpretação

- **Proteção de bens individuais:** o líder **não** pode retirar retroativamente itens individuais já atribuídos a outro jogador; a liderança e os cargos auxiliares **não** concedem propriedade sobre inventários individuais; a expulsão ou saída de um integrante **não** autoriza apropriação indevida de seus bens; recompensas individuais e patrimônio pessoal (`DEC-003`) permanecem protegidos.
- **Proteção contra abuso de votação/remoção:** remoção durante atividade não pode gerar prejuízo artificial ao jogador removido; votação de expulsão não pode servir de mecanismo de confisco de recursos.
- **Distinção entre desconexão e abandono:** desconexões técnicas involuntárias recebem tolerância de reconexão e não são tratadas automaticamente como deserção voluntária.
- **Proporcionalidade e autonomia:** consequências devem ser proporcionais e justificadas pela atividade, sem punições automáticas arbitrárias e preservando sempre a autonomia dos personagens.
- **Não invenção de regras de votação ou fórmulas:** maioria simples fica documentada sem inventar quórum, desempate, prazo ou número mínimo de votos; nenhuma fórmula de distribuição, probabilidade ou valor econômico foi definida.

---

## 6. Implicações Arquiteturais (Alinhadas ao TDD §14.4)

- **Autoridade exclusiva do servidor (`Social Service`):** criação, convites, solicitações, limite de 6 jogadores (ou limite específico da atividade), liderança, sucessão automática, cargos auxiliares, votação de expulsão, tolerância de reconexão, confirmação de entrada em dungeons, sorteio de itens raros e permissões do inventário coletivo são validados exclusivamente no servidor.
- **Separação entre estado temporário e persistência individual (`Persistence Service`):** o estado operacional da party é **efêmero/de sessão** — **a party não possui sistema próprio de histórico de atividades** — e é completamente separado de `PlayerProfile.Slots[SlotId]`. Essa ausência de histórico operacional da party **não** impede o registro de eventos importantes no mundo persistente (quando previsto por outras decisões aprovadas, como `DEC-001` e `DEC-002`) nem altera o histórico individual do personagem (que continua sujeito às regras próprias do sistema de personagem). Apenas consequências individuais legítimas (recompensas atribuídas, progresso individual, reputação, memórias e marcos narrativos relevantes) persistem no perfil do personagem ou no estado compartilhado do mundo.
- **Proteção contra manipulação e duplicação (`Economy Service` / `Inventory Service`):** transferências envolvendo inventário coletivo e sorteio automático de itens raros exigem validação de permissão, controle de concorrência e idempotência server-side para impedir duplicação de itens, *race conditions* durante expulsão/saída ou manipulação de remotes.

---

## 7. Consequências

### Positivas
- Oferece cooperação flexível, social e acessível sem barreiras artificiais de nível, raça ou função fixa.
- Garante organização tática (chat, marcadores, painel, cargos auxiliares, confirmação de dungeon) sem burocracia de organização permanente.
- Protege a confiança dos jogadores com salvaguardas explícitas contra abuso de liderança, roubo de saque e punição por desconexão involuntária.
- Cria ponte orgânica entre grupos temporários e a fundação formal de organizações permanentes (`DEC-004`).

### Riscos e Consequências Negativas
- **Conflitos de saque e remoção durante atividades:** exigem desenho cuidadoso de janela de elegibilidade e entrega segura de recompensas já conquistadas para evitar exploits ou prejuízo artificial.
- **Complexidade de estado de reconexão:** gerenciar tolerância de desconexão involuntária em dungeons/instâncias sem travar o grupo ou permitir abuso.
- **Risco de duplicação no inventário coletivo:** exige travas atômicas no servidor durante depósito, retirada, dissolução da party ou saída simultânea de membros.
- **Acoplamento com política/facções (`DEC-004`):** parties mistas entre facções rivais demandam clareza sobre como reputação e consequências individuais/coletivas se propagam.

---

## 8. Parâmetros Ainda Pendentes (Não Inventados)

Os 12 itens abaixo permanecem explicitamente **pendentes de definição futura**:

1. Fórmulas e critérios exatos de distribuição de recompensas.
2. Regras detalhadas de elegibilidade para sorteios de itens raros.
3. Definição de maioria simples em termos de quórum, desempate, prazo de votação e número mínimo de votos.
4. Duração exata do período de tolerância para reconexão após desconexão involuntária.
5. Distância exata para alertas de separação na exploração em grupo.
6. Critérios de elegibilidade para sucessão automática de liderança.
7. Regras detalhadas de remoção durante atividades (incluindo garantias contra prejuízo artificial).
8. Permissões específicas e destino de itens do inventário coletivo (ex.: na dissolução da party).
9. Requisitos e processo formal para fundação de organizações permanentes a partir de uma party (vinculado a `ADR 0005` §5.4 / `DEC-011`).
10. Fórmulas de sinergia cooperativa e bônus de funções de combate.
11. Limites específicos de tamanho de party em cada atividade especial.
12. Duração e gravidade exatas das consequências por abandono voluntário em atividades ou situações críticas.

---

## 9. Impacto no Roadmap e Referências

- **Referências:** [`docs/GDD.md`](../GDD.md) (§11.5, §21.4) · [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) (§14.4, §23) · [`docs/DEVELOPMENT_ROADMAP.md`](../DEVELOPMENT_ROADMAP.md) (§3.1, §14, §22)
- **Fases do Roadmap afetadas:**
  - **Fase 2 (Persistência — `DAT-003`, `DAT-005`):** preservação estrita da fronteira entre estado efêmero da party e dados persistentes do slot.
  - **Fase 5 (NPCs — `NPC-005`, `NPC-009`, `NPC-010`):** companheiros NPC não ocupam vagas de jogadores; reputação individual/coletiva e reações a parties mistas entre facções.
  - **Fase 6 (Mundo — `WOR-003`, `WOR-007`):** apenas eventos específicos e relevantes deixam marcas permanentes no mundo; estado temporário de grupo.
  - **Fase 7 (Missões — `QST-001`, `QST-004`, `QST-006`):** objetivos coletivos com progresso individual e consequências diferenciadas por personagem.
  - **Fase 8 (Combate e Progressão — `COM-001`, `COM-002`, `COM-010`):** funções opcionais, sinergias cooperativas e subordinação da morte às regras de `DEC-007`.
  - **Fase 9 (Dungeons — `DUN-001`, `DUN-010`):** solicitação do líder + confirmação individual, tolerância de reconexão e saída/remoção segura em instâncias.
  - **Fase 10 — Fase Principal (Multiplayer e Social — `MUL-001`, `MUL-002`, `MUL-003`, `MUL-004`, `MUL-005`, `MUL-006`, `MUL-008`):** núcleo completo da party (limite 6, convite/solicitação, liderança/sucessão, cargos auxiliares, votação maioria simples, comunicação tática, ponte formal para fundação de organização).
  - **Fase 11 (Economia — `ECO-001`, `ECO-010`):** proteção anti-duplicação no inventário coletivo e distribuição/sorteio seguro de saque.
  - **Fases 14 e 15 (Experiência, Segurança e Testes — `UX-001`, `SEC-001`, `SEC-002`, `REL-002`, `REL-004`):** UI de party/marcadores/painel, validação de remotes/permissões, moderação do chat exclusivo e testes multiplayer de reconexão/concorrência.

---

## 10. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-09 | Formalização inicial da decisão de produto `DEC-005` (Grupos e Parties Temporárias), consolidando todas as regras aprovadas, salvaguardas, implicações técnicas e os 12 parâmetros pendentes. |
| `1.1` | 2026-12-09 | Ajuste documental de precisão: (1) explicitação inequívoca da ausência de sistema de matchmaking automático no escopo da `DEC-005` (formação exclusivamente manual por convite ou solicitação); (2) explicitação de que a party não possui sistema próprio de histórico de atividades, preservando a distinção frente ao registro de eventos no mundo persistente e ao histórico individual do personagem. |
