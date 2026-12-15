# 0021 — DEC-020: Idiomas e Localização

- **Identificador:** `DEC-020` (`ADR 0021`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; arquitetura internacionalizada desde o início; idiomas futuros, fornecedores e calendário de expansão permanecem pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§16, §21), `docs/TECHNICAL_DESIGN.md` (§4, §19, §20, §23), `docs/DEVELOPMENT_ROADMAP.md` (§5 Fase 1, §18 Fase 14 `UX-001`/`UX-004`, §19 Fase 15 `REL-008`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-020`** sobre os três idiomas de lançamento (`pt-BR`, `en`, `es`), estrutura preparada desde a fundação e localização cultural completa, orientando o design de chaves de localização e UI expansível no TDD sem fixar fornecedores ou calendário de novos idiomas.

---

## 1. Contexto e Problema

O GDD (§16 e §21) e o Roadmap (§18–§19) previam acessibilidade e lançamento global, mas deixavam pendente (`DEC-020`) quais idiomas estariam disponíveis no lançamento, quando a estrutura de localização seria preparada e qual seria a profundidade editorial (tradução literal vs. adaptação cultural completa).

---

## 2. Objetivo

Estabelecer os idiomas oficiais de lançamento, a exigência de arquitetura preparada para localização desde a fundação e o padrão de localização cultural completa para interfaces, diálogos e narrativa.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-020`), que aprovou português brasileiro, inglês e espanhol no lançamento, estrutura preparada desde o início com expansão contínua e revisão cultural, e localização completa de interfaces e conteúdo narrativo.

---

## 4. Decisão Aprovada (`DEC-020`)

Respostas integralmente aprovadas pelo usuário:

1. **1-c:** **Português brasileiro (`pt-BR`), inglês (`en`) e espanhol (`es`)** no lançamento.
2. **2-d:** **Estrutura preparada desde o início**, com **expansão contínua** e **revisão cultural**.
3. **3-d:** **Localização completa**, incluindo **contexto cultural, nomes, expressões, interfaces e conteúdo narrativo**.

---

## 5. Diretrizes Obrigatórias

- O lançamento inclui suporte completo a **português brasileiro**, **inglês** e **espanhol**.
- A arquitetura de código, dados e UI deve nascer preparada para internacionalização (`i18n`), evitando strings de interface ou narrativa hardcoded no código desde a Fase 1.
- A localização **não** deve ser mera tradução literal: exige adaptação cultural, glossário consistente de nomes/termos do universo, revisão cultural e suporte a expansão contínua de idiomas.
- Layouts de interface devem acomodar variações de comprimento de texto entre idiomas em PC, mobile e gamepad.

---

## 6. Regras que Não Devem Ser Inferidas

- Não assumir tradução automática sem revisão cultural como padrão definitivo de qualidade.
- Não definir ainda idiomas adicionais pós-lançamento, fornecedores de tradução, custos ou calendário de expansão.

---

## 7. Relação com Outras DECs

- **GDD / TDD / Roadmap (transversal a todas as fases):** impacta diretamente a Fase 1 (chaves/tabelas de localização sem strings hardcoded), Fase 5/7 (diálogos, nomes e narrativa adaptáveis culturalmente), Fase 14 (`UX-001`, `UX-004`) e Fase 15 (`REL-008` — validação de localização antes do lançamento). *(Totalmente compatível.)*
- **`DEC-016` ([`ADR 0017`](./0017-dec-016-finais-e-encerramento-da-jornada.md)):** textos composicionais de avaliação final e legado devem ser projetados para localização limpa (evitando concatenação gramatical rígida que quebre em inglês/espanhol). *(Compatível — requisito arquitetural importante.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §16 (adicionando requisitos oficiais de idiomas de lançamento `pt-BR`/`en`/`es`, localização cultural completa e revisão contínua) e §21 (`DEC-020` **APROVADA** via `ADR 0021`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §20 / §23 exigindo:
  - Camada de localização baseada em chaves estruturadas e interpolação segura (compatível com `LocalizationService` / tabelas de tradução do Roblox), sem strings de jogador hardcoded em módulos de serviço ou cliente.
  - Suporte a composição gramatical localizada para mensagens dinâmicas, diálogos de NPCs e finais composicionais (`DEC-016`).
  - Validação automatizada de chaves ausentes ou não traduzidas no pipeline de qualidade.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 1 (Fundação)**, **Fase 14 (`UX-001`, `UX-004`)** e **Fase 15 (`REL-008`)** exigindo estrutura `i18n` desde o início, revisão cultural e validação completa em `pt-BR`, `en` e `es` antes do lançamento.
- Atualiza §22 registrando `DEC-020` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Glossário oficial de termos próprios do universo (nomes de continentes, raças, facções, títulos) nos 3 idiomas iniciais.
- Lista de idiomas adicionais pós-lançamento, fornecedores/processo editorial de revisão cultural e calendário de expansão.

---

## 12. Pendências Técnicas

- Convenção definitiva de formato de arquivos/tabelas de localização (`CSV`/Roblox Cloud Localization vs. módulos de catálogo versionados) e validação de chaves em CI.

---

## 13. Critérios de Aceitação da Futura Implementação

1. Toda interface, diálogo, missão e texto visível ao jogador utiliza chaves de localização com fallback seguro e zero strings hardcoded.
2. O jogo opera integralmente em português brasileiro, inglês e espanhol sem cortes de layout em PC, mobile e gamepad.
3. Novos idiomas podem ser adicionados sem alteração estrutural no código de gameplay.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-020` (Idiomas e Localização). |
