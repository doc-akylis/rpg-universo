# ENVIRONMENT_SETUP_REPORT — Relatório Final da Fase 0

**Projeto:** `rpg-universo` (RPG Multiplayer de Mundo Vivo — Roblox)  
**Fase:** Fase 0 — Preparação do Ambiente de Desenvolvimento  
**Data:** 2026-12-07  
**Workspace:** `c:\Users\akylis\Desktop\00_Workspace\02_Dev_Projetos\Roblox\rpg-universo`  
**Agente Executor:** Antigravity IDE  

---

## Tabela de Status Consolidada

| Verificação | Status | Evidência |
| --- | --- | --- |
| Luau LSP | PASSOU | Extensão `johnnymorganz.luau-lsp@1.70.1` ativa no Antigravity IDE; `.luaurc` e `.vscode/settings.json` configurados; `server.exe 1.70.1 analyze --sourcemap=sourcemap.json src` retornou exit `0` e probe de tipo inválido retornou `TypeError: Expected this to be 'number', but got 'string'` (exit `1`). |
| Rojo | PASSOU | `Rojo 7.7.1` gerenciado via Rokit (`C:\Users\akylis\.rokit\bin\rojo.exe`); `default.project.json` válido; `rojo sourcemap` exit `0`; `rojo serve default.project.json --port 34873` iniciou e respondeu em `/api/rojo` (protocolo `5`, projeto `rpg-universo`); `RojoManagedPlugin.rbxm` presente em `%LOCALAPPDATA%\Roblox\Plugins`. |
| Rokit | PASSOU | `rokit 1.2.0` instalado da release oficial `rojo-rbx/rokit`; 5 repositórios confiados via `rokit trust`; `rokit install` exit `0`; `.rokit\bin` posicionado antes de `.aftman\bin` no `PATH` do usuário. |
| Wally | PASSOU | `wally 0.3.2` via Rokit; `wally.toml` válido sem Knit e sem dependências de gameplay; `wally install` atualizou `https://github.com/UpliftGames/wally-index`, retornou `Downloaded 0 packages!` (exit `0`) e gerou `wally.lock`. |
| StyLua | PASSOU | `stylua 2.6.0` via Rokit; `.stylua.toml` (`syntax = "Luau"`) aplicado; detectou diffs reais na primeira checagem e aprovou `stylua --check src tools tests` com exit `0` após formatação. |
| Selene | PASSOU | `selene 0.33.0` via Rokit; `selene.toml` com `std = "roblox"`; `selene validate-config` e `selene src tools tests` encerraram com `0 errors, 0 warnings, 0 parse errors` (exit `0`); probe temporário validou reconhecimento de `game:GetService("ReplicatedStorage")` e detecção de `unused_variable`/`shadowing`. |
| Lune | PASSOU | `lune 0.11.2` via Rokit; `lune run tools/validation/validate_repo.luau` exit `0`; `lune run tests/unit/environment_smoke.luau` passou `4/4` testes (exit `0`). |
| Git | PARCIAL | Repositório inicializado com `git init -b main`; `.gitignore` validado via `git check-ignore -v` protegendo `.env`, `build/`, `sourcemap.json`, `Packages/`, `.key`, `credentials.json`, `.robloxrc`; **pendente** configuração de `user.name` e `user.email` pelo usuário para realizar o commit inicial e criar a branch `develop`. |
| GitHub | NÃO EXECUTADO | GitHub CLI (`gh`) ausente no ambiente; nenhum repositório remoto foi criado e nenhum `git push` foi executado, respeitando a obrigatoriedade de confirmação prévia do usuário. |
| Build Rojo | PASSOU | `rojo build default.project.json --output build/rpg-universo.rbxlx` exit `0`; artefato XML `<roblox version="4">` válido gerado com `3.231` bytes contendo toda a árvore `DataModel` e `ModuleScript ProjectInfo`, sem inclusão de `.gitkeep`. |
| CI | PARCIAL | `.github/workflows/validate.yml` e `.github/workflows/build.yml` criados com actions fixadas por commit SHA e validados sintaticamente via parser YAML (`@lune/serde`, exit `0`); execução remota no GitHub Actions pendente de conexão/push autorizado ao GitHub. |
| Segurança | PASSOU | Zero credenciais, tokens, senhas ou `.ROBLOSECURITY` no projeto; `.env.example` vazio e seguro; `validate_repo.luau` aprovou varredura de arquivos proibidos e padrões de segredos; `docs/SECURITY.md` criado; nenhuma publicação ou alteração no Roblox. |

