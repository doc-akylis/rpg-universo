# 0012 — DEC-011: Regras Operacionais e Políticas das Organizações de Jogadores

- **Identificador:** `DEC-011` (`ADR 0012`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário complementando `DEC-004`; **AMBIGUIDADE REGISTRADA** sobre o alcance exato de "totalmente desvinculadas" para organizações independentes frente a relações diplomáticas/comerciais/alianças temporárias com facções globais — aguarda validação fina do usuário)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§9.1, §21), `docs/TECHNICAL_DESIGN.md` (§14.5, §23), `docs/DEVELOPMENT_ROADMAP.md` (§14 Fase 10 `MUL-006`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-011`** como complemento operacional e político da `DEC-004` (`ADR 0005`), sem alterar nenhuma regra já aprovada em `DEC-004` nem definir ainda custos, quóruns ou limites numéricos.

---

## 1. Contexto e Problema

A `DEC-004` (`ADR 0005`) aprovou a existência de organizações permanentes criadas por jogadores (afiliadas a facções globais ou independentes), com autonomia administrativa e ciclo de vida próprio, mas manteve abertas (`DEC-011`) as regras gerais de criação, amplitude da estrutura hierárquica, personalização de sucessão, procedimentos de fusão/dissolução e grau de desvinculação das organizações independentes.

---

## 2. Objetivo

Estabelecer as regras operacionais e políticas de criação, hierarquia, sucessão, fusão, dissolução e independência institucional das organizações de jogadores, em harmonia com `DEC-004`, `DEC-014` e `DEC-018`.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-011`), que estabeleceu criação com requisitos combinados, hierarquia ampla, sucessão personalizável com limites, regras distintas para fusão e dissolução com participação de oficiais (`b + d`) e desvinculação total das organizações independentes frente às facções globais.

---

## 4. Decisão Aprovada (`DEC-011`)

Respostas integralmente aprovadas pelo usuário (preservando integralmente a combinação `4-b + 4-d`):

1. **1-c:** Criação exige **requisitos de progressão, participantes e custo**.
2. **2-c:** **Estrutura hierárquica ampla**, com funções **políticas, militares, econômicas e administrativas**.
3. **3-d:** **Estrutura de sucessão personalizável pelo líder**, respeitando limites e funções obrigatórias.
4. **4-b + 4-d:** **Fusão e dissolução terão regras diferentes**; a decisão do líder **poderá exigir aprovação dos oficiais**, conforme a situação.
5. **5-a:** Organizações independentes permanecerão **totalmente desvinculadas das facções globais**.

---

## 5. Diretrizes Obrigatórias

- A fundação de uma organização não é irrestrita: exige requisitos combinados de progressão, participantes mínimos e custo (complementando a ponte formal a partir de uma party em `DEC-005`).
- Organizações suportam hierarquias amplas e personalizáveis abrangendo funções políticas, militares, econômicas e administrativas, sempre respeitando funções obrigatórias do sistema e os limites de autoridade sobre bens particulares já firmados em `DEC-004`.
- A sucessão de liderança é configurável pelo líder dentro dos limites e salvaguardas do sistema.
- Fusão e dissolução seguem procedimentos distintos, podendo exigir aprovação de oficiais conforme o tipo de decisão e a situação (evitando dissolução unilateral abusiva).
- Organizações independentes não possuem vínculo formal de filiação com facções globais.

---

## 6. Regras que Não Devem Ser Inferidas

- Não transformar "totalmente desvinculadas" automaticamente em proibição absoluta de qualquer contato diplomático, comercial ou cooperação temporária sem confirmação explícita do usuário.
- Não revogar a existência de organizações afiliadas aprovadas na `DEC-004`: `DEC-011` (5-a) aplica-se às **organizações independentes**.
- Não definir ainda valores de criação, número máximo de membros, quantidade definitiva de cargos, custos de fusão, quóruns exatos, fórmulas de sucessão ou limites numéricos.

---

## 7. Relação com Outras DECs e Ponto de Atenção (`AMBIGUIDADE`)

