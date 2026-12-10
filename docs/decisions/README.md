# Decisões Arquiteturais (ADRs) — Índice Único (`docs/decisions/`)

Este diretório é o **local oficial e único** para todos os **Registros de Decisão Arquitetural (ADRs)** do projeto **`rpg-universo`** (padronização `DIV-002`, substituindo qualquer referência anterior a `DECISIONS.md`).

---

## 1. Índice Único de ADRs

| ID | Título | Status | Responsável | Data | Documentos Afetados |
| --- | --- | --- | --- | --- | --- |
| [0001](./0001-toolchain-rokit-e-fundacao-fase-0.md) | Adoção da toolchain fixada via Rokit e fundação sem Knit (Fase 0) | Aceita *(diretriz explícita da Fase 0)* | Usuário / Antigravity | 2026-12-07 | `rokit.toml`, `wally.toml`, `default.project.json`, `docs/DEPENDENCIES.md`, `docs/ARCHITECTURE.md`, `.github/workflows/*` |
| [0002](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md) | DEC-001: Evolução do Mundo Sem Jogadores Conectados | Aceita *(produto aprovado; motor híbrido sujeito a `PROTO-001`)* | Usuário / Antigravity | 2026-12-08 | `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/prototypes/PROTO-001-hybrid-world-simulation.md` |
| [0003](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md) | DEC-002: Modelo Misto de Colapso e Recuperação Regional | Aceita *(produto aprovado; implicações técnicas e protótipos pendentes)* | Usuário / Antigravity | 2026-12-08 | `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md`, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md` |
| [0004](./0004-dec-003-propriedades-negocios-e-renda-passiva.md) | DEC-003: Propriedades, Negócios e Renda Passiva dos Jogadores | Aceita *(produto aprovado; parâmetros operacionais e protótipos pendentes)* | Usuário / Antigravity | 2026-12-08 | `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md`, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md`, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md` |
| [0005](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) | DEC-004: Facções, Organizações e Autoridade Coletiva | Aceita *(produto aprovado; 10 pendências operacionais e protótipos abertos)* | Usuário / Antigravity | 2026-12-09 | `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md`, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md`, `docs/decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md`, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md` |
| [0006](./0006-dec-005-grupos-e-parties-temporarias.md) | DEC-005: Grupos e Parties Temporárias | Aceita *(produto aprovado; 12 parâmetros operacionais pendentes)* | Usuário / Antigravity | 2026-12-09 | `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md`, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md`, `docs/decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md`, `docs/decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md`, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md` |
| [0007](./0007-dec-006-sistema-de-progressao-dos-personagens.md) | DEC-006: Sistema de Progressão dos Personagens | Accepted *(produto aprovado; 11 parâmetros operacionais pendentes)* | Usuário / Antigravity | 2026-12-10 | `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md`, `docs/decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md`, `docs/decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md`, `docs/decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md`, `docs/decisions/0006-dec-005-grupos-e-parties-temporarias.md`, `docs/prototypes/PROTO-001-hybrid-world-simulation.md`, `README.md` |

*(Nenhum ADR adicional foi inventado ou aprovado automaticamente. Novas decisões técnicas só passam a `Aceita` mediante aprovação explícita do responsável pelo projeto.)*

---

## 2. Posição na Hierarquia Documental (`CONT-001`)

1. **GDD** (`docs/GDD.md`): visão, regras e requisitos do produto.
2. **Roadmap** (`docs/DEVELOPMENT_ROADMAP.md`): fases, prioridades, dependências e entregáveis.
3. **TDD** (`docs/TECHNICAL_DESIGN.md`): arquitetura técnica geral.
4. **ADRs aprovados** (`docs/decisions/`): decisões técnicas específicas, **podendo substituir o TDD somente no escopo explicitamente documentado**.
5. **Código** (`src/`, `tests/`): implementação subordinada aos documentos vigentes.
6. **Relatórios** (`docs/`): evidências e registros, sem autoridade para modificar decisões.

---

## 3. Ciclo de Vida de um ADR

Todo ADR deve seguir formalmente este fluxo:

1. **Proposta (`Proposta`):**
   - Criar `docs/decisions/NNNN-titulo-curto.md` usando o template abaixo, identificando autor/responsável, data, documentos afetados e, se aplicável, o escopo exato do TDD que se propõe substituir.
   - Registrar a entrada na tabela do Índice Único acima com status `Proposta`.
2. **Revisão (`Em Revisão`):**
   - Verificar compatibilidade com o GDD (sem alterar regras de produto sem autorização), Roadmap, TDD, segurança, desempenho e ADRs anteriores.
   - Avaliar alternativas reais, riscos e consequências; quando uma decisão depender de validação empírica (ex.: TDD §23), realizar protótipo antes da aprovação final.
3. **Aprovação (`Aceita`):**
   - Apenas o responsável pelo projeto (**usuário**) tem autoridade para mudar o status para `Aceita`.
   - A partir da aprovação, o ADR entra em vigor e substitui o TDD **estritamente no escopo explicitamente documentado**, devendo `docs/TECHNICAL_DESIGN.md` e `docs/IMPLEMENTATION_STATUS.md` referenciá-lo.
4. **Rejeição (`Rejeitada`):**
   - Se recusado, o arquivo **não é apagado**; seu status passa para `Rejeitada` com registro claro da justificativa para preservar memória histórica e evitar retrabalho.
5. **Substituição (`Substituída por NNNN`):**
   - ADRs aceitos nunca são removidos ou reescritos silenciosamente. Quando uma nova decisão técnica substituir uma anterior, cria-se um novo ADR (`MMMM`) que declara explicitamente qual ADR anterior substitui e, após aprovação de `MMMM`, o ADR anterior recebe status `Substituída por MMMM`.

---

## 4. Convenção de Nomenclatura

- Formato obrigatório: `NNNN-titulo-curto-em-kebab-case.md` (ex.: `0002-estrategia-rede-cliente-servidor.md`).
- Numeração sequencial de 4 dígitos, sem reutilizar números de ADRs rejeitados ou substituídos.

---

## 5. Template Obrigatório de ADR

```markdown
# NNNN — Título da Decisão

- **Status:** Proposta | Em Revisão | Aceita | Rejeitada | Substituída por MMMM
- **Responsável:** <Nome / Papel>
- **Data:** AAAA-MM-DD
- **Documentos Afetados:** `docs/TECHNICAL_DESIGN.md` (§X), `docs/...`
- **Escopo de Substituição do TDD (se aplicável):** Nenhum | Substitui exclusivamente `docs/TECHNICAL_DESIGN.md` §X.Y quanto a <escopo delimitado>

## 1. Contexto
Descreva o cenário atual, restrições técnicas, requisitos do GDD/Roadmap e forças em jogo.

## 2. Problema
Defina de forma clara e objetiva qual problema arquitetural precisa ser resolvido.

## 3. Alternativas
Liste as opções avaliadas (incluindo prós e contras reais de cada uma).

## 4. Decisão
Declare objetivamente a opção escolhida (ou proposta, enquanto não aprovada).

## 5. Justificativa
Explique por que esta decisão é a mais adequada diante das alternativas e restrições.

## 6. Consequências
Registre impactos positivos, trade-offs, custos de manutenção e riscos conhecidos.

## 7. Sistemas Afetados
Liste os diretórios, serviços, ferramentas, workflows ou módulos impactados.
```
