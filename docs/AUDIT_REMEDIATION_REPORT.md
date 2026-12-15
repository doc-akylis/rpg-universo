# AUDIT_REMEDIATION_REPORT — Remediação Pós-Auditoria (`ACH-001` a `ACH-004`)

**Projeto:** `rpg-universo` (RPG Multiplayer de Mundo Vivo — Roblox)  
**Repositório:** https://github.com/doc-akylis/rpg-universo  
**Data da remediação:** 2026-12-10  
**Referência da auditoria:** Auditoria independente de `10/12/2026` (`ACH-001` a `ACH-004`)  
**Branch de referência:** `main`  
**Commit de referência (HEAD inicial):** `2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`

---

## 1. Resumo Executivo dos Achados

| Achado | Correção | Validação | Status |
|---|---|---|---|
| **ACH-001** | Atualização do estado oficial em `docs/IMPLEMENTATION_STATUS.md` com fatos verificáveis do GitHub e do CI | Evidência da API do GitHub (`repos`, `branches/main`, `actions/runs`, `check-runs`) + auditoria documental | **CONCLUÍDO (LOCAL)** |
| **ACH-002** | Harmonização de versões (`TDD v1.7`), índice de ADRs (`0001`–`0007`) e status das `DEC` em `AGENTS.md`, `GEMINI.md` e `README.md` | Auditoria automatizada de referências e links Markdown (26 arquivos `.md`, 0 links quebrados) | **CONCLUÍDO (LOCAL)** |
| **ACH-003** | Endurecimento de `tools/validation/validate_repo.luau` (detecção geral de `.env.*` preservando `.env.example`; exclusões por caminho relativo exato) + 7 testes controlados em `tests/unit/security_validation.luau` + integração em `validate.yml` e `docs/SECURITY.md` | `lune run tools/validation/validate_repo.luau`, `lune run tests/unit/security_validation.luau` (`7/7`), `stylua --check`, `selene` | **CONCLUÍDO (LOCAL)** |
| **ACH-004** | Inspeção da branch `main` (`protected: false`, `rulesets: 0`), identificação dos 2 status checks exatos e documentação da proteção recomendada e passos manuais em `docs/SECURITY.md` e neste relatório *(sem alterar configurações remotas sem autorização)* | Inspeção da API do GitHub (`branches/main`, `rulesets`, `check-runs`) | **PREPARADO — AGUARDANDO ATIVAÇÃO AUTORIZADA NO GITHUB** |

---

## 2. Estado Inicial do Git e Commit de Referência

Inspecionado antes de qualquer alteração local:

- **Branch atual:** `main` (acompanhando `origin/main`)
- **Commit HEAD:** `2d3ab2dc00ce1be081b88edff6d19ad18ac690b0` (`chore: initialize RPG universe project infrastructure`)
- **Remote `origin`:** `https://github.com/doc-akylis/rpg-universo.git` (fetch e push)
- **Working tree inicial:** limpo (nenhuma alteração local não relacionada)

### Evidências Verificáveis do GitHub (consulta à API em `2026-12-10`)

- **Repositório:** `https://github.com/doc-akylis/rpg-universo` — `visibility: public`, `private: false`, `default_branch: main`.
- **Branch `main`:** `sha: 2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`, **`protected: false`**, **`rulesets: 0`**.
- **GitHub Actions executados para `2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`:**
  - Workflow **`Validate`** — Run ID `48614791531` (`status: completed`, `conclusion: success`) → Check **`Format, Lint, Structure, Security & Lune Tests`** (`id: 149396568493`).
  - Workflow **`Build`** — Run ID `48614791424` (`status: completed`, `conclusion: success`) → Check **`Validate & Build Rojo Place (.rbxlx)`** (`id: 149396569309`, artefato `.rbxlx` gerado e validado pelo CI).

---

## 3. Arquivos Criados e Modificados

### Criados (2)
1. [`tests/unit/security_validation.luau`](../tests/unit/security_validation.luau) — suíte controlada de 7 testes de segurança em fixtures temporárias isoladas.
2. [`docs/AUDIT_REMEDIATION_REPORT.md`](./AUDIT_REMEDIATION_REPORT.md) — este relatório de remediação.