---

## 1. Resumo da Preparação

A infraestrutura base do repositório **`rpg-universo`** foi criada e validada em `c:\Users\akylis\Desktop\00_Workspace\02_Dev_Projetos\Roblox\rpg-universo`, estabelecendo:

- Toolchain Roblox/Luau reproduzível e fixada via **Rokit** (`Rojo`, `Wally`, `StyLua`, `Selene`, `Lune`).
- Extensões essenciais de desenvolvimento no **Antigravity IDE**.
- Estrutura modular de pastas (`src/`, `docs/`, `assets/`, `tests/`, `tools/`, `.vscode/`, `.github/workflows/`).
- Documentação permanente de governança para IA (`AGENTS.md`, `GEMINI.md`), arquitetura, segurança, testes, dependências, pipeline de assets e ADRs (`docs/decisions/`).
- Workflows de CI (`validate.yml` e `build.yml`) prontos para ativação quando o remoto GitHub for autorizado.
- **Nenhuma mecânica de gameplay** e **nenhum sistema fictício** foram implementados nesta etapa. Apenas `src/ReplicatedStorage/Config/ProjectInfo.luau` (metadados mínimos congelados de infraestrutura), `tools/validation/validate_repo.luau` e `tests/unit/environment_smoke.luau` foram criados para possibilitar validações reais.

---

## 2. Configuração do Ambiente (Diagnóstico Inicial vs. Estado Final)

### Diagnóstico Inicial (antes de qualquer modificação)

| Componente | Estado Inicial | Detalhes Observados |
| --- | --- | --- |
| Windows 11 Pro x64 | INSTALADO E VALIDADO | Versão `10.0.26300`, Build `26300`, 64 bits |
| PowerShell | INSTALADO E VALIDADO | Windows PowerShell `5.1.26100.9818` |
| Espaço em disco | INSTALADO E VALIDADO | Unidade `C:` `158,95 GB` livres; `G:` `151,01 GB` livres |
| VS Code | INSTALADO E VALIDADO | `1.147.0` (`8a14f0cc1b...`, x64) |
| Antigravity IDE / CLI | INSTALADO E VALIDADO | Antigravity IDE `1.107.0` (`antigravity-ide.cmd`), App `44.9.1`, `agy 1.5.11` |
| Git | INSTALADO, MAS PRECISA DE AJUSTE | `git 2.56.1.windows.1` presente, porém `user.name`, `user.email` e `init.defaultBranch` vazios (sem `~/.gitconfig`) |
| GitHub CLI (`gh`) | AUSENTE | Não encontrado no `PATH` nem em diretórios padrão |
| Roblox Studio | INSTALADO E VALIDADO | `RobloxStudioBeta.exe` v`0.746.0.7461269` + `RojoManagedPlugin.rbxm` (`504.236` bytes) em `%LOCALAPPDATA%\Roblox\Plugins` |
| Python | INSTALADO E VALIDADO | `Python 3.11.9` |
| Rust / Cargo | INSTALADO E VALIDADO | `cargo 1.100.0` |
| Pasta do projeto / GDD | AUSENTE | Diretório `...\Roblox` estava vazio; GDD e Roadmap não presentes |
| Rokit | AUSENTE | Não instalado |
| Rojo | INSTALADO, MAS PRECISA DE AJUSTE | Apenas shim órfão do Aftman (`0.3.0`) em `C:\Users\akylis\.aftman\bin\rojo.exe` sem `aftman.toml` ativo (falhava com exit `1`) |
| Wally | AUSENTE | Não instalado |
| StyLua | AUSENTE | Não instalado |
| Selene | AUSENTE | Não instalado |
| Lune | AUSENTE | Não instalado |
| Luau Language Server | INSTALADO, MAS PRECISA DE AJUSTE | Extensão `johnnymorganz.luau-lsp@1.70.1` presente no Antigravity IDE com `bin/server.exe`, porém sem `.luaurc`/`.vscode/settings.json` e coexistindo com `sumneko.lua@3.19.2` |
| Extensão Rojo (IDE) | INSTALADO E VALIDADO | `evaera.vscode-rojo@2.1.2` já instalada no Antigravity IDE |
| GitLens, GitHub PRs, Error Lens, Markdown All in One | AUSENTE | Não instaladas no Antigravity IDE |
| Ferramentas de Assets (Blender, Blockbench, Krita, Figma, Audacity, REAPER, LMMS) | AUSENTE | Nenhuma localizada no registro ou caminhos padrão (não bloqueante na Fase 0) |

