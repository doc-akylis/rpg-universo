# NETWORKING — Comunicação Cliente-Servidor (`ARC-003`)

Este documento descreve a infraestrutura mínima de comunicação cliente-servidor implementada na **ARC-003**, alinhada ao [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (§3.2, §4, §14.3 e §19.2), ao [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md) (§4–§8) e ao [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) (§5).

> **Status da ARC-003:** `EM DESENVOLVIMENTO` — lógica pura, validação de contratos, transporte servidor/cliente com implementações falsas e build Rojo validados localmente; **ainda pendente validação no runtime do Roblox Studio** e revisão final antes de aprovação.

---

## 1. Visão Geral e Módulos Implementados

| Módulo | Camada (`ARCHITECTURE.md`) | Responsabilidade |
| --- | --- | --- |
| [`src/ReplicatedStorage/Shared/Contracts/NetworkContracts.luau`](../src/ReplicatedStorage/Shared/Contracts/NetworkContracts.luau) | `Shared` | Define tipos públicos (`export type`), valida contratos de endpoints com limites de tamanho obrigatórios, valida envelopes (`RequestId` com limite explícito) e payloads recursivamente (`ValidateEndpointContract`, `ValidateRequestId`, `ValidateRequestEnvelope`, `ValidatePayload`), constrói e valida respostas/erros padronizados (`Ok`, `Fail`, `IsValidResponse`, `FormatError`). |
| [`src/ServerScriptService/Core/NetworkServer.luau`](../src/ServerScriptService/Core/NetworkServer.luau) | `Networking` (servidor) | Registro explícito de endpoints, limitação de frequência configurável por endpoint e remetente, validação de entrada antes do handler, respostas/erros padronizados sem vazamento de detalhes internos e integração ao ciclo de vida do `GameCore` (`CreateService()`). |
| [`src/ServerScriptService/Core/RobloxNetworkTransport.luau`](../src/ServerScriptService/Core/RobloxNetworkTransport.luau) | `Networking` (adaptador servidor Roblox) | Garante a pasta `ReplicatedStorage/Remotes`, cria/vincula instâncias `RemoteEvent` exclusivamente para endpoints registrados e conecta `OnServerEvent`, `FireClient`, `FireAllClients` e `Players.PlayerRemoving`. |
| [`src/StarterPlayer/StarterPlayerScripts/Controllers/NetworkClient.luau`](../src/StarterPlayer/StarterPlayerScripts/Controllers/NetworkClient.luau) | `Client / Presentation` | Envia `RequestEnvelope` para endpoints registrados (com validação local apenas para feedback de UX) e recebe `NetworkResponse` padronizadas com descarte/reporte de mensagens fora do contrato. Aceita qualquer `ClientTransport` injetado (adaptador Roblox ou transporte falso em testes). |
| [`src/StarterPlayer/StarterPlayerScripts/Controllers/RobloxClientNetworkTransport.luau`](../src/StarterPlayer/StarterPlayerScripts/Controllers/RobloxClientNetworkTransport.luau) | `Networking` (adaptador cliente Roblox) | Descobre com segurança a pasta `ReplicatedStorage/Remotes` (validando `IsA("Folder")`), resolve cada `RemoteEvent` com tratamento explícito de ausência/tipo inválido, conecta `FireServer` e `OnClientEvent`, e gerencia desconexão individual e coletiva (`DisconnectAll`) de listeners. |
| [`src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau) | `Bootstrap` (servidor) | Compõe `RobloxNetworkTransport` + `NetworkServer` e registra `networkServer:CreateService()` no `GameCore` (`Init` → `Start` → `Stop` em `BindToClose`). |

> **Sem endpoints fictícios:** nesta etapa, nenhum endpoint de gameplay é registrado e nenhum método interno de serviço é exposto ao cliente. Apenas o container `ReplicatedStorage/Remotes` e a infraestrutura reutilizável de contratos, registro, validação, rate limit, transportes e despacho são preparados.

---

## 2. Escolha de Primitiva: `RemoteEvent` vs. `RemoteFunction`

- Esta entrega utiliza **exclusivamente `RemoteEvent`** (`Kind = "RemoteEvent"`) para comunicação assíncrona.
- Correlação entre solicitação e resposta assíncrona é suportada pelo campo opcional `RequestId` presente em `RequestEnvelope` e preservado em `NetworkResponse` (para endpoints `Bidirectional`), com tamanho obrigatoriamente limitado por `MaxRequestIdLength` no contrato do endpoint.
- **`RemoteFunction` não foi introduzida** por não existir necessidade concreta nesta entrega, evitando os riscos de bloqueio indefinido (`InvokeClient` / chamadas síncronas acopladas). Caso um caso de uso futuro exija `RemoteFunction`, a extensão deverá ser avaliada e registrada formalmente.

---

## 3. Contratos Compartilhados (`NetworkContracts`)

### 3.1. Contrato de Endpoint (`EndpointContract`) — Limites Explícitos Obrigatórios

Nenhum limite numérico padrão é inventado. Todo endpoint registrado no estado `"Idle"` (antes de `Init`) deve declarar:

- `Name`: identificador único não vazio (`^[%w_%-%.]+$`).
- `Kind`: `"RemoteEvent"`.
- `Direction`: `"ClientToServer" | "ServerToClient" | "Bidirectional"`.
- Para endpoints que recebem dados do cliente (`ClientToServer` e `Bidirectional`), **todos os limites abaixo são obrigatórios** (contratos sem limites são rejeitados com `INVALID_RATE_LIMIT` ou `INVALID_SCHEMA`):
  - `RateLimit`: `{ MaxRequests: number (>= 1 inteiro), WindowSeconds: number (> 0 finito) }`.
  - `RequestSchema`:
    - `MaxFields`: inteiro `>= 0` (limite de campos no payload raiz).
    - `MaxFieldNameLength`: inteiro `>= 0` (limite de tamanho para nomes de campos recebidos na raiz do payload; nomes declarados em `Fields` também devem respeitar esse limite).
    - `MaxRequestIdLength`: inteiro `>= 0` (`0` proíbe `RequestId`; `>= 1` limita o tamanho em caracteres do `RequestId` aceito no envelope e ecoado em erros).
    - `Fields`: mapa fechado de `{ [string]: PayloadFieldRule }` — chaves não declaradas são sempre rejeitadas (`AllowUnknownFields` não é aceito). Nomes de campos acima de `MaxFieldNameLength` (e chaves extras no `RequestEnvelope`) são rejeitados **antes** de qualquer interpolação e **nunca** são ecoados na resposta de erro ao cliente nem nos logs.

### 3.2. Regras por Tipo de Campo (`PayloadFieldRule`) e Validação Recursiva de Tabelas

Somente tipos declarados no contrato (`"string"`, `"number"`, `"boolean"`, `"table"`) são aceitos; qualquer valor de tipo não suportado (`function`, `userdata`, `thread`, `Instance`, etc.) é rejeitado com `INVALID_PAYLOAD`:

- **`string`:** exige `MaxLength` explícito (inteiro `>= 0`).
- **`number`:** rejeita sempre `NaN` e `±inf`; `Min`, `Max` e `IntegerOnly` são opcionais (`Min <= Max`).
- **`boolean`:** tamanho fixo.
- **`table`:** exige `MaxKeys` (inteiro `>= 0`), `MaxDepth` (inteiro `>= 1`) e **exatamente uma** das duas definições explícitas (tabelas aninhadas sem esquema/limites explícitos, esquemas cíclicos ou payloads cíclicos são sempre rejeitados):
  1. **Objeto estruturado (`Fields` + `MaxFieldNameLength`):** exige `MaxFieldNameLength` explícito (inteiro `>= 0`) para limitar o tamanho dos nomes de campos recebidos no objeto aninhado (sem ecoar nomes excessivos em erros/logs) e valida cada campo declarado em `Fields` recursivamente contra sua `PayloadFieldRule`, respeitando a profundidade efetiva decrescente.
  2. **Mapa/coleção tipada (`KeyType`, `ValueRule`):**
     - `KeyType`: `"string"` (exige `MaxKeyLength` inteiro `>= 0`, rejeitando chaves acima do limite sem ecoá-las) ou `"number"` (aceita apenas números finitos, com `KeyIntegerOnly`, `KeyMin`, `KeyMax` opcionais);
     - `ValueRule`: `PayloadFieldRule` validada recursivamente contra cada valor, respeitando a profundidade restante.

### 3.3. Envelope de Entrada (`RequestEnvelope`)

```luau
type RequestEnvelope = {
	Payload: { [string]: unknown },
	RequestId: string?,
}
```

Qualquer campo extra no envelope, `Payload` não-tabela, `RequestId` vazio ou acima de `MaxRequestIdLength` (ou presente quando `MaxRequestIdLength == 0`) é rejeitado com `INVALID_PAYLOAD`.

### 3.4. Resposta e Erro Padronizados (`NetworkResponse` / `NetworkError`)

```luau
type NetworkError = {
	Code: NetworkErrorCode,
	Endpoint: string?,
	Message: string,
	Detail: string?,
}

type NetworkResponse = {
	Ok: boolean,
	RequestId: string?,
	Data: unknown?,
	Error: NetworkError?,
}
```

Códigos padronizados (`NetworkErrorCode`): `INVALID_ENDPOINT`, `DUPLICATE_ENDPOINT`, `UNKNOWN_ENDPOINT`, `INVALID_STATE`, `INVALID_DIRECTION`, `INVALID_RATE_LIMIT`, `INVALID_SCHEMA`, `INVALID_SENDER`, `INVALID_PAYLOAD`, `RATE_LIMITED`, `HANDLER_FAILED`, `INVALID_RESPONSE`.

---

## 4. Fluxo Cliente-Servidor e Adaptador Cliente

```text
Cliente (NetworkClient + RobloxClientNetworkTransport)
  1. Valida localmente RequestId (MaxRequestIdLength) e Payload (feedback de UX)
  2. Resolve com seguranca ReplicatedStorage/Remotes (IsA("Folder")) e o RemoteEvent (IsA("RemoteEvent"))
     -> pasta/remote ausente ou tipo invalido: erro controlado via pcall -> NetworkResponse de falha
  3. Monta RequestEnvelope { Payload, RequestId? } e chama RemoteEvent:FireServer(envelope)
        │
        ▼
Servidor (RobloxNetworkTransport -> NetworkServer:HandleIncoming)
  4. Verifica estado == "Running", endpoint registrado e direcao permitida
  5. Identifica remetente autenticado pelo motor (Player.UserId) -> rejeita INVALID_SENDER
  6. Aplica rate limit configuravel do endpoint (janela deslizante por endpoint + remetente)
     -> excedeu: reporta e retorna Fail("RATE_LIMITED", ...) sem chamar o handler
        (so ecoa RequestId se estiver dentro de MaxRequestIdLength)
  7. Valida RequestEnvelope (incluindo MaxRequestIdLength) e Payload recursivamente contra RequestSchema
     (limites de entradas, profundidade, chaves, tipos suportados, NaN/infinito, ciclos)
     -> invalido: reporta e retorna Fail("INVALID_PAYLOAD", ...) sem chamar o handler
  8. Executa handler explicito do endpoint via pcall
     -> excecao: reporta detalhe completo no servidor via ErrorReporter e devolve ao cliente
        Fail("HANDLER_FAILED", ...) sem expor stack trace interno
  9. Valida que o retorno do handler respeita NetworkResponse (preservando RequestId)
 10. Se Direction == "Bidirectional", envia NetworkResponse via FireClient
        │
        ▼
Cliente (RobloxClientNetworkTransport.OnClientEvent -> NetworkClient:OnMessage)
 11. Valida NetworkContracts.IsValidResponse(rawMessage) antes de entregar ao listener
```

### Descoberta segura e desconexão no cliente (`RobloxClientNetworkTransport`)

- Em runtime Roblox, `RobloxClientNetworkTransport.new(options?)` usa `game:GetService("ReplicatedStorage")` por padrão; em testes unitários, aceita `options.RootContainer` (container falso) além de `NetworkClient.new(...)` continuar aceitando qualquer `ClientTransport` falso.
- Se `options.WaitTimeoutSeconds` não for fornecido, a descoberta usa `FindFirstChild` sem bloquear o cliente; quando configurado explicitamente (`> 0`), usa `WaitForChild(nome, timeout)` (sem timeout numérico inventado).
- Remotes ou pasta `Remotes` ausentes (ou de classe diferente de `Folder` / `RemoteEvent`) geram erro controlado capturado pelo `NetworkClient`, sem derrubar o cliente.
- Cada inscrição em `OnMessage` retorna uma função `disconnect()` idempotente; `NetworkClient:DisconnectAll()` e `RobloxClientNetworkTransport:DisconnectAll()` encerram todas as conexões `OnClientEvent` ativas.

---

## 5. Limites de Segurança e Divisão `ARC-003` × `ARC-007`

| Escopo | Tarefa responsável | O que cobre |
| --- | --- | --- |
| **Infraestrutura e mecanismo genérico de rede** | **`ARC-003`** *(em desenvolvimento)* | Contratos compartilhados com limites obrigatórios, registro explícito de `RemoteEvent`, validação recursiva de envelope e payload (tipos, profundidade, quantidade de entradas, tamanho de strings e `RequestId`, rejeição de `NaN`/infinito/ciclos/campos desconhecidos/tipos não suportados), respostas e erros padronizados sem vazamento de detalhes internos, **mecanismo genérico de limitação de frequência configurável por endpoint** e adaptadores servidor/cliente. |
| **Políticas de segurança e autorização** | **`ARC-007`** *(pendente)* | Políticas operacionais de segurança, verificação de permissões/papéis/titularidade, proteção de operações sensíveis, auditoria de abuso/penalidades, validações de estado e contexto específicas de gameplay e definição das políticas de limites por categoria de operação. |

### Limites atuais e pendências da `ARC-003`

1. **Validação no runtime do Roblox Studio ainda pendente:** a lógica pura (`NetworkContracts`, `NetworkServer`, `NetworkClient`, `RobloxClientNetworkTransport` com container falso e integração com `GameCore`) está validada em Lune (`tests/unit/networking.luau`); porém a execução real em sessão no Roblox Studio (`ServerBootstrap`, `RobloxNetworkTransport`, criação de `ReplicatedStorage/Remotes`, `FireServer` e `OnClientEvent` reais) **ainda não foi executada**, mantendo a `ARC-003` como `EM DESENVOLVIMENTO` (não aprovada).
2. **Sem autorização de domínio:** `NetworkServer` valida remetente, frequência e formato estrutural, mas não verifica permissões de conta/slot/cargo nem regras de estado de jogo (responsabilidade da `ARC-007` e de cada serviço autoritativo).
3. **Sem logging estruturado definitivo, eventos internos ou configuração de ambientes:** pertencem respectivamente à `ARC-006`, `ARC-004` e `ARC-005`.
