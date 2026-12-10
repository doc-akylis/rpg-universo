# DEPENDENCIES — Política e Registro de Dependências

Este documento registra todas as ferramentas CLI gerenciadas pelo **Rokit** e estabelece a política obrigatória de avaliação e controle de pacotes Luau via **Wally**.

---

## 1. Toolchain CLI (Gerenciada via `rokit.toml`)

Todas as ferramentas de desenvolvimento têm versões fixadas para reprodutibilidade entre ambiente local e CI:

| Alias | Repositório Oficial | Versão Fixada | Licença (upstream) | Finalidade |
| --- | --- | --- | --- | --- |
| `rokit` | `rojo-rbx/rokit` | `1.2.0` | MPL-2.0 | Gerenciador de toolchain |
| `rojo` | `rojo-rbx/rojo` | `7.7.1` | MPL-2.0 | Sincronização Studio e build `.rbxlx` |
| `wally` | `UpliftGames/wally` | `0.3.2` | MPL-2.0 | Gerenciador de dependências Luau |
| `stylua` | `JohnnyMorganz/StyLua` | `2.6.0` | MPL-2.0 | Formatador de código Luau |
| `selene` | `Kampfkarren/selene` | `0.33.0` | MPL-2.0 | Análise estática (linter) Luau/Roblox |
| `lune` | `lune-org/lune` | `0.11.2` | MPL-2.0 | Runtime standalone Luau para scripts/testes |

> **Observação de ambiente:** o gerenciador legado `aftman` encontrava-se previamente instalado na máquina local, mas o projeto adota exclusivamente **Rokit** (`rokit.toml`).

---

## 2. Dependências Luau (Gerenciadas via `wally.toml`)

### Estado atual (Fase 0)

- **Nenhuma dependência de gameplay ou biblioteca externa instalada.**
- `wally.toml` está configurado apontando para o registro oficial `https://github.com/UpliftGames/wally-index`, com `private = true` e seções vazias `[dependencies]`, `[server-dependencies]` e `[dev-dependencies]`.

### Restrições explícitas

- **PROIBIDO adotar `Knit` como framework central:** o repositório oficial do Knit foi arquivado e não deve ser utilizado como fundação arquitetural do projeto. A validação automatizada em `tools/validation/validate_repo.luau` bloqueia explicitamente a inclusão de `knit` no `wally.toml`.

---

## 3. Fluxo Obrigatório para Adicionar Novas Dependências

Antes de adicionar qualquer biblioteca ao `wally.toml`:

1. **Avaliação individual obrigatória:**
   - **Origem:** repositório oficial verificável e autor/organização confiável.
   - **Licença:** compatível com uso comercial/fechado no Roblox (ex.: MIT, Apache-2.0, BSD, MPL-2.0).
   - **Manutenção:** projeto ativo, sem arquivamento, compatível com Luau moderno e tipagem estrita.
   - **Necessidade real:** confirmar que não há duplicidade com outra biblioteca já adotada nem sobrecarga desnecessária.
2. **Declaração e fixação de versão:**
   - Declarar na seção correta (`[dependencies]`, `[server-dependencies]` ou `[dev-dependencies]`) usando versão exata ou faixa controlada e gerar/atualizar `wally.lock` via `wally install`.
   - `wally.lock` **deve ser versionado no Git** assim que houver dependências, garantindo instalações idênticas no CI e em outras máquinas.
   - As pastas geradas (`Packages/`, `ServerPackages/`, `DevPackages/`) permanecem ignoradas no `.gitignore`.
3. **Integração com Rojo (`default.project.json`):**
   - Ao instalar a primeira dependência compartilhada pelo Wally, atualizar o mapeamento `ReplicatedStorage.Packages` em `default.project.json` para apontar para `"Packages"` (e, se houver `[server-dependencies]`, adicionar `ServerPackages` em `ServerScriptService`), registrando a alteração em ADR caso necessário.
4. **Registro neste documento:**
   - Adicionar entrada na tabela abaixo informando nome, versão, escopo (`shared`/`server`/`dev`), licença, justificativa e data de aprovação.

### Tabela de Pacotes Luau Aprovados

| Alias | Pacote Wally | Versão | Escopo | Licença | Justificativa |
| --- | --- | --- | --- | --- | --- |
| *(nenhum na Fase 0)* | — | — | — | — | — |
