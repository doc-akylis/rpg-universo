# PROTO-001 — Especificação de Protótipo: Simulação Híbrida do Mundo Sem Jogadores (`DEC-001`)

- **Status:** Especificado *(Revisão técnica 1.1 em 2026-12-08; aguardando autorização futura para execução — não implementado na Fase 0)*
- **Decisão vinculada:** [`ADR 0002 — DEC-001`](../decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md) (Rev. 1.1)
- **Referências:** `docs/TECHNICAL_DESIGN.md` (§10, §15, §17, §23) · `docs/TEST_STRATEGY.md` · `docs/DEVELOPMENT_ROADMAP.md` (Fases 2, 5, 6, 11, 14, 15)

---

## 1. Objetivo do Protótipo

Validar empiricamente, **antes da implementação definitiva da Fase 6**, se a arquitetura de **simulação híbrida em três níveis** (Ativa, Reduzida e Histórica) especificada no ADR 0002 é tecnicamente viável, determinística, segura contra duplicidade/corrupção (incluindo *indeterminate writes* e expiração de lease) e compatível com as cotas reais de `DataStoreService`, `MemoryStoreService` e `MessagingService` da Roblox.

### O que este protótipo NÃO é
- Não é o sistema final de mundo, economia ou NPCs.
- Não implementa gameplay, interface final, assets 3D ou persistência de produção.
- Não altera nem pré-aprova decisões ainda pendentes (`DEC-007` a `DEC-020`). *(Notas de referência cruzada: `DEC-002` foi aprovada via [`ADR 0003`](../decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md), `DEC-003` via [`ADR 0004`](../decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md), `DEC-004` via [`ADR 0005`](../decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md), `DEC-005` via [`ADR 0006`](../decisions/0006-dec-005-grupos-e-parties-temporarias.md) e `DEC-006` via [`ADR 0007`](../decisions/0007-dec-006-sistema-de-progressao-dos-personagens.md); falhas técnicas da simulação offline em `PROTO-001` continuam estritamente proibidas de gerar destruição irreversível ou dissolução arbitrária.)*

---

## 2. Hipóteses Técnicas a Validar

| ID | Hipótese | Métrica Principal |
| --- | --- | --- |
| **H1** | Um estado regional particionado (`region:<id>:state`) mantém tamanho compacto mesmo após longas ausências e compactação em `HistoricalSummaryRing`. | Tamanho serializado JSON em bytes (alvo `< 256 KB`, teto Roblox `4 MB`). |
| **H2** | O *catch-up* histórico com teto de passos (`MaxDetailedStepsPerActivation`) + agregação analítica executa em tempo previsível sem iterar todos os acontecimentos intermediários mesmo após 30 ou 365 dias offline. | Tempo de CPU (ms), contagem de passos executados e alocação de memória por ativação. |
| **H3** | A combinação `LastAppliedEpochIndex` + `StateVersion` + `EventWatermark` + máquina de estados terminais dentro de `DataStoreService:UpdateAsync` (com `MemoryStoreService` apenas como *advisory lock*) elimina duplicidade sob disputa concorrente, expiração de lease, reenvio de eventos antigos e gravação com resultado desconhecido. | Contagem de épocas ou eventos aplicados duas vezes (exigência: `0`). |
| **H4** | Saltos de relógio, recuos de timestamp e períodos extremos offline não produzem `NaN`, valores negativos inválidos, explosão inflacionária ou mutações irreversíveis destrutivas. | `100%` de preservação das invariantes matemáticas e rejeição segura de anomalias. |
| **H5** | A perda simulada ou real de mensagens no `MessagingService` (*best-effort*) não causa divergência permanente entre servidores ativos. | Tempo máximo até convergência via reconciliação de `StateVersion`/`LastAppliedEpochIndex`. |
| **H6** | O consumo real em `DataStoreService`, `MemoryStoreService` (`1000 + 120 × usuários` RU/min; `64 KB + 1,2 KB × usuários`) e `MessagingService` permanece com margem segura e aciona corretamente alertas operacionais amarelo/vermelho. | RU/min, MB/min, bytes/min e disparos de degradação graciosa medidos frente às cotas oficiais. |