---

## 3. Sistema Operacional

- **SO:** Microsoft Windows 11 Pro
- **Versão / Build:** `10.0.26300` (Build `26300`)
- **Arquitetura:** 64 bits (`x64`)
- **Terminal:** Windows PowerShell `5.1.26100.9818`
- **Disco disponível:** `158,95 GB` livres em `C:\`

---

## 4. Ferramentas Instaladas e Versões (Novas na Fase 0)

Instaladas em espaço de usuário via release oficial do Rokit (`rojo-rbx/rokit` v1.2.0) e `rokit.toml`:

| Ferramenta | Versão Validada | Origem Oficial | Caminho Resolvido |
| --- | --- | --- | --- |
| **Rokit** | `1.2.0` | `rojo-rbx/rokit@v1.2.0` | `C:\Users\akylis\.rokit\bin\rokit.exe` |
| **Rojo** | `7.7.1` | `rojo-rbx/rojo@7.7.1` | `C:\Users\akylis\.rokit\bin\rojo.exe` |
| **Wally** | `0.3.2` | `UpliftGames/wally@0.3.2` | `C:\Users\akylis\.rokit\bin\wally.exe` |
| **StyLua** | `2.6.0` | `JohnnyMorganz/StyLua@2.6.0` | `C:\Users\akylis\.rokit\bin\stylua.exe` |
| **Selene** | `0.33.0` | `Kampfkarren/selene@0.33.0` | `C:\Users\akylis\.rokit\bin\selene.exe` |
| **Lune** | `0.11.2` | `lune-org/lune@0.11.2` | `C:\Users\akylis\.rokit\bin\lune.exe` |

---

## 5. Ferramentas que Já Existiam

- **Git:** `2.56.1.windows.1` (`C:\Users\akylis\tools\git\cmd\git.exe`)
- **VS Code:** `1.147.0` (`C:\Users\akylis\AppData\Local\Programs\Microsoft VS Code\bin\code.cmd`)
- **Antigravity IDE:** `1.107.0` (`C:\Users\akylis\AppData\Local\Programs\Antigravity IDE\bin\antigravity-ide.cmd`), App `44.9.1`, `agy 1.5.11`
- **Roblox Studio:** `0.746.0.7461269` (`C:\Users\akylis\AppData\Local\Roblox\Versions\version-67c8b1dedbb74fed\RobloxStudioBeta.exe`) + plugin `RojoManagedPlugin.rbxm`
- **Python:** `3.11.9` (`C:\Users\akylis\AppData\Local\Programs\Python\Python311\python.exe`)
- **Rust / Cargo:** `1.100.0` (`C:\Users\akylis\.cargo\bin\cargo.exe`)
- **Node.js / npm:** `C:\Program Files\nodejs\`
- **Aftman (legado):** `0.3.0` (`C:\Users\akylis\.aftman\bin\aftman.exe`, mantido sem remoção)
- **Winget / Scoop:** disponíveis em espaço de usuário

---

## 6. Extensões Instaladas (Antigravity IDE)

### Já existentes (mantidas)
- `johnnymorganz.luau-lsp@1.70.1` (Luau Language Server — inclui binário `bin/server.exe`)
- `evaera.vscode-rojo@2.1.2` (Rojo para VS Code / Antigravity IDE)
- `github.vscode-github-actions@0.32.3` (suporte a workflows GitHub Actions)

### Instaladas na Fase 0
- `eamodio.gitlens@19.7.0`
- `github.vscode-pull-request-github@0.126.0`
- `usernamehw.errorlens@3.30.0`
- `yzhang.markdown-all-in-one@3.6.2`

> **Observação sobre conflito potencial:** a extensão `sumneko.lua@3.19.2` já estava instalada no ambiente. Para evitar conflitos com o Luau Language Server, `.vscode/settings.json` associa explicitamente `*.luau` à linguagem `luau` e instrui `Lua.workspace.ignoreDir` a ignorar `src`, `tests` e `tools`.

---

## 7. Estrutura Criada

```text
rpg-universo/
├── .github/
│   └── workflows/
│       ├── validate.yml
│       └── build.yml
├── .vscode/
│   ├── extensions.json
│   └── settings.json
├── docs/
│   ├── GDD.md                         (marcado como PENDENTE)
│   ├── DEVELOPMENT_ROADMAP.md         (marcado como PENDENTE)
│   ├── TECHNICAL_DESIGN.md
│   ├── ARCHITECTURE.md
│   ├── DEVELOPMENT_RULES.md
│   ├── DEPENDENCIES.md
│   ├── ASSET_PIPELINE.md
│   ├── TEST_STRATEGY.md
│   ├── SECURITY.md
│   ├── ENVIRONMENT_SETUP_REPORT.md
│   └── decisions/
│       ├── README.md
│       └── 0001-toolchain-rokit-e-fundacao-fase-0.md
├── src/
│   ├── ReplicatedStorage/
│   │   ├── Shared/                    (.gitkeep)
│   │   ├── Packages/                  (.gitkeep)
│   │   └── Config/
│   │       └── ProjectInfo.luau
│   ├── ServerScriptService/
│   │   ├── Core/                      (.gitkeep)
│   │   ├── Character/                 (.gitkeep)
│   │   ├── Personality/               (.gitkeep)
│   │   ├── NPC/                       (.gitkeep)
│   │   ├── World/                     (.gitkeep)
│   │   ├── Economy/                   (.gitkeep)
│   │   ├── Combat/                    (.gitkeep)
│   │   ├── Quest/                     (.gitkeep)
│   │   ├── Dungeon/                   (.gitkeep)
│   │   ├── Social/                    (.gitkeep)
│   │   └── Persistence/               (.gitkeep)
│   ├── ServerStorage/                 (.gitkeep)
│   └── StarterPlayer/
│       └── StarterPlayerScripts/      (.gitkeep)
├── assets/
│   ├── concepts/                      (.gitkeep)
│   ├── characters/                    (.gitkeep)
│   ├── environments/                  (.gitkeep)
│   ├── audio/                         (.gitkeep)
│   ├── animations/                    (.gitkeep)
│   ├── models/                        (.gitkeep)
│   └── references/                    (.gitkeep)
├── tests/
│   ├── unit/
│   │   └── environment_smoke.luau
│   ├── integration/                   (.gitkeep)
│   └── scenarios/                     (.gitkeep)
├── tools/
│   ├── blender/                       (.gitkeep)
│   ├── generation/                    (.gitkeep)
│   └── validation/
│       └── validate_repo.luau
├── .env.example
├── .gitignore
├── .luaurc
├── .stylua.toml
├── default.project.json
├── rokit.toml
├── selene.toml
├── wally.toml
├── wally.lock
├── README.md
├── AGENTS.md
└── GEMINI.md
```

---

## 8. Configurações Realizadas

1. **`rokit.toml`:** fixação exata de `rojo@7.7.1`, `wally@0.3.2`, `stylua@2.6.0`, `selene@0.33.0` e `lune@0.11.2`.
2. **Precedência de `PATH` do usuário (`HKCU\Environment\Path`):** após `rokit self-install` adicionar `%USERPROFILE%\.rokit\bin` no índice `28` (após `%USERPROFILE%\.aftman\bin` no índice `23`), `%USERPROFILE%\.rokit\bin` foi movido para o início do `PATH` do usuário, mantendo `.aftman\bin` preservado e garantindo que `rojo` e demais ferramentas resolvam para o Rokit. Nenhuma variável global de sistema (`HKLM`) foi alterada.
3. **`default.project.json`:** mapeamento completo do `DataModel` (`ReplicatedStorage/{Shared,Packages,Config}`, `ServerScriptService`, `ServerStorage`, `StarterPlayer/StarterPlayerScripts`) com `$ignoreUnknownInstances: true` nos serviços raiz.
4. **`wally.toml`:** manifesto privado apontando para `https://github.com/UpliftGames/wally-index`, sem dependências de gameplay e com bloqueio automatizado contra `Knit`.
5. **`.stylua.toml`:** `syntax = "Luau"`, largura `100`, `Unix` LF, tabs (`indent_width = 4`), `AutoPreferDouble`, `call_parentheses = "Always"`, ordenação de `require`.
6. **`selene.toml`:** `std = "roblox"` com exclusão restrita apenas a diretórios gerados (`Packages/**`, `ServerPackages/**`, `DevPackages/**`, `build/**`, `dist/**`), sem silenciar nenhuma regra globalmente.
7. **`.luaurc`:** `languageMode = "strict"` e lints habilitados (`"*": true`).
8. **`.vscode/settings.json` e `.vscode/extensions.json`:** associação `*.luau`, `luau-lsp.platform.type = "roblox"`, autogeração de `sourcemap.json`, isolamento de `sumneko.lua` e lista de extensões recomendadas.
9. **`.gitignore` e `.env.example`:** bloqueio de artefatos `.rbxl`/`.rbxlx`, `build/`, `sourcemap.json`, `Packages/`, `.env*`, chaves, cookies e caches; preservação de arquivos compartilháveis e `wally.lock`.
10. **`.github/workflows/validate.yml` e `.github/workflows/build.yml`:** workflows de CI com `permissions: contents: read` e GitHub Actions fixadas por commit SHA (`actions/checkout@v7.0.1`, `paradoxum-games/setup-rokit@v3` com `version: "1.2.0"`, `actions/upload-artifact@v7.0.2`).

