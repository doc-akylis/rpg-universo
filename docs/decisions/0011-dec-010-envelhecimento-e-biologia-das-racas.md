# 0011 — DEC-010: Envelhecimento e Biologia das Raças

- **Identificador:** `DEC-010` (`ADR 0011`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; **AMBIGUIDADE REGISTRADA** entre efeitos graduais em atributos [1-c] e não influência direta na progressão [3-a] — aguarda validação fina de equilíbrio pelo usuário antes da Fase 3/8)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§3.1, §4.3.1, §21), `docs/TECHNICAL_DESIGN.md` (§8, §10, §12.3, §23), `docs/DEVELOPMENT_ROADMAP.md` (§7 Fase 3 `CHAR-004`, §9 Fase 5 `NPC-001`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-010`** sobre envelhecimento biológico integrado ao tempo do mundo e expectativas de vida raciais moderadamente distintas, preservando explicitamente ambas as regras aprovadas (`1-c` e `3-a`) e destacando a ambiguidade para validação posterior.

---

## 1. Contexto e Problema

O GDD (§3.1 e §21) previa diferenças biológicas entre raças e envelhecimento no mundo vivo, mas deixava pendente (`DEC-010`) se o envelhecimento produziria efeitos práticos, qual a amplitude das diferenças de longevidade entre raças, se a idade alteraria a progressão e como o tempo do mundo atuaria sobre cada raça.

---

## 2. Objetivo

Estabelecer como idade, longevidade e biologia das raças influenciam personagens e NPCs, integrando o envelhecimento ao tempo do mundo sem distorcer o sistema de progressão aprovado na `DEC-006`.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-010`), que aprovou envelhecimento com efeitos graduais, expectativas de vida raciais com diferenças moderadas, ausência de influência direta da idade sobre a progressão e regras biológicas próprias por raça integradas ao tempo do mundo.

---

## 4. Decisão Aprovada (`DEC-010`)

Respostas integralmente aprovadas pelo usuário:

1. **1-c:** Envelhecimento com **efeitos graduais em atributos, aparência e comportamento**.
2. **2-b:** Cada raça terá **expectativa de vida própria, com diferenças moderadas**.
3. **3-a:** **Idade não deverá influenciar diretamente a progressão.**
4. **4-d:** Cada raça poderá ter **regras próprias de envelhecimento, integradas ao tempo do mundo**.

---

## 5. Diretrizes Obrigatórias

- O envelhecimento existe como sistema ativo do universo para personagens e NPCs, integrado à passagem de tempo do mundo.
- Raças possuem biologia, ciclos etários e expectativas de vida próprios, com **diferenças moderadas** (distinguíveis, sem tornar todas as raças equivalentes nem criar disparidades extremas incontroláveis).
- A idade pode produzir efeitos graduais em aparência, comportamento e condições físicas/atributos.
- A idade **não** altera diretamente a velocidade de ganho de experiência, aquisição de habilidades, estágios de domínio ou as regras estruturais de progressão (`DEC-006`).

---

## 6. Regras que Não Devem Ser Inferidas

- Não anular `1-c` por causa de `3-a`, nem anular `3-a` por causa de `1-c`: ambas as respostas permanecem válidas e coexistentes.
- Não inferir morte automática obrigatória por velhice para personagens de jogadores sem aprovação específica futura (compatibilizar com a excepcionalidade de morte permanente em `DEC-007`).
- Não definir ainda taxas de passagem do tempo biológico, idades numéricas por raça, modificadores percentuais de atributos ou curvas de envelhecimento.

---

## 7. Relação com Outras DECs e Ponto de Atenção (`AMBIGUIDADE`)