---

## 3. Separação Obrigatória de Níveis de Teste

> **Regra fundamental de honestidade técnica (`docs/TEST_STRATEGY.md`):** **nenhum teste executado em Lune comprova o comportamento real de `DataStoreService`, `MemoryStoreService` ou `MessagingService`.** Testes em Lune validam exclusivamente lógica pura Luau e protocolos sob adaptadores simulados; comportamento de armazenamento, cotas, latência, throttling e entrega *best-effort* exige validação dedicada em ambiente Roblox.

| Nível | Ambiente de Execução | O que Comprova | O que NÃO Comprova |
| --- | --- | --- | --- |
| **Nível 1 — Testes unitários em Lune** | Lune (`0.11.2`) | Determinismo bit-a-bit, ordenação determinística de chaves, clamps econômicos/temporais, teto de passos + agregação analítica (30d/365d), compactação de histórico, rejeição de eventos `<= EventWatermark`, anomalias de relógio e orçamento de bytes JSON. | Não comprova latência, throttling, SLA, semântica real de `UpdateAsync`, TTL do `MemoryStoreService` nem entrega do `MessagingService`. |
| **Nível 2 — Concorrência simulada (Lune + adaptadores em memória)** | Lune (`0.11.2`) com injeção determinística de falhas | Correção lógica do protocolo sob disputa simulada de 5 servidores, expiração artificial de lease, gravação com resultado desconhecido (*timeout* após commit ou antes do commit), perda de 50% das mensagens e reenvio de evento antigo fora da janela recente. | Não substitui semântica real de concorrência distribuída nem cotas reais da infraestrutura Roblox. |
| **Nível 3 — Testes reais no Roblox Studio (Local / Local Server)** | Roblox Studio | Compatibilidade real com o runtime Luau da engine Roblox, `workspace:GetServerTimeNow()`, impacto real no Heartbeat/FPS durante *catch-up* e comportamento multi-instância local. | Não mede limites reais de produção nem throttling distribuído sob carga em servidores da nuvem Roblox. |
| **Nível 4 — Integração com serviços Roblox** | Experiência de **teste/staging isolada** (com API Services habilitados; nunca produção) | Comportamento real de `DataStoreService:UpdateAsync`, aquisição/expiração real de leases em `MemoryStoreService`, publicação/assinatura real em `MessagingService` e failover real após queda de servidor de teste. | Não comprova por si só escalabilidade sob dezenas de regiões/servidores sem carga sintética. |
| **Nível 5 — Testes de carga e consumo de cotas** | Ambiente de **teste/staging** com múltiplas regiões/servidores sintéticos + observabilidade Creator Hub | Consumo real de `DataStoreService` (leitura/escrita MB/min, fila/throttling), `MemoryStoreService` (RU/min vs. `1000 + 120 × usuários` e memória vs. `64 KB + 1,2 KB × usuários`) e `MessagingService` (bytes/min, taxa de recebimento), além dos gatilhos de alerta amarelo (`>= 50%`) e vermelho (`>= 75%`). | Deve ser revalidado nas Fases 14 e 15 com o jogo completo sob tráfego real de Beta. |

---

## 4. Cenários de Teste Obrigatórios

