# 0002 — DEC-001: Evolução do Mundo Sem Jogadores Conectados

- **Status:** Aceita *(decisão de produto aprovada pelo usuário; parâmetros e mecanismos do motor híbrido sujeitos ao protótipo `PROTO-001`)*
- **Responsável:** Usuário (aprovação de produto) / Antigravity (especificação arquitetural)
- **Data:** 2026-12-08 *(Revisão técnica 1.1 aplicada em 2026-12-08)*
- **Documentos Afetados:** `docs/GDD.md` (§8.1, §21), `docs/DEVELOPMENT_ROADMAP.md` (§22 e Fases 2, 5, 6, 7, 10, 11, 14, 15, 16), `docs/TECHNICAL_DESIGN.md` (§10, §15, §17, §23), `docs/IMPLEMENTATION_STATUS.md`, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`
- **Escopo de Substituição do TDD (se aplicável):** Formaliza em `docs/TECHNICAL_DESIGN.md` §10.1–10.2 e §23 a obrigatoriedade da decisão de produto `DEC-001` (anteriormente pendente). Os detalhes de implementação do modelo híbrido em três níveis permanecem classificados como diretriz recomendada sujeita à validação empírica via `PROTO-001`.

---

## 1. Contexto

Um dos pilares inegociáveis do projeto (`docs/GDD.md` §1.3 e §22.1) estabelece que *"o mundo não existe exclusivamente para o jogador"*. Durante a Fase 0, a questão `DEC-001` (*Simulação do mundo sem jogadores*) encontrava-se em aberto no GDD (§21.1) e no Roadmap (§22).

Na plataforma **Roblox**, instâncias de servidor são encerradas automaticamente quando não há jogadores conectados — não existe um processo nativo continuamente ativo executando scripts Luau com zero jogadores. Além disso, os serviços persistentes e distribuídos da plataforma (`DataStoreService`, `MemoryStoreService` e `MessagingService`) impõem limites rígidos de tamanho de chave, throughput, memória proporcional à concorrência e modelo de entrega *best-effort*.

Em 2026-12-08, o usuário aprovou formalmente a decisão de produto **`DEC-001`**, determinando que a ausência de jogadores não pode congelar a economia, os acontecimentos regionais, os objetivos de organizações ou a evolução dos NPCs.

---

## 2. Problema

Como garantir que o universo multiplayer continue evoluindo de maneira coerente, persistente, segura e sincronizada entre servidores — inclusive após longos períodos com regiões vazias ou sem nenhum servidor ativo — respeitando simultaneamente:

1. As restrições operacionais da plataforma Roblox (ausência de servidores sempre ligados, limites de cotas e custos).
2. A proibição de manter servidores ativos exclusivamente para simular regiões vazias.
3. A proibição de simular individualmente todas as ações de todos os NPCs durante longos períodos offline.
4. A prevenção de duplicidade, saltos temporais, explosões econômicas e corrupção irreversível por falhas técnicas.
5. A preservação de todas as demais decisões ainda pendentes (`DEC-002` a `DEC-020`).

---

## 3. Alternativas

### Alternativa A — Mundo congelado na ausência de jogadores
- *Descrição:* o estado regional e econômico só avança enquanto houver jogadores presentes na região.
- *Prós:* implementação trivial; baixo uso de armazenamento.
- *Contras:* **rejeitada** por violar diretamente a decisão aprovada `DEC-001` e a Diretriz Inegociável #1 do GDD.

### Alternativa B — Servidores dedicados sempre ativos (ou workers externos via Open Cloud)
- *Descrição:* manter servidores Roblox ocupados artificialmente ou rodar um backend externo contínuo escrevendo em DataStores via Open Cloud.
- *Prós:* simulação em tempo real contínuo mesmo com 0 jogadores.
- *Contras:* **rejeitada como fundação** — viola explicitamente a restrição contra manter servidores vazios ativos, cria custo mensal recorrente de infraestrutura externa, adiciona superfície de falha/segredos de Open Cloud e aumenta a pressão de escrita em DataStore.

### Alternativa C — Simulação híbrida orientada a eventos e épocas em 3 níveis (nativa Roblox, com *catch-up* histórico sob demanda) *(Adotada como diretriz recomendada sujeita a `PROTO-001`)*
- *Descrição:* combina simulação detalhada nas regiões com jogadores (**Ativa**), simulação agregada periódica em regiões sem jogadores quando há servidores ativos (**Reduzida**) e cálculo determinístico limitado de acontecimentos acumulados após períodos sem simulação (**Histórica**), usando `DataStoreService` como fonte de verdade, `MemoryStoreService` para leases distribuídos curtos e `MessagingService` apenas para invalidação *best-effort*.
- *Prós:* planejada para operar inicialmente dentro das cotas padrão dos serviços Roblox, sem infraestrutura externa dedicada; compatível nativamente com o ciclo de vida elástico dos servidores Roblox; custo computacional limitado e previsível; auditável e testável deterministicamente em Lune (lógica pura) e no Roblox Studio (integração real).
- *Contras:* evolução durante períodos com zero servidores online é materializada sob demanda (*lazy catch-up*) na próxima ativação; exige controle cuidadoso de concorrência, idempotência, clamps e limites de payload.

---

## 4. Decisão

### 4.1. Requisitos Obrigatórios (Aprovados em `DEC-001`)

1. **Evolução contínua independente de presença:** o mundo **deve** continuar evoluindo mesmo sem jogadores em uma região ou sem jogadores conectados na experiência.
2. **Domínios abrangidos:** economia (estoques, preços, rotas comerciais), acontecimentos regionais, objetivos de organizações/facções e evolução macro dos NPCs não podem congelar pela ausência de jogadores.
3. **Restrições invioláveis:**
   - **Proibido** manter servidores ativos exclusivamente para simular regiões vazias.
   - **Proibido** depender de execução contínua de scripts quando não existem servidores ativos.
   - **Proibido** simular individualmente todas as ações de todos os NPCs durante longos períodos offline.
   - **Proibido** permitir que falhas técnicas no processamento offline gerem consequências irreversíveis ou inconsistentes.
   - **Proibido** alterar decisões ainda pendentes (`DEC-007` a `DEC-020`). *(Notas de referência cruzada: `DEC-002` foi formalizada no [`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md), `DEC-003` no [`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md), `DEC-004` no [`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md), `DEC-005` no [`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md) e `DEC-006` no [`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md), sem alterar `DEC-001` nem a proibição de destruição irreversível por falhas técnicas offline.)*

