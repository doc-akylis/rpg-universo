# AGENTS.md — Diretrizes Permanentes para Agentes de Desenvolvimento

Este documento estabelece as regras obrigatórias para qualquer agente de IA (incluindo Antigravity IDE / Gemini) que atuar no repositório **`rpg-universo`** (RPG Multiplayer de Mundo Vivo no Roblox).

---

## 1. Fonte de Verdade e Hierarquia de Referência

Em caso de conflito ou dúvida, consulte e respeite estritamente esta ordem de prioridade:

1. **GDD** (`docs/GDD.md` — v2.0): visão, regras e requisitos do produto.
2. **Roadmap** (`docs/DEVELOPMENT_ROADMAP.md` — v1.0): fases, prioridades, dependências e entregáveis.
3. **TDD** (`docs/TECHNICAL_DESIGN.md` — v1.8): arquitetura técnica geral.
4. **ADRs aprovados** (`docs/decisions/` — ADRs `0001`–`0021`): decisões técnicas específicas, **podendo substituir o TDD somente no escopo explicitamente documentado**.
5. **Código** (`src/`, `tests/`): implementação subordinada aos documentos vigentes.
6. **Relatórios** (`docs/`): evidências e registros, sem autoridade para modificar decisões.

> **Governança harmonizada (`CONT-001` resolvido):** o índice único de ADRs fica em [`docs/decisions/README.md`](./docs/decisions/README.md), o estado oficial das fases em [`docs/IMPLEMENTATION_STATUS.md`](./docs/IMPLEMENTATION_STATUS.md) e o histórico completo das harmonizações em [`docs/DOCUMENTATION_HARMONIZATION_REPORT.md`](./docs/DOCUMENTATION_HARMONIZATION_REPORT.md).

### Regra de imutabilidade do GDD e decisões pendentes

- **NUNCA** modifique regras aprovadas do GDD nem invente especificações de gameplay por suposição.
- Qualquer proposta de alteração no GDD deve ser registrada formalmente como proposta de mudança (ou ADR em `docs/decisions/`) e aguardar aprovação explícita do responsável pelo projeto antes da implementação.
- **NUNCA** transforme pendências operacionais ou técnicas em decisões definitivas por conta própria: consulte sempre `docs/GDD.md` (§21), `docs/DEVELOPMENT_ROADMAP.md` (§22 — `DEC-001`–`DEC-020` aprovadas via `ADRs 0002`–`0021`, com parâmetros operacionais ainda abertos), `docs/TECHNICAL_DESIGN.md` (§23, decisões que exigem protótipo) e `docs/IMPLEMENTATION_STATUS.md` antes de projetar ou implementar qualquer sistema.

---

## 2. Padrões Obrigatórios de Implementação (Luau / Roblox)

Todo código criado ou modificado neste repositório deve seguir:

- **Tipagem estrita:** utilizar `--!strict` no topo dos arquivos `.luau` sempre que viável.
- **Módulos pequenos e coesos:** cada módulo deve ter uma responsabilidade única e bem delimitada.
- **Separação de responsabilidades:** respeitar rigorosamente os limites entre `ReplicatedStorage` (compartilhado/configuração/pacotes), `ServerScriptService` (lógica autoritativa do servidor), `ServerStorage` (recursos exclusivos do servidor) e `StarterPlayer/StarterPlayerScripts` (apresentação e entrada do cliente).
- **Nomes claros e consistentes:** evitar abreviações obscuras; usar nomenclatura explícita para módulos, funções, eventos e tipos.
- **Interfaces documentadas:** exportar tipos (`export type`) e documentar contratos de entrada, saída e pré-condições nas fronteiras dos módulos.
- **Tratamento explícito de erros:** não silenciar falhas com `pcall` vazio; propagar ou registrar erros com contexto claro.
- **Dependências criteriosas:** evitar dependências desnecessárias. Cada pacote Wally deve ser avaliado individualmente quanto a origem, licença, manutenção ativa e compatibilidade, e documentado em `docs/DEPENDENCIES.md`. **Não adotar Knit** como framework central (repositório arquivado).
- **Sem lógica duplicada:** centralizar regras compartilhadas em módulos apropriados, sem criar abstrações prematuras.
- **Sem estado global injustificado:** evitar `_G`, `shared` ou singletons implícitos sem justificativa arquitetural registrada.
- **Segurança autoritativa no servidor:** **NUNCA** confiar no cliente para validar operações críticas (combate, economia, inventário, progressão, persistência, permissões).
- **Zero segredos no código:** nunca incluir chaves de API, tokens, senhas ou cookies de sessão do Roblox em código, configurações, testes ou histórico do Git.
- **Sem abstrações prematuras:** implementar exatamente o necessário para a etapa aprovada do roadmap.

---

## 3. Processo Obrigatório por Funcionalidade (Fluxo Oficial Padronizado — `DIV-006`)

Toda funcionalidade futura (a partir da Fase 1) **DEVE** seguir integralmente estas **5 macrofases e 15 etapas padronizadas** (idênticas em `AGENTS.md`, `GEMINI.md`, `DEVELOPMENT_ROADMAP.md` §26 e `TECHNICAL_DESIGN.md` §22):