| Cenário | Níveis Aplicáveis | Descrição | Resultado Esperado |
| --- | --- | --- | --- |
| **C1 — Ausência curta (1 hora)** | N1, N3, N4 | Região sem jogadores por 1h com caravana agendada e consumo de recursos. | Caravana resolvida exatamente 1 vez (`Scheduled → Applied`); `EventWatermark` atualizado; estoque/preços dentro dos clamps. |
| **C2 — Ausência prolongada (30 e 365 dias)** | N1, N3 | Zero servidores ativos por 30 dias e por 365 dias; primeira ativação da região. | Motor executa no máximo `MaxDetailedStepsPerActivation` passos e aplica agregação/amortecimento analítico para o excedente (sem simular cada evento intermediário); tempo `< 50 ms`; payload `< 256 KB`. |
| **C3 — Disputa concorrente e expiração de lease** | N2 (simulado), N4 (real) | 5 servidores tentam avançar a mesma região simultaneamente, incluindo atraso artificial que expira o lease do Servidor A enquanto o Servidor B commita `StateVersion + 1`. | Apenas 1 commit aceito por `StateVersion`/`LastAppliedEpochIndex`; `UpdateAsync` do Servidor A retorna `nil`, descarta delta obsoleto e sincroniza estado de B; `0` duplicidades. |
| **C4 — Gravação com resultado desconhecido (*indeterminate write*)** | N2 (falha injetada), N4 (observação de erros reais) | Injeção de timeout/erro de rede em `UpdateAsync` em dois subcasos: (a) gravação persistiu no backend; (b) gravação não persistiu. | Servidor não aplica efeitos locais nem envia `MessagingService`; realiza reconciliação por releitura durável: no subcaso (a) sincroniza sem reaplicar; no subcaso (b) reexecuta com resultado idêntico bit-a-bit. |
| **C5 — Reenvio de evento antigo fora da janela recente** | N1, N2 | Após avançar `N + 50` épocas (expulsando o ID de `RecentEventDedupeWindow`), tenta-se reinjetar um evento antigo já concluído. | Rejeitado estruturalmente em $O(1)$ por `ScheduledEpochIndex <= EventWatermark` e imutabilidade de estado terminal; `0` reaplicações. |
| **C6 — Perda de mensagens no `MessagingService`** | N2 (50% descarte), N4 (real) | Metade das notificações de invalidação é perdida entre servidores ativos. | Servidores convergem via reconciliação periódica de `StateVersion`/`LastAppliedEpochIndex` sem divergência permanente. |
| **C7 — Anomalias de relógio e violação de invariante** | N1, N2, N3 | Injeção de `now < LastSimulatedAt`, salto de +10 anos e falha simulada de invariante (estoque negativo / `NaN`). | Recuo de relógio ignorado com log; salto extremo contido por horizonte/passos/amortecimento; violação de invariante aborta commit preservando checkpoint anterior intacto. |
| **C8 — Hierarquia de NPCs offline** | N1, N3 | 100 NPCs (60 Ambiente, 20 Funcionais, 12 Sociais, 6 Centrais, 2 Globais) após 7 dias offline. | Zero persistência de histórico individual offline para NPCs de Ambiente e Funcionais; apenas Sociais/Centrais/Globais atualizam estado macro compacto. |
| **C9 — Carga multi-região e alertas de cota** | N5 | Simulação simultânea de múltiplas regiões (ex.: 10–20 regiões) e múltiplos servidores em staging medindo RU/min, MB/min e gatilhos de alerta. | Consumo dentro da margem operacional projetada; limiares amarelo (`>= 50%`) e vermelho (`>= 75%`) disparam corretamente ampliação de intervalo e degradação graciosa sem travar perfis de jogadores. |

---

## 5. Parâmetros Provisórios a Calibrar Durante o Protótipo

Os valores abaixo **não são finais**; serão calibrados empiricamente em `PROTO-001`:

- **Duração da época (`EpochDurationSeconds`):** testar `300s` (5 min) vs. `900s` (15 min) vs. `1800s` (30 min).
- **Horizonte máximo detalhado por ativação (`MaxCatchUpHorizonPerActivation`):** testar `24h` vs. `72h` antes de acionar agregação analítica.
- **Teto de passos detalhados por ativação (`MaxDetailedStepsPerActivation`):** testar `24`, `48` e `96` passos.
- **Orçamento máximo de CPU por ativação (`MaxExecutionBudgetMs`):** alvo `< 50 ms` (com *guardrail* de interrupção segura antes de degradar o Heartbeat).
- **TTL do lease regional (`LeaseTtlSeconds`):** testar `30s` vs. `60s` (muito abaixo do limite oficial de 45 dias do `MemoryStoreService`).
- **Clamps econômicos por época (`MaxPriceDeltaPerEpoch`):** testar `±5%` a `±15%` com banda de equilíbrio regional.
- **Tamanho fixo de `HistoricalSummaryRing`:** testar `32` vs. `64` registros compactados na chave ativa.
- **Intervalo de reconciliação de cache (`ReconcileIntervalSeconds`):** testar `60s` a `180s`.