### 4.2. Diretriz Arquitetural Recomendada *(Sujeita à Validação Empírica via `PROTO-001`)*

Adota-se como proposta arquitetural de referência a **simulação híbrida em três níveis**, orientada a eventos e intervalos de época:

| Nível | Condição de Ativação | Comportamento Proposto | Granularidade / Orçamento |
| --- | --- | --- | --- |
| **1. Simulação Ativa** | Região com jogadores presentes no servidor | Comportamento completo de NPCs ativos (por prioridade/LOD), combate, interações, eventos locais e emissão de alterações relevantes. | Tick controlado por orçamento de frame/ciclo (nunca ilimitado). |
| **2. Simulação Reduzida** | Região sem jogadores, mas com servidores da experiência ativos e atividade regional relevante | Atualização simplificada e agregada de estoques, preços, caravanas, metas macro de organizações, eventos agendados e estado macro de NPCs relevantes. | Intervalos periódicos discretos (ex.: épocas de minutos, a calibrar no `PROTO-001`), executados por um único servidor detentor de lease. |
| **3. Simulação Histórica** | Região após ausência prolongada (incluindo 0 servidores ativos) | Cálculo determinístico *catch-up* limitado por passos fixos entre `LastSimulatedAt` e o tempo atual do servidor, agregando eventos acumulados em resumos históricos compactos. | Execução sob demanda na primeira ativação da região/servidor, com teto máximo de passos e amortecimento temporal. |

---

## 5. Especificação Técnica dos Requisitos (Proposta Sujeita a `PROTO-001`)

> **Separação explícita:** os itens abaixo definem o desenho técnico proposto para atender aos requisitos obrigatórios da Seção 4.1. Todos os valores numéricos (intervalos de época, TTLs, limites de passos, taxas de amortecimento e orçamentos de memória) são **parâmetros provisórios de hipótese** e somente se tornarão definitivos após validação em [`docs/prototypes/PROTO-001-hybrid-world-simulation.md`](../prototypes/PROTO-001-hybrid-world-simulation.md).

