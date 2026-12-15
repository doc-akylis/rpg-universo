# 0019 — DEC-018: PvP e Conflitos Entre Jogadores

- **Identificador:** `DEC-018` (`ADR 0019`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; subordinada às regras contextuais de morte da `DEC-007` e à estrutura política de `DEC-004`/`DEC-011`; parâmetros numéricos e fórmulas pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§11.3, §21), `docs/TECHNICAL_DESIGN.md` (§12.4–§12.5, §14, §23), `docs/DEVELOPMENT_ROADMAP.md` (§12 Fase 8 `COM-009`, §14 Fase 10 `MUL-007`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-018`** sobre PvP aberto com zonas seguras, duelos configuráveis, criminalidade/investigação contextual e guerras territoriais persistentes, orientando o combate autoritativo e a sincronização multi-servidor no TDD.

---

## 1. Contexto e Problema

O GDD (§11.3) previa PvP com balanceamento próprio, mas mantinha pendente (`DEC-018`) onde o PvP seria permitido, como funcionariam duelos, quais seriam as consequências de derrota e ataques injustificados, e como conflitos organizados e guerras territoriais impactariam o mundo persistente.

---

## 2. Objetivo

Definir as regras oficiais de combate entre jogadores, distinguindo claramente PvP individual, duelo amistoso, crime/ataque injustificado, guerra organizada e disputa territorial com consequências persistentes.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-018`), que aprovou PvP aberto em grande parte do mundo com zonas seguras e regras contextuais, duelos personalizáveis com recompensas opcionais, consequências variáveis respeitando `DEC-007`, sistema contextual de criminalidade/investigação/punições e guerras por territórios e recursos com consequências persistentes.

---

## 4. Decisão Aprovada (`DEC-018`)

Respostas integralmente aprovadas pelo usuário:

1. **1-d:** **PvP permitido em grande parte do mundo**, com **zonas seguras** e **regras contextuais**.
2. **2-c:** **Duelos com regras personalizáveis** e **recompensas opcionais**.
3. **3-d:** **Consequências variáveis** conforme local, atividade e tipo de conflito, **respeitando a `DEC-007`**.
4. **4-d:** **Sistema contextual de criminalidade**, investigação, punições e consequências políticas.
5. **5-c:** **Guerras por territórios e recursos**, com **consequências persistentes**.

---

## 5. Diretrizes Obrigatórias

- O PvP **não** fica restrito a arenas: é permitido em grande parte do mundo aberto, equilibrado por zonas seguras claras e regras contextuais.
- Deve-se distinguir formalmente: **PvP individual**, **duelo amistoso** (com regras personalizáveis e recompensas opcionais), **crime/ataque injustificado**, **guerra organizada** e **conflito territorial**.
- Todas as consequências de derrota em PvP respeitam rigorosamente a `DEC-007` (contexto, proteção contra perdas arbitrárias e excepcionalidade da morte permanente).
- Ataques injustificados acionam sistema contextual de criminalidade, investigação, punições e repercussões políticas/reputacionais.
- Guerras por territórios e recursos apoiam-se nas estruturas de facções e organizações já aprovadas em `DEC-004` e `DEC-011` e produzem consequências persistentes no mundo.

---

## 6. Regras que Não Devem Ser Inferidas

- Não redefinir a existência das facções globais (`DEC-004`) nem a autonomia administrativa das organizações (`DEC-004`/`DEC-011`).
- Não presumir saque irrestrito de itens permanentes ou morte permanente comum em PvP aberto (respeitar `DEC-007`).
- Não definir ainda recompensas, percentuais de perda, tempos de punição, fórmulas de criminalidade, regras de normalização numérica ou limites de guerra.

---

## 7. Relação com Outras DECs

- **`DEC-007` ([`ADR 0008`](./0008-dec-007-morte-e-consequencias-dos-personagens.md)):** consequências de derrota e morte em PvP (duelo, mundo aberto, guerra) são regidas pelas políticas contextuais da `DEC-007`. *(Compatível.)*
- **`DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)) e `DEC-011` ([`ADR 0012`](./0012-dec-011-regras-operacionais-e-politicas-das-organizacoes.md)):** fornecem a base institucional de facções, organizações, hierarquias militares e patrimônio coletivo para guerras territoriais. *(Compatível.)*
- **`DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)):** permite diferenças expressivas de poder com compensação por estratégia/domínio e eventual normalização contextual em modos competitivos (`TDD §12.4`). *(Compatível.)*
- **`DEC-014` ([`ADR 0015`](./0015-dec-014-construcao-de-propriedades-e-estabelecimentos.md)):** instalações coletivas e territórios construídos podem tornar-se alvos ou objetivos em guerras territoriais conforme regras futuras. *(Compatível — parâmetros pendentes.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §11.3 formalizando PvP em grande parte do mundo com zonas seguras/regras contextuais, duelos personalizáveis, criminalidade/investigação/punições políticas, guerras territoriais persistentes e subordinação à `DEC-007`, e atualiza §21 (`DEC-018` **APROVADA** via `ADR 0019`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §12.4–§12.5 e §14 exigindo:
  - Classificação autoritativa de zona e contexto de combate no servidor (`SafeZone`, `OpenPvP`, `Duel`, `WarZone`) no `Combat Service` e `DeathResolver`.
  - Motor de registro de criminalidade/evidências e propagação de consequências políticas para `NPC Service`, `World Service` e `Social Service`.
  - Proteções anti-griefing, anti-exploit de duelos/recompensas e sincronização multi-servidor de estado de guerra territorial (`TDD §23`).

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 8 (`COM-009`)** e **Fase 10 (`MUL-007`)** incorporando zonas seguras, duelos personalizáveis, sistema contextual de criminalidade/investigação e guerras territoriais persistentes.
- Atualiza §22 registrando `DEC-018` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Definição de zonas seguras vs. áreas de PvP aberto por região.
- Opções exatas personalizáveis em duelos e limites de recompensas opcionais.
- Fórmulas de criminalidade, tempos de investigação, tipos de punição e consequências políticas.
- Regras detalhadas de declaração, janelas, conquista e manutenção em guerras territoriais (`ADR 0005` §5.4).
- Critérios de normalização contextual em modos competitivos.

---

## 12. Pendências Técnicas

- Resolução consistente multi-servidor para guerras territoriais e disputa de recursos (`TDD §23`).
- Sistemas anti-cheat e validação server-side de combate PvP de baixa latência (`SEC-001`).

---

## 13. Critérios de Aceitação da Futura Implementação

1. Zonas seguras bloqueiam autoritativamente dano PvP não consentido no servidor.
2. Duelos permitem configuração consensual de regras e recompensas opcionais sem acionar criminalidade ou penalidades de morte fora do combinado.
3. Ataques injustificados registram criminalidade e propagam consequências políticas/investigativas.
4. Guerras por territórios e recursos persistem seus resultados no estado compartilhado do mundo.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-018` (PvP e Conflitos Entre Jogadores). |
