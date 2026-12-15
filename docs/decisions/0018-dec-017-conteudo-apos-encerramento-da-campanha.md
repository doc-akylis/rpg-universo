# 0018 — DEC-017: Conteúdo Após o Encerramento da Campanha

- **Identificador:** `DEC-017` (`ADR 0018`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; preserva o isolamento de identidade dos slots [`CONT-002`]; lista e limites de recursos compartilháveis entre jornadas permanecem pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§2.4, §3.2, §21), `docs/TECHNICAL_DESIGN.md` (§11, §16.2, §23), `docs/DEVELOPMENT_ROADMAP.md` (§11 Fase 7 `QST-007`, §20 Fase 16 `LIVE-003`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-017`** sobre continuidade no mesmo mundo pós-final, novos arcos/regiões/desafios e possibilidade controlada de compartilhar alguns recursos entre jornadas independentes, registrando os limites arquiteturais de isolamento de slots (`CONT-002`) no TDD.

---

## 1. Contexto e Problema

Com a aprovação dos finais personalizados e composicionais (`DEC-016`), era necessário definir oficialmente (`DEC-017`) o que acontece após a conclusão da campanha principal: se o personagem continua jogável no mesmo mundo, que tipo de conteúdo pós-campanha existirá e como funcionam novas jornadas em outros slots.

---

## 2. Objetivo

Garantir a continuidade orgânica da experiência após o encerramento da campanha principal, preservando as consequências do final no mundo, oferecendo novos arcos/desafios e disciplinando o eventual compartilhamento limitado de recursos entre jornadas independentes.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-017`), que aprovou permanência no mesmo mundo com consequências do final, expansão pós-campanha (novos arcos, eventos, regiões e desafios) e novas jornadas independentes com possibilidade de compartilhamento limitado de alguns recursos.

---

## 4. Decisão Aprovada (`DEC-017`)

Respostas integralmente aprovadas pelo usuário:

1. **1-d:** O jogador poderá **continuar no mesmo mundo**, com **novas possibilidades narrativas e consequências do final**.
2. **2-c:** O pós-campanha terá **novos arcos narrativos, eventos, regiões e desafios**.
3. **3-b:** O jogador poderá **iniciar outra jornada com personagens independentes** e **possibilidade de compartilhar alguns recursos**.

---

## 5. Diretrizes Obrigatórias

- Concluir a campanha principal **não** encerra a jornada nem bloqueia o personagem: o jogador continua jogando no mesmo mundo com as consequências do final (`DEC-016`) refletidas na experiência.
- O pós-campanha inclui novos arcos narrativos, eventos, regiões e desafios contínuos (`DEC-009`, `DEC-015`).
- O jogador pode iniciar novas jornadas independentes em outros slots com outros personagens.
- **Proteção estrita ao isolamento de slots (`CONT-002`):** o eventual compartilhamento limitado de recursos entre jornadas **nunca** pode destruir a individualidade de identidade, personalidade, relações ou histórico de cada personagem, nem gerar saltos/progressão indevida que anulem a jornada do novo personagem.

---

## 6. Regras que Não Devem Ser Inferidas

- Não presumir transferência irrestrita de níveis, atributos, habilidades, equipamentos de endgame, reputação ou relações entre slots.
- Não revogar o isolamento de `PlayerProfile.Slots[SlotId]` (`CONT-002`): qualquer recurso explicitamente elegível para compartilhamento no futuro deverá trafegar por uma fronteira controlada e auditável no servidor.
- Não definir ainda quais recursos exatos poderão ser compartilhados, limites, condições, custos ou regras econômicas.

---

## 7. Relação com Outras DECs

- **`DEC-016` ([`ADR 0017`](./0017-dec-016-finais-e-encerramento-da-jornada.md)):** as consequências compostas no final alimentam diretamente o estado pós-campanha da `DEC-017`. *(Compatível.)*
- **Sistema de Slots (`CONT-002`) e `DEC-008` ([`ADR 0009`](./0009-dec-008-catalogo-inicial-de-personagens-e-raridades.md)):** novas jornadas utilizam slots independentes e respeitam a exclusividade de personagens do catálogo por conta; qualquer recurso compartilhado entre jornadas exige fronteira explícita e controlada na conta (`Account`), sem misturar dados exclusivos de `Slots[SlotId]`. *(Compatível — requer lista fechada de recursos compartilháveis como pendência operacional.)*
- **`DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md)) e `DEC-006` ([`ADR 0007`](./0007-dec-006-sistema-de-progressao-dos-personagens.md)):** continuidade pós-campanha sustenta a progressão de longo prazo (domínio, prestígio, legado e negócios) sem teto artificial. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §2.4 e §3.2 incorporando continuidade no mesmo mundo pós-final, conteúdo pós-campanha (novos arcos, eventos, regiões e desafios) e compartilhamento limitado de recursos entre jornadas sem violar a independência dos slots, e atualiza §21 (`DEC-017` **APROVADA** via `ADR 0018`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §11 e §16.2 exigindo:
  - Estado pós-campanha persistido no slot (`PostCampaignFlags` / consequências ativas) lido por `Quest Service` e `World Service`.
  - Fronteira estrita de auditoria em `Persistence Service` caso um recurso seja marcado futuramente como compartilhável entre slots (mantendo 100% da regra `CONT-002` contra vazamento implícito de dados entre jornadas e prevenção anti-duplicação/exploit).

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 7 (`QST-007`)** e **Fase 16 (`LIVE-003`)** incorporando estado pós-campanha, novos arcos/desafios e suporte futuro controlado para compartilhamento limitado de recursos.
- Atualiza §22 registrando `DEC-017` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Lista fechada de quais recursos (se houver) poderão ser compartilhados entre jornadas independentes.
- Limites, condições, custos e proteções anti-inflação/anti-atalho para qualquer recurso compartilhado.
- Estrutura e cadência dos arcos narrativos pós-campanha.

---

## 12. Pendências Técnicas

- Contrato transacional seguro em `Persistence Service` / `Economy Service` para eventual transferência/acesso controlado de recursos compartilháveis entre slots sem duplicação (`CONT-002`).

---

## 13. Critérios de Aceitação da Futura Implementação

1. Após concluir a campanha principal, o personagem permanece jogável no mesmo mundo com as consequências do final ativas.
2. Novos arcos, eventos, regiões e desafios pós-campanha podem ser integrados sem reiniciar o slot.
3. Novas jornadas mantêm identidade, progressão e relações estritamente isoladas, permitindo apenas o compartilhamento de recursos explicitamente autorizados e validados no servidor.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-017` (Conteúdo Após o Encerramento da Campanha). |
