# CONFIGURATION — Sistema Central de Configuração e Feature Flags (`ARC-005`)

Este documento descreve a arquitetura de configuração implementada na **ARC-005**, alinhada ao [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) (§5), ao [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) (§3.4, §4) e ao [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md) (§4–§8).

---

## 1. Módulos e Separação de Fronteiras

| Módulo | Contêiner Roblox | Visibilidade | Responsabilidade |
| --- | --- | --- | --- |
| [`src/ReplicatedStorage/Shared/Config/SharedConfig.luau`](../src/ReplicatedStorage/Shared/Config/SharedConfig.luau) | `ReplicatedStorage/Shared/Config` | Compartilhado (cliente + servidor) | Tipos públicos (`EnvironmentName`, `FeatureFlagDefinition`, `SharedConfigSnapshot`), parâmetros públicos não sensíveis (`ProjectName`, `Runtime`, `RemotesFolderName`, `SupportedLocales` alinhado à `DEC-020`), validação de flags, `BuildPublicSnapshot`, `IsFeatureEnabled` e `DeepFreezeCopy`. |
| [`src/ServerStorage/ServerOnlyData/ServerConfigDefinitions.luau`](../src/ServerStorage/ServerOnlyData/ServerConfigDefinitions.luau) | `ServerStorage/ServerOnlyData` | Exclusivo do servidor | Definições declarativas e congeladas de `PlaceMappings`, perfis `Development`, `Test` e `Production` (`Logging`, `Diagnostics`, `Security`, `Networking`) e catálogo tipado de feature flags (`ServerOnly` e `Shared`). |
| [`src/ServerScriptService/Core/ServerConfig.luau`](../src/ServerScriptService/Core/ServerConfig.luau) | `ServerScriptService/Core` | Exclusivo do servidor | Resolução *fail-safe* de ambiente, validação rigorosa de definições/overrides, bloqueio de padrões literais de segredos, congelamento profundo (`table.freeze`), consulta clara de parâmetros/flags e geração de snapshot público filtrado (`GetPublicConfig`). |
| [`src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau`](../src/ServerScriptService/Bootstrap/ServerBootstrap.server.luau) | `ServerScriptService/Bootstrap` | Exclusivo do servidor | Resolve `ServerConfig` via `RunService:IsStudio()` + `game.PlaceId` e injeta o snapshot congelado no `GameCore` (`ServiceContext.Config`). |

> **Compatibilidade com a Fase 0:** [`src/ReplicatedStorage/Config/ProjectInfo.luau`](../src/ReplicatedStorage/Config/ProjectInfo.luau) foi preservado intacto conforme decisão do usuário, evitando quebra de referências da Fase 0 enquanto os novos módulos compartilhados residem em `src/ReplicatedStorage/Shared/Config/`.

---

## 2. Resolução Fail-Safe de Ambientes (`Development`, `Test`, `Production`)

1. **Roblox Studio (`RunService:IsStudio() == true`):** resolve para `"Development"` (salvo `ExplicitEnvironment` explícito em cenários controlados de teste).
2. **Servidor publicado (`RunService:IsStudio() == false`):**
   - Resolve para `"Test"` **apenas** se `game.PlaceId` constar explicitamente em `ServerConfigDefinitions.PlaceMappings.TestPlaceIds` (inicialmente vazio até existir place de testes publicado).
   - Qualquer outro servidor publicado resolve para `"Production"` (**fail-safe**).
3. **Proteção contra downgrade acidental:** em servidor publicado (`IsStudio == false`), `ExplicitEnvironment` é rejeitado com `INVALID_OVERRIDE` a menos que `AllowExplicitOverride == true` (uso restrito a testes automatizados).
4. **Proibição de regras inseguras em produção:** `Security.AllowStudioImplicitDevRole = true` é rejeitado em `"Production"`, e `Security.DefaultDenySensitiveOperations` é obrigatório como `true` em todos os ambientes.

---

## 3. Feature Flags e Consulta Clara

Toda feature flag declara obrigatoriamente `Name`, `Scope` (`"Shared" | "ServerOnly"`), `Description` e `DefaultByEnvironment` (`Development`, `Test`, `Production`).

- **`serverConfig:IsFeatureEnabled(flagName)`:** consulta booleana direta com comportamento **fail-closed** (retorna `false` para flags não declaradas ou inválidas).
- **`serverConfig:GetFeatureFlagState(flagName)`:** consulta diagnóstica retornando `(ok, enabled?, configError?)`, diferenciando `UNKNOWN_FEATURE_FLAG` de flag desabilitada.
- **`serverConfig:GetPublicConfig()` / `SharedConfig.IsFeatureEnabled(publicSnapshot, flagName)`:** expõe **exclusivamente** flags de escopo `"Shared"`; flags `"ServerOnly"` nunca vazam para `ReplicatedStorage` ou para o cliente.

---

## 4. Proteção contra Mutação e Vazamento de Segredos

- **Imutabilidade profunda:** todas as tabelas retornadas por `ServerConfigDefinitions`, `SharedConfig`, `GetSnapshot()`, `GetSection()`, `GetAllFeatureFlags()`, `GetPublicConfig()` e `ServiceContext.Config` passam por cópia profunda + `table.freeze` recursivo (incluindo proteção contra mutação posterior das tabelas de entrada fornecidas ao construtor).
- **Zero segredos no código:** `ServerConfig.ValidateDefinitions` e `mergeSectionOverrides` rejeitam padrões conhecidos de segredos literais (`SECRET_PATTERN_DETECTED`), complementando a varredura estática de [`tools/validation/validate_repo.luau`](../tools/validation/validate_repo.luau).
- **Sem parâmetros definitivos de gameplay:** apenas parâmetros técnicos de fundação da Fase 1 estão centralizados aqui; parâmetros operacionais de gameplay pendentes (`Roadmap §22`, `TDD §23`, `ADRs`) permanecem em aberto.
