# ARCHITECTURE — Infraestrutura Base (Fase 0) e Estrutura Modular (Fase 1+)

> **Escopo (`CONT-003` resolvido · `ARC-001`):** Este documento descreve a **infraestrutura provisória de bootstrap da Fase 0** atualmente presente em `src/`, registra sua transição planejada para a **arquitetura definitiva da Fase 1+** definida em [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (§3, §4, §4.1, §5 e §6) e formaliza as fronteiras de módulos, regras de dependência, contratos e prevenção de ciclos da **ARC-001**. Nenhuma pasta ou módulo vazio adicional será criado antes da respectiva implementação.

---

## 1. Separação de Ambientes

| Ambiente | Responsabilidade |
| --- | --- |
| **Antigravity IDE (Windows)** | Desenvolvimento primário em Luau, versionamento Git, formatação (StyLua), análise estática (Selene), tipagem (Luau LSP), scripts auxiliares e testes fora do motor (Lune), build Rojo. |
| **Roblox Studio** | Sincronização local via Rojo (`rojo serve`), validação visual, física, animações, replicação cliente-servidor, testes de integração no runtime Roblox e publicação futura (quando autorizada). |
| **GitHub Actions (CI)** | Validação independente de formatação, análise estática, integridade estrutural, verificação de segredos, testes Lune e build `.rbxlx` auditável. |

---

## 2. Estrutura Provisória de Bootstrap da Fase 0 (`default.project.json` atual)

A árvore atualmente mapeada em [`default.project.json`](../default.project.json) existe exclusivamente para validar o build Rojo, o `sourcemap.json`, o Selene, o StyLua e o Luau LSP durante a **Fase 0**, **não** constituindo a arquitetura final do jogo:

```text
DataModel (rpg-universo — bootstrap provisório da Fase 0)
├── ReplicatedStorage/
│   ├── Shared/       -> src/ReplicatedStorage/Shared      (vazio / .gitkeep)
│   ├── Packages/     -> src/ReplicatedStorage/Packages    (vazio / .gitkeep)
│   └── Config/       -> src/ReplicatedStorage/Config      (ProjectInfo.luau)
│
├── ServerScriptService/ -> src/ServerScriptService        (11 pastas vazias provisórias de bootstrap)
│   ├── Core/, Character/, Personality/, NPC/, World/, Economy/,
│   ├── Combat/, Quest/, Dungeon/, Social/, Persistence/
│
├── ServerStorage/    -> src/ServerStorage                 (vazio / .gitkeep)
│
└── StarterPlayer/
    └── StarterPlayerScripts/ -> src/StarterPlayer/StarterPlayerScripts (vazio / .gitkeep)
```

---

## 3. Arquitetura Definitiva (Fase 1+) e Plano de Migração Física (`CONT-003` / `DIV-005`)

A **referência arquitetural definitiva** para a Fase 1 em diante é a estrutura em 4 camadas (`Presentation`, `Networking`, `Game Services`, `Infrastructure`) especificada em [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (§3 e §4).

A migração física ocorrerá **somente a partir da Fase 1**, conforme cada sistema for efetivamente implementado:

| Diretório da Fase 0 | Classificação | Destino / Ação na Fase 1+ |
| --- | --- | --- |
| `src/ReplicatedStorage/Shared/` | **Mantido** | Receberá `Types/`, `Contracts/`, `Constants/`, `Config/`, `Utilities/` sob demanda. |
| `src/ReplicatedStorage/Packages/` | **Mantido** | Mantido até remapeamento para `Packages/` do Wally ao adotar o primeiro pacote compartilhado. |
| `src/ReplicatedStorage/Config/` | **Movido** *(pasta original removida após migração)* | Mover `ProjectInfo.luau` para `src/ReplicatedStorage/Shared/Config/` na Fase 1, atualizando `default.project.json` e `tests/unit/environment_smoke.luau`. |
| `src/ServerScriptService/Core/` | **Mantido** | Receberá o núcleo da Fase 1 (`ARC-002`, `ARC-004`, `ARC-006`). |
| `src/ServerScriptService/{Persistence,Character,Personality,NPC,World,Quest,Combat,Dungeon,Social,Economy}/` | **Removidos por estarem vazios na Fase 0 → Recriados sob `src/ServerScriptService/Services/` na fase correspondente** | `Services/Persistence/` (Fase 2), `Services/Character/` (Fase 3), `Services/Personality/` (Fase 4), `Services/NPC/` (Fase 5), `Services/World/` com `Organizations/` e `EnvironmentCycle/` (Fase 6), `Services/Quest/` (Fase 7), `Services/Combat/` com `DeathResolver` (Fase 8), `Services/Dungeon/` (Fase 9), `Services/Social/` (Fase 10), `Services/Economy/` (Fase 11). |
| `src/ServerStorage/` | **Mantido** | Receberá `Assets/`, `Templates/`, `ServerOnlyData/` sob demanda. |
| `src/StarterPlayer/StarterPlayerScripts/` | **Mantido** | Receberá `Bootstrap/`, `Controllers/`, `UI/`, `Presentation/` a partir da Fase 1. |
| *(Renomeações)* | **Nenhuma** | Nenhuma pasta da Fase 0 exige renomeação de nome-base; apenas reorganização hierárquica sob `Shared/` e `Services/`. |

Diretórios novos previstos no TDD (`Remotes/`, `Bootstrap/`, `Services/`, `Infrastructure/`, `Jobs/`, `Companion/`, `Progression/`, `Inventory/`, `Event/`, `Monetization/`) **não existem na Fase 0** e só serão criados quando houver implementação correspondente.

---

## 4. Estrutura Modular e Responsabilidades (`ARC-001` · TDD §3 e §4)

A estrutura definitiva da Fase 1+ organiza o código em cinco blocos complementares — o núcleo compartilhado (`Shared`) e as quatro camadas do TDD §3 (`Client / Presentation`, `Networking`, `Game Services` e `Infrastructure`). Nenhum serviço ou diretório novo é introduzido além do previsto no TDD §3 e §4; cada diretório só é criado quando sua implementação iniciar.

| Bloco / Camada | Localização definitiva (`TDD §4`) | Responsabilidades delimitadas | Fora do escopo |
| --- | --- | --- | --- |
| **`Shared`** | `src/ReplicatedStorage/Shared/` (`Types/`, `Contracts/`, `Constants/`, `Config/`, `Utilities/`) e `src/ReplicatedStorage/Packages/` | Tipos públicos (`export type`), contratos/schemas de comunicação e de módulos, constantes não sensíveis, configurações compartilháveis, utilitários puros/determinísticos e pacotes compartilhados aprovados (Wally). | Segredos, regras autoritativas exclusivas do servidor, estado mutável global, persistência ou acesso a serviços exclusivos do servidor. |
| **`Client / Presentation`** | `src/StarterPlayer/StarterPlayerScripts/` (`Bootstrap/`, `Controllers/`, `UI/`, `Presentation/`) | Experiência local do jogador: entrada, UI, câmera, animações, VFX, áudio e apresentação de personagem, combate, mundo e diálogos (`Input`, `UI`, `Camera`, `Animation`, `VFX`, `Audio Controllers` e `Character/Combat/World/Dialogue Presentation`). Solicita ações via `Networking` e renderiza estado replicado. | Autoridade sobre regras de negócio, dano, sorteios, inventário, economia, compras, missões, reputação, persistência ou permissões. |
| **`Networking`** | `src/ReplicatedStorage/Remotes/` e adaptadores de entrada/saída cliente-servidor | Fronteira contratual entre cliente e servidor: registro de `RemoteEvents`/`RemoteFunctions`, validação de origem/tipo/tamanho/payload, rate limiting, despacho de respostas e replicação de estado de rede (`TDD §3.2`). *(Implementação de remotes e proteção pertencem a `ARC-003` e `ARC-007`.)* | Regras de negócio de gameplay, acesso direto a `DataStore`/`MemoryStore` ou exposição de operações internas de serviços sem contrato. |
| **`Game Services`** | `src/ServerScriptService/Services/` *(orquestrados por `Bootstrap/`, `Core/` e `Jobs/`, apoiados por `src/ServerStorage/`)* | Camada de aplicação autoritativa com os 15 serviços definidos no TDD §3.3 e §4: `Persistence`, `Character`, `Personality`, `NPC`, `Companion`, `World` (com submódulos `Organizations/` e `EnvironmentCycle/`), `Quest`, `Combat` (com submódulo `DeathResolver`), `Progression` *(conceito lógico provisório conforme `ADR 0007`)*, `Dungeon`, `Economy`, `Inventory`, `Social`, `Event` e `Monetization`. Coordena regras de negócio e estado autoritativo. `Services/Persistence/` é o ponto único de orquestração de perfis, slots, sessões e migrações sobre `Infrastructure/`. | Detalhes de UI/câmera/VFX do cliente e chamadas diretas a APIs de persistência fora de `Services/Persistence/`. |
| **`Infrastructure`** | `src/ServerScriptService/Infrastructure/` | Recursos técnicos e adaptadores de baixo nível previstos no TDD §3.4: `DataStore Adapter`, `MemoryStore Adapter`, `Messaging Adapter`, `Teleport Adapter`, `Profile Repository`, `Transaction Repository`, `Logging`, `Metrics`, `Configuration`, `Time Provider`, `Random Provider` e `Serialization`. | Regras de negócio de gameplay, conhecimento de `Game Services`, `Networking` ou `Client / Presentation`. |

> **Apoio estrutural no servidor (`TDD §4` e §5.3):** `Bootstrap/` realiza composição e inicialização ordenada; `Core/` concentra primitivas centrais da fundação arquitetural (`ARC-002`, `ARC-004`, `ARC-006`); `Jobs/` agenda execuções periódicas sobre contratos de `Game Services`; `ServerStorage/` (`Assets/`, `Templates/`, `ServerOnlyData/`) guarda ativos e dados exclusivos do servidor.

---

## 5. Limites entre Lógica Compartilhada, Servidor Exclusivo e Apresentação do Cliente

| Fronteira | Contêineres Roblox | O que pode existir aqui | Regra de isolamento |
| --- | --- | --- | --- |
| **Lógica compartilhada** | `ReplicatedStorage/Shared/`, `ReplicatedStorage/Packages/` | Definições de tipos, contratos de entrada/saída, constantes públicas, tabelas de configuração não sensíveis e funções puras (cálculos/validações reutilizáveis sem efeito colateral). | Todo conteúdo em `ReplicatedStorage` é replicado ao cliente; nunca armazenar segredos, chaves, parâmetros antifraude privados ou estado autoritativo. |
| **Lógica exclusiva do servidor** | `ServerScriptService/`, `ServerStorage/` | Regras de negócio autoritativas, validação final de requisições, gestão de sessões/slots, combate, inventário, economia, compras, sorteios, progressão, NPCs, mundo, persistência e dados/templates privados. | Única fonte de verdade do jogo. Toda validação crítica e toda escrita em serviços Roblox server-side (`DataStoreService`, `MemoryStoreService`, `MessagingService`, `TeleportService`, `MarketplaceService`, `PolicyService`) ocorrem exclusivamente aqui. |
| **Apresentação do cliente** | `StarterPlayer/StarterPlayerScripts/` | Controles de entrada, interface, câmera, animações, VFX, áudio, feedback visual e leitura de estado replicado pelo servidor. | Cliente é sempre não confiável. Validações locais servem apenas para responsividade/UX e nunca substituem a validação autoritativa no servidor. |

---

## 6. Regras de Dependência entre Módulos (`ARC-001`)

### 6.1. Direção permitida das dependências

As dependências seguem fluxo acíclico das camadas externas/orquestradoras para camadas de contrato e infraestrutura:

```text
Client / Presentation ──► Networking (fronteira cliente) ──┐
          │                                                ├──► Shared (Types, Contracts, Constants, Config, Utilities, Packages)
          └────────────────────────────────────────────────┘

Bootstrap / Jobs (servidor) ──► Core / Networking / Game Services / Infrastructure / Shared
Networking (servidor)       ──► Game Services (contratos públicos) / Shared
Game Services               ──► Shared / Core / outros Game Services (contratos públicos, DAG) / Services/Persistence / Infrastructure (abstrações técnicas permitidas) / ServerStorage
Services/Persistence        ──► Infrastructure (adaptadores e repositórios de armazenamento) / Shared
Infrastructure              ──► Shared / APIs nativas Roblox
Shared                      ──► apenas módulos internos de Shared (DAG) e Packages aprovados
```

### 6.2. Dependências proibidas

1. **`Shared` → qualquer camada acima ou de runtime exclusivo:** `Shared` nunca importa `ServerScriptService`, `ServerStorage`, `StarterPlayerScripts` nem instâncias concretas de `Remotes/`.
2. **`Client / Presentation` → servidor:** o cliente nunca depende de `ServerScriptService`, `ServerStorage` ou `Infrastructure` do servidor, nem muta estado autoritativo localmente.
3. **`Infrastructure` → aplicação/rede/cliente:** adaptadores de `Infrastructure/` nunca importam `Game Services`, `Networking` ou `Client / Presentation`.
4. **`Game Services` → cliente ou internos de outro serviço:** serviços nunca dependem de `StarterPlayerScripts` nem acessam arquivos privados/estado interno de outro serviço fora do contrato público.
5. **Bypass de persistência (`DIV-005` / TDD §6.6):** nenhum `Game Service` (exceto `Services/Persistence/`) pode depender diretamente de `DataStoreService`, `MemoryStoreService`, `DataStore Adapter`, `MemoryStore Adapter`, `Profile Repository` ou `Transaction Repository`.
6. **Bypass de autoridade de domínio (`TDD §6`):** nenhum serviço pode alterar diretamente saldos/estoques fora dos contratos do `Economy Service` ou executar mutações sob responsabilidade de outro serviço proprietário (ex.: `Personality Service` executando ações gerais do personagem).
7. **Ciclos, estado global implícito e Knit:** são proibidos `require` circulares, acoplamento via `_G`/`shared` sem ADR aprovado e adoção de Knit (`ADR 0001`).

---

## 7. Contratos entre Módulos (`ARC-001` · TDD §5 e §6)

Todo módulo exposto a outros módulos ou camadas deve publicar uma interface clara em Luau (`--!strict`) com contrato documentado contendo obrigatoriamente:

1. **Módulo responsável (proprietário):** identificação explícita do serviço ou módulo que detém autoridade sobre o domínio, implementa o contrato e controla sua evolução.
2. **Tipos de entrada e saída (`export type`):** assinaturas explícitas para parâmetros, retornos e payloads (evitando `any` sem justificativa e tabelas arbitrárias sem esquema), acompanhadas das pré-condições e invariantes exigidas.
3. **Erros e estados esperados:** enumeração explícita dos estados válidos (pré e pós-condição) e dos códigos/estruturas de erro retornados em falhas previsíveis — nunca silenciar exceções com `pcall` vazio.

**Organização dos contratos (`TDD §4` e §5):**

- Contratos compartilhados entre cliente e servidor ou entre múltiplos serviços residem em `ReplicatedStorage/Shared/Contracts/` e `ReplicatedStorage/Shared/Types/`.
- Tipos restritos a um único serviço residem em `<Modulo>Types.luau` dentro da pasta do serviço (seguindo, conforme a complexidade real e sem criar arquivos vazios, os papéis recomendados no TDD §5: `Service`, `Repository`, `Validator`, `Factory`, `Types`, `Tests`).

---

## 8. Prevenção de Dependências Circulares (`ARC-001` · TDD §5.2 e §17)

Para manter o grafo de dependências estritamente acíclico (DAG) conforme o projeto cresce:

1. **Hierarquia unidirecional entre camadas:** nenhuma camada inferior referencia uma camada superior (`Shared` ← `Infrastructure` ← `Game Services` ← `Networking` ← `Client / Presentation`).
2. **Separação de tipos e contratos em `Shared/`:** quando dois módulos precisarem dos mesmos tipos ou interfaces, os `export type` devem ser extraídos para `Shared/Types/` ou `Shared/Contracts/` em vez de criar `require` cruzado.
3. **Injeção explícita de dependências (`TDD §5.2`):** serviços recebem suas dependências explicitamente na composição (`Bootstrap/`), em ordem topológica, evitando `require` mútuo direto entre serviços.
4. **Eventos internos para reações transversais (`TDD §17`):** quando um serviço precisar reagir a fatos produzidos por outro sem acoplamento bidirecional, a integração deve ocorrer via publicação/inscrição de eventos internos *(a implementar em `ARC-004`)*.
5. **Coesão sob o serviço proprietário:** submódulos fortemente ligados ao mesmo domínio permanecem dentro do serviço dono (ex.: `World/Organizations/` e `World/EnvironmentCycle/` sob `World Service`; `Combat/DeathResolver` sob `Combat Service`, conforme TDD §6.4).
6. **Refatoração antes do ciclo:** caso dois módulos `A` e `B` precisem depender mutuamente, o contrato comum deve ser extraído para `Shared/` ou a coordenação movida para um nível/serviço orquestrador antes da implementação.

---

## 9. Resumo das Fronteiras de Segurança e Governança

1. **Autoridade no Servidor:** toda regra crítica de estado, validação de ações, persistência, combate, economia, sorteios e compras pertence exclusivamente ao servidor (`ServerScriptService`).
2. **Isolamento de Persistência (`DIV-005`):** apenas `Services/Persistence/` orquestra acesso aos adaptadores de armazenamento de `Infrastructure/`; serviços de gameplay nunca acessam DataStore diretamente.
3. **Cliente não confiável:** `StarterPlayerScripts` cuida de entrada e apresentação; todo dado vindo do cliente passa por validação de origem, tipo, tamanho, permissão, rate limiting e estado no servidor.
4. **Código Compartilhado Puro:** `ReplicatedStorage` nunca contém segredos nem lógica exclusiva do servidor.
5. **Sem Knit:** conforme [ADR 0001](./decisions/0001-toolchain-rokit-e-fundacao-fase-0.md), o projeto não utiliza Knit como framework central.

---

## 10. Diretórios Fora do `DataModel`

- `docs/` — GDD, Roadmap, TDD, governança, relatórios e índice único de ADRs em [`docs/decisions/README.md`](./decisions/README.md).
- `assets/` — Fontes de arte, áudio, modelos, animações e referências antes da importação controlada no Studio.
- `tests/` — Testes unitários executáveis em Lune (`tests/unit/`), testes de integração (`tests/integration/`) e cenários (`tests/scenarios/`).
- `tools/` — Scripts auxiliares para Blender (`tools/blender/`), geração (`tools/generation/`) e validação (`tools/validation/`).
- `build/` (ignorado no Git) — Artefatos descartáveis gerados localmente por `rojo build`.
