# 0010 — DEC-009: Escala do Universo no Lançamento

- **Identificador:** `DEC-009` (`ADR 0010`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; escopo geográfico inicial e regras de acesso definidos; parâmetros quantitativos e protótipos espaciais pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§5.1–§5.2, §6.1, §6.4, §21), `docs/TECHNICAL_DESIGN.md` (§10, §13, §23), `docs/DEVELOPMENT_ROADMAP.md` (§10 Fase 6, §13 Fase 9, §16 Fase 12 `ART-004`, §20 Fase 16 `LIVE-006`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-009`** sobre a escala geográfica inicial, acesso a dimensões, estratégia de expansão e exploração sem bloqueios artificiais de nível, orientando o TDD sem definir tamanhos de mapa, número de places ou calendário de atualizações.

---

## 1. Contexto e Problema

O GDD (§5–§6) descreve um universo expansível (`Universo → Continentes → Regiões → Localidades → Áreas especiais → Dungeons e dimensões`), mas deixava pendente (`DEC-009`) qual escala geográfica deveria existir no lançamento, como as dimensões seriam acessadas, como o universo cresceria e se áreas perigosas teriam bloqueios artificiais por nível.

---

## 2. Objetivo

Estabelecer a escala inicial realista e coesa do universo no lançamento, a forma de integração das dimensões à narrativa, a estratégia combinada de expansão e o princípio de exploração livre orientada pelo risco real.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-009`), que combinou núcleo em um continente principal + regiões menores/dimensões, acesso narrativo/condicional às dimensões (`c + d`), expansão híbrida vinculada inclusive a acontecimentos do mundo (`c + d`) e exploração livre de áreas perigosas sem bloqueios artificiais.

---

## 4. Decisão Aprovada (`DEC-009`)

Respostas integralmente aprovadas pelo usuário (preservando integralmente as combinações):

1. **1-d:** **Um continente principal** e **outras regiões menores ou dimensões acessíveis** no lançamento.
2. **2-c + 2-d:** Dimensões acessíveis por **condições especiais** e **integradas à progressão narrativa**, sendo descobertas ao longo da jornada.
3. **3-c + 3-d:** Expansão combinando **novas regiões menores e grandes expansões**, com expansão também **motivada por acontecimentos do mundo**.
4. **4-a:** Jogadores poderão **explorar regiões perigosas desde cedo, sem bloqueios artificiais**; o risco real deverá ser suficiente.

---

## 5. Diretrizes Obrigatórias

- O lançamento foca em **um continente principal** como núcleo vivo, complementado por regiões menores e dimensões acessíveis — sem exigir múltiplos continentes completos no dia 1.
- Dimensões não são meros mapas avulsos: exigem **condições especiais** e estão **integradas à progressão narrativa** e à descoberta durante a jornada.
- A expansão contínua combina regiões menores, grandes expansões e desbloqueios/transformações motivados por **acontecimentos do mundo** (`DEC-001`, `DEC-002`, `DEC-015`).
- Áreas perigosas **não** podem usar barreiras artificiais baseadas apenas em nível; o jogo deve comunicar claramente os riscos (sinalização ambiental, avisos narrativos/NPCs, fauna e ameaças reais) e deixar que o perigo real e as consequências guiem a autonomia do jogador.

---

## 6. Regras que Não Devem Ser Inferidas

- Não inferir múltiplos continentes completos no lançamento.
- Não inferir que ausência de bloqueio artificial por nível impeça restrições narrativas/físicas justificadas para **dimensões especiais** (que, pela resposta `2-c + 2-d`, exigem condições especiais e descoberta narrativa).
- Não definir ainda quantidade exata de mapas, dimensões, quilômetros, tamanho de regiões, número de atualizações ou calendário de expansões.

---

## 7. Relação com Outras DECs

- **`DEC-001` ([`ADR 0002`](./0002-dec-001-evolucao-do-mundo-sem-jogadores.md)):** acontecimentos autônomos do mundo offline podem revelar novas regiões, alterar rotas e motivar expansões geográficas (`3-d`). *(Compatível.)*
- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** colapsos e transformações permanentes de regiões integram-se à evolução geográfica do continente principal e de regiões menores. *(Compatível.)*
- **`DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)):** exploração livre sem bloqueio por nível harmoniza-se com a Diretriz 1 (nível não é poder absoluto) e compensação por estratégia e domínio. *(Compatível.)*
- **`DEC-015` ([`ADR 0016`](./0016-dec-015-ciclo-ambiental-e-eventos-globais.md)):** eventos globais e fenômenos ambientais extremos podem abrir condições especiais para acesso a dimensões ou transformar rotas regionais. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §5.1–§5.2 (núcleo em um continente principal + regiões menores, expansão combinada e motivada por eventos do mundo, exploração de áreas perigosas sem bloqueio artificial por nível com comunicação clara de risco) e §6.4 (acesso condicional e narrativo às dimensões).
- Atualiza §21 registrando `DEC-009` como **APROVADA** via `ADR 0010`.

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §10 e §13 exigindo:
  - Arquitetura modular de registro de regiões/dimensões que permita adicionar regiões menores e grandes expansões sem refatoração estrutural do `World Service`.
  - Validação server-side de condições especiais e marcos narrativos para acesso a dimensões (`Dungeon Service` / `Quest Service`), sem bloqueio arbitrário de nível para regiões abertas.
  - Compatibilidade com streaming, teleporte entre places/instâncias e gatilhos de desbloqueio orientados a eventos do mundo (`Event Service`).

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 6 (`WOR-001`)**, **Fase 9 (`DUN-001`–`DUN-003`)**, **Fase 12 (`ART-004`)** e **Fase 16 (`LIVE-006`)** refletindo o escopo de lançamento (1 continente principal + regiões menores/dimensões) e a expansão híbrida orientada por eventos.
- Atualiza §22 registrando `DEC-009` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Quantidade definitiva de regiões, localidades e dimensões no lançamento.
- Escala física/métrica dos mapas e critérios de comunicação visual/narrativa de risco por região.
- Calendário e cadência de regiões menores e grandes expansões.

---

## 12. Pendências Técnicas

- Estratégia de particionamento de places/servidores e streaming espacial para o continente principal e regiões menores (`TDD §23`).
- Protótipo de dimensões com geometria não euclidiana simulada e instanciamento de dungeons (`TDD §23`).

---

## 13. Critérios de Aceitação da Futura Implementação

1. O ambiente de lançamento suporta um continente principal funcional com regiões menores e pelo menos uma dimensão acessível por condição especial/descoberta narrativa.
2. Áreas perigosas do mundo aberto são acessíveis sem bloqueio artificial de nível, com sinalização clara de risco.
3. Novas regiões e dimensões podem ser registradas de forma data-driven, incluindo desbloqueios disparados por estado do mundo.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-009` (Escala do Universo no Lançamento). |