- **`DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)) — CLASSIFICAÇÃO: `AMBIGUIDADE` A VALIDAR PELO USUÁRIO:**
  - `DEC-004` estabelece que existem organizações afiliadas e organizações independentes, e prevê relações externas, diplomacia, rivalidades e alianças.
  - A resposta `5-a` da `DEC-011` determina que organizações independentes permanecerão **"totalmente desvinculadas das facções globais"**.
  - **Distinção registrada sem presumir proibição não autorizada:** diferencia-se formalmente: (1) **filiação formal / subordinação institucional** *(inexistente para organizações independentes)*; (2) **independência institucional** *(garantida)*; de (3) **relação diplomática**, (4) **relação comercial**, (5) **aliança ou acordo** e (6) **cooperação temporária**.
  - **Ponto pendente de validação do usuário:** confirmar se "totalmente desvinculadas" significa apenas ausência de filiação/subordinação formal (permitindo diplomacia, comércio e acordos externos contextuais) ou se também impede alianças formais/contratos políticos com facções globais.
- **`DEC-005` ([`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md)):** a fundação formal de organização a partir de uma party passa a seguir os requisitos de progressão, participantes e custo definidos em `DEC-011`. *(Compatível.)*
- **`DEC-014` ([`ADR 0015`](./0015-dec-014-construcao-de-propriedades-e-estabelecimentos.md)):** construções coletivas e instalações de organizações utilizam a hierarquia administrativa/econômica e separação patrimonial de `DEC-004` + `DEC-011`. *(Compatível.)*
- **`DEC-018` ([`ADR 0019`](./0019-dec-018-pvp-e-conflitos-entre-jogadores.md)):** guerras territoriais e conflitos organizados apoiam-se nas funções militares e políticas das organizações (`DEC-004` + `DEC-011`). *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §9.1 incorporando os requisitos de criação, hierarquia ampla (política/militar/econômica/administrativa), sucessão personalizável com limites, regras distintas de fusão e dissolução com participação de oficiais, e a distinção entre independência institucional e interações externas.
- Atualiza §21 registrando `DEC-011` como **APROVADA** via `ADR 0012`.

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §14.5 exigindo:
  - Validação autoritativa no servidor para fundação (verificação simultânea de progressão, participantes e débito atômico de custo), criação/atribuição de cargos, regras configuráveis de sucessão e fluxos distintos de fusão vs. dissolução com aprovação de oficiais.
  - Modelo de permissões RBAC configurável com funções obrigatórias mínimas e travas de proteção do patrimônio particular dos membros (`DEC-004`).
  - Persistência distribuída consistente do estado da organização, organograma, fila de sucessão e propostas pendentes de fusão/dissolução.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 10 (`MUL-006` — Organizações de jogadores)** detalhando os fluxos de fundação, cargos em 4 eixos, sucessão configurável e fusão/dissolução com oficiais.
- Atualiza §22 registrando `DEC-011` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Esclarecimento pelo usuário do alcance exato de "totalmente desvinculadas" para organizações independentes (filiação vs. diplomacia/comércio/alianças).
- Custos, requisitos exatos de progressão e número mínimo/máximo de participantes para criação.
- Quantidade definitiva de cargos, funções obrigatórias mínimas e limites de personalização.
- Quóruns de oficiais, prazos e custos para fusão e dissolução.
- Pendências operacionais remanescentes da `DEC-004` (`ADR 0005` §5.4: mudança de afiliação de organizações afiliadas, critérios de promoção/destituição, limites de autoridade em cargos estratégicos de facções globais).

---

## 12. Pendências Técnicas

- Consistência multi-servidor para votações de oficiais, fusão patrimonial e sucessão automática/personalizada (`TDD §23`).
- Auditoria de transações do cofre e patrimônio coletivo durante fusões e dissoluções.

---

## 13. Critérios de Aceitação da Futura Implementação

1. A criação de organização valida autoritativamente progressão, participantes e custo de forma atômica.
2. O sistema suporta cargos nos quatro eixos (político, militar, econômico, administrativo) e sucessão configurável respeitando funções obrigatórias.
3. Fusão e dissolução operam por fluxos distintos, exigindo aprovação de oficiais nos casos configurados.
4. Organizações independentes não possuem vínculo formal de filiação a facções globais.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-011` (Regras Operacionais e Políticas das Organizações de Jogadores), com registro da ambiguidade sobre independência total × interações externas. |
