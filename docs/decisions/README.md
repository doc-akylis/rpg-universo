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
| [0007](./0007-dec-006-sistema-de-progressao-dos-personagens.md) | DEC-006: Sistema de Progressão dos Personagens | Accepted *(produto aprovado; 11 parâmetros operacionais pendentes; refinado por `DEC-013`)* | Usuário / Antigravity | 2026-12-10 | `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/TECHNICAL_DESIGN.md`, `docs/IMPLEMENTATION_STATUS.md`, `README.md` |
| [0008](./0008-dec-007-morte-e-consequencias-dos-personagens.md) | DEC-007: Morte e Consequências dos Personagens | APROVADA *(produto aprovado; parâmetros operacionais e técnicos pendentes; compatibilizada com `DEC-002`, `DEC-018`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0009](./0009-dec-008-catalogo-inicial-de-personagens-e-raridades.md) | DEC-008: Catálogo Inicial de Personagens e Raridades | APROVADA *(produto aprovado; estatísticas e questão de variantes pendentes; compatibilizada com slots/`DEC-006`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0010](./0010-dec-009-escala-do-universo-no-lancamento.md) | DEC-009: Escala do Universo no Lançamento | APROVADA *(produto aprovado; quantidades exatas e protótipos espaciais pendentes; integra `DEC-001`, `DEC-015`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0011](./0011-dec-010-envelhecimento-e-biologia-das-racas.md) | DEC-010: Envelhecimento e Biologia das Raças | APROVADA *(produto aprovado; ambiguidade `1-c` × `3-a` registrada para validação; integra `DEC-006`, `DEC-012`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0012](./0012-dec-011-regras-operacionais-e-politicas-das-organizacoes.md) | DEC-011: Regras Operacionais e Políticas das Organizações | APROVADA *(produto aprovado; ambiguidade sobre independentes registrada; complementa `DEC-004`, integra `DEC-014`, `DEC-018`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0013](./0013-dec-012-romance-familia-e-relacoes-avancadas.md) | DEC-012: Romance, Família e Relações Avançadas | APROVADA *(produto aprovado; subordinada a políticas Roblox; integra `DEC-010`, `DEC-013`, `DEC-019`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0014](./0014-dec-013-morte-afastamento-e-autonomia-dos-companheiros.md) | DEC-013: Morte, Afastamento e Autonomia dos Companheiros | APROVADA *(produto aprovado; refina `DEC-006`: evolução independente opcional pelo jogador; integra `DEC-007`, `DEC-012`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0015](./0015-dec-014-construcao-de-propriedades-e-estabelecimentos.md) | DEC-014: Construção de Propriedades e Estabelecimentos | APROVADA *(produto aprovado; separada da gestão simplificada `DEC-003`; protótipo espacial pendente; integra `DEC-011`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0016](./0016-dec-015-ciclo-ambiental-e-eventos-globais.md) | DEC-015: Ciclo Ambiental e Eventos Globais | APROVADA *(produto aprovado; durações e probabilidades pendentes; integra `DEC-001`, `DEC-002`, `DEC-009`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0017](./0017-dec-016-finais-e-encerramento-da-jornada.md) | DEC-016: Finais e Encerramento da Jornada | APROVADA *(produto aprovado; estrutura aberta composicional; integra `DEC-017`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0018](./0018-dec-017-conteudo-apos-encerramento-da-campanha.md) | DEC-017: Conteúdo Após o Encerramento da Campanha | APROVADA *(produto aprovado; lista de recursos compartilháveis pendente; preserva `CONT-002`; integra `DEC-016`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0019](./0019-dec-018-pvp-e-conflitos-entre-jogadores.md) | DEC-018: PvP e Conflitos Entre Jogadores | APROVADA *(produto aprovado; parâmetros de criminalidade/guerras pendentes; integra `DEC-004`, `DEC-007`, `DEC-011`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0020](./0020-dec-019-comunicacao-e-ferramentas-sociais.md) | DEC-019: Comunicação e Ferramentas Sociais | APROVADA *(produto aprovado; subordinada a políticas Roblox; complementa `DEC-005`)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |
| [0021](./0021-dec-020-idiomas-e-localizacao.md) | DEC-020: Idiomas e Localização | APROVADA *(produto aprovado; `pt-BR`, `en`, `es` no lançamento e `i18n` desde a Fase 1; expansão contínua pendente)* | Usuário / Antigravity | 2026-12-11 | `docs/GDD.md`, `docs/TECHNICAL_DESIGN.md`, `docs/DEVELOPMENT_ROADMAP.md`, `docs/IMPLEMENTATION_STATUS.md` |

> **Separação obrigatória:** Todas as **20 decisões de produto (`DEC-001`–`DEC-020`)** encontram-se formalmente **aprovadas** (`ADR 0002`–`ADR 0021`). A aprovação de produto **não** equivale à definição de parâmetros operacionais (fórmulas, percentuais, custos, limites numéricos), **não** substitui protótipos técnicos (`TDD §23` / `PROTO-001`) e **não** significa que os sistemas tenham sido implementados.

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
