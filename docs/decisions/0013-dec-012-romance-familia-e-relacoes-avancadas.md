# 0013 — DEC-012: Romance, Família e Relações Avançadas

- **Identificador:** `DEC-012` (`ADR 0013`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; subordinada integralmente às políticas de segurança e classificação etária da plataforma Roblox; parâmetros operacionais pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§7.4, §17, §21), `docs/TECHNICAL_DESIGN.md` (§9, §14, §19, §23), `docs/DEVELOPMENT_ROADMAP.md` (§9 Fase 5 `NPC-005`, §14 Fase 10 `MUL-004`, §18 Fase 14 `SEC-002`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-012`** sobre relações sociais/afetivas avançadas (amizade, rivalidade, romance, casamento, família e descendentes) e registra seus requisitos de conformidade Roblox, consentimento e persistência no TDD.

---

## 1. Contexto e Problema

O GDD (§7.4) já prevê amizade, confiança, rivalidade, lealdade e vínculos com NPCs, mas mantinha pendente (`DEC-012`) se o sistema incluiria romance, casamento, família, descendentes, se abrangeria tanto NPCs quanto jogadores e se esses vínculos teriam impacto sistêmico no mundo.

---

## 2. Objetivo

Ampliar oficialmente o sistema de relações sociais e afetivas entre personagens de jogadores e NPCs, garantindo profundidade contextual (personalidade, memória, confiança e experiências), impacto narrativo/sistêmico e conformidade rigorosa com as políticas do Roblox.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-012`), que aprovou sistema social completo, relações com NPCs e jogadores sob regras diferenciadas, evolução contextual, casamento/família/descendentes com regras próprias e impacto em decisões, reputação, alianças, missões e mundo.

---

## 4. Decisão Aprovada (`DEC-012`)

Respostas integralmente aprovadas pelo usuário:

1. **1-d:** Sistema completo, incluindo **amizade, rivalidade, romance, família, casamento e vínculos sociais complexos**.
2. **2-d:** Relacionamentos com **NPCs e jogadores, com regras e possibilidades diferentes para cada caso**.
3. **3-c:** **Evolução contextual** considerando **personalidade, memória, confiança e experiências**.
4. **4-d:** **Casamento, família e possibilidade de descendentes**, com regras próprias.
5. **5-d:** Relacionamentos podem **influenciar decisões, reputação, alianças, missões e acontecimentos do mundo**.

---

## 5. Diretrizes Obrigatórias

- Relações sociais **não** são meros contadores numéricos de afinidade: evoluem contextualmente a partir de personalidade (`Fase 4`), memória (`NPC-004`), confiança e experiências compartilhadas.
- O sistema contempla amizade, rivalidade, romance, casamento, família e possibilidade de descendentes.
- Relações **jogador × NPC** e **jogador × jogador** possuem regras e possibilidades distintas.
- Vínculos familiares e descendentes devem respeitar a biologia das raças e o envelhecimento definidos na `DEC-010`.
- Relacionamentos produzem efeitos concretos em decisões, reputação, alianças, missões e acontecimentos do mundo.
- **Conformidade Roblox obrigatória:** respeitar integralmente as políticas da plataforma Roblox (segurança infantil/adolescente, moderação, proibição de conteúdo impróprio), com **mecanismos explícitos de consentimento mútuo**, bloqueio e revogação para interações entre jogadores.

---

## 6. Regras que Não Devem Ser Inferidas

- Não presumir que todas as possibilidades de relacionamento com NPCs sejam idênticas às permitidas entre jogadores.
- Não introduzir qualquer conteúdo romântico/familiar incompatível com as diretrizes da plataforma Roblox.
- Não definir ainda faixas etárias numéricas, fórmulas de afinidade, probabilidades de relacionamento, regras de herança genética, mecânicas detalhadas de descendentes ou bônus estatísticos.

---

## 7. Relação com Outras DECs

- **`DEC-010` ([`ADR 0011`](./0011-dec-010-envelhecimento-e-biologia-das-racas.md)):** família, descendentes e longevidade obedecem às regras biológicas e etárias de cada raça. *(Compatível.)*
- **`DEC-013` ([`ADR 0014`](./0014-dec-013-morte-afastamento-e-autonomia-dos-companheiros.md)):** vínculos afetivos, confiança e conflitos graves influenciam diretamente lealdade, afastamento, resgate e autonomia dos companheiros NPC. *(Compatível.)*
- **`DEC-016` ([`ADR 0017`](./0017-dec-016-finais-e-encerramento-da-jornada.md)):** relações, família e legado compõem a avaliação da trajetória nos finais personalizados. *(Compatível.)*
- **`DEC-019` ([`ADR 0020`](./0020-dec-019-comunicacao-e-ferramentas-sociais.md)):** ferramentas de bloqueio, denúncia, privacidade e moderação reforçam a segurança das relações entre jogadores. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §7.4 (sistema completo de relações sociais, afetivas e familiares com evolução contextual, regras diferenciadas para NPCs vs. jogadores, descendentes compatíveis com `DEC-010`, impactos no mundo e conformidade Roblox) e §21 (`DEC-012` **APROVADA** via `ADR 0013`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §9, §14 e §19 exigindo:
  - Grafo de relações contextual persistido no slot (`PlayerProfile.Slots[SlotId]`) integrado a `Personality Service`, `NPC Service` (memória) e `Social Service`.
  - Fluxo autoritativo de consentimento explícito, revogação unilateral instantânea e bloqueio para relações jogador × jogador, em total conformidade com as políticas Roblox.
  - Eventos de impacto social propagados para `Quest Service`, reputação e `World Service`.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 5 (`NPC-005`)**, **Fase 10 (`MUL-004`)** e **Fase 14 (`SEC-002`)** incluindo relações avançadas contextuais, consentimento/segurança jogador × jogador e conformidade Roblox.
- Atualiza §22 registrando `DEC-012` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Regras específicas que diferenciam relações jogador × NPC de jogador × jogador (sempre dentro das políticas Roblox).
- Regras detalhadas de casamento, estrutura familiar, descendentes, herança narrativa e eventuais efeitos sociais.
- Fórmulas contextuais de evolução de confiança/afinidade baseadas em personalidade, memória e experiências.

---

## 12. Pendências Técnicas

- Modelo de persistência e sincronização multi-servidor para vínculos jogador × jogador (incluindo revogação/bloqueio offline).
- Revisão formal de conformidade com as políticas de segurança e classificação etária da plataforma Roblox antes da implementação na Fase 10/14.

---

## 13. Critérios de Aceitação da Futura Implementação

1. Relações evoluem a partir de personalidade, memória, confiança e eventos, não apenas por incremento numérico simples.
2. Interações sociais/afetivas entre jogadores exigem consentimento explícito, suportam revogação/bloqueio imediato e respeitam integralmente as políticas Roblox.
3. Relações e vínculos familiares produzem efeitos verificáveis em diálogos, missões, reputação ou eventos do mundo.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-012` (Romance, Família e Relações Avançadas). |