### Modificados (7)
1. [`docs/IMPLEMENTATION_STATUS.md`](./IMPLEMENTATION_STATUS.md) — **ACH-001** (estado real do GitHub, commit inicial publicado, CI remoto concluído, distinção explícita entre validação automatizada de infraestrutura e testes no Roblox Studio/gameplay, `protected: false` registrado sem simular proteção ativa).
2. [`AGENTS.md`](../AGENTS.md) — **ACH-002** (`TDD v1.1` → `v1.7`, ADRs `0001`–`0007`, `DEC-001`–`DEC-006` aprovadas / `DEC-007`–`DEC-020` pendentes).
3. [`GEMINI.md`](../GEMINI.md) — **ACH-002** (`TDD v1.1` → `v1.7`, ADRs `0001`–`0007`, `DEC-001`–`DEC-006` aprovadas / `DEC-007`–`DEC-020` pendentes).
4. [`README.md`](../README.md) — **ACH-002** (`TDD v1.6` → `v1.7`, ADRs `0001`–`0007`, `DEC-001`–`DEC-006` aprovadas / `DEC-007`–`DEC-020` pendentes, link para este relatório).
5. [`tools/validation/validate_repo.luau`](../tools/validation/validate_repo.luau) — **ACH-003** (detecção abrangente de `.env` e qualquer `.env.*` exceto `.env.example`; substituição de `IGNORED_SCAN_DIRS` por `IGNORED_SCAN_PATHS` com caminhos relativos exatos; suporte a `--scan-dir <diretorio>` para testes isolados).
6. [`.github/workflows/validate.yml`](../.github/workflows/validate.yml) — **ACH-003** (inclusão de `lune run tests/unit/security_validation.luau` na etapa de testes standalone do CI).
7. [`docs/SECURITY.md`](./SECURITY.md) — **ACH-003 e ACH-004** (documentação do validador endurecido, da suíte de testes de segurança e da proteção recomendada para a branch `main`).

---

## 4. Detalhamento das Correções Aplicadas

### ACH-001 — Estado Oficial de Implementação
- Atualizado `docs/IMPLEMENTATION_STATUS.md` para refletir repositório público criado, branch `main`, commit inicial `2d3ab2dc00ce1be081b88edff6d19ad18ac690b0`, remote `origin` configurado e workflows `Validate` e `Build` concluídos com sucesso no GitHub Actions.
- Preservadas rigorosamente: Fase 0 como fase em curso, Fase 1 como `NÃO INICIADO`, ausência de branch `develop`, ausência de proteção ativa na branch `main` (`protected: false`), ausência de testes executados no Roblox Studio, `DEC-001`–`DEC-006` aprovadas e `DEC-007`–`DEC-020` (14 decisões) pendentes.

### ACH-002 — Harmonização Documental
- Corrigidas todas as referências defasadas em `AGENTS.md` (`TDD v1.1` → `v1.7`), `GEMINI.md` (`TDD v1.1` → `v1.7`) e `README.md` (`TDD v1.6` → `v1.7`, ADRs `0001`–`0006` → `0001`–`0007`, `DEC-001`–`DEC-006` aprovadas / `DEC-007`–`DEC-020` pendentes).
- Hierarquia documental (`GDD → Roadmap → TDD → ADRs aprovados → Código → Relatórios`) e conteúdo decisório de `DEC-001`–`DEC-006` preservados integralmente.

