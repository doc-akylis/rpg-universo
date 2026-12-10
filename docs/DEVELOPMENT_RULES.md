# DEVELOPMENT_RULES — Regras de Desenvolvimento e Fluxo Git

Este documento define o padrão operacional de engenharia, versionamento e controle de qualidade do repositório **`rpg-universo`**.

---

## 1. Estratégia de Branches

| Branch | Finalidade | Política |
| --- | --- | --- |
| `main` | Versão estável e auditável | Recebe alterações apenas via merge revisado após validação completa. Sem commits diretos de trabalho experimental. |
| `develop` | Integração contínua das entregas de fase | Base para criação de branches de trabalho e consolidação antes de promover para `main`. |
| `feature/<escopo>` | Novas funcionalidades aprovadas no roadmap | Criada a partir de `develop`; escopo estritamente delimitado. |
| `fix/<escopo>` | Correções de bugs ou regressões | Criada a partir de `develop` (ou `main` para hotfix crítico). |
| `chore/<escopo>` | Infraestrutura, documentação, CI e manutenção | Criada a partir de `develop` (ou `main` na Fase 0). |

---

## 2. Convenções de Commits

- Usar mensagens claras, concisas e rastreáveis (recomendado padrão Conventional Commits: `chore:`, `docs:`, `feat:`, `fix:`, `test:`, `refactor:`, `ci:`).
- Cada commit deve representar uma unidade lógica coesa e auditável.
- **Nunca** incluir segredos, credenciais, arquivos `.env`, logs locais ou artefatos `.rbxl`/`.rbxlx` em commits.
- **Nunca** executar `git push` ou criar repositório remoto sem confirmação explícita do usuário.

---

## 3. Padrões de Código Luau

- Declarar `--!strict` no início dos módulos `.luau`.
- Manter módulos pequenos, coesos e com responsabilidades bem separadas.
- Exportar e documentar tipos nas interfaces entre módulos.
- Tratar erros explicitamente sem engolir exceções silenciosamente.
- Evitar estado global (`_G`, `shared`) sem justificativa formal em ADR.
- Evitar lógica duplicada e abstrações prematuras.
- Não silenciar avisos do Selene ou do Luau LSP globalmente; qualquer exceção pontual deve ser documentada com justificativa técnica.

---

## 4. Portões Obrigatórios de Qualidade (Local e CI)

Antes de considerar qualquer alteração concluída, executar e validar:

1. **Formatação:** `stylua --check src tools tests`
2. **Análise estática:** `selene validate-config` e `selene src tools tests`
3. **Validação estrutural e segurança:** `lune run tools/validation/validate_repo.luau`
4. **Testes fora do motor:** `lune run tests/unit/environment_smoke.luau` (e demais suites aplicáveis)
5. **Build Rojo:** `rojo build default.project.json --output build/rpg-universo.rbxlx`
6. **Revisão de diff:** `git status` e `git diff`

---

## 5. Governança para Desenvolvimento Assistido por IA

As regras permanentes para agentes de IA estão definidas em [`AGENTS.md`](../AGENTS.md) e [`GEMINI.md`](../GEMINI.md). Nenhuma entrega deve ser marcada como concluída sem evidência real de execução das validações aplicáveis.
