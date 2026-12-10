# TEST_STRATEGY — Estratégia de Testes e Limites de Runtime

Este documento define como os testes são organizados, quais validações podem ser executadas fora do Roblox Studio via **Lune** e quais exigem obrigatoriamente o **runtime do Roblox Studio**.

> **Princípio de honestidade técnica:** nunca declarar testes de runtime Roblox como executados no GitHub Actions ou no Lune se eles não tiverem rodado em um ambiente compatível com a engine Roblox.

---

## 1. Estrutura de Diretórios (`tests/`)

```text
tests/
├── unit/           # Testes unitários e smoke tests executáveis fora do motor (Lune)
├── integration/    # Testes de integração cliente-servidor e serviços Roblox (Roblox Studio)
└── scenarios/      # Roteiros de validação funcional, multiplayer e regressão (Roblox Studio)
```

---

## 2. Matriz de Execução: Lune vs. Roblox Studio

### A. Testes executáveis fora do motor (Lune — local e CI)

Podem e devem ser automatizados com `lune run ...`:

- Lógica pura em Luau (`--!strict`): cálculos matemáticos, tabelas de regras puras, máquinas de estado isoladas, validadores de esquema, parsers, serialização/desserialização.
- Integridade estrutural do repositório e configurações (`default.project.json`, `rokit.toml`, `wally.toml`, `selene.toml`, `.stylua.toml`).
- Verificações de segurança estática: detecção de arquivos proibidos e padrões de segredos (`tools/validation/validate_repo.luau`).
- Invariantes de contratos de dados que não dependam de instâncias ou serviços ativos da engine Roblox.
- Inspeção estática de arquivos `.rbxl`/`.rbxlx` gerados pelo Rojo (quando pertinente via `@lune/roblox`, sabendo que `@lune/roblox` manipula a árvore de instâncias em disco e **não** simula o motor de jogo em tempo real).

### B. Testes que EXIGEM o runtime do Roblox Studio

**Não** podem ser substituídos por Lune e **não** devem ser simulados falsamente no CI:

- **Replicação e rede real:** `RemoteEvent`, `RemoteFunction`, `UnreliableRemoteEvent`, replicação de atributos e `CollectionService` entre servidor e múltiplos clientes (Local Server no Studio).
- **Física e colisão:** `BasePart`, `AssemblyLinearVelocity`, `Raycast`, `Shapecast`, constraints, `Humanoid` e movimentação de personagens.
- **Renderização, UI e câmera:** `ScreenGui`, `Camera`, `Lighting`, `Terrain`, `ParticleEmitter`, efeitos visuais e animações (`Animator`, `AnimationTrack`).
- **Serviços exclusivos da plataforma:** `DataStoreService`, `MemoryStoreService`, `MessagingService`, `PolicyService`, `TextService`, `TeleportService`, `MarketplaceService`, `Players`.
- **Desempenho e memória reais:** MicroProfiler, uso de rede (KB/s), taxa de quadros e comportamento sob múltiplos jogadores simultâneos.

---

## 3. Testes Disponíveis na Fase 0

| Arquivo | Runtime | Objetivo | Comando |
| --- | --- | --- | --- |
| `tests/unit/environment_smoke.luau` | Lune `0.11.2` | Valida execução de Luau estrito, módulo `ProjectInfo`, `default.project.json`, `rokit.toml` e `wally.toml` | `lune run tests/unit/environment_smoke.luau` |
| `tools/validation/validate_repo.luau` | Lune `0.11.2` | Valida árvore de diretórios, arquivos obrigatórios, configs TOML/JSON, arquivos proibidos e padrões de segredo | `lune run tools/validation/validate_repo.luau` |

---

## 4. Evolução Planejada (Fase 1+)

- Quando módulos de lógica de domínio forem introduzidos, manter a lógica pura desacoplada dos serviços Roblox sempre que possível para maximizar cobertura em `tests/unit/` (Lune).
- Avaliar um runner de testes Luau leve e ativamente mantido apenas quando o volume de testes justificar a dependência (registrando a avaliação em `docs/DEPENDENCIES.md`).
- Documentar critérios de aceitação manuais/automatizados para sessões de teste no Roblox Studio em `tests/integration/` e `tests/scenarios/`.
