# 0014 — DEC-013: Morte, Afastamento e Autonomia dos Companheiros

- **Identificador:** `DEC-013` (`ADR 0014`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; **REFINAMENTO EXPLÍCITO REGISTRADO** sobre `DEC-006` / `ADR 0007`: evolução independente dos companheiros passa a depender de escolha do jogador — preservando `DEC-006` sem apagá-la)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§7.5, §4.3.1, §21), `docs/TECHNICAL_DESIGN.md` (§9, §12.3, §23), `docs/DEVELOPMENT_ROADMAP.md` (§9 Fase 5 `NPC-010`, §14 Fase 10 `MUL-005`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-013`** sobre morte permanente, afastamento, resgate/reencontro e controle opcional pelo jogador sobre a evolução independente de companheiros NPC, registrando impactos arquiteturais no `Companion Service` e refinando a leitura conjunta com `DEC-006`.

---

## 1. Contexto e Problema

O GDD (§7.5) define companheiros recrutáveis como NPCs com vontade própria, mas deixava pendente (`DEC-013`) se companheiros poderiam morrer permanentemente, quais causas levariam ao afastamento, se seria possível resgatá-los ou reencontrá-los e como a evolução autônoma se relacionaria com a preferência do jogador.

---

## 2. Objetivo

Definir o destino, a autonomia, as condições de morte permanente ou afastamento, as possibilidades de resgate/reencontro e a regra explícita de escolha do jogador sobre a evolução independente dos companheiros NPC.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-013`), que aprovou morte permanente vinculada a escolhas e riscos, abandono por combinação de objetivos pessoais/personalidade/acontecimentos e conflitos graves (`c + b`), resgate/reencontro dependente das circunstâncias (`b + d`) e condição personalizada tornando a evolução independente uma opção controlada pelo jogador.

---

## 4. Decisão Aprovada (`DEC-013`)

Respostas integralmente aprovadas pelo usuário (preservando integralmente combinações e condição personalizada):

1. **1-d:** Companheiros poderão **morrer permanentemente conforme as escolhas e os riscos assumidos** pelo jogador.
2. **2-c + 2-b:** Companheiros poderão **abandonar o jogador por objetivos pessoais, personalidade e acontecimentos**, incluindo **conflitos graves e quebra de confiança**.
3. **3-b + 3-d:** O jogador poderá **tentar resgatar ou reencontrar** o companheiro, mas o **destino dependerá das circunstâncias**.
4. **4 (Condição personalizada aprovada):** **Sim, os companheiros poderão evoluir por conta própria, mas o jogador deverá definir se deseja permitir essa evolução independente.**

---

## 5. Diretrizes Obrigatórias

- Companheiros NPC **não** são equipamentos descartáveis nem entidades totalmente subordinadas ao jogador: possuem personalidade, objetivos, memória, relações e autonomia.
- Morte permanente de companheiros é possível quando coerente com as escolhas e riscos assumidos (nunca arbitrária ou causada por falha técnica).
- Afastamento/abandono pode ocorrer por objetivos pessoais, personalidade, acontecimentos, conflitos graves ou quebra de confiança — e afastamento **não** significa necessariamente morte.
- O jogador pode tentar resgatar ou reencontrar um companheiro afastado ou em perigo quando houver possibilidade narrativa, com resultado dependente das circunstâncias.
- Companheiros afastados podem continuar sua trajetória própria no mundo.
- **Regra explícita de evolução independente opcional:** o jogador deve definir se deseja permitir que seus companheiros evoluam por conta própria; o sistema deve respeitar essa escolha, **sem** tornar a evolução independente obrigatória para todos os companheiros.

---

## 6. Regras que Não Devem Ser Inferidas

- Não tornar a evolução independente obrigatória para todos os companheiros (respeitar a escolha do jogador definida em `4`).
- Não apagar a `DEC-006` (`ADR 0007`): `DEC-013` **refina** a regra de progressão independente de companheiros ao submetê-la à preferência do jogador.
- Não definir ainda frequência de evolução independente, quantidade de eventos, probabilidades de morte, custos de resgate ou duração de afastamento.

