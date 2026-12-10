# 0003 — DEC-002: Modelo Misto de Colapso e Recuperação Regional

- **Status:** Aceita *(decisão de produto aprovada pelo usuário; implicações arquiteturais, planejamento de regiões elegíveis e detalhes técnicos permanecem sujeitos às especificações de design e protótipos das fases correspondentes)*
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Data:** 2026-12-08
- **Documentos Afetados:** `docs/GDD.md` (§8.4, §21), `docs/DEVELOPMENT_ROADMAP.md` (§22 e Fases 2, 5, 6, 7, 10, 11, 12, 14, 15, 16), `docs/TECHNICAL_DESIGN.md` (§10.5, §23), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md` *(referência cruzada sem alterar DEC-001)*, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md`
- **Escopo de Substituição do TDD (se aplicável):** Substitui exclusivamente `docs/TECHNICAL_DESIGN.md` §10.5 quanto à classificação da decisão `DEC-002` (anteriormente pendente com recomendação única de recuperação universal), estabelecendo o **modelo misto** aprovado (regiões recuperáveis + regiões/cidades centrais elegíveis para destruição ou transformação histórica permanente). Não transforma recomendações técnicas em requisitos de implementação já aprovados e não altera `DEC-001` (`ADR 0002`).

---

## 1. Contexto

O projeto é um RPG multiplayer de mundo aberto e persistente no Roblox, cujo pilar de Mundo Vivo estabelece consequências reais e memória histórica compartilhada (`docs/GDD.md` §1.3 e §8).