---

## 9. Comandos Executados

Principais comandos executados e auditados durante a Fase 0:

1. Inspeção de SO, disco, PowerShell, Git, VS Code, Antigravity IDE, Roblox Studio, plugins e ferramentas de assets.
2. Consulta à API oficial do GitHub para confirmar tags mais recentes de `rojo-rbx/rokit`, `rojo-rbx/rojo`, `UpliftGames/wally`, `JohnnyMorganz/StyLua`, `Kampfkarren/selene`, `lune-org/lune`, `paradoxum-games/setup-rokit`, `actions/checkout` e `actions/upload-artifact`.
3. Download e execução de `rokit.exe self-install` a partir de `rokit-1.2.0-windows-x86_64.zip`.
4. `antigravity-ide.cmd --install-extension` para `eamodio.gitlens`, `github.vscode-pull-request-github`, `usernamehw.errorlens`, `yzhang.markdown-all-in-one`.
5. `rokit trust` para os 5 repositórios oficiais + `rokit install`.
6. `stylua src tools tests` e `stylua --check src tools tests`.
7. `selene validate-config`, `selene src tools tests` e teste com arquivo temporário utilizando `game:GetService("ReplicatedStorage")` + avisos intencionais.
8. `server.exe --version`, `server.exe analyze --sourcemap=sourcemap.json src` e probe de erro de tipo no binário `luau-lsp 1.70.1`.
9. `lune run tools/validation/validate_repo.luau`, `lune run tests/unit/environment_smoke.luau` e validação YAML via `@lune/serde`.
10. `wally install`.
11. `rojo sourcemap default.project.json --output sourcemap.json`.
12. `rojo build default.project.json --output build/rpg-universo.rbxlx`.
13. `rojo serve default.project.json --port 34873` + verificação HTTP em `http://127.0.0.1:34873/api/rojo` (e encerramento limpo do processo).
14. `git init -b main`, `git check-ignore -v ...` e `git status --short`.

