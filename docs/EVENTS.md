# EVENTS — Sistema de Eventos Interno (`ARC-004`)

Este documento descreve o barramento de eventos interno implementado na **ARC-004**, alinhado ao [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (§17), ao [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md) (§4, §6–§8) e ao [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) (§5).

> **Status da ARC-004:** `EM DESENVOLVIMENTO` — aguardando revisão final do Codex e validação em sessão no Roblox Studio.

---

## 1. Visão Geral e Integração

| Módulo | Papel |
| --- | --- |
| [`src/ServerScriptService/Core/EventBus.luau`](../src/ServerScriptService/Core/EventBus.luau) | Barramento de eventos interno síncrono e em memória, sem estado global (`_G`/`shared`), com registro explícito de contratos, envelopes padronizados, validação de payload, cancelamento idempotente, isolamento de erros e observador opcional. |
| [`src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau) | Instancia o `EventBus` e registra `eventBus:CreateService()` no `GameCore` antes de `NetworkServer` (garantindo que `EventBus` inicialize antes e encerre depois em `Stop()`). |
| [`tests/unit/event_bus.luau`](../tests/unit/event_bus.luau) | Suíte unitária em Lune cobrindo contratos, metadados, validação de payload, múltiplos assinantes, cancelamento, erros de assinantes, observador opcional e integração ao ciclo de vida do `GameCore`. |

> **Sem eventos fictícios:** nenhum contrato de evento de gameplay é registrado nesta entrega. Contratos reais deverão ser registrados explicitamente via `eventBus:RegisterEvent(...)` na composição do servidor antes de `core:Init()`.

---

## 2. Contratos e Envelope (`TDD §17`)

### 2.1. Contrato de Evento (`EventContract`)

Todo tipo de evento deve ser registrado explicitamente no estado `"Idle"` (antes de `Init`):

```luau
type EventScope = "Server" | "Session" | "Individual" | "Group" | "Regional" | "Global"

type EventPayloadValidator = (payload: { [string]: unknown }) -> (boolean, string?)

type EventContract = {
	Type: string,               -- identificador unico [A-Za-z0-9_.-]
	Version: number,            -- inteiro >= 1
	Scope: EventScope,
	Important: boolean?,        -- marca opcional para rastreamento via Observer
	ValidatePayload: EventPayloadValidator,
}
```

Contratos com tipo inválido, duplicado, versão `< 1`, escopo inválido ou sem função `ValidatePayload` são rejeitados com `INVALID_CONTRACT` ou `DUPLICATE_EVENT_TYPE`.

### 2.2. Envelope Padronizado (`EventEnvelope`)

Toda publicação válida produz um envelope imutável (`table.freeze`) contendo os 7 campos obrigatórios do TDD §17:

```luau
type EventEnvelope = {
	Id: string,                 -- gerado por IdGenerator injetavel (padrao: sequencial por instancia)
	Type: string,               -- do contrato
	Version: number,            -- do contrato
	Origin: string,             -- modulo/servico publicador (string nao vazia)
	Timestamp: number,          -- numero finito gerado por Clock injetavel (padrao: os.time)
	Scope: EventScope,          -- do contrato
	Payload: { [string]: unknown }, -- payload validado, clonado profundamente e congelado
}
```

O `Payload` é copiado profundamente e congelado antes da entrega, impedindo que um assinante altere dados vistos por outros assinantes ou que mutações posteriores do publicador afetem o envelope.

---

## 3. Ciclo de Vida, Publicação, Inscrição e Isolamento de Erros

```text
Idle ──(RegisterEvent)──► Idle ──(Init)──► Initialized ──(Start)──► Running ──(Stop)──► Stopped
```

- **Registro (`RegisterEvent`):** permitido exclusivamente no estado `"Idle"`.
- **Inscrição (`Subscribe`):** permitida nos estados `"Initialized"` e `"Running"` apenas para tipos de evento registrados. Retorna `{ Ok, Unsubscribe, Error }`, sendo `Unsubscribe()` **idempotente** e seguro inclusive se chamado durante um `Publish()` ou após `Stop()`.
- **Publicação (`Publish`):** permitida exclusivamente no estado `"Running"`. Valida `eventType`, `origin`, `payload` (via `contract.ValidatePayload`), `timestamp` e `id` antes de entregar de forma síncrona aos assinantes ativos na ordem de inscrição. Retorna `PublishResult`:
  - `Ok`: `true` quando a publicação e a entrega aos assinantes concluem sem falhas de assinantes (`FailedCount == 0`); `false` em erros pré-entrega ou quando algum assinante falha (`FailedCount > 0`).
  - `ObserverOk`: resultado separado da observação (`false` quando o `Observer` lança exceção; `true` caso contrário).
  - `Envelope`, `DeliveredCount`, `FailedCount` e `Errors` (lista congelada contendo erros de assinantes e eventual `OBSERVER_FAILED`).
- **Isolamento de falhas de assinantes e proteção do `ErrorReporter`:** cada assinante é executado em `pcall`. Se um assinante lançar exceção, o erro estruturado (`SUBSCRIBER_FAILED`, contendo `EventType`, `EventId`, `SubscriberId` e `Detail`) é reportado ao `ErrorReporter` injetável (padrão `warn(EventBus.FormatError(...))`, reservado para acoplamento ao logging da `ARC-006`) e **a entrega continua normalmente para os demais assinantes**. Todas as invocações ao `ErrorReporter` em todo o `EventBus` são igualmente protegidas por `pcall` (com fallback defensivo via `warn`) para que uma exceção no próprio reporter nunca interrompa a publicação nem a entrega aos demais assinantes.
- **Prevenção de vazamentos (`Stop`):** ao encerrar via `Stop()` (ou `GameCore:Stop()`), todas as inscrições ativas são marcadas inativas e removidas da memória (`GetSubscriberCount() == 0`).
- **Observação de eventos importantes (`Observer`):** ponto opcional `Observer(envelope, contract)` em `EventBusOptions` (por padrão invocado apenas quando `contract.Important == true`, ou em todos os eventos quando `ObserveAll = true`). **Não** implementa logging estruturado nem armazena histórico em memória; falhas no observador reportam `OBSERVER_FAILED` (em `Errors` e `ErrorReporter`) e marcam `ObserverOk = false` **sem** tornar `PublishResult.Ok = false` e sem sugerir repetição automática do evento, desde que a entrega aos assinantes tenha sucesso.
- **Testabilidade sem estado global:** cada `EventBus.new(options)` é isolada e aceita `Clock`, `IdGenerator`, `ErrorReporter` e `Observer` injetáveis.

---

## 4. Limitações Explícitas e Requisito de Durabilidade (`TDD §17`)

1. **Barramento estritamente síncrono e em memória:** esta entrega entrega eventos apenas dentro do processo do servidor local, de forma síncrona e volátil.
2. **Sem persistência, repetição durável ou deduplicação global:** conforme [`docs/TECHNICAL_DESIGN.md` §17](./TECHNICAL_DESIGN.md), **eventos críticos não podem depender apenas de uma mensagem temporária em memória sem registro durável**, e **eventos globais exigem estratégia de persistência, repetição segura e deduplicação**. Antes de qualquer uso em gameplay envolvendo consequências persistentes ou sincronização multi-servidor (`Persistence Service` na Fase 2, `World Service` na Fase 6, `Event Service` em fases futuras), esses eventos deverão adotar registro durável fora do escopo da `ARC-004`.
3. **Sem histórico em memória nem logging estruturado:** não há retenção de histórico de envelopes no `EventBus`; o acoplamento definitivo ao sistema de logging pertence à `ARC-006`.
4. **Escopos fora desta entrega:** configuração por ambiente e feature flags (`ARC-005`), logging estruturado (`ARC-006`) e políticas de segurança/autorização (`ARC-007`).
5. **Validação no Roblox Studio:** a lógica do `EventBus` e sua integração ao `GameCore` foram validadas em Lune (`tests/unit/event_bus.luau`); o boot atualizado em [`ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau) ainda depende de validação em sessão no Roblox Studio.