### 1. Planejamento
1. **Consultar os documentos vigentes** (`docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, ADRs em `docs/decisions/` e `docs/IMPLEMENTATION_STATUS.md`).
2. **Identificar a funcionalidade, seu ID oficial no Roadmap** e verificar dependências e decisões pendentes (`DEC-*` e TDD §23).
3. **Inspecionar o código existente e o estado do Git** antes de propor ou executar alterações; nunca sobrescrever arquivos sem ler seu conteúdo.
4. **Elaborar plano técnico** claro e verificável identificando contratos, riscos e lista explícita de arquivos que serão criados ou alterados.

### 2. Implementação
5. **Implementar em escopo estritamente delimitado**, sem criar módulos vazios nem realizar refatorações fora da tarefa.

### 3. Validação
6. **Executar formatação:** `stylua --check src tools tests`.
7. **Executar análise estática:** `selene validate-config` e `selene src tools tests`.
8. **Executar validação estrutural/segurança e testes fora do motor:** `lune run tools/validation/validate_repo.luau` e testes aplicáveis (`lune run ...`).
9. **Realizar build real:** `rojo build default.project.json --output build/rpg-universo.rbxlx`.
10. **Validar no Roblox Studio** quando a funcionalidade depender do runtime Roblox (registrando explicitamente o que foi e o que não foi executado).

### 4. Revisão
11. **Analisar o diff completo** (`git status` e `git diff`) verificando escopo, qualidade e ausência de segredos ou arquivos descartáveis.
12. **Atualizar a documentação impactada** (`docs/IMPLEMENTATION_STATUS.md`, `docs/TECHNICAL_DESIGN.md`, `docs/ARCHITECTURE.md`, `docs/DEPENDENCIES.md`, ADRs em `docs/decisions/`, etc.).
13. **Registrar limitações, riscos e pendências** conhecidas de forma transparente.

### 5. Encerramento
14. **Apresentar relatório final obrigatório** com evidências reais de execução (seguindo os campos exigidos em `DEVELOPMENT_ROADMAP.md` §26).
15. **Registrar commit somente quando autorizado** pelo fluxo/usuário (nunca executar `git push` nem avançar automaticamente de fase sem autorização explícita).

> **Regra crítica:** A IA **NÃO** pode declarar uma funcionalidade como concluída apenas por ter criado seus arquivos. Conclusão exige execução real e evidência de formatação, lint, testes e build.

---

## 4. Mudanças Arquiteturais e Ciclo de Vida de ADRs (`docs/decisions/`)

Toda decisão ou alteração arquitetural relevante deve ser registrada em `docs/decisions/` seguindo o padrão numerado (`NNNN-titulo-curto.md`) e listada no índice único [`docs/decisions/README.md`](./docs/decisions/README.md).

Cada ADR deve conter obrigatoriamente:

1. **Metadados:** Status, Responsável, Data, Documentos Afetados e Escopo de Substituição do TDD (se aplicável).
2. **Contexto**
3. **Problema**
4. **Alternativas**
5. **Decisão**
6. **Justificativa**
7. **Consequências**
8. **Sistemas afetados**

### Ciclo de vida obrigatório de um ADR

- **Proposta (`Proposta`):** redigida com o template oficial sem alterar código ou regras antes da aprovação.
- **Revisão (`Em Revisão`):** verificação de compatibilidade com GDD, Roadmap, TDD, segurança, desempenho e protótipos quando aplicável.
- **Aprovação (`Aceita`):** exclusiva do responsável pelo projeto (usuário); um ADR aprovado pode substituir o TDD **somente no escopo explicitamente documentado**.
- **Rejeição (`Rejeitada`):** preservada no histórico com justificativa da recusa.
- **Substituição (`Substituída por NNNN`):** ADRs aprovados nunca são apagados; um novo ADR aprovado declara explicitamente qual ADR anterior substitui.

---

## 5. Regras Invioláveis de Segurança e Operação

- **Não publicar** nenhuma experiência no Roblox nem modificar assets publicados.
- **Não utilizar** nem solicitar cookies de sessão do Roblox (`.ROBLOSECURITY`).
- **Não armazenar** tokens, senhas ou credenciais no repositório.
- **Não executar** comandos destrutivos (`rm -rf`, `git reset --hard`, `git push --force`, exclusão de branches/repositórios) sem explicar previamente o impacto e obter autorização explícita.
- **Não criar** repositórios remotos nem executar `git push` sem confirmação explícita do usuário quanto ao destino e à operação.
- **Não alterar** configurações globais do sistema operacional sem necessidade e autorização.
- **Não simular sucesso:** se uma ferramenta, teste ou integração falhar ou estiver bloqueada, registrar exatamente o estado real, a causa e a alternativa recomendada.
- **Não silenciar avisos globalmente** no Selene ou no Luau LSP apenas para obter uma validação verde; qualquer exceção de regra exige justificativa documentada.

---

## 6. Comandos de Referência do Ambiente

```powershell
# Instalar / sincronizar ferramentas fixadas no rokit.toml
rokit install

# Formatação (verificação e aplicação)
stylua --check src tools tests
stylua src tools tests

# Análise estática
selene src tools tests

# Validação de estrutura, configurações e segredos (Lune)
lune run tools/validation/validate_repo.luau

# Testes unitários/smoke fora do Roblox Studio (Lune)
lune run tests/unit/environment_smoke.luau

# Build do projeto Rojo
rojo build default.project.json --output build/rpg-universo.rbxlx

# Sourcemap para Luau LSP
rojo sourcemap default.project.json --output sourcemap.json

# Sincronização local com Roblox Studio (somente sessão de teste local)
rojo serve default.project.json
```