---

## 10. Resultados de Cada Validação

- **StyLua:** detectou quebras de linha > 100 colunas na primeira checagem (`exit 1`); após `stylua src tools tests`, `stylua --check src tools tests` retornou `exit 0`.
- **Selene:** `selene validate-config` (`exit 0`); `selene src tools tests` (`0 errors, 0 warnings, 0 parse errors`, `exit 0`); probe com `game:GetService("ReplicatedStorage")` não acusou indefinido e capturou `unused_variable` e `shadowing` (`exit 1`).
- **Luau LSP (`1.70.1`):** leu `.luaurc`, analisou `src/` com `--sourcemap=sourcemap.json` (`exit 0`) e reportou `TypeError: Expected this to be 'number', but got 'string'` no probe (`exit 1`).
- **Lune (`0.11.2`):** `validate_repo.luau` aprovou estrutura, JSON/TOML, arquivos proibidos e segredos (`exit 0`); `environment_smoke.luau` passou `4/4` testes (`exit 0`).
- **Wally (`0.3.2`):** sincronizou índice oficial, `Downloaded 0 packages!` (`exit 0`), gerou `wally.lock`.
- **Rojo (`7.7.1`):** `sourcemap.json` gerado (`exit 0`), `build/rpg-universo.rbxlx` gerado (`exit 0`, sem `.gitkeep`), `rojo serve` respondeu em `/api/rojo` com `serverVersion=7.7.1`, `protocolVersion=5`, `projectName=rpg-universo`.
- **Workflows YAML:** `.github/workflows/validate.yml` e `.github/workflows/build.yml` validados como YAML válido via `@lune/serde` (`exit 0`).
- **Git / `.gitignore`:** branch inicial `main`; todos os arquivos sensíveis/descartáveis testados em `git check-ignore -v` foram corretamente ignorados.