### 5.1. Persistência dos estados regionais (`DataStoreService` — Checkpoint Durável)
- Particionar a persistência por região (`region:<regionId>:state`) e separar metadados globais (`world:global:state`) de históricos arquivados (`region:<regionId>:history:<bucket>`), evitando concentração em uma única chave quente.
- **Checkpoint durável mínimo por chave regional:**
  - `SchemaVersion`: versão do esquema de dados para migrações seguras.
  - `RegionId`: identificador da região.
  - `StateVersion`: inteiro estritamente monotônico incrementado em toda escrita confirmada (barreira de controle de concorrência otimista).
  - `LastAppliedEpochIndex`: identificador inteiro monotônico da última época aplicada (`floor((timestamp - WorldOriginTimestamp) / EpochDurationSeconds)`).
  - `LastSimulatedAt`: timestamp UTC do servidor correspondente ao último checkpoint confirmado.
  - `EventWatermark`: marca d'água monotônica de época indicando que todos os eventos agendados com `ScheduledEpochIndex <= EventWatermark` já foram concluídos ou expirados e **não podem ser reaplicados**.
  - `PendingScheduledEvents`: lista estruturada de eventos agendados ativos (com `EventId`, `ScheduledEpochIndex` e `State`).
  - `RecentEventDedupeWindow`: janela auxiliar limitada apenas para deduplicação de eventos assíncronos/externos recentes acima de `EventWatermark` *(nunca usada como única barreira contra eventos antigos)*.
  - `MarketSummary`, `OrganizationsSummary`, `NpcMacroStates`, `HistoricalSummaryRing` (anel fixo de resumos compactados) e `InvariantChecksum`.
- Manter o payload serializado confortavelmente abaixo do limite oficial de **4 MB por chave** (alvo do protótipo: `< 256 KB` por região ativa, arquivando histórico antigo em buckets separados).

### 5.2. Agendamento e processamento de eventos
- Eventos futuros (chegada de caravanas, conclusão de produção, escalada ou resolução de crises regionais, ciclos de organizações) são persistidos como registros orientados a época e timestamp (`EventId`, `Type`, `RegionId`, `ScheduledEpochIndex`, `ScheduledAt`, `Priority`, `State`, `Payload`, `Version`).
- Durante a simulação reduzida ou histórica, apenas eventos em estado `Scheduled` com `ScheduledEpochIndex > EventWatermark` e `ScheduledEpochIndex <= targetEpochIndex` são resolvidos em ordem determinística `(ScheduledEpochIndex, Priority, EventId)` usando gerador pseudoaleatório com semente derivada de `(RegionId, EpochIndex, EventId)` para reprodutibilidade e auditoria.

### 5.3. Evolução de NPCs sem presença de jogadores
Respeita rigorosamente a hierarquia de 5 níveis do GDD (§7.2) e TDD (§9.2):
- **NPC de Ambiente:** não persiste nem evolui offline; recriado sob demanda na simulação ativa.
- **NPC Funcional:** não simula ações individuais offline; ao reentrar na simulação ativa, posiciona-se conforme o horário/fase do ciclo ambiental e reflete o estado atualizado da região (ex.: loja sem estoque).
- **NPC Social e Central:** evoluem apenas no plano **macro** (progresso de objetivos ativos, deslocamento abstrato entre localidades, marcos de relacionamento/reputação e registro de memória de eventos regionais significativos) — **nunca** simulando rotinas frame-a-frame ou conversas triviais offline.
- **NPC Global:** atualiza apenas marcos e posicionamento global quando afetado por eventos regionais/globais relevantes.

