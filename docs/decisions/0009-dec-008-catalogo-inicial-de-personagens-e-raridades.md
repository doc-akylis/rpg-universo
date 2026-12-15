# 0009 — DEC-008: Catálogo Inicial de Personagens e Raridades

- **Identificador:** `DEC-008` (`ADR 0009`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; ponto de design sobre eventuais variantes/personagens alternativos mantido em aberto; parâmetros estatísticos pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§3.2–§3.4, §21), `docs/TECHNICAL_DESIGN.md` (§8, §16, §23), `docs/DEVELOPMENT_ROADMAP.md` (§7 Fase 3 `CHAR-001`–`CHAR-003`, §16 Fase 12 `ART-002`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-008`** sobre dimensão do catálogo, categorias de raridade e exclusividade por conta, registrando impactos de persistência no nível de `Account` vs. `Slots` no TDD sem fixar tabelas estatísticas ou fórmulas de sorteio.

---

## 1. Contexto e Problema

O GDD (§3.3–§3.4) estabelece o sorteio cinematográfico e um catálogo diverso de personagens com identidades próprias, mas mantinha pendente (`DEC-008`) o tamanho inicial do catálogo, o ritmo de expansão, o número de categorias de raridade, o significado real da raridade e a regra sobre personagens duplicados.

---

## 2. Objetivo

Estabelecer a dimensão inicial do catálogo de personagens, sua estratégia de crescimento, as categorias de raridade, o princípio de ponderação de obtenção e a regra de exclusividade por conta compatível com múltiplos slots.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário original de seis perguntas respondido pelo usuário (`DEC-008`), que definiu catálogo inicial entre 21 e 50 personagens, expansão por grandes atualizações, cinco categorias de raridade sem bloqueio de potencial, probabilidades por categoria + pesos individuais e exclusividade por conta sem duplicados.

---

## 4. Decisão Aprovada (`DEC-008`)

Respostas integralmente aprovadas pelo usuário:

1. **1-b:** Catálogo inicial entre **21 e 50 personagens**.
2. **2-c:** Crescimento do catálogo principalmente por **grandes atualizações**.
3. **3-c:** **Cinco (5) categorias de raridade**.
4. **4-d:** A raridade combina **características e possibilidades sem limitar o potencial de desenvolvimento** do personagem.
5. **5-c:** As probabilidades serão definidas por **categoria geral, com pesos individuais** para cada personagem.
6. **6-b:** **Não haverá personagens duplicados**; cada personagem será **exclusivo por conta**.

---

## 5. Diretrizes Obrigatórias

- O catálogo de lançamento conterá entre 21 e 50 personagens distintos.
- Novos personagens entrarão principalmente em grandes atualizações.
- Existirão exatamente 5 categorias de raridade, representando combinação de características, identidade, história e possibilidades — **nunca** condenando personagens de categorias inferiores à inutilidade nem bloqueando artificialmente seu potencial de desenvolvimento (`DEC-006`).
- As probabilidades de obtenção combinam a probabilidade da categoria geral com pesos individuais por personagem, com transparência compatível com as políticas Roblox (`GDD §14.3`).
- **Exclusividade por conta:** um personagem do catálogo não pode ser obtido repetidamente na mesma conta.
- **Distinção conceitual obrigatória:** não confundir:
  - Personagem duplicado *(proibido por conta)*;
  - Cópia visual ou variante cosmética de um personagem;
  - Slots independentes de jornada (`CONT-002`);
  - Personagens distintos que compartilham raça, habilidades ou características.

---

## 6. Regras que Não Devem Ser Inferidas

- Não inventar exceções para duplicação de personagens na mesma conta.
- Não assumir existência automática de variantes ou versões alternativas de um mesmo personagem (se forem necessárias no futuro, devem ser tratadas como questão de design específica a esclarecer com o usuário).
- Não definir ainda percentuais de raridade, taxas individuais, quantidade exata por categoria, distribuição estatística, fórmula de sorteio ou regra de compensação quando a conta possuir todos os personagens do catálogo.

---

## 7. Relação com Outras DECs

- **Sistema de Slots (`CONT-002` / `GDD §3.2`):** cada slot preserva uma jornada e identidade independentes; a exclusividade por conta significa que o catálogo de personagens desbloqueados/ativos na conta não gera cópias duplicadas do mesmo personagem do catálogo. *(Atenção / Questão de Design em aberto: se o jogador apagar um slot ou concluir a campanha em `DEC-017`, definir futuramente se aquele personagem retorna ao pool da conta ou permanece vinculado à jornada — sem inventar exceções de duplicação.)*
- **`DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)):** totalmente alinhado à Diretriz 3 e à regra de superação por esforço — raridade não limita o potencial máximo de desenvolvimento. *(Compatível.)*
- **`DEC-010` ([`ADR 0011`](./0011-dec-010-envelhecimento-e-biologia-das-racas.md)):** personagens do catálogo pertencem a raças com biologia e expectativas de vida próprias. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §3.2–§3.4 formalizando o catálogo inicial de 21–50 personagens, crescimento por grandes atualizações, 5 categorias de raridade sem limitação de potencial, ponderação por categoria + peso individual e exclusividade por conta com distinção frente a slots e cosméticos.
- Atualiza §21 registrando `DEC-008` como **APROVADA** via `ADR 0009`.

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §8 / §16 registrando:
  - Registro autoritativo de `OwnedCharacterCatalogIds` (ou equivalente) em `PlayerProfile.Account` para garantir exclusividade por conta no servidor antes de confirmar qualquer sorteio.
  - Validação server-side da elegibilidade do pool restante (excluindo personagens já possuídos pela conta) e transparência de taxas exigida pela política Roblox.
  - Separação estrita entre catálogo de identidade (`Account`) e estado individual de jornada (`Slots[SlotId]`).

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 3 (`CHAR-001`, `CHAR-002`, `CHAR-003`)** e **Fase 12 (`ART-002`)** definindo a meta de catálogo inicial (21–50 personagens), 5 categorias de raridade e validação de exclusividade por conta.
- Atualiza §22 registrando `DEC-008` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Nomes e distribuição exata das 5 categorias de raridade.
- Quantidade exata de personagens no lançamento (dentro da faixa 21–50) e por categoria.
- Percentuais de raridade, pesos individuais e fórmula de sorteio.
- Comportamento operacional quando uma conta já possuir todos os personagens elegíveis do catálogo e eventual regra para variantes/personagens alternativos (se desejados no futuro).

---

## 12. Pendências Técnicas

- Esquema de versionamento do catálogo em `Account` vs. `Slots` (`docs/DATA_MODEL.md`).
- Mecanismo transacional idempotente no servidor para impedir obtenção duplicada em requisições concorrentes.

---

## 13. Critérios de Aceitação da Futura Implementação

1. O catálogo inicial contém entre 21 e 50 personagens classificados em 5 categorias de raridade.
2. O sorteio server-side aplica categoria geral + peso individual e exclui estritamente personagens já pertencentes à conta.
3. Nenhuma limitação artificial de potencial de desenvolvimento é imposta com base na raridade.
4. A exclusividade por conta é preservada sob requisições concorrentes sem quebrar o isolamento de jornadas dos slots.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-008` (Catálogo Inicial de Personagens e Raridades). |