---

## 11. Build Rojo e Localização do Artefato

- **Comando:** `rojo build default.project.json --output build/rpg-universo.rbxlx`
- **Localização local (descartável, ignorado no Git):** `c:\Users\akylis\Desktop\00_Workspace\02_Dev_Projetos\Roblox\rpg-universo\build\rpg-universo.rbxlx`
- **Tamanho:** `3.231` bytes
- **Formato:** XML válido do Roblox (`<roblox version="4">`)
- **Conteúdo verificado:** `ReplicatedStorage` (`Config/ProjectInfo` como `ModuleScript`, `Packages`, `Shared`), `ServerScriptService` (11 pastas de domínio), `ServerStorage`, `StarterPlayer/StarterPlayerScripts`. Nenhum arquivo `.gitkeep` foi incluído no artefato.

---

## 12. Estado do Git

- **Inicialização:** repositório Git inicializado em `rpg-universo/` na branch `main`.
- **Commits realizados:** nenhum (aguardando configuração de identidade do usuário para não inventar `user.name`/`user.email`).
- **Branches configuradas:** `main` (unborn, aguardando primeiro commit para criação de `develop`).
- **Remoto configurado:** nenhum.
- **Arquivos ignorados verificados:** `.env`, `.env.local`, `build/rpg-universo.rbxlx`, `sourcemap.json`, `Packages/example`, `secret.key`, `credentials.json`, `.robloxrc`.

### Comandos para o usuário concluir a configuração local do Git

```powershell
Set-Location 'c:\Users\akylis\Desktop\00_Workspace\02_Dev_Projetos\Roblox\rpg-universo'

# 1. Definir identidade local (ou use --global se preferir)
git config user.name "Seu Nome"
git config user.email "seu-email@exemplo.com"

# 2. Revisar arquivos e criar o commit inicial da Fase 0 em main
git status
git add .
git commit -m "chore: prepara ambiente e infraestrutura base da Fase 0"

# 3. Criar branch de integracao develop a partir de main
git branch develop
```

---

## 13. Estado do GitHub

- **GitHub CLI (`gh`):** **AUSENTE** no ambiente atual.
- **Autenticação GitHub:** não verificada / não configurada.
- **Repositório remoto:** não criado; nenhum `git push` foi executado (conforme regra obrigatória).