### 5.4. Atualização de estoques, preços e rotas comerciais
- Cada passo de época aplica fórmulas agregadas de produção regional, consumo base, desgaste/perecibilidade (quando aplicável) e resolução de rotas/caravanas agendadas.
- Preços regionais recalculam-se a partir da razão oferta/demanda/estoque atualizada, com **clamps estritos por época** e **bandas de equilíbrio** para evitar divergência numérica.
- Propriedades, negócios e renda passiva offline foram formalizados em **`DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md))** (com apuração *lazy* sob limites de execução/persistência); detalhes finais de trocas diretas, leilões, contratos e os 13 parâmetros operacionais de propriedades permanecem pendentes (Fase 11).

### 5.5. Ações de organizações e facções
- Organizações do mundo (`World/Organizations/`) avançam objetivos macro por época (acúmulo/consumo de recursos, influência regional, envio de escoltas, disputas ou acordos diplomáticos), podendo gerar eventos e oportunidades de missões dinâmicas.
- O modelo misto de colapso e recuperação de regiões está formalizado em **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md))** (mantendo proibição total de destruição irreversível causada por falhas técnicas offline); a criação de organizações por jogadores permanece em **`DEC-011`**.

### 5.6. Simulação histórica, limites operacionais e determinismo sob saltos temporais longos

Períodos longos sem jogadores ou sem servidores ativos **não** podem exigir a simulação individual de todos os acontecimentos intermediários nem de todas as ações de NPCs. A simulação histórica é regida obrigatoriamente por seis controles (com valores numéricos provisórios sujeitos à calibração em `PROTO-001`):

1. **Intervalo máximo processado por ativação (`MaxCatchUpHorizonPerActivation`):** define o teto de horizonte temporal avançado por ativação da região (ex.: janelas longas são convertidas em transição analítica agregada em vez de iterar infinitamente).
2. **Número máximo de passos detalhados (`MaxDetailedStepsPerActivation`):** teto rígido de passos discretos por ativação (hipótese provisória: `24`–`96` passos). Quando `targetEpochIndex - LastAppliedEpochIndex > MaxDetailedStepsPerActivation`, o motor processa apenas o conjunto limitado de passos/marcos essenciais e aplica uma **função agregada/analítica de amortecimento** para o restante do intervalo, garantindo custo $O(1)$ além do teto mesmo para ausências de 30 ou 365 dias.
3. **Tempo máximo de execução (`MaxExecutionBudgetMs`):** teto estrito de CPU por ativação (alvo do protótipo: `< 50 ms` em Luau). Se o orçamento estiver próximo do limite, o motor comuta para resumo analítico ou interrompe o ciclo antes de afetar o Heartbeat do servidor, sem commitar estado parcial.
4. **Amortecimento de eventos acumulados:** aplicação de decaimento/reversão amortecida em direção à banda de equilíbrio regional e limite máximo de crises simultâneas geradas offline, impedindo empilhamento exponencial de eventos durante ausências prolongadas.
5. **Compactação de acontecimentos históricos:** múltiplos períodos offline são consolidados deterministicamente em registros resumidos (`HistoricalPeriodSummary`) armazenados em anel fixo (`HistoricalSummaryRing`) na chave ativa da região; o excedente relevante é arquivado em `region:<regionId>:history:<bucket>` apenas quando necessário.
6. **Determinismo diante de falhas e reexecuções:** a transição de estado é uma função pura `advance(committedState, targetEpochIndex, deterministicSeed)` que depende exclusivamente do checkpoint persistido, do `targetEpochIndex` e de semente derivada de `(RegionId, EpochIndex, EventId)`, exigindo **ordenação determinística explícita de chaves** (proibido depender da ordem de `pairs`, `os.clock()`, `math.random()` global ou `JobId`). Assim, se um servidor falhar no meio do cálculo e outro reexecutar o mesmo intervalo a partir do mesmo checkpoint, o resultado produzido é idêntico bit-a-bit.

- **Salvaguarda de integridade:** nenhum processamento offline pode aplicar mutações irreversíveis destrutivas sem passar por validação de invariantes antes do commit. Se o cálculo falhar, exceder orçamento ou violar invariantes, a transação de época é descartada intacta, um erro estruturado é registrado e o último checkpoint consistente é preservado.

### 5.7. Análise de idempotência, concorrência e recuperação de falhas

#### Por que uma janela circular isolada (`ProcessedEpochIds`) é insuficiente
Uma janela circular de tamanho fixo $N$ expulsa identificadores antigos após $N$ gravações. Se um reenvio atrasado, uma tentativa travada de outro servidor ou um evento agendado mais antigo que $N$ épocas retornar após a expulsão, a janela circular isolada não reconheceria o identificador e poderia **reaplicar indevidamente um evento antigo**. Por essa razão, **a arquitetura NÃO se apoia em janela circular como barreira primária de idempotência**.

#### Mecanismo completo de integridade e proteção multi-servidor
O `MemoryStoreService` é utilizado **exclusivamente como otimização de contenção (*advisory lock*)** e **nunca** como fonte única de integridade. A integridade real é garantida pelos sete mecanismos combinados abaixo:

1. **Identificador monotônico de época (`LastAppliedEpochIndex` + `StateVersion`):** cada época possui índice inteiro monotônico derivado do relógio âncora do mundo. Toda tentativa de processar ou commitar uma época com `epochIndex <= stored.LastAppliedEpochIndex` é rejeitada em $O(1)$, independentemente do tempo decorrido ou de qualquer janela circular.
2. **Checkpoint durável autoritativo (`DataStoreService`):** somente o estado confirmado na chave `region:<regionId>:state` define a verdade do mundo.
3. **Identificador único de evento (`EventId`) + `EventWatermark`:** cada evento possui `EventId` determinístico e `ScheduledEpochIndex`. Ao encerrar uma época, `EventWatermark` avança monotonicamente para `LastAppliedEpochIndex`, tornando qualquer evento com `ScheduledEpochIndex <= EventWatermark` estruturalmente inelegível para reaplicação mesmo após deixar `RecentEventDedupeWindow`.
4. **Regras explícitas de transição de estado:**
   - *Transição regional:* `Idle → Advancing (em memória, sem efeitos externos) → Committed (atômico via UpdateAsync) | Aborted (descarte integral)`.
   - *Ciclo de vida de eventos:* `Scheduled → Applied | Expired | Cancelled`. Estados terminais (`Applied`, `Expired`, `Cancelled`) são imutáveis; nenhuma transição tem efeito antes do commit atômico no `DataStoreService`.
5. **Comportamento diante de gravação com resultado desconhecido (*indeterminate write*):** se `DataStoreService:UpdateAsync` expirar por timeout ou retornar erro de rede/serviço sem confirmar se a gravação foi persistida no backend Roblox, o servidor **NÃO** assume sucesso nem falha, **NÃO** efetiva alterações locais definitivas e **NÃO** publica no `MessagingService`. Em vez disso, entra em **reconciliação por releitura durável** (com *exponential backoff + jitter*): lê o checkpoint atual (ou executa novo `UpdateAsync` verificando `StateVersion` e `LastAppliedEpochIndex`); se `stored.LastAppliedEpochIndex >= targetEpochIndex`, trata o commit anterior como concluído e sincroniza o cache local; se não avançou, reexecuta a transição puramente determinística com a mesma semente.
6. **Recuperação após expiração do lease (`MemoryStoreService`):** se o Servidor A obtiver o lease `sim_lease:<regionId>` e sofrer atraso ou queda, o lease expira automaticamente após seu TTL curto (hipótese: 30–60s), permitindo que o Servidor B assuma legitimamente e commite `StateVersion + 1`. Caso o Servidor A se recupere posteriormente e tente executar `DataStoreService:UpdateAsync`, a verificação otimista (`stored.StateVersion == expectedStateVersion and stored.LastAppliedEpochIndex == expectedEpochIndex`) falhará: a função de transformação retorna `nil` (aborto sem escrita), descarta o delta obsoleto em memória e recarrega o checkpoint commitado pelo Servidor B.
7. **Proteção contra dois servidores processando a mesma região:** o lease em `MemoryStoreService` evita que dezenas de servidores façam trabalho redundante em paralelo, enquanto o **controle de concorrência otimista atômico em `DataStoreService:UpdateAsync`** + invariantes monotônicas garante que, mesmo sob *split-brain* transitório em que dois servidores processem a mesma região simultaneamente, **apenas um commit prevalece por `StateVersion`/`LastAppliedEpochIndex`**, sem duplicação de eventos nem corrupção.

### 5.8. Sincronização entre servidores e indisponibilidade temporária
- Após commit confirmado no `DataStoreService`, o servidor detentor do lease publica uma notificação compacta (`< 256 bytes`, muito abaixo do teto de `1 KB`) no `MessagingService` contendo `{ RegionId, StateVersion, LastAppliedEpochIndex, LastSimulatedAt }`.
- Como o `MessagingService` opera estritamente em modelo ***best-effort*** (sem garantia de entrega ou ordem), servidores ativos mantêm reconciliação periódica leve de versão contra o checkpoint durável para convergir mesmo sob perda de mensagens.
- Se `DataStoreService` estiver temporariamente indisponível ou throttled, os servidores entram em modo degradado/somente-leitura para a simulação offline, adiando o avanço de época com *backoff + jitter* sem divergir do último checkpoint íntegro.

### 5.9. Limites de variação econômica/temporal e proteção contra saltos de relógio
- **Fonte única de tempo:** utilizar exclusivamente `workspace:GetServerTimeNow()` (UTC sincronizado do servidor Roblox) via `Time Provider`; nunca utilizar relógios de clientes.
- **Proteção contra recuo ou salto anômalo:**
  - Se `now <= LastSimulatedAt`, nenhum passo é executado (`delta = 0`, evento de diagnóstico registrado caso haja desvio significativo).
  - Aplicar teto por ativação (`MaxCatchUpDuration` e `MaxStepsPerActivation`) para impedir congelamento do servidor ou saltos abruptos de meses em um único tick; se o atraso exceder o teto detalhado, aplicar compressão/amortecimento analítico antes de avançar `LastSimulatedAt`.
- **Clamps econômicos e de estado:** todo indicador econômico (preço, estoque, taxa de câmbio, inflação) e métrica de influência organizacional possui variação máxima permitida por época (`maxDeltaPerEpoch`) e limites mínimo/máximo configuráveis.

### 5.10. Compatibilidade com serviços Roblox, limites oficiais, custos e monitoramento operacional

**Data de consulta da documentação oficial Roblox:** `2026-12-08`  
**Endereços oficiais consultados:**
- `DataStoreService`: `https://create.roblox.com/docs/cloud-services/data-stores` e `https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits`
- `MemoryStoreService`: `https://create.roblox.com/docs/cloud-services/memory-stores` e `https://create.roblox.com/docs/cloud-services/memory-stores/observability`
- `MessagingService`: `https://create.roblox.com/docs/cloud-services/cross-server-messaging`

