# GEMINI.md — Instruções Operacionais para o Agente Antigravity / Gemini

Este arquivo complementa e espelha as diretrizes permanentes definidas em [`AGENTS.md`](./AGENTS.md), que devem ser lidas e seguidas integralmente em toda sessão neste repositório (`rpg-universo`).

---

## 1. Papel do Agente e Separação de Ambientes

- **Ambiente principal de engenharia:** Antigravity IDE (Windows), utilizando Luau, Rojo, Rokit, Wally, StyLua, Selene, Lune e Git.
- **Ambiente complementar:** Roblox Studio, utilizado para sincronização local via Rojo, testes de integração no runtime Roblox, validação visual, física, animações e replicação.
- **Restrição absoluta:** nenhuma operação de publicação, alteração de assets publicados ou automação de deploy em produção é permitida sem autorização explícita em etapa futura apropriada.

---

## 2. Hierarquia de Fonte de Verdade

1. `docs/GDD.md` (GDD v2.0): visão, regras e requisitos do produto.
2. `docs/DEVELOPMENT_ROADMAP.md` (Roadmap Mestre v1.0): fases, prioridades, dependências e entregáveis.
3. `docs/TECHNICAL_DESIGN.md` (TDD v1.8): arquitetura técnica geral.
4. `docs/decisions/` (ADRs aprovados `0001`–`0021` — índice em `docs/decisions/README.md`): decisões técnicas específicas, **podendo substituir o TDD somente no escopo explicitamente documentado**.
5. Código implementado e validado (`src/`, `tests/`): implementação subordinada aos documentos vigentes.
6. Relatórios (`docs/`, incluindo `docs/IMPLEMENTATION_STATUS.md` e `docs/DOCUMENTATION_HARMONIZATION_REPORT.md`): evidências e registros, sem autoridade para modificar decisões.

Nunca altere regras aprovadas do GDD sem proposta formal e aprovação prévia. Nunca transforme pendências operacionais ou técnicas (`GDD §21`, `Roadmap §22` — `DEC-001`–`DEC-020` aprovadas via `ADRs 0002`–`0021`, `TDD §23`) em decisões definitivas sem autorização.

---

## 3. Padrões Técnicos Obrigatórios

- Adotar `--!strict` em todos os módulos `.luau` sempre que viável.
- Manter módulos pequenos, coesos, com nomes claros e interfaces tipadas/documentadas.
- Manter autoridade no servidor (`ServerScriptService`) para qualquer validação crítica; nunca confiar em dados provenientes do cliente.
- Tratar erros explicitamente; evitar lógica duplicada, estado global injustificado e abstrações prematuras.
- Gerenciar ferramentas exclusivamente via `rokit.toml` (versões fixadas) e bibliotecas Luau via `wally.toml` (avaliação individual obrigatória; **não instalar Knit**).
- Nunca armazenar segredos, credenciais, tokens ou cookies de sessão do Roblox no projeto.

---

## 4. Ciclo Obrigatório de Entrega por Tarefa (5 Macrofases / 15 Passos — `DIV-006`)

Antes de concluir qualquer implementação de funcionalidade, execute e evidencie integralmente o fluxo oficial (idêntico em `AGENTS.md`, `DEVELOPMENT_ROADMAP.md` §26 e `TECHNICAL_DESIGN.md` §22):

- **Planejamento:** (1) consultar GDD, Roadmap, TDD, ADRs e `docs/IMPLEMENTATION_STATUS.md`; (2) identificar ID oficial da tarefa, dependências e decisões pendentes; (3) inspecionar código existente e estado do Git; (4) elaborar plano técnico com contratos, riscos e lista de arquivos afetados.
- **Implementação:** (5) implementar em escopo estritamente delimitado, sem módulos vazios.
- **Validação:** (6) `stylua --check src tools tests`; (7) `selene validate-config` e `selene src tools tests`; (8) `lune run tools/validation/validate_repo.luau` e testes Lune; (9) `rojo build default.project.json --output build/rpg-universo.rbxlx`; (10) validar no Roblox Studio quando depender do runtime Roblox.
- **Revisão:** (11) revisar `git status` e `git diff`; (12) atualizar documentação impactada (`docs/IMPLEMENTATION_STATUS.md`, TDD, ADRs); (13) registrar limitações, riscos e pendências.
- **Encerramento:** (14) apresentar relatório final obrigatório com evidências reais; (15) registrar commit somente quando autorizado (nunca executar `git push` nem avançar de fase sem autorização).

**Proibido:** marcar tarefas como aprovadas apenas pela criação de arquivos ou simular validações não executadas.

---

## 5. Critérios e Ciclo de Vida de Decisões Arquiteturais (`docs/decisions/`)

Toda mudança arquitetural deve gerar um ADR no índice único [`docs/decisions/README.md`](./docs/decisions/README.md) contendo:
- Metadados (Status, Responsável, Data, Documentos Afetados e Escopo de Substituição do TDD, se aplicável)
- Contexto, Problema, Alternativas, Decisão, Justificativa, Consequências e Sistemas afetados

Ciclo obrigatório: `Proposta` → `Em Revisão` → `Aceita` (aprovação exclusiva do usuário; substitui o TDD apenas no escopo documentado) ou `Rejeitada` (mantida no histórico) → `Substituída por NNNN` (nunca apagar ADRs aprovados).

---

## 6. Limites de Segurança e Git

- Nunca executar comandos destrutivos sem explicar previamente o impacto e obter confirmação.
- Nunca criar repositório remoto ou fazer `git push` sem confirmação explícita do usuário.
- Nunca silenciar alertas de linter globalmente para forçar passagem no CI.
- Em caso de bloqueio técnico ou ferramenta indisponível, documentar a limitação com clareza e propor alternativa viável.