### Procedimento para criar repositório privado e conectar ao GitHub (mediante autorização do usuário)

**Opção A — Via interface web do GitHub (sem instalar `gh`):**
1. Crie um repositório **privado** e vazio (sem README/.gitignore) no GitHub chamado `rpg-universo`.
2. Após confirmar a URL exata e realizar o commit inicial local, conecte e envie as branches:
   ```powershell
   git remote add origin https://github.com/<SEU_USUARIO>/rpg-universo.git
   git push -u origin main
   git push -u origin develop
   ```

**Opção B — Instalando GitHub CLI (`gh`) em espaço de usuário (ex.: `scoop install gh`):**
1. Autentique-se interativamente: `gh auth login`
2. Crie o repositório privado e faça push após revisão:
   ```powershell
   gh repo create rpg-universo --private --source=. --remote=origin --push
   git push -u origin develop
   ```

---

## 14. Situação dos Workflows (CI)

- [`.github/workflows/validate.yml`](../.github/workflows/validate.yml): criado e sintaticamente válido; executa StyLua, Selene, `validate_repo.luau` (estrutura, configs, arquivos proibidos, segredos), `wally install` e smoke tests em Lune. Declara explicitamente que testes dependentes da engine Roblox exigem Roblox Studio.
- [`.github/workflows/build.yml`](../.github/workflows/build.yml): criado e sintaticamente válido; executa `rojo sourcemap`, `rojo build`, valida integridade do `.rbxlx` e faz upload do artefato + logs por 14 dias.
- **Execução remota:** ainda não executados no GitHub Actions por aguardar criação/conexão autorizada do repositório remoto.

---

## 15. Pendências

1. **Inclusão do GDD e Roadmap aprovados:** substituir os placeholders pendentes em [`docs/GDD.md`](./GDD.md) e [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md).
2. **Identidade Git (`user.name` e `user.email`):** configurar localmente ou globalmente para permitir o commit inicial em `main` e a criação da branch `develop`.
3. **Repositório remoto no GitHub:** autorizar criação do repositório privado, conectar `origin`, fazer push e validar a primeira execução real dos workflows `Validate` e `Build` no GitHub Actions.
4. **Instalação opcional do `gh` CLI:** caso deseje gerenciar PRs e repositórios via terminal.
5. **Conexão interativa com Roblox Studio:** abrir uma sessão local vazia (Baseplate) no Roblox Studio, rodar `rojo serve default.project.json` no terminal e conectar pelo plugin Rojo em `localhost:34872` para testar a sincronização visual em tempo real (sem publicar).
6. **Ferramentas de assets (futuro):** instalar Blender, Roblox Blender Plugin, Krita/Figma e ferramentas de áudio conforme as fases de produção de assets exigirem.
7. **Reabertura do Antigravity IDE / terminais:** abrir a pasta `rpg-universo/` diretamente no Antigravity IDE para herdar o novo `PATH` do usuário (`.rokit\bin`) e ativar o download automático das definições globais Roblox pelo `johnnymorganz.luau-lsp`.

---

## 16. Problemas Encontrados e Resoluções

1. **Conflito de precedência entre Aftman legado e Rokit no `PATH`:**
   - *Sintoma:* `rokit self-install` adicionou `%USERPROFILE%\.rokit\bin` no final do `PATH` do usuário (índice 28), ficando atrás de `%USERPROFILE%\.aftman\bin` (índice 23), o que fazia `rojo` executar o shim órfão do Aftman (exit `1`).
   - *Resolução:* `.rokit\bin` foi posicionado antes de `.aftman\bin` no `PATH` do usuário (`HKCU\Environment\Path`), mantendo o Aftman intacto. Validado com `Get-Command rojo` apontando para `C:\Users\akylis\.rokit\bin\rojo.exe` (`Rojo 7.7.1`).
2. **Política de confiança do Rokit no primeiro `rokit install`:**
   - *Sintoma:* `rokit install` bloqueou a instalação até aprovação explícita das fontes (`JohnnyMorganz/StyLua`, etc.).
   - *Resolução:* executou-se `rokit trust` explicitamente apenas para os 5 repositórios oficiais verificados.
