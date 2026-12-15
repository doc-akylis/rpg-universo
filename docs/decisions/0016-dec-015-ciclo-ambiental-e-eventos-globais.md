# 0016 — DEC-015: Ciclo Ambiental e Eventos Globais

- **Identificador:** `DEC-015` (`ADR 0016`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; integrada à simulação híbrida da `DEC-001` e ao modelo misto de colapso da `DEC-002`; durações, probabilidades e fórmulas pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§5.2, §8.1–§8.4, §21), `docs/TECHNICAL_DESIGN.md` (§10.4, §23), `docs/DEVELOPMENT_ROADMAP.md` (§10 Fase 6 `WOR-004`/`WOR-008`, §20 Fase 16 `LIVE-002`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-015`** sobre ciclo dia/noite variável, clima dinâmico sistêmico, estações completas e eventos globais de múltiplas escalas, orientando `World/EnvironmentCycle` e `Event Service` no TDD sem fixar tempos ou probabilidades.

---

## 1. Contexto e Problema

O GDD (§5.2 e §8) e o TDD (§10.4 — `DIV-004`) previam ciclo ambiental e eventos globais, mas mantinham pendente (`DEC-015`) a variabilidade do ciclo dia/noite, o grau de impacto real de clima e estações sobre NPCs/economia/exploração e a combinação de gatilhos e escalas para eventos globais.

---

## 2. Objetivo

Definir o comportamento oficial do ambiente (dia/noite, clima dinâmico, fenômenos extremos e estações completas) e a cadência/origem dos eventos globais em harmonia com `DEC-001` e `DEC-002`.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-015`), que aprovou ciclo dia/noite variável, clima dinâmico com fenômenos extremos (`c + d`), estações completas com impactos sistêmicos, eventos globais com múltiplos gatilhos e combinação de eventos pequenos frequentes com grandes eventos raros.

---

## 4. Decisão Aprovada (`DEC-015`)

Respostas integralmente aprovadas pelo usuário (preservando integralmente a combinação `2-c + 2-d`):

1. **1-d:** Ciclo de **dia e noite variável**, influenciado por regiões e acontecimentos especiais.
2. **2-c + 2-d:** **Clima dinâmico**, com efeitos sobre **NPCs, criaturas, economia e exploração**, incluindo **fenômenos extremos e consequências regionais**.
3. **3-d:** **Estações completas**, com impactos **econômicos, ecológicos, sociais e narrativos**.
4. **4-d:** **Eventos globais** combinando **calendário, condições do mundo e acontecimentos imprevisíveis**.
5. **5-d:** **Eventos pequenos frequentes** e **grandes eventos raros**.

---

## 5. Diretrizes Obrigatórias

- O ciclo dia/noite varia por região e pode ser alterado por acontecimentos especiais.
- Clima e estações **não** são meramente visuais: produzem impactos reais em NPCs, criaturas, rotas, produção/economia, ecologia, vida social e narrativa.
- Fenômenos climáticos extremos podem gerar consequências regionais proporcionais à sua magnitude.
- Eventos globais combinam três origens: calendário, condições acumuladas do mundo e acontecimentos imprevisíveis, alternando eventos pequenos frequentes com grandes eventos raros de impacto proporcional.
- Total compatibilidade com `DEC-001` (atualização agregada e recuperação temporal na simulação híbrida offline, sem simular individualmente todos os NPCs offline) e `DEC-002` (eventos capazes de transformar ou destruir regiões subordinam-se estritamente ao modelo misto de colapso/recuperação).

---

## 6. Regras que Não Devem Ser Inferidas

- Não inferir que todo fenômeno extremo provoque destruição permanente de regiões (permanência exige elegibilidade e narrativa previstas na `DEC-002`).
- Não exigir execução contínua de servidores vazios para manter clima/estações avançando (respeitar `DEC-001`).
- Não definir ainda duração exata de dias, estações, fenômenos extremos, probabilidades, frequências em horas ou fórmulas de simulação ambiental.

---

## 7. Relação com Outras DECs

- **`DEC-001` ([`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md)):** ciclo ambiental, estações e eventos globais avançam na simulação híbrida offline por atualização agregada e recuperação temporal (`PROTO-001`). *(Compatível.)*
- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** grandes eventos raros e fenômenos extremos respeitam a distinção entre regiões recuperáveis e localidades permanentemente colapsáveis. *(Compatível.)*
- **`DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md)):** estações e clima afetam oferta, demanda, rotas e produtividade de propriedades/negócios. *(Compatível.)*
- **`DEC-009` ([`ADR 0010`](./0010-dec-009-escala-do-universo-no-lancamento.md)):** acontecimentos globais e ambientais podem revelar novas regiões ou ativar condições especiais de acesso a dimensões. *(Compatível.)*
- **`DEC-010` ([`ADR 0011`](./0011-dec-010-envelhecimento-e-biologia-das-racas.md)):** o relógio mundial e as estações fornecem a linha do tempo compartilhada à qual o envelhecimento se integra. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §5.2 e §8.1 (adicionando subseção formal do ciclo ambiental, estações completas e eventos globais da `DEC-015`) e §21 (`DEC-015` **APROVADA** via `ADR 0016`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §10.4 (`World/EnvironmentCycle` + `Event Service`) exigindo:
  - Estado ambiental autoritativo sincronizado entre servidores (relógio mundial, fase sazonal, clima regional e eventos ativos) com deduplicação idempotente.
  - Emissão de eventos de domínio para `NPC Service`, `Economy Service`, `Quest Service` e `Dungeon Service` (desacoplado de efeitos visuais no cliente).
  - Atualização agregada/determinística durante ausência de jogadores (`PROTO-001`), garantindo que falhas técnicas nunca disparem destruição irreversível.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 6 (`WOR-004`, `WOR-008`)** e **Fase 16 (`LIVE-002`)** incorporando dia/noite variável, clima sistêmico com extremos, estações completas e eventos em duas escalas (frequentes vs. grandes raros).
- Atualiza §22 registrando `DEC-015` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Duração exata de ciclos de dia/noite (padrão e variações regionais) e de cada estação.
- Catálogo de fenômenos climáticos extremos e magnitude de seus impactos econômicos/ecológicos.
- Frequências, probabilidades e critérios exatos de disparo de eventos pequenos e grandes eventos raros.

---

## 12. Pendências Técnicas

- Distribuição, persistência e deduplicação multi-servidor de eventos globais (`TDD §23`).
- Integração determinística com o amortecimento de saltos temporais offline (`PROTO-001`).

---

## 13. Critérios de Aceitação da Futura Implementação

1. O servidor mantém ciclo dia/noite variável por região, clima dinâmico e estações sincronizados entre jogadores e servidores.
2. Clima e estações produzem efeitos mensuráveis em pelo menos NPCs, economia e exploração.
3. Eventos globais suportam disparo por calendário, condições do mundo e eventos imprevisíveis, sem duplicação entre servidores nem consequências irreversíveis causadas por falhas técnicas.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-015` (Ciclo Ambiental e Eventos Globais). |
