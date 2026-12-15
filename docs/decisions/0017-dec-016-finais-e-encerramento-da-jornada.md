# 0017 — DEC-016: Finais e Encerramento da Jornada

- **Identificador:** `DEC-016` (`ADR 0017`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; estrutura narrativa aberta e composta; critérios de avaliação e catálogo de desfechos permanecem como detalhamento narrativo/operacional futuro)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§2.3–§2.4, §21), `docs/TECHNICAL_DESIGN.md` (§11, §16, §23), `docs/DEVELOPMENT_ROADMAP.md` (§11 Fase 7 `QST-005`/`QST-007`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-016`** sobre finais personalizados, estrutura composicional aberta e avaliação holística da trajetória/legado, orientando o registro histórico de marcos no TDD sem fixar fórmulas de pontuação ou lista fechada de finais.

---

## 1. Contexto e Problema

O GDD (§2.3–§2.4) introduz a avaliação divina e o encerramento personalizado como pilares narrativos, mas mantinha pendente (`DEC-016`) se haveria uma quantidade fixa de finais pré-definidos ou uma estrutura aberta e composicional baseada na trajetória completa do personagem.

---

## 2. Objetivo

Estabelecer oficialmente como a campanha principal se encerra e quais dimensões da jornada do personagem são avaliadas para compor o desfecho e o legado no mundo.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-016`), que aprovou finais personalizados com avaliação narrativa da jornada, estrutura aberta composicional e consideração integral da trajetória, impacto no mundo e legado.

---

## 4. Decisão Aprovada (`DEC-016`)

Respostas integralmente aprovadas pelo usuário:

1. **1-d:** **Finais personalizados**, incluindo avaliação da jornada pelo sistema narrativo previsto no GDD.
2. **2-d:** **Estrutura aberta**, com finais **compostos por diferentes resultados e consequências**.
3. **3-d:** O encerramento considera **toda a trajetória relevante**, incluindo **impacto no mundo e legado do personagem**.

---

## 5. Diretrizes Obrigatórias

- Não existe obrigação de um único final fixo nem de uma quantidade rígida e fechada de finais: a estrutura é **aberta e composicional**, combinando múltiplos resultados e consequências.
- O encerramento avalia toda a trajetória relevante: escolhas, relações (`DEC-012`), companheiros (`DEC-013`), reputação, facções/organizações (`DEC-004`/`DEC-011`), conquistas, missões, impacto no mundo (`DEC-001`/`DEC-002`) e legado.
- O sistema deve ser capaz de reconhecer legados diversos, incluindo resultados raros ou inesperados.
- O encerramento **não** deve ser tratado como mera tela binária de vitória/derrota, preservando a identidade de mundo vivo e jornada individual.

---

## 6. Regras que Não Devem Ser Inferidas

- Não impor um número rígido de finais (ex.: "exatamente 3 finais").
- Não reduzir a avaliação a um único medidor binário de moralidade (bem vs. mal).
- Não definir ainda quantidade exata de composições, fórmulas de ponderação ou lista definitiva de desfechos narrativos.

---

## 7. Relação com Outras DECs

- **`DEC-017` ([`ADR 0018`](./0018-dec-017-conteudo-apos-encerramento-da-campanha.md)):** o encerramento da campanha principal não encerra a experiência — as consequências compostas no final da `DEC-016` permanecem refletidas no mundo pós-campanha da `DEC-017`. *(Compatível e diretamente acoplada.)*
- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)) e `DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)):** marcos históricos vividos, domínio, prestígio e legado alimentam a composição do final. *(Compatível.)*
- **`DEC-012` ([`ADR 0013`](./0013-dec-012-romance-familia-e-relacoes-avancadas.md)) e `DEC-013` ([`ADR 0014`](./0014-dec-013-morte-afastamento-e-autonomia-dos-companheiros.md)):** vínculos familiares, destinos de companheiros e relações sociais integram a avaliação da trajetória. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §2.3–§2.4 consolidando a estrutura aberta e composicional de finais personalizados baseados em toda a trajetória, impacto no mundo e legado, e atualiza §21 (`DEC-016` **APROVADA** via `ADR 0017`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §11 e §16 exigindo:
  - Registro estruturado e compacto de **marcos de trajetória e legado** em `PlayerProfile.Slots[SlotId]` (evitando depender de logs brutos ilimitados).
  - Motor declarativo/composicional no servidor (`Quest Service` / avaliador narrativo) que consulta estado de missões, reputação, relações, personalidade e marcos mundiais para montar o desfecho e persistir as consequências do final.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 7 (`QST-005`, `QST-007`)** definindo a arquitetura de avaliação composicional da jornada e persistência de legado/consequências do encerramento.
- Atualiza §22 registrando `DEC-016` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Matriz editorial de dimensões avaliadas e catálogo inicial de resultados/desfechos composicionais.
- Critérios de reconhecimento de legados raros ou inesperados.
- Forma de apresentação audiovisual e narrativa da avaliação final.

---

## 12. Pendências Técnicas

- Estratégia de compactação e particionamento do histórico narrativo do slot para suportar avaliação de jornadas longas dentro dos limites de `DataStoreService` (`TDD §23`).

---

## 13. Critérios de Aceitação da Futura Implementação

1. O avaliador de encerramento lê exclusivamente marcos autoritativos persistidos no servidor e produz desfechos compostos refletindo múltiplas dimensões da trajetória.
2. Resultados e consequências do final são persistidos no slot de modo verificável para continuidade pós-campanha (`DEC-017`).

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-016` (Finais e Encerramento da Jornada). |