3. **Preservação de diretórios vazios entre Git e Rojo:**
   - *Sintoma:* Git não versiona pastas vazias, o que quebraria `rojo build` e `validate_repo.luau` em clones limpos (como no GitHub Actions).
   - *Resolução:* adicionados `.gitkeep` em 26 diretórios vazios e confirmado na inspeção completa do XML `build/rpg-universo.rbxlx` que o Rojo ignora `.gitkeep` sem criar instâncias extras.
4. **Ausência de `user.name` e `user.email` no Git local e ausência de `gh` CLI:**
   - *Ação:* respeitadas as regras obrigatórias — nenhuma identidade fictícia foi inventada e nenhum remoto/push foi executado; situação registrada transparentemente como `PARCIAL` (Git) e `NÃO EXECUTADO` (GitHub).
5. **Aviso de definições Roblox ao invocar `luau-lsp analyze` fora do IDE:**
   - *Observação:* o binário `server.exe analyze` via CLI não baixa automaticamente `globalTypes.d.luau` (essa tarefa é feita pela extensão `johnnymorganz.luau-lsp` ao abrir o projeto no Antigravity IDE). A validação de tipagem estrita com `.luaurc` e emissão de `TypeError` foi confirmada diretamente.

---

## 17. Evidências de Execução (Resumo Literal)

```text
rokit -> C:\Users\akylis\.rokit\bin\rokit.exe (rokit 1.2.0)
rojo  -> C:\Users\akylis\.rokit\bin\rojo.exe  (Rojo 7.7.1)
wally -> C:\Users\akylis\.rokit\bin\wally.exe (wally 0.3.2)
stylua -> C:\Users\akylis\.rokit\bin\stylua.exe (stylua 2.6.0)
selene -> C:\Users\akylis\.rokit\bin\selene.exe (selene 0.33.0)
lune  -> C:\Users\akylis\.rokit\bin\lune.exe  (lune 0.11.2)

stylua --check src tools tests -> exit 0
selene validate-config -> exit 0
selene src tools tests -> Results: 0 errors, 0 warnings, 0 parse errors (exit 0)
luau-lsp 1.70.1 analyze --sourcemap=sourcemap.json src -> exit 0
luau-lsp probe -> TypeError: Expected this to be 'number', but got 'string' (exit 1)
lune run tools/validation/validate_repo.luau -> [OK] ... (exit 0)
lune run tests/unit/environment_smoke.luau -> 4 passaram, 0 falharam (exit 0)
YAML check -> [PASS] validate.yml (Validate), [PASS] build.yml (Build) (exit 0)
wally install -> [INFO ] Downloaded 0 packages! (exit 0)
rojo sourcemap default.project.json --output sourcemap.json -> exit 0
rojo build default.project.json --output build/rpg-universo.rbxlx -> 3231 bytes, Contains .gitkeep? False (exit 0)
rojo serve default.project.json --port 34873 -> /api/rojo HTTP 200 OK (serverVersion=7.7.1, protocolVersion=5, projectName=rpg-universo)
git init -b main -> branch main; git check-ignore -v confirmou protecao de .env, build/, sourcemap.json, Packages/, *.key, credentials.json, .robloxrc
```

---

## 18. Próxima Etapa Recomendada

1. **Revisar este relatório e a estrutura criada em `rpg-universo/`.**
2. **Inserir os documentos aprovados** em `docs/GDD.md` e `docs/DEVELOPMENT_ROADMAP.md`.
3. **Configurar `user.name` e `user.email` no Git**, realizar o commit inicial em `main`, criar `develop` e autorizar (caso deseje) a conexão com o repositório privado no GitHub.
4. **Testar a conexão local no Roblox Studio** (sessão vazia + `rojo serve default.project.json`, sem publicar) e abrir o projeto no Antigravity IDE para confirmar os diagnósticos visuais do `Luau Language Server`.
5. **Somente após sua revisão e autorização explícita**, iniciar a **Fase 1** do roadmap aprovado.