- **`DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)) — CLASSIFICAÇÃO: `AMBIGUIDADE` A VALIDAR PELO USUÁRIO:**
  - A resposta **1-c** prevê efeitos graduais do envelhecimento em *atributos*, enquanto a resposta **3-a** determina que a *idade não influencia diretamente a progressão*.
  - **Interpretação documental preservada (sem cancelar nenhuma das duas regras):** distingue-se (a) **progressão permanente** (experiência, nível geral, aquisição/domínio de habilidades, potencial e árvores de desenvolvimento — **não alterados pela idade**), de (b) **modificadores biológicos/condição física contextual** vinculados à fase etária da raça.
  - **Ponto pendente de validação do usuário:** confirmar se os efeitos graduais em atributos (`1-c`) devem atuar apenas como modificadores biológicos leves/compensados (ex.: ajuste físico equilibrado por aspectos mentais/experiência) ou se podem reduzir permanentemente atributos efetivos de combate, impactando o equilíbrio de longo prazo da `DEC-006`.
- **`DEC-001` ([`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md)) e `DEC-015` ([`ADR 0016`](./0016-dec-015-ciclo-ambiental-e-eventos-globais.md)):** o tempo do mundo avança continuamente; será necessário definir tecnicamente como a passagem de tempo offline afeta a idade biológica de personagens inativos vs. NPCs do mundo.
- **`DEC-012` ([`ADR 0013`](./0013-dec-012-romance-familia-e-relacoes-avancadas.md)):** casamento, família e possibilidade de descendentes devem respeitar integralmente a biologia e as regras etárias das raças definidas em `DEC-010`. *(Compatível.)*
- **`DEC-007` ([`ADR 0008`](./0008-dec-007-morte-e-consequencias-dos-personagens.md)):** morte por velhice para personagens de jogadores não está autorizada automaticamente; depende de detalhamento futuro compatível com a excepcionalidade de morte permanente.

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §3.1 (biologia das raças, expectativas de vida moderadamente distintas, envelhecimento integrado ao tempo do mundo com efeitos graduais em aparência/comportamento/condição física sem alterar diretamente a progressão) e §21 (`DEC-010` **APROVADA** via `ADR 0011`, com nota da ambiguidade `1-c` × `3-a`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §8 e §12.3 separando explicitamente **atributos/progresso permanente de `DEC-006`** de **modificadores biológicos etários** (camada de cálculo separada por raça e relógio do mundo), mantendo cálculo autoritativo no servidor e persistência de idade biológica/estágio etário no slot (`PlayerProfile.Slots[SlotId]`) e nos NPCs relevantes.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 3 (`CHAR-004`)** e **Fase 5 (`NPC-001`, `NPC-008`)** incluindo metadados biológicos por raça, estágios etários e integração com o relógio mundial (Fase 6 / `DEC-015`).
- Atualiza §22 registrando `DEC-010` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Validação pelo usuário da ambiguidade `1-c` × `3-a` (alcance exato dos efeitos etários em atributos frente ao equilíbrio de combate e progressão).
- Expectativa de vida numérica, estágios etários e regras biológicas específicas por raça.
- Regra sobre o que ocorre com a idade biológica de personagens de jogadores durante ausências prolongadas offline (`DEC-001`) e ao atingir idade avançada (`DEC-007`).

---

## 12. Pendências Técnicas

- Sincronização do relógio biológico com o tempo do mundo (`World Service` / `EnvironmentCycle` / simulação histórica `PROTO-001`).
- Camada de modificadores de atributos desacoplada da progressão permanente no `Character Service`.

---

## 13. Critérios de Aceitação da Futura Implementação

1. Cada raça declara regras próprias de biologia e expectativa de vida moderadamente distintas em configuração data-driven.
2. O envelhecimento atualiza aparência, comportamento e eventuais modificadores biológicos de forma coerente com o relógio do mundo.
3. O sistema de ganho de experiência, aquisição de habilidades e estágios de domínio (`DEC-006`) não sofre alteração direta pela idade do personagem.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-010` (Envelhecimento e Biologia das Raças), com registro explícito da ambiguidade `1-c` × `3-a`. |