| Serviço Roblox | Papel na Arquitetura | Limites Oficiais Verificados (`2026-12-08`) | Mitigação Arquitetural |
| --- | --- | --- | --- |
| **`DataStoreService`** | Fonte de verdade durável por região (`UpdateAsync` atômico por chave) | Máx. **4 MB/chave** (`4.194.304` bytes); nomes/chaves/escopos até `50` chars; throughput **25 MB/min leitura** e **4 MB/min escrita** por chave; fila de até `30` reqs; armazenamento padrão da experiência `500 MB + 1 MB × usuários únicos históricos`. | Uma chave por região; agrupamento de mudanças por época (nunca a cada segundo); histórico antigo compactado/particionado; `UpdateAsync` apenas pelo detentor do lease com verificação otimista. |
| **`MemoryStoreService`** | Coordenação efêmera de leases distribuídos por região (*advisory lock* — nunca fonte única de integridade) | Cota de memória: **`64 KB + 1,2 KB × usuários simultâneos`** (grace period ~8 dias); Request Units: **`1000 + 120 × usuários simultâneos` RU/min**; SortedMap máx. `32 KB`/valor e `100.000` RU/min (partição única; HashMap particionado); **TTL máximo de 45 dias** (`3.888.000` s). | Nunca usado como fonte de verdade durável; chaves minúsculas (`< 256 B`) com TTL curto (`30–60s`, muito abaixo dos 45 dias) liberando memória automaticamente; escalonamento da renovação proporcional às regiões ativas. |
| **`MessagingService`** | Invalidação rápida de cache entre servidores ativos | Máx. **1 KB/mensagem**; entrega ***best-effort*** (sem garantia de ordem ou entrega); envio `600 + 240 × jogadores/servidor/min`; recebimento por tópico `(40 + 80 × servidores)/min` e global `(400 + 200 × servidores)/min`; assinaturas `20 + 8 × jogadores/servidor`. | Payload compacto (`< 256 B`) apenas com `RegionId`, `StateVersion` e `LastAppliedEpochIndex`; nunca transporta estado completo; reconciliação obrigatória contra `DataStoreService`. |