### ACH-003 — Endurecimento da Validação de Segredos e Arquivos Proibidos
- **Arquivos `.env.*`:** implementada `isForbiddenEnvFilename`, bloqueando `.env` e qualquer variante `.env.*` (`.env.local`, `.env.staging`, `.env.test`, `.env.custom`, etc., case-insensitive), preservando exclusivamente `.env.example` (que continua sendo escaneado por `SECRET_PATTERNS` para impedir credenciais reais).
- **Exclusões por caminho relativo exato:** `IGNORED_SCAN_DIRS` (por nome solto) foi substituído por `IGNORED_SCAN_PATHS` com caminhos relativos exatos a partir da raiz (`.git`, `build`, `dist`, `Packages`, `src/ReplicatedStorage/Packages`, `ServerPackages`, `DevPackages`). Diretórios homônimos em outros caminhos (ex.: `docs/Packages`, `src/ServerScriptService/Core/build`) passam a ser inspecionados integralmente.
- **Testes de segurança (`tests/unit/security_validation.luau`):** 7 testes automatizados em Lune usando fixtures temporárias sob `build/_security_validation_fixtures` (removidas automaticamente após cada teste) e padrões sintéticos gerados dinamicamente (nenhuma credencial real no repositório).

### ACH-004 — Preparação da Proteção da Branch `main`
- **Estado real verificado na API do GitHub (`2026-12-10`):** `protected: false`, `rulesets: 0`.
- **Nenhuma configuração remota foi alterada** (respeitando a restrição de autorização explícita).
- **Configuração recomendada:**
  - Alvo: branch `main` (via Repository Ruleset ou Classic Branch Protection Rule).
  - Exigir Pull Request antes do merge.
  - Bloquear force push (`allow_force_pushes: false`).
  - Bloquear exclusão da branch (`allow_deletions: false`).
  - Exigir aprovação dos status checks obrigatórios (com branch atualizada / strict):
    1. `Format, Lint, Structure, Security & Lune Tests` *(workflow `Validate`)*
    2. `Validate & Build Rojo Place (.rbxlx)` *(workflow `Build`)*
  - Aplicar regras também a administradores (`enforce_admins: true`, recomendado).
- **Ativação:** passos detalhados registrados em [`docs/SECURITY.md`](./SECURITY.md#6-proteção-recomendada-para-a-branch-main-no-github-ach-004).

---

## 5. Testes Executados, Evidências de Segurança e Integridade Documental

Todas as 12 verificações obrigatórias da Seção 7 serão registradas com evidência real de execução na entrega final (executadas sobre o estado final dos arquivos após a criação deste relatório):

- `stylua --check src tools tests`
- `selene validate-config` e `selene src tools tests`
- `lune run tools/validation/validate_repo.luau`
- `lune run tests/unit/environment_smoke.luau`
- `lune run tests/unit/security_validation.luau` (7 cenários cobrindo `.env.example` limpo, `.env.example` com segredo sintético, variantes `.env.*`, extensões sensíveis/nomes proibidos, diretórios homônimos fora dos caminhos autorizados, todos os 5 padrões de segredo suportados e ausência de falsos positivos em arquivos legítimos)
- `rojo sourcemap default.project.json`
- `rojo build default.project.json --output build/rpg-universo.rbxlx`
- Auditoria de links Markdown, versões, índice de ADRs (`0001`–`0007`) e status `DEC-001`–`DEC-006` / `DEC-007`–`DEC-020`
- `git diff --check` e revisão integral do diff final

---

## 6. Pendências Restantes

1. **Publicação local das correções:** commit e push das alterações desta remediação aguardam revisão e autorização explícita do usuário.
2. **Ativação da proteção da branch `main` no GitHub (`ACH-004`):** branch continua com `protected: false` até ativação autorizada pelo responsável.
3. **Execução futura no Roblox Studio:** nenhum teste no runtime Roblox foi executado nesta etapa.
4. **Decisões `DEC-007`–`DEC-020` e protótipos TDD §23 (`PROTO-001` etc.):** permanecem pendentes conforme `docs/IMPLEMENTATION_STATUS.md`.

---

## 7. Confirmações de Escopo

- **Nenhuma funcionalidade de gameplay foi implementada.**
- **A Fase 1 continua `NÃO INICIADO`.**
- **Nenhuma decisão aprovada (`DEC-001`–`DEC-006` ou ADRs `0001`–`0007`) teve seu conteúdo decisório alterado.**
- **Nenhuma configuração remota do GitHub foi modificada, e nenhum `git commit`, `git push` ou operação destrutiva foi executado.**
