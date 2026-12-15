# SECURITY — Segurança, Credenciais e Controle de Operações

Este documento estabelece as diretrizes obrigatórias de segurança para o repositório **`rpg-universo`**, cobrindo segredos locais, GitHub Secrets, Roblox Open Cloud e limites de automação.

---

## 1. Regras Absolutas de Credenciais

1. **Zero segredos no Git:** nunca commitar chaves de API, senhas, tokens, certificados (`.pem`, `.key`, `.p12`), arquivos `.env` reais ou credenciais de serviço.
2. **Proibição total de cookies de sessão do Roblox:** **NUNCA** solicitar, armazenar, exportar ou utilizar `.ROBLOSECURITY` em scripts, variáveis locais, workflows ou prompts de IA.
3. **Apenas exemplos seguros versionados:** somente `.env.example` (com valores vazios) pode ser versionado. Arquivos `.env` e `.env.*` permanecem bloqueados no `.gitignore` e verificados por `tools/validation/validate_repo.luau`.
4. **Revogação imediata em caso de vazamento:** se qualquer segredo for acidentalmente exposto em arquivo local ou commit, revogar/rotacionar a credencial imediatamente no provedor antes de limpar o histórico.

---

## 2. Configuração Segura de GitHub Secrets (Etapas Futuras)

Quando o repositório remoto no GitHub for autorizado e configurado pelo responsável:

1. Acessar no GitHub: **Repository → Settings → Secrets and variables → Actions**.
2. Utilizar **Environment secrets** (ex.: ambiente `staging` com aprovação manual obrigatória) em vez de secrets globais sempre que possível.
3. Aplicar princípio do menor privilégio nos workflows:
   - Declarar `permissions: contents: read` explicitamente no topo de cada workflow.
   - Fixar versões de GitHub Actions por commit SHA com comentário da tag correspondente.
   - Nunca imprimir segredos em logs nem passá-los em argumentos de linha de comando visíveis.
4. Segredos nunca devem ser expostos em workflows disparados por `pull_request` de forks externos.

---

## 3. Roblox Open Cloud (Uso Futuro, Não Integrado na Fase 0)

A integração com **Roblox Open Cloud** está **desabilitada na Fase 0** e só deverá ser adotada em fase futura mediante necessidade concreta e aprovação explícita.

Quando autorizada no futuro, seguir obrigatoriamente:

- Criar **API Keys** dedicadas no Creator Dashboard (`create.roblox.com`) em vez de qualquer autenticação baseada em sessão.
- Restringir cada chave ao **menor escopo possível**:
  - Somente o `Universe ID` / ambiente de testes (`staging`) específico.
  - Somente as permissões estritamente necessárias (evitar permissões amplas).
  - Definir data de expiração e restrição de IP quando aplicável.
- Armazenar a chave exclusivamente em **GitHub Environment Secrets** (para automações autorizadas) ou em `.env` local não rastreado pelo Git.
- Nunca utilizar a mesma chave para ambiente de testes e produção.

---

## 4. Matriz de Autorização e Restrições de Automação

### Operações que EXIGEM autorização explícita do usuário

- Criação de repositório remoto no GitHub ou alteração de `git remote`.
- Execução de `git push` para qualquer branch remota.
- Alteração de configurações globais do Windows ou variáveis globais do sistema.
- Adição de novas bibliotecas de terceiros ao `wally.toml` ou novas ferramentas ao `rokit.toml`.
- Qualquer operação destrutiva (remoção de arquivos, branches, históricos ou reset de alterações).
- Integração futura com Roblox Open Cloud ou criação de ambientes/secrets no GitHub.

### Ações que NÃO devem ser automatizadas por agentes/CI

- **Publicação automática em produção** no Roblox.
- **Modificação ou exclusão automática de assets publicados** no Roblox.
- **Aprovação ou merge automático** de Pull Requests em `main` sem revisão humana.
- **Coleta, leitura ou uso de `.ROBLOSECURITY`**.
- **Desativação de regras de segurança, lint ou verificação de segredos** para forçar passagem de pipeline.

---

## 5. Verificação Automatizada na Fase 0

O script [`tools/validation/validate_repo.luau`](../tools/validation/validate_repo.luau), executado localmente e no workflow `.github/workflows/validate.yml`, bloqueia o pipeline caso encontre:
- Qualquer arquivo `.env` ou variante `.env.*` não autorizada (preservando exclusivamente `.env.example`, que ainda assim é inspecionado contra padrões de credenciais reais).
- Outros arquivos e extensões proibidos (`.robloxrc`, `credentials.json`, `.pem`, `.key`, `.p12`, `.pfx`, `.jks`, `.cookie`, `.cookies`, `.secret`, `.secrets`).
- Padrões conhecidos de segredos (cabeçalho de cookie Roblox, GitHub PATs clássicos e fine-grained, AWS Access Key IDs, blocos `BEGIN PRIVATE KEY`).
- **Exclusões por caminho relativo exato:** somente `.git`, `build`, `dist`, `Packages`, `src/ReplicatedStorage/Packages`, `ServerPackages` e `DevPackages` na raiz correspondente são ignorados na varredura; diretórios homônimos em outros locais (ex.: `docs/Packages`, `src/ServerScriptService/Core/build`) continuam sendo inspecionados.

A cobertura automatizada dessas regras é validada em fixtures temporárias isoladas (sem credenciais reais) via [`tests/unit/security_validation.luau`](../tests/unit/security_validation.luau).

---

## 6. Proteção Recomendada para a Branch `main` no GitHub (`ACH-004`)

Em inspeção à API do GitHub (`2026-12-10`), a branch `main` de `https://github.com/doc-akylis/rpg-universo` encontra-se com **`protected: false`** e **`rulesets: 0`**. Nenhuma alteração remota deve ser executada sem autorização explícita do responsável.

### Configuração recomendada (Branch Protection Rule ou Repository Ruleset para `main`)

- **Exigir Pull Request antes do merge:** habilitado (com revisão humana obrigatória; mínimo de 1 aprovação quando houver revisores ou exigência de PR mesmo em fluxo solo).
- **Exigir status checks obrigatórios antes do merge (strict / branch atualizada):**
  1. `Format, Lint, Structure, Security & Lune Tests` *(workflow `Validate` — `.github/workflows/validate.yml`)*
  2. `Validate & Build Rojo Place (.rbxlx)` *(workflow `Build` — `.github/workflows/build.yml`)*
- **Bloquear force push (`allow_force_pushes: false`):** habilitado.
- **Bloquear exclusão da branch (`allow_deletions: false`):** habilitado.
- **Aplicar regras também a administradores (`enforce_admins: true`):** recomendado para evitar desvios acidentais.

### Passos manuais para ativação no GitHub

1. Acessar **https://github.com/doc-akylis/rpg-universo/settings/rules** (ou **Settings → Branches → Add classic branch protection rule**).
2. Selecionar alvo `main` (ou `Default branch`).
3. Ativar: **Restrict deletions**, **Block force pushes**, **Require a pull request before merging** e **Require status checks to pass** selecionando os dois checks exatos listados acima.
4. Salvar e confirmar via consulta `GET https://api.github.com/repos/doc-akylis/rpg-universo/branches/main` que `protected` passou para `true` (ou que o ruleset está ativo em `/rulesets`).