#### Estimativa de custos operacionais
Arquitetura planejada para operar inicialmente dentro das cotas padrão dos serviços Roblox, sem infraestrutura externa dedicada. Custos adicionais podem ocorrer caso sejam utilizados serviços estendidos ou ultrapassadas as cotas padrão.

#### Monitoramento de consumo e alertas operacionais
O subsistema de simulação deverá integrar-se ao componente `Metrics` (`ServerScriptService/Infrastructure/`) e aos painéis nativos de observabilidade do Creator Hub, coletando continuamente:
- **Consumo de cotas:** requisições/min e KB/min em `DataStoreService`, RU/min e % de memória em `MemoryStoreService`, mensagens/min em `MessagingService`.
- **Saúde da simulação:** latência de *catch-up* (ms), taxa de conflitos de `StateVersion`, contagem de gravações com resultado desconhecido (*indeterminate writes*), erros de throttling e falhas de invariantes.
- **Limiares de alerta e degradação graciosa (valores a calibrar em `PROTO-001` / Fase 14):**
  - **Alerta Amarelo (`>= 50%` da cota projetada ou aumento anômalo de retries):** emitir alerta estruturado e aumentar dinamicamente o intervalo entre épocas reduzidas.
  - **Alerta Vermelho / Crítico (`>= 75%` da cota projetada ou throttling sustentado):** pausar temporariamente ticks de simulação reduzida em regiões sem jogadores (preservando prioridade máxima para perfis de jogadores e operações críticas) e disparar alerta operacional para revisão de parâmetros.

