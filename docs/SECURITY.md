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

O script [`tools/validation/validate_repo.luau`](../tools/validation/validate_repo.luau), executado localmente e no workflow `.github/workflows/validate.yml`, bloqueia o build caso encontre:
- Arquivos proibidos (`.env`, `.env.local`, `.robloxrc`, `credentials.json`, `.pem`, `.key`, `.cookie`, etc.).
- Padrões conhecidos de segredos (cabeçalho de cookie Roblox, GitHub PATs, AWS Access Key IDs, blocos `BEGIN PRIVATE KEY`).
