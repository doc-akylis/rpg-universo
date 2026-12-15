# 0015 — DEC-014: Construção de Propriedades e Estabelecimentos

- **Identificador:** `DEC-014` (`ADR 0015`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; amplia a construção física preservando integralmente o modelo acessível de negócios/renda passiva da `DEC-003`; parâmetros operacionais e protótipos espaciais pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§10.8, §21), `docs/TECHNICAL_DESIGN.md` (§14, §15, §23), `docs/DEVELOPMENT_ROADMAP.md` (§14 Fase 10 `MUL-006`, §15 Fase 11 `ECO-005`/`ECO-011`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-014`** sobre construção física ampla (pessoal e coletiva) de propriedades e instalações, separando estritamente construção física de administração econômica (`DEC-003`) e direitos territoriais (`DEC-004`/`DEC-011`).

---

## 1. Contexto e Problema

A `DEC-003` (`ADR 0004`) aprovou a aquisição de propriedades e negócios geradores de renda passiva com administração acessível e operação offline, mas deixou pendente (`DEC-014`) se jogadores e organizações poderiam construir fisicamente estruturas personalizadas, em quais áreas territoriais e com qual nível de detalhamento construtivo.

---

## 2. Objetivo

Estabelecer o sistema de construção física de propriedades, estruturas complexas e instalações coletivas, preservando a separação de responsabilidades frente à administração econômica simplificada da `DEC-003`.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-014`), que aprovou construção ampla e detalhada (materiais, dimensões, estruturas e funcionalidades) em áreas próprias, coletivas e territoriais, incluindo construções coletivas por organizações, comunidades e alianças.

---

## 4. Decisão Aprovada (`DEC-014`)

Respostas integralmente aprovadas pelo usuário:

1. **1-d:** Construção ampla, incluindo **estruturas complexas e instalações coletivas**.
2. **2-d:** Construção em **áreas próprias, coletivas e territoriais**, conforme influência e direitos adquiridos.
3. **3-d:** **Construção detalhada**, com **materiais, dimensões, estruturas e funcionalidades**.
4. **4-d:** **Construções coletivas** envolvendo **organizações, comunidades e alianças**, com regras de propriedade e administração.

---

## 5. Diretrizes Obrigatórias

- Jogadores podem construir estruturas próprias e participar de construções coletivas (sem ficar restritos apenas a modelos pré-prontos).
- A construção detalhada contempla materiais, dimensões, módulos/estruturas e funcionalidades integráveis à economia e ao mundo.
- O direito de construir depende estritamente de direitos sobre o terreno, influência, permissões e regras territoriais.
- Construções coletivas suportam participação de organizações (`DEC-004`/`DEC-011`), comunidades e alianças, diferenciando claramente **propriedade**, **administração**, **manutenção** e **responsabilidades**.
- **Separação obrigatória frente à `DEC-003`:** manter claramente separados: (1) construção física; (2) propriedade e posse; (3) administração econômica; (4) manutenção; (5) funcionamento offline; e (6) direitos territoriais — **sem** transformar automaticamente a gestão de negócios da `DEC-003` em um simulador empresarial excessivamente complexo.

---

## 6. Regras que Não Devem Ser Inferidas

- Não redefinir nem complicar as regras econômicas e de renda passiva já aprovadas na `DEC-003`.
- Não presumir construção livre em áreas sem direitos territoriais, zonas seguras proibidas ou regiões fora de permissão.
- Não definir ainda catálogo definitivo de materiais, limites exatos de dimensões/peças, custos, fórmulas de construção, quantidades máximas ou protocolos técnicos de posicionamento/streaming.

---

## 7. Relação com Outras DECs

- **`DEC-002` ([`ADR 0003`](./0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md)):** construções situadas em regiões sujeitas a colapso ou transformação histórica interagem com as regras regionais (regras específicas de compensação/transferência continuam pendentes). *(Compatível.)*
- **`DEC-003` ([`ADR 0004`](./0004-dec-003-propriedades-negocios-e-renda-passiva.md)):** `DEC-014` amplia o eixo construtivo físico sem substituir a acessibilidade administrativa nem a operação offline de negócios aprovados em `DEC-003`. *(Compatível — separação obrigatória de domínios.)*
- **`DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)) e `DEC-011` ([`ADR 0012`](./0012-dec-011-regras-operacionais-e-politicas-das-organizacoes.md)):** construções coletivas e instalações estratégicas respeitam a separação entre patrimônio coletivo e particular e a hierarquia administrativa das organizações. *(Compatível.)*
- **`DEC-018` ([`ADR 0019`](./0019-dec-018-pvp-e-conflitos-entre-jogadores.md)):** guerras territoriais podem afetar instalações coletivas conforme regras futuras de conflito territorial. *(Compatível — parâmetros pendentes.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §10.8 diferenciando explicitamente o módulo de **construção física ampla e coletiva (`DEC-014`)** da gestão acessível de negócios e renda passiva (`DEC-003`), e atualiza §21 (`DEC-014` **APROVADA** via `ADR 0015`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §15 e §23 exigindo:
  - Validação autoritativa no servidor de direitos territoriais, limites de volume/peças, colisões, consumo de materiais e permissões coletivas.
  - Serialização compacta e persistência versionada de estruturas (evitando ultrapassar limites de tamanho do `DataStoreService`), além de streaming/LOD para não degradar FPS em regiões densas.
  - Desacoplamento estrito entre persistência de geometria/estruturas (`DEC-014`) e apuração econômica offline (`DEC-003`).
  - **Requer protótipo técnico** para limites de instâncias, serialização de construções detalhadas e sincronização multi-servidor (`TDD §23`).

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 10 (`MUL-006`)** e **Fase 11 (`ECO-005`, `ECO-011`)** incluindo construção pessoal/coletiva, validação territorial e separação de propriedade vs. administração.
- Atualiza §22 registrando `DEC-014` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Catálogo definitivo de materiais, módulos estruturais e funcionalidades construtivas.
- Limites máximos de dimensões, peças e quantidade de construções por jogador/organização.
- Custos, tempo de obra e regras detalhadas de manutenção estrutural e administração coletiva (comunidades/alianças).
- Proteção ou destino de construções em cidades permanentemente colapsadas (`DEC-002`) ou territórios conquistados (`DEC-018`).

---

## 12. Pendências Técnicas

- Protótipo de serialização compacta, validação de colisão/terreno e limites de replicação/streaming de estruturas detalhadas no Roblox (`TDD §23`).
- Sincronização entre servidores para construções coletivas em regiões compartilhadas.

---

## 13. Critérios de Aceitação da Futura Implementação

1. O servidor valida direitos territoriais, materiais, limites e permissões antes de persistir qualquer alteração construtiva.
2. Propriedade, administração, manutenção e direitos territoriais são representados separadamente em estruturas individuais e coletivas.
3. A introdução de construção física detalhada não altera nem complica o fluxo acessível de gestão de negócios da `DEC-003`.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-014` (Construção de Propriedades e Estabelecimentos). |