---

## 6. Justificativa

A simulação híbrida orientada a épocas e eventos é a abordagem que melhor compatibiliza a decisão de produto `DEC-001` (o mundo evolui sem jogadores) com as restrições reais do Roblox (inexistência de servidores sempre ligados, operação inicial dentro das cotas padrão sem infraestrutura externa dedicada, ausência de transações multi-chave e limites de throughput/memória), preservando determinismo, testabilidade isolada em Lune, validação integrada no Roblox Studio e segurança contra duplicação e corrupção.

---

## 7. Consequências

### Positivas
- Cumpre integralmente `DEC-001` e o pilar central de Mundo Vivo do GDD sem custo de servidores externos.
- Evita consumo desperdiçado de CPU e cotas em regiões vazias ou períodos sem jogadores.
- Permite testar matematicamente a evolução de dias/meses em milissegundos usando Lune antes de integrar ao motor Roblox.
- Protege contra *split-brain* e duplicação por meio de dupla barreira (`MemoryStore` lease + `DataStore:UpdateAsync` com `EpochVersion`).

### Trade-offs e Riscos Técnicos
- **Latência de ativação após longos períodos offline:** o primeiro servidor a ativar uma região antiga executa o *catch-up* histórico (mitigado por limite rígido de passos e amortecimento).
- **Consistência eventual entre servidores ativos:** por ser `MessagingService` *best-effort*, servidores distintos podem observar atraso breve até reconciliar `EpochVersion`.
- **Ausência de ACID multi-região:** transferências entre regiões (ex.: caravanas inter-regionais na Fase 11) exigirão protocolo de intenção/reconciliação entre chaves distintas (`TDD §15.3`).
- **Acoplamento com outras decisões:** a interação entre crises graves recuperáveis e destruições narrativas permanentes segue o modelo misto aprovado em `DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)); a frequência/duração de eventos globais permanece pendente em `DEC-015`.

---

## 8. Sistemas e Fases do Roadmap Afetados

### Sistemas / Módulos (Arquitetura TDD Fase 1+)
- `ServerScriptService/Infrastructure/` (`DataStoreAdapter`, `MemoryStoreAdapter`, `MessagingAdapter`, `TimeProvider`, `RandomProvider`, `Logging`, `Metrics`)
- `ServerScriptService/Services/Persistence/` (checkpoints regionais, versionamento e recuperação)
- `ServerScriptService/Services/World/` (`WorldService`, `Organizations/`, `EnvironmentCycle/`)
- `ServerScriptService/Services/Event/` (agendamento, deduplicação e despacho de eventos)
- `ServerScriptService/Services/NPC/` (atualização macro por hierarquia e memória compactada)
- `ServerScriptService/Services/Economy/` (estoques, preços, rotas comerciais e clamps por época)
- `ServerScriptService/Services/Quest/` (geração de missões dinâmicas a partir de eventos acumulados)
- `ServerScriptService/Jobs/` (agendador periódico de épocas para simulação reduzida)

### Fases do Roadmap Afetadas (`docs/DEVELOPMENT_ROADMAP.md`)
- **Fase 2 — Dados e Persistência (`DAT-004`, `DAT-005`, `DAT-006`, `DAT-007`):** persistência particionada de estado compartilhado, controle de concorrência, versionamento e histórico.
- **Fase 5 — Motor de NPCs (`NPC-002`, `NPC-004`, `NPC-008`):** evolução macro diferenciada por hierarquia de NPC, compactação de memória e simulação fora da presença do jogador.
- **Fase 6 — Motor do Mundo e Consequências (`WOR-004`, `WOR-005`, `WOR-006`, `WOR-007`, `WOR-008`, `WOR-010`) — FASE PRINCIPAL:** implementação do núcleo de simulação híbrida, eventos regionais/globais e integração com organizações e ciclo ambiental (após validação de `PROTO-001`).
- **Fase 7 — Missões e Narrativa (`QST-003`, `QST-004`, `QST-005`):** geração de missões dinâmicas e relatos/rumores a partir de acontecimentos ocorridos offline.
- **Fase 10 — Multiplayer e Sistemas Sociais:** coerência de estado compartilhado entre múltiplos servidores e jogadores.
- **Fase 11 — Economia Global (`ECO-001`–`ECO-008`, `ECO-010`, `ECO-011`):** atualização agregada de mercados, caravanas, inflação e proteção contra variação anômala em épocas offline.
- **Fase 14 — Desempenho e Segurança (`PERF-001`, `PERF-002`, `SEC-003`):** benchmarks de orçamento de CPU/memória/cotas Roblox e auditoria de eventos globais.
- **Fase 15 — Testes e Lançamento (`REL-003`, `REL-004`, `REL-005`, `REL-006`):** testes de reconexão, concorrência multi-servidor, economia sob escassez e carga.
- **Fase 16 — Operação e Expansão (`LIVE-001`, `LIVE-002`):** monitoramento de cotas e eventos regionais/globais em produção.

---

## 9. Histórico de Revisões Técnicas

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-08 | Formalização inicial da decisão aprovada `DEC-001` e da diretriz híbrida em 3 níveis. |
| `1.1` | 2026-12-08 | Revisão técnica solicitada pelo usuário: (1) corrigida cota de `MemoryStoreService` para `1000 + 120 × usuários simultâneos` RU/min (preservando `64 KB + 1,2 KB × usuários` e TTL máx. de 45 dias) com URLs oficiais e data de consulta; (2) substituídas menções absolutas a custo zero por formulação realista de cotas padrão/serviços estendidos e adicionado monitoramento com alertas amarelo/vermelho; (3) demonstrada insuficiência de janela circular isolada (`ProcessedEpochIds`) e especificados `StateVersion`, `LastAppliedEpochIndex`, `EventWatermark`, máquina de estados, reconciliação de gravação com resultado desconhecido (*indeterminate write*), failover de lease e proteção otimista no `DataStoreService:UpdateAsync`; (4) formalizados os 6 limites da simulação histórica garantindo agregação analítica sob saltos longos e determinismo com chaves ordenadas. |
| `1.1.1` | 2026-12-08 | Sincronização exclusivamente de referências cruzadas com o [`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md) (`DEC-002`), sem alterar nenhum requisito ou restrição de `DEC-001`. |
| `1.1.2` | 2026-12-08 | Sincronização exclusivamente de referências cruzadas com o [`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md) (`DEC-003`), sem alterar nenhum requisito ou restrição de `DEC-001`. |
| `1.1.3` | 2026-12-09 | Sincronização exclusivamente de referências cruzadas com o [`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) (`DEC-004`), sem alterar nenhum requisito ou restrição de `DEC-001`. |
| `1.1.4` | 2026-12-09 | Sincronização exclusivamente de referências cruzadas com o [`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md) (`DEC-005`), sem alterar nenhum requisito ou restrição de `DEC-001`. |
