# ARCHITECTURE — Infraestrutura Base (Fase 0) e Referência de Evolução (Fase 1+)

> **Escopo (`CONT-003` resolvido):** Este documento descreve a **infraestrutura provisória de bootstrap da Fase 0** atualmente presente em `src/` e registra sua transição planejada para a **arquitetura definitiva da Fase 1+**, definida em [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (§3 e §4). Nenhuma pasta ou módulo vazio adicional será criado antes da respectiva implementação.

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

## 4. Fronteiras de Segurança e Responsabilidade

1. **Autoridade no Servidor:** toda regra crítica de estado, validação de ações, persistência, combate, economia, sorteios e compras pertence exclusivamente ao servidor (`ServerScriptService`).
2. **Isolamento de Persistência (`DIV-005`):** apenas `Services/Persistence/` orquestra acesso aos adaptadores de `Infrastructure/` (`DataStoreAdapter`, `MemoryStoreAdapter`, `ProfileRepository`, `TransactionRepository`); serviços de gameplay nunca acessam DataStore diretamente.
3. **Cliente não confiável:** `StarterPlayerScripts` cuida de entrada e apresentação; todo dado vindo do cliente passa por validação de origem, tipo, tamanho, permissão, rate limiting e estado no servidor.
4. **Código Compartilhado Puro:** `ReplicatedStorage` nunca contém segredos nem lógica exclusiva do servidor.
5. **Sem Knit:** conforme [ADR 0001](./decisions/0001-toolchain-rokit-e-fundacao-fase-0.md), o projeto não utiliza Knit como framework central.

---

## 5. Diretórios Fora do `DataModel`

- `docs/` — GDD, Roadmap, TDD, governança, relatórios e índice único de ADRs em [`docs/decisions/README.md`](./decisions/README.md).
- `assets/` — Fontes de arte, áudio, modelos, animações e referências antes da importação controlada no Studio.
- `tests/` — Testes unitários executáveis em Lune (`tests/unit/`), testes de integração (`tests/integration/`) e cenários (`tests/scenarios/`).
- `tools/` — Scripts auxiliares para Blender (`tools/blender/`), geração (`tools/generation/`) e validação (`tools/validation/`).
- `build/` (ignorado no Git) — Artefatos descartáveis gerados localmente por `rojo build`.
