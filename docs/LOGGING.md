# LOGGING — Logging Estruturado, Erros e Diagnóstico (`ARC-006`)

Este documento descreve o sistema de logging estruturado, contexto de erros, rastreamento de operações e ferramentas administrativas de desenvolvimento implementado na **ARC-006**, alinhado ao [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) (§5) e ao [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (§3.4, §19.3 e §20.4).

---

## 1. Módulos Implementados

| Módulo | Camada | Responsabilidade |
| --- | --- | --- |
| [`src/ServerScriptService/Core/Logger.luau`](../src/ServerScriptService/Core/Logger.luau) | `Core` (servidor) | Logs estruturados imutáveis (`LogEntry`), 5 níveis de severidade (`Debug`, `Info`, `Warn`, `Error`, `Critical`), `ErrorContext`, sanitização/redação automática de chaves sensíveis e padrões de segredo, rastreamento de operações (`StartOperation` / `TraceOperation`), ring buffers limitados e adaptadores para `GameCore`, `EventBus` e `NetworkServer`. |
| [`src/ServerScriptService/Core/DevDiagnostics.luau`](../src/ServerScriptService/Core/DevDiagnostics.luau) | `Core` (servidor) | Ferramenta administrativa de diagnóstico em desenvolvimento/teste: coleta snapshot congelado de saúde (`GameCore`, `NetworkServer`, `EventBus`, contadores/logs/traces recentes) com bloqueio estrito em `Production` (`DIAGNOSTICS_DISABLED`) e suporte a autorizador injetável (`ARC-007`). |
| [`src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau) | `Bootstrap` (servidor) | Constrói `Logger.FromConfig(configSnapshot)`, conecta os reporters de `GameCore`, `EventBus` e `NetworkServer`, liga o `Observer` de eventos importantes conforme feature flag e rastreia `ServerBoot` e `ServerShutdown`. |

---

## 2. Níveis de Severidade e Uso no Roblox

| Nível | Severidade | Saída nativa Roblox | Padrão mínimo por ambiente (`ARC-005`) |
| --- | --- | --- | --- |
| `Debug` | 1 | `print` | `Development` |
| `Info` | 2 | `print` | `Test` |
| `Warn` | 3 | `warn` | `Production` |
| `Error` | 4 | `warn` | Todos |
| `Critical` | 5 | `warn` | Todos |

- O `Logger` **nunca** invoca `error()` durante o registro de logs: todas as chamadas a `print`, `warn` e sinks customizados são protegidas por `pcall`. Falhas de sink são contabilizadas em `GetCounts().SinkFailures` sem interromper o servidor nem outros sinks.
- `Logger.FromConfig(configSnapshot)` aplica automaticamente os parâmetros centralizados da `ARC-005` (`MinLevel`, `MaxBufferEntries`, `MaxMessageLength`, `MaxContextDepth`, `MaxContextKeys`, `AllowTraceRecording`, `MaxRecentTraces` e a feature flag `EnableOperationTracing`).

---

## 3. Sanitização e Segurança dos Logs (`TDD §19.3`)

- **Redação por chave:** qualquer campo cujo nome contenha termos sensíveis (`password`, `passwd`, `secret`, `token`, `apikey`, `api_key`, `cookie`, `roblosecurity`, `authorization`, `credential`, `privatekey`, `private_key`, `sessionid`, `session_id`, case-insensitive) é substituído por `"[REDACTED]"`.
- **Redação por valor:** strings contendo padrões literais de credenciais (cookie Roblox, GitHub PATs, AWS Access Key, cabeçalho PEM) são substituídas por `"[REDACTED_SECRET]"`.
- **Limites de proteção:** strings são normalizadas em linha única e truncadas a `MaxMessageLength`; tabelas de contexto respeitam `MaxContextDepth`, `MaxContextKeys`, proteção contra ciclos (`"[CYCLE]"`) e marcação segura para valores não serializáveis (`"[function]"`, `"[userdata]"`).

---

## 4. Rastreamento de Operações e Integração

- **`StartOperation` / `TraceOperation`:** gera `TraceId` único, mede duração em milissegundos via relógio monotônico injetável (`os.clock` por padrão), registra `Started` → `Succeeded` ou `Failed` (com `ErrorContext`) de forma idempotente e armazena traces recentes no ring buffer somente quando `AllowTraceRecording` e `EnableOperationTracing` estiverem ativos (desligado em `Production`).
- **Integrações nativas:**
  - `GameCore`: `CreateGameCoreErrorReporter()` (promove `SERVICE_INIT_FAILED` e `SERVICE_START_FAILED` para `Critical`) e injeção de `Logger` em `ServiceContext.Logger`.
  - `EventBus`: `CreateEventBusErrorReporter()` e `CreateEventBusObserver()` para eventos marcados como `Important = true`.
  - `NetworkServer`: `CreateNetworkErrorReporter()` (classifica violações de cliente como `Warn` e falhas internas como `Error`) e `OperationObserver` opcional para rastreamento em `Development`.