---

## 6. Critérios Objetivos de Aceitação do Protótipo (por Nível de Validação)

O protótipo `PROTO-001` só poderá ser declarado **APROVADO** quando **todos** os critérios dos cinco níveis forem comprovados separadamente (evidências de um nível não substituem outro):

### Nível 1 — Unitários em Lune (Lógica Pura)
1. **Determinismo bit-a-bit:** duas execuções independentes com mesmo checkpoint, `targetEpochIndex` e seed produzem serialização idêntica (chaves ordenadas deterministicamente).
2. **Limites de simulação histórica:** saltos de 30 e 365 dias executam no máximo `MaxDetailedStepsPerActivation` passos detalhados + passo analítico agregado, concluindo em `< 50 ms` sem iterar todos os acontecimentos intermediários.
3. **Orçamento de armazenamento:** payload JSON serializado da chave regional mantém-se `< 256 KB` após 30 e 365 dias simulados (`> 15×` abaixo do limite de `4 MB`).
4. **Integridade temporal e matemática:** `0` valores `NaN`/negativos inválidos, `100%` de rejeição de eventos com `ScheduledEpochIndex <= EventWatermark` e `100%` de preservação do checkpoint em falhas de invariante ou recuos de relógio.

### Nível 2 — Concorrência Simulada (Lune + Falhas Injetadas)
5. **Protocolo de idempotência sob falhas:** `0` épocas ou eventos reaplicados em C3 (5 servidores + lease expirado), C4 (*indeterminate write* com e sem persistência prévia) e C5 (reenvio fora da janela recente).
6. **Convergência simulada sob perda de mensagens:** `100%` dos servidores simulados convergem para a mesma `StateVersion` em C6 (50% de perda).

### Nível 3 — Runtime Real no Roblox Studio (Local / Local Server)
7. **Execução na engine Roblox:** núcleo do simulador executa sem erros no Luau do Roblox Studio usando `workspace:GetServerTimeNow()`, sem degradar o Heartbeat do servidor durante *catch-up* de 30 dias.

### Nível 4 — Integração Real com Serviços Roblox (Staging Isolado)
8. **Persistência e concorrência reais:** `DataStoreService:UpdateAsync` rejeita efetivamente escritas obsoletas entre instâncias reais; leases no `MemoryStoreService` expiram conforme TTL permitindo failover limpo; `100%` dos payloads enviados ao `MessagingService` ficam `< 512 bytes` (`2×` abaixo do limite de `1 KB`).

### Nível 5 — Carga e Consumo de Cotas (Staging + Observabilidade)
9. **Conformidade com cotas oficiais (`2026-12-08`):** consumo medido em ambiente de teste permanece `< 25%` das cotas padrão (`MemoryStoreService`: `1000 + 120 × usuários` RU/min e `64 KB + 1,2 KB × usuários`; `DataStoreService`: `25 MB/min` leitura e `4 MB/min` escrita; `MessagingService`: limites por servidor/tópico) e os alertas amarelo (`>= 50%`) e vermelho (`>= 75%`) disparam corretamente a degradação graciosa.
10. **Conformidade com restrições de `DEC-001`:** nenhum servidor mantido artificialmente ativo, nenhum script contínuo para 0 jogadores e nenhuma simulação individual de ações de todos os NPCs offline.

---

## 7. Entregáveis Esperados Quando o Protótipo For Executado

Ao concluir o protótipo (na preparação da Fase 6, mediante autorização explícita):
1. Relatório separado por nível de teste (N1 Lune, N2 Concorrência Simulada, N3 Studio Local, N4 Integração Serviços Roblox, N5 Carga e Cotas) com evidências reais e limitações de cada nível.
2. Parâmetros calibrados de época, horizonte, teto de passos, TTL, clamps e limiares de alerta.
3. Proposta de ADR complementar (ou atualização formal do TDD §10) para aprovação do usuário antes da implementação definitiva da Fase 6.