Com a decisão **`DEC-001`** já aprovada e formalizada no [`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md) (Rev. 1.1) — determinando que o mundo continua evoluindo mesmo sem jogadores conectados — permanecia em aberto a decisão **`DEC-002`** (*Colapso e recuperação de regiões após crises*, `docs/GDD.md` §21.2 e `docs/DEVELOPMENT_ROADMAP.md` §22).

Em `2026-12-08`, o usuário aprovou explicitamente a **Opção C — Modelo misto**, citando como referência puramente conceitual a capacidade de grandes eventos narrativos transformarem permanentemente o mundo compartilhado (ex.: destruição de uma cidade central de alta relevância histórica, comparável em *conceito de impacto permanente* a grandes eventos de mundo em jogos como Fortnite).

> **Diretriz estrita de propriedade intelectual:** a menção a Fortnite serve **exclusivamente** como referência conceitual ao efeito narrativo de eventos capazes de transformar permanentemente um mundo compartilhado. É expressamente proibido copiar personagens, mapas, histórias, eventos, nomes ou qualquer propriedade intelectual de Fortnite ou de terceiros (`docs/GDD.md` §3.6).

---

## 2. Problema

Definir como o mundo persistente deve responder a crises graves e a grandes acontecimentos históricos/narrativos, conciliando:

1. A necessidade de o mundo possuir **peso histórico real**, permitindo que cidades centrais ou regiões de alta relevância narrativa sejam destruídas ou transformadas permanentemente.
2. A necessidade de **sustentabilidade operacional e jogável** do universo, evitando que crises rotineiras destruam irreversivelmente todo o mapa.
3. A **continuidade das jornadas individuais** dos jogadores quando uma localidade importante é destruída.
4. A compatibilidade total com `DEC-001` (`ADR 0002`), preservando a proibição de que falhas técnicas no processamento offline gerem destruição irreversível ou estado corrompido.

---

## 3. Alternativas

### Alternativa A — Recuperação universal obrigatória (sem destruição permanente)
- *Descrição:* todas as regiões e cidades se recuperam inevitavelmente de qualquer crise ou evento, mantendo apenas registro histórico textual/simbólico.
- *Prós:* menor complexidade de produção de variantes de mapa e de redirecionamento de missões/rotas.
- *Contras:* **rejeitada** pelo usuário por limitar o impacto transformador dos grandes marcos narrativos da história do universo.

### Alternativa B — Colapso irreversível irrestrito para qualquer região
- *Descrição:* qualquer região pode entrar em colapso permanente sob crises sistêmicas comuns.
- *Prós:* consequência máxima sem distinção entre regiões.
- *Contras:* **rejeitada** pelo risco elevado de desertificação irreversível do mundo jogável, quebra de progressão e custos desproporcionais de conteúdo.

### Alternativa C — Modelo misto: regiões recuperáveis + regiões/cidades centrais permanentemente colapsáveis *(Aprovada pelo usuário em `DEC-002`)*
- *Descrição:* o universo combina regiões com capacidade de recuperação após crises e regiões/cidades centrais elegíveis para destruição ou transformação histórica permanente por acontecimentos narrativos relevantes.
- *Prós:* preserva a estabilidade de longo prazo do mundo enquanto habilita eventos históricos marcantes e permanentes com consequências narrativas, sociais e econômicas reais.
- *Contras:* aumenta o rigor exigido em planejamento de mundo (`WORLD_BIBLE.md`), design de missões resilientes, gerenciamento de NPCs sobreviventes/deslocados, variantes de mapa/assets e sincronização entre servidores.

---

## 4. Decisão — Requisitos de Produto Aprovados (`DEC-002`)

Fica oficialmente aprovado o **Modelo Misto de Colapso e Recuperação Regional**, regido pelos quatro grupos de princípios abaixo:

### 4.1. Regiões recuperáveis
- Podem sofrer crises econômicas, políticas, sociais e militares.
- Podem perder influência, população, infraestrutura e capacidade econômica.
- Podem reconstruir suas estruturas e recuperar sua estabilidade.
- A recuperação pode depender de tempo, recursos e decisões de NPCs, organizações e jogadores *(regras e fórmulas específicas permanecem pendentes de design futuro)*.
- A recuperação **não apaga** a memória histórica dos acontecimentos anteriores.

### 4.2. Regiões permanentemente colapsáveis
- Algumas regiões podem sofrer destruição ou transformação histórica irreversível.
- A destruição ocorre por **acontecimentos narrativos importantes** (não por falhas técnicas nem automaticamente por qualquer crise rotineira).
- A transformação pode modificar geografia, fronteiras, rotas comerciais, distribuição de poder, organizações e relações entre NPCs.
- A destruição de uma região **não** é revertida automaticamente por mecanismos comuns de recuperação.
- A permanência da transformação integra de forma durável a história compartilhada do mundo.

### 4.3. Cidades centrais e eventos históricos
- Cidades centrais e locais de grande relevância histórica ou narrativa podem ser destruídos por acontecimentos importantes da história do mundo.
- Eventos globais podem alterar permanentemente o estado do mundo compartilhado.
- As consequências alcançam jogadores, NPCs, organizações, economia e regiões relacionadas conforme a relevância do acontecimento.
- A destruição deve gerar **consequências narrativas significativas**, não funcionando apenas como alteração visual/cosmética de mapa.
- Nem toda cidade central precisa ser destruída e nem toda crise deve resultar em destruição permanente; a elegibilidade de cada localidade respeitará a narrativa e o planejamento oficial do mundo.

### 4.4. Continuidade da experiência dos jogadores
A destruição de uma cidade ou região **não pode apagar a experiência dos jogadores**:
- Preservação da história e das consequências dos acontecimentos.
- Continuidade das jornadas individuais dos jogadores.
- Possibilidade de deslocamento, refúgio, reconstrução (em áreas/formas coerentes) ou novas oportunidades narrativas.
- Tratamento adequado de NPCs sobreviventes, desaparecidos ou mortos.
- Preservação de itens, conquistas e progressos pessoais, salvo quando alguma regra específica de produto **ainda não aprovada** determinar outra coisa.
- **Restrição explícita:** esta decisão **não** cria nem aprova regras de morte permanente de jogadores, perda de inventário ou punições (que permanecem pendentes em `DEC-007` e `DEC-013`).

### 4.5. Harmonização obrigatória com `DEC-001` (`ADR 0002`)
- A decisão `DEC-001` permanece integralmente intacta.
- Destruição ou transformação permanente sob `DEC-002` só pode ocorrer por meio de **acontecimentos narrativos/históricos válidos e elegíveis** segundo o planejamento do mundo.
- Continua expressamente proibido que falhas técnicas, saltos de relógio, bugs de simulação ou erros no processamento offline (`DEC-001`) disparem destruição irreversível ou corrompam o estado de qualquer região.

---

## 5. Separação Rigorosa de Escopo (Produto vs. Arquitetura vs. Protótipo vs. Pendências)

### 5.1. Requisitos de produto aprovados
Todos os princípios listados na Seção 4 (`4.1` a `4.5`).

### 5.2. Implicações técnicas (orientações arquiteturais ainda não convertidas em contrato definitivo)
- **Classificação estrutural de regiões/localidades:** os dados de mundo (`World Service`) deverão distinguir explicitamente a política de cada região/localidade (ex.: recuperável vs. elegível para transformação/colapso permanente) e seu estado histórico atual (`Intact`, `InCrisis`, `Recovering`, `Transformed/Destroyed` — nomes conceituais a formalizar na Fase 6).
- **Persistência durável e memória histórica (`Persistence Service`):** transformações permanentes exigem registro durável imutável no estado compartilhado regional/global com versionamento de esquema e salvaguardas de auditoria, separado de estados transitórios de crise.
- **Resiliência de NPCs (`NPC Service`):** NPCs vinculados a uma cidade destruída precisam de transições definidas de estado e localização (realocação para refúgio/outra região, desaparecimento narrativo ou baixa registrada na memória histórica), mantendo coerência de relações e diálogos.
- **Resiliência de missões e narrativa (`Quest Service`):** missões ativas referenciando locais ou NPCs afetados precisam suportar ramificação, redirecionamento, conclusão alternativa ou encerramento narrativo coerente, alimentando o histórico da jornada e a avaliação divina.
- **Adaptação econômica (`Economy Service`):** destruição de um polo comercial deve reconfigurar oferta/demanda, invalidar ou redirecionar rotas comerciais e caravanas afetadas e refletir escassez nas regiões conectadas sem causar divergência matemática.
- **Sincronização entre servidores (`Event Service` / `World Service`):** transições permanentes decorrentes de eventos globais exigem propagação consistente entre servidores ativos e reconciliação durável para servidores abertos posteriormente (compatível com o modelo `DataStoreService` + `MessagingService` *best-effort* descrito no ADR 0002).
- **Planejamento de mapas, spawns e variantes (`ServerStorage` / `assets/`):** localidades elegíveis para transformação permanente precisam de planejamento prévio de estados geográficos/variantes e pontos seguros de spawn/teleporte para jogadores que retornem após o evento.

### 5.3. Hipóteses técnicas que exigem protótipo antes da implementação definitiva
- Estratégia técnica para transição entre estados geográficos/variantes de uma localidade (ex.: compatibilidade com `StreamingEnabled`, carregamento por instância/região e redirecionamento seguro de jogadores presentes ou reconectados).
- Arquitetura definitiva de coordenação, persistência e deduplicação de **eventos globais** capazes de disparar transformações permanentes entre múltiplos servidores (`TDD §23`).
- Modelo de particionamento e compactação do histórico permanente do mundo frente aos limites de armazenamento do `DataStoreService` (`TDD §23` e `PROTO-001`).
- Protocolo de reconfiguração de rotas econômicas e migração de NPCs sobreviventes sem inconsistências concorrentes entre regiões.

### 5.4. Decisões que continuam pendentes (não aprovadas nem inventadas na `DEC-002`)
- **Identificação de cidades/regiões elegíveis:** quais cidades centrais ou regiões específicas poderão ser destruídas (dependerá de `WORLD_BIBLE.md` e `DEC-009`).
- **Gatilhos, frequência, duração e probabilidades:** não foram definidos critérios numéricos, frequências de eventos globais (`DEC-015`) nem probabilidades de destruição.
- **Regras exatas de recuperação:** prazos, custos em recursos e fórmulas de reconstrução de regiões recuperáveis.
- **Morte, inventário e punições:** consequências exatas de morte de jogadores (`DEC-007`) e eventual morte permanente ou afastamento de companheiros (`DEC-013`).
- **Propriedades, comércio e política de jogadores:** a posse de propriedades/negócios e renda passiva foi aprovada posteriormente em `DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md)) e o modelo de facções globais/organizações de jogadores em `DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)); permanecem pendentes regras de proteção/compensação de propriedades em cidades destruídas, detalhes de trocas/leilões/contratos, construção física (`DEC-014`), parâmetros operacionais de organizações (`ADR 0005` §5.4 / `DEC-011`) e guerras entre jogadores (`DEC-018`).
- **Demais decisões de produto pendentes:** `DEC-007` a `DEC-020` (`DEC-005` foi formalizada no [`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md) e `DEC-006` no [`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md); 14 decisões permanecem integralmente pendentes).

---

## 6. Justificativa

O modelo misto atende diretamente à visão central do GDD de um universo vivo com história irrepetível — permitindo que eventos históricos de grande magnitude deixem marcas permanentes reais no mundo compartilhado — ao mesmo tempo em que preserva a saúde de longo prazo da experiência por meio de regiões recuperáveis e garantias explícitas de continuidade para as jornadas individuais dos jogadores.

---

## 7. Consequências

### Positivas
- Eleva o peso narrativo e a memorabilidade de eventos globais e arcos históricos do universo.
- Garante que cidades e regiões não fiquem presas a um ciclo artificial em que tudo sempre volta exatamente ao estado original.
- Protege a jornada do jogador contra perdas arbitrárias de progresso ou travamento narrativo quando uma localidade é transformada.

### Trade-offs e Riscos
- **Custo adicional de produção de conteúdo (Fase 12):** localidades elegíveis para destruição/transformação permanente exigirão planejamento de pelo menos dois estados geográficos coerentes (pré e pós-evento) e rotas seguras de refúgio/exploração.
- **Complexidade de missões e NPCs (Fases 5 e 7):** missões e NPCs não podem assumir que toda cidade central existirá eternamente no estado original.
- **Risco de irreversibilidade acidental:** exige validação rigorosa, autorização explícita de transição e isolamento total em relação a falhas técnicas da simulação offline (`ADR 0002`).

---

## 8. Análise de Impacto no Roadmap e Sistemas Afetados

| Área de Impacto | Fases do Roadmap Afetadas | Tarefas / Escopo Impactado |
| --- | --- | --- |
| **Persistência e histórico** | **Fase 2** *(Dados e Persistência)* | `DAT-005`, `DAT-006`, `DAT-007` — esquema versionado de estado regional/global distinguindo crises reversíveis de marcos históricos permanentes e garantindo continuidade dos perfis/slots individuais. |
| **NPCs e sobreviventes** | **Fase 5** *(Motor de NPCs)* | `NPC-001`, `NPC-004`, `NPC-006`, `NPC-007`, `NPC-009`, `NPC-010` — tratamento de NPCs sobreviventes, deslocados, desaparecidos ou mortos; memórias e diálogos reagindo a destruições históricas *(morte permanente de companheiros segue pendente em `DEC-013`)*. |
| **Simulação do mundo e eventos narrativos** | **Fase 6** *(Motor do Mundo — FASE PRINCIPAL)* | `WOR-001`, `WOR-004`, `WOR-005`, `WOR-006`, `WOR-007`, `WOR-008` — distinção entre regiões recuperáveis e permanentemente colapsáveis, contenção de crises recuperáveis, execução controlada de transformações permanentes e registro histórico durável. |
| **Missões e consequências** | **Fase 7** *(Missões e Narrativa)* | `QST-001`, `QST-003`, `QST-004`, `QST-005`, `QST-006`, `QST-007` — resiliência de missões diante de cidades destruídas, geração de novas oportunidades narrativas (refúgio, investigação, consequências), lendas de jogadores e insumo para a avaliação divina. |
| **Multiplayer e sincronização entre servidores** | **Fase 10** *(Multiplayer e Social)* | Coerência do estado transformado do mundo entre múltiplos servidores ativos, grupos/parties e proteção contra inconsistências de spawn ou sessão durante/após eventos globais. |
| **Economia e rotas comerciais** | **Fase 11** *(Economia Global)* | `ECO-001`, `ECO-003`, `ECO-006`, `ECO-008`, `ECO-011` — redirecionamento de rotas comerciais e caravanas, reequilíbrio de oferta/demanda e impacto econômico em regiões vizinhas quando um centro comercial é destruído. |
| **Produção de conteúdo e planejamento de mapas** | **Fase 12** *(Produção de Conteúdo e Assets)* | `ART-004`, `ART-006`, `ART-007`, `ART-009` — planejamento antecipado em `WORLD_BIBLE.md` de localidades elegíveis para destruição, variantes geográficas (antes/depois), áreas de refúgio e efeitos/áudio de eventos históricos. |
| **Qualidade, testes e operação** | **Fases 14, 15 e 16** | `PERF-001`, `PERF-002`, `SEC-003`, `REL-003`, `REL-004`, `LIVE-002`, `LIVE-006` — auditoria de eventos globais transformadores, testes de continuidade de jornadas após transformação regional e governança de eventos históricos em operação. |