---

## 7. Relação com Outras DECs e Refinamento Explícito (`DEC-013` × `DEC-006`)

- **`DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)) — CLASSIFICAÇÃO: `REFINAMENTO EXPLÍCITO / PONTO DE ATENÇÃO A VALIDAR`:**
  - `DEC-006` (e Diretriz 8 do `ADR 0007`) estabelece que NPCs companheiros possuem progressão independente e não precisam acompanhar automaticamente o poder do jogador.
  - `DEC-013` (resposta personalizada #4) **refina** essa regra determinando que **o jogador deve definir se deseja permitir a evolução independente dos seus companheiros**.
  - **Harmonização registrada (sem apagar `DEC-006`):** o sistema de companheiros suporta progressão própria e independente (`DEC-006`), **ativada/controlada conforme escolha explícita do jogador (`DEC-013`)**; permanece como ponto de validação operacional se essa preferência será configurada por jornada/slot ou individualmente por companheiro, e como o companheiro evolui quando a evolução independente estiver desabilitada.
- **`DEC-005` ([`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md)):** companheiros NPC continuam fora das vagas de jogadores em parties. *(Compatível.)*
- **`DEC-007` ([`ADR 0008`](./0008-dec-007-morte-e-consequencias-dos-personagens.md)):** morte permanente de companheiros (`DEC-013`) coexiste com a morte contextual do jogador (`DEC-007`), mantendo o princípio de consequência proporcional ao risco assumido. *(Compatível.)*
- **`DEC-012` ([`ADR 0013`](./0013-dec-012-romance-familia-e-relacoes-avancadas.md)):** confiança, amizade, romance e conflitos graves alimentam diretamente as decisões de permanência, abandono ou reencontro. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §7.5 (morte permanente por risco/escolhas, abandono por objetivos/personalidade/conflitos/quebra de confiança, tentativa de resgate/reencontro dependente das circunstâncias e opção explícita do jogador para habilitar/desabilitar a evolução independente de companheiros) e adiciona nota de refinamento cruzado em §4.3.1 e §21 (`DEC-013` **APROVADA** via `ADR 0014`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §9 e §12.3 exigindo no `Companion Service`:
  - Persistência autoritativa de estado vital (`Active`, `Departed`, `Missing`, `Deceased`), histórico de confiança/conflitos e **flag de preferência do jogador para evolução independente** no slot (`PlayerProfile.Slots[SlotId]`).
  - Integração com `Quest Service` e `World Service` para eventos de afastamento, trajetórias autônomas fora do grupo e missões contextuais de resgate/reencontro.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 5 (`NPC-010`)** e **Fase 10 (`MUL-005`)** incluindo política de morte permanente por risco, abandono por conflito/objetivos, resgate/reencontro circunstancial e controle do jogador sobre evolução independente.
- Atualiza §22 registrando `DEC-013` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Escopo da preferência de evolução independente (configuração por slot/jornada vs. por companheiro individual) e comportamento padrão quando desativada.
- Frequência e cadência de evolução independente quando habilitada.
- Critérios e probabilidades de morte permanente de companheiros em situações críticas.
- Custos, condições e janelas de oportunidade para resgate ou reencontro.

---

## 12. Pendências Técnicas

- Sincronização da trajetória de companheiros afastados com a simulação híbrida offline (`DEC-001` / `PROTO-001`).
- Proteção contra perda definitiva de companheiro por falha técnica ou desconexão involuntária do jogador.

---

## 13. Critérios de Aceitação da Futura Implementação

1. O jogador consegue definir explicitamente se permite evolução independente para companheiros, e o servidor respeita integralmente essa configuração.
2. Conflitos graves, quebra de confiança ou objetivos pessoais podem desencadear abandono sem exigir morte, preservando possibilidade circunstancial de resgate ou reencontro.
3. Morte permanente de companheiro ocorre somente em condições de risco assumido, nunca por erro técnico, sendo persistida de forma auditável.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-013` (Morte, Afastamento e Autonomia dos Companheiros), registrando o refinamento explícito sobre `DEC-006`. |
