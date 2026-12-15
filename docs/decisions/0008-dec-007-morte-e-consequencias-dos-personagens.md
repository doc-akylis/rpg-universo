# 0008 — DEC-007: Morte e Consequências dos Personagens

- **Identificador:** `DEC-007` (`ADR 0008`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; consequências arquiteturais registradas no TDD; parâmetros operacionais e técnicos permanecem pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§12, §21), `docs/TECHNICAL_DESIGN.md` (§12.5, §23), `docs/DEVELOPMENT_ROADMAP.md` (§12 `COM-010`, §13 `DUN-009`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Este documento formaliza a **decisão de produto `DEC-007`** aprovada pelo usuário e registra suas consequências arquiteturais de alto nível para o TDD (módulo `Combat/DeathResolver` e contratos de eventos), sem antecipar fórmulas numéricas ou implementação.

---

## 1. Contexto e Problema

O GDD (§12) prevê que a morte do personagem não deve ser trivial nem gerar frustração arbitrária, mas deixava pendente (`DEC-007`) quais recursos, equipamentos, atividades e condições poderiam resultar em penalidades ou morte permanente. Era necessário definir o comportamento oficial da morte em múltiplos contextos (exploração, combate, dungeons e PvP) de forma compatível com a continuidade das jornadas (`DEC-002`) e com os conflitos entre jogadores (`DEC-018`).

---

## 2. Objetivo

Definir oficialmente o que acontece quando um personagem controlado pelo jogador morre, distinguindo derrota, incapacitação, resgate, recuperação e morte permanente excepcional, com consequências diferenciadas por contexto.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial de produto respondido pelo usuário (`DEC-007`), que optou pelo modelo contextual com morte permanente restrita a situações excepcionais, perdas parciais (recursos, equipamentos temporários e progresso da atividade) e recuperação podendo exigir missão ou atividade específica.

---

## 4. Decisão Aprovada (`DEC-007`)

Respostas integralmente aprovadas pelo usuário:

1. **1-c:** A morte permanente poderá acontecer em situações excepcionais.
2. **2-c:** O jogador poderá perder recursos, equipamentos temporários e progresso da atividade.
3. **3-c:** A recuperação poderá exigir uma missão ou atividade de recuperação do próprio personagem.
4. **4-b:** As consequências serão diferentes conforme o contexto, incluindo exploração, combate, dungeon e PvP.

---

## 5. Diretrizes Obrigatórias

- A morte permanente é possível, mas **não** deve ser uma consequência comum nem arbitrária.
- O sistema deve distinguir claramente **morte**, **derrota**, **incapacitação**, **resgate** e **recuperação**.
- As consequências podem afetar recursos, equipamentos temporários e progresso da atividade em curso.
- As regras devem variar conforme o contexto (`exploração`, `combate`, `dungeon`, `PvP`, duelos amistosos, entre outros).
- A recuperação do personagem poderá exigir uma missão ou atividade específica de recuperação.
- Compatibilidade obrigatória com `DEC-002` (preservação da continuidade da jornada diante de transformações/colapsos regionais) e com `DEC-018` (consequências contextuais de PvP).

---

## 6. Regras que Não Devem Ser Inferidas

- Não assumir que toda derrota ou fracasso leve à morte permanente.
- Não assumir que todos os contextos (ex.: duelo amistoso vs. dungeon crítica vs. PvP aberto) apliquem a mesma penalidade.
- Não assumir perda automática de equipamentos permanentes, conquistas ou patrimônio não autorizado.
- Não definir ainda probabilidades de morte permanente, percentuais de perda, duração de recuperação, fórmulas de penalidade ou valores de recursos.

---

## 7. Relação com Outras DECs

- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** `DEC-002` protege a continuidade da jornada do jogador diante de colapsos regionais; a morte permanente excepcional de `DEC-007` não pode ocorrer de forma arbitrária por evento técnico ou colapso sem justificativa narrativa/mecânica. *(Compatível — sem conflito.)*
- **`DEC-005` ([`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md)):** a morte pode retirar temporariamente o jogador da atividade da party, subordinada integralmente às regras de `DEC-007`. *(Compatível.)*
- **`DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)):** Diretriz 7 exige que perdas permanentes sejam excepcionais, justificadas e coerentes com a narrativa — totalmente alinhada a `DEC-007`. *(Compatível.)*
- **`DEC-013` ([`ADR 0014`](./0014-dec-013-morte-afastamento-e-autonomia-dos-companheiros.md)):** trata separadamente a morte permanente e o resgate de companheiros NPC. *(Complementar.)*
- **`DEC-018` ([`ADR 0019`](./0019-dec-018-pvp-e-conflitos-entre-jogadores.md)):** consequências de derrota em PvP (duelos, conflitos abertos, guerras) subordinam-se explicitamente às regras contextuais da `DEC-007`. *(Compatível — requer detalhamento operacional conjunto.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §12 (Morte e Consequências) formalizando os estados (derrota, incapacitação, morte, resgate, recuperação), a excepcionalidade da morte permanente, perdas de recursos/equipamentos temporários/progresso da atividade, atividades de recuperação e variação por contexto.
- Atualiza §21 registrando `DEC-007` como **APROVADA** via `ADR 0008`.

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §12.5 (`Combat/DeathResolver`) confirmando a resolução autoritativa no servidor com classificação explícita de contexto (`OpenWorld`, `Combat`, `Dungeon`, `PvP`, `PvPDuel`), estados intermediários de incapacitação/resgate, disparo de missões de recuperação via contrato com `Quest Service`, e bloqueio absoluto de morte permanente por falha técnica ou desconexão involuntária.
- Exige persistência autoritativa e auditável de estado de incapacitação, missão de recuperação ativa e eventual flag de morte permanente no slot (`PlayerProfile.Slots[SlotId]`).

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 8 (`COM-010`)** e **Fase 9 (`DUN-009`)** com critérios de distinção de estados (derrota/incapacitação/morte/resgate/recuperação), políticas contextuais e integração com missões de recuperação (Fase 7) e PvP (Fase 10 / `MUL-007`).
- Atualiza §22 registrando `DEC-007` como aprovada (mantendo pendências operacionais abertas e fases `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Probabilidades e critérios exatos para ocorrência de morte permanente excepcional.
- Percentuais e regras de perda de recursos, equipamentos temporários e progresso de atividade por contexto.
- Duração, requisitos e estrutura das missões/atividades de recuperação.
- Fórmulas de penalidade e proteção contra abuso em PvP (`DEC-018`).

---

## 12. Pendências Técnicas

- Contrato de eventos entre `Combat/DeathResolver`, `Inventory Service`, `Quest Service`, `Dungeon Service` e `Persistence Service`.
- Proteção contra *race conditions* e desconexões involuntárias (`DEC-005`) para impedir morte permanente acidental por queda de servidor ou rede.
- Trilha de auditoria server-side para validação de eventos de morte permanente.

---

## 13. Critérios de Aceitação da Futura Implementação

1. O servidor distingue autoritativamente derrota, incapacitação, resgate, recuperação e morte permanente.
2. Contextos distintos (`exploração`, `combate`, `dungeon`, `PvP`, duelo amistoso) aplicam políticas parametrizadas distintas.
3. Perdas afetam exclusivamente os itens/recursos/progresso autorizados pelo contexto, sem corrupção do slot.
4. Atividades/missões de recuperação funcionam de ponta a ponta com persistência íntegra em `PlayerProfile.Slots[SlotId]`.
5. Falhas técnicas ou desconexões involuntárias nunca acionam morte permanente.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-007` (Morte e Consequências dos Personagens). |
