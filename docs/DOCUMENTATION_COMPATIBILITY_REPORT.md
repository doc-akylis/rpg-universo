# DOCUMENTATION_COMPATIBILITY_REPORT — Relatório de Compatibilidade e Contradições (GDD × Roadmap × TDD)

**Projeto:** `rpg-universo` (RPG Multiplayer de Mundo Vivo — Roblox)  
**Data da auditoria inicial:** 2026-12-08  
**Atualização pós-harmonização:** 2026-12-08 — **Todas as contradições (`CONT-001`–`CONT-004`) e divergências (`DIV-001`–`DIV-006`) foram resolvidas documentalmente** conforme autorizado pelo usuário; detalhes e evidências completos em [`docs/DOCUMENTATION_HARMONIZATION_REPORT.md`](./DOCUMENTATION_HARMONIZATION_REPORT.md).  
**Etapa atual:** Fase 0 — Preparação do ambiente e harmonização documental (Fase 1 **não** iniciada)  
**Regra aplicada:** Todas as decisões pendentes (`DEC-001`–`DEC-020` e protótipos do TDD §23) permanecem formalmente como **PENDENTES**.

> ### Quadro de Resolução Pós-Harmonização
>
> | Item | Status Atual | Onde Foi Resolvido |
> | --- | --- | --- |
> | `CONT-001` (Hierarquia documental e ciclo de vida de ADRs) | **RESOLVIDO** | `TECHNICAL_DESIGN.md` §1.1, `AGENTS.md` §1/§4, `GEMINI.md` §2/§5, `DEVELOPMENT_ROADMAP.md` §29, `docs/decisions/README.md` |
> | `CONT-002` (Isolamento de slots em `PlayerProfile`) | **RESOLVIDO** | `TECHNICAL_DESIGN.md` §16.1 e §16.2 |
> | `CONT-003` (Estrutura Fase 0 bootstrap vs. Fase 1+ definitiva) | **RESOLVIDO** | `TECHNICAL_DESIGN.md` §4 e §4.1, `docs/ARCHITECTURE.md` §2 e §3, `README.md` |
> | `CONT-004` (Reclassificação de `DEC-001`, `DEC-002`, `DEC-006` como pendentes) | **RESOLVIDO** | `TECHNICAL_DESIGN.md` §1, §10.1–10.2, §10.5, §12.3, §23 e nota de consistência em `GDD.md` §8.4 |
> | `DIV-001` (Matriz macroetapas GDD × fases Roadmap + Vertical Slice) | **RESOLVIDO** | `DEVELOPMENT_ROADMAP.md` §3.1 e §23, `TECHNICAL_DESIGN.md` §25.1 |
> | `DIV-002` (Padronização de `docs/decisions/` e índice único) | **RESOLVIDO** | `docs/decisions/README.md`, `DEVELOPMENT_ROADMAP.md` §21, `TECHNICAL_DESIGN.md` §4 |
> | `DIV-003` (Requisitos técnicos de monetização e idempotência) | **RESOLVIDO** | `TECHNICAL_DESIGN.md` §18 (§18.1–§18.3) |
> | `DIV-004` (Organizações, ciclo ambiental e morte contextual) | **RESOLVIDO** | `TECHNICAL_DESIGN.md` §3.3, §4, §6.4, §10.6, §12.5 |
> | `DIV-005` (Consistência do `Persistence Service` em §3.3, §4 e §6.6) | **RESOLVIDO** | `TECHNICAL_DESIGN.md` §3.3, §4, §4.1, §6.6, `docs/ARCHITECTURE.md` §3–§4 |
> | `DIV-006` (Fluxo oficial padronizado: 5 macrofases / 15 passos) | **RESOLVIDO** | `AGENTS.md` §3, `GEMINI.md` §4, `DEVELOPMENT_ROADMAP.md` §26, `TECHNICAL_DESIGN.md` §22 |

*(Abaixo preserva-se integralmente o diagnóstico original da auditoria inicial para rastreabilidade histórica.)*

---

## 1. Documentos Inspecionados

| Documento | Versão / Status Declarado | Extensão | Ação Aplicada |
| --- | --- | --- | --- |
| [`docs/GDD.md`](./GDD.md) | Versão `2.0` — Pré-produção / Documento de concepção | 1.526 linhas (`49.121` bytes) | Inspecionado integralmente; preservado sem alterações |
| [`docs/DEVELOPMENT_ROADMAP.md`](./DEVELOPMENT_ROADMAP.md) | Versão `1.0` — Planejamento aprovado / Desenvolvimento não iniciado | 2.029 linhas (`48.364` bytes) | Inspecionado integralmente; preservado sem alterações |
| [`docs/TECHNICAL_DESIGN.md`](./TECHNICAL_DESIGN.md) | Versão `1.0` — Documento técnico inicial | 1.338 linhas (`35.064` bytes) | Já integrado integralmente pelo usuário; inspecionado e preservado sem alterações |
| Infraestrutura da Fase 0 (`AGENTS.md`, `GEMINI.md`, `README.md`, `default.project.json`, `docs/decisions/0001-...`) | Fase 0 concluída | — | Inspecionados; atualizadas apenas referências documentais em `README.md`, `AGENTS.md` e `GEMINI.md` |

---

## 2. Análise Geral de Compatibilidade

De forma geral, o **TDD v1.0** apresenta **alta compatibilidade conceitual e arquitetural** com o **GDD v2.0** e o **Roadmap v1.0**:

- **Pilares centrais preservados:** personalidade em 3 camadas (temperamento original, personalidade desenvolvida, comportamento contextual) sem retirar a autonomia do jogador; NPCs em 5 níveis hierárquicos (ambiente, funcional, social, central, global) com memória compactada e companheiros autônomos; mundo persistente com consequências individuais, de grupo, regionais e globais.
- **Alinhamento de fases:** as **17 fases (`0` a `16`)** do `TECHNICAL_DESIGN.md` §25 coincidem integralmente com as **17 fases (`0` a `16`)** do `DEVELOPMENT_ROADMAP.md` §3.
- **Autoridade e segurança:** GDD (§15.3, §17), Roadmap (§2.4, `ARC-003`, `ARC-007`, `SEC-001`) e TDD (§2.2, §14.3, §19) convergem integralmente na autoridade do servidor para combate, dano, sorteios, inventário, compras, economia, progressão, missões, reputação e persistência.
- **Restrições de IA e plataforma:** GDD, Roadmap (§27.14) e TDD (§8.4) proíbem dependência de IA generativa em tempo real para decisões de personalidade/NPCs; TDD (§13.2, §15.3, §20.2, §21.4) respeita os limites reais do motor Roblox (sem assumir geometria não euclidiana nativa, sem assumir ACID multi-chave em DataStore, sem substituir testes no Roblox Studio por Lune).
- **Monetização ética e conformidade Roblox:** GDD (§14), Roadmap (Fase 13) e TDD (§18) proíbem pay-to-win, apostas pagas com Robux e prêmios transferíveis no distrito recreativo, exigindo aderência às políticas da Roblox e proteção de menores.
- **Diretriz de desenvolvimento incremental:** TDD (§2.6, §4 L296) reforça não criar módulos vazios antecipadamente, alinhado à disciplina da Fase 0.

---

## 3. Contradições Diretas Identificadas (Sem Resolução Unilateral)

Os pontos abaixo apresentam conflito direto entre documentos e exigem decisão explícita do responsável pelo projeto antes da implementação das fases correspondentes.

### CONT-001 — Precedência entre TDD e ADRs na Hierarquia de Documentação

- **O que diz `docs/TECHNICAL_DESIGN.md` (§1.1, linhas 40–47):**
  1. GDD → 2. Roadmap → **3. TDD** → **4. ADRs** → 5. Código → 6. Relatórios.
- **O que dizem `AGENTS.md` (§1, linhas 11–16) e `GEMINI.md` (§2, linhas 17–22) (especificação da Fase 0):**
  1. GDD aprovado → 2. Roadmap aprovado → **3. ADRs (`docs/decisions/`)** → **4. `TECHNICAL_DESIGN.md`** → 5. Código → 6. Relatórios.
- **Nota adicional (`docs/DEVELOPMENT_ROADMAP.md` §26 L1917–1919 e §29 L2017–2020):**
  - §26 lista a ordem de consulta `1. Roadmap → 2. GDD → 3. Decisões arquiteturais` (sem citar explicitamente o TDD nessa lista), enquanto §29 define os papéis `GDD (o quê) / TDD (como) / Roadmap (quando)`.
- **Impacto:** Em caso de conflito futuro entre uma seção do TDD e um ADR mais recente ainda não incorporado ao TDD, não está unificado qual documento prevalece.
- **Decisão necessária do usuário:** Confirmar se a precedência oficial será `TDD > ADRs` ou `ADRs > TDD`.

### CONT-002 — Estrutura Conceitual de `PlayerProfile` (TDD §16.1) vs. Isolamento Estrito de Slots (GDD §3.2/§15.4, Roadmap DAT-001/DAT-003 e TDD §16.2)

- **O que diz `docs/GDD.md` (§3.2 L174–188, §15.4 L1092–1115 e Diretriz Inegociável #3 L1497):**
  - **Conta:** identificador, data de criação, slots adquiridos, saldo premium, cosméticos de conta, configurações.
  - **Cada Slot (independente):** identidade do personagem, atributos, personalidade, **inventário**, habilidades, **progressão**, **relações**, **histórico**, reputação e **descobertas individuais**.
- **O que diz `docs/DEVELOPMENT_ROADMAP.md` (`DAT-001` L302–310 e `DAT-003` L321–333):**
  - Espelha exatamente o GDD: inventário, progressão, relações, histórico e reputação pertencem ao perfil do personagem/slot, não à conta.
- **O que diz `docs/TECHNICAL_DESIGN.md` (§16.2 L968–972):**
  - Confirma que cada slot armazena uma jornada independente e a troca de slot deve evitar compartilhamento indevido de dados.
- **O que diz `docs/TECHNICAL_DESIGN.md` (§16.1 L945–961):**
  - O tipo conceitual `PlayerProfile` coloca `Inventory`, `Progression`, `Relationships`, `Discoveries`, `JourneyHistory` e `Achievements` **no nível raiz do perfil (fora de `Slots`)**, ao lado de `Account` e `Slots`.
- **Impacto:** Se implementado literalmente conforme o bloco §16.1, dados exclusivos de uma jornada vazariam entre slots diferentes da mesma conta, violando a Diretriz Inegociável #3 do GDD.
- **Decisão necessária do usuário:** Confirmar (antes da Entrega 3 — `DATA_MODEL.md` — e da Fase 2) se `Inventory`, `Progression`, `Relationships`, `Discoveries`, `JourneyHistory` e `Achievements` devem residir dentro de cada entrada de `Slots` (mantendo em `Account`/raiz apenas dados compartilhados de conta, como cosméticos de conta e conquistas globais de conta, se aplicável).

### CONT-003 — Estrutura de Diretórios em `src/` e Política de Pastas Iniciais (Fase 0 / `default.project.json` vs. TDD §4)

- **O que estabeleceu a Fase 0 (`default.project.json` e especificação da Fase 0 §4.3):**
  - `src/ReplicatedStorage/Config/` no mesmo nível de `Shared/` e `Packages/`.
  - 11 pastas de domínio diretamente em `src/ServerScriptService/` (`Core/`, `Character/`, `Personality/`, `NPC/`, `World/`, `Economy/`, `Combat/`, `Quest/`, `Dungeon/`, `Social/`, `Persistence/`), criadas antecipadamente na Fase 0 (atualmente vazias com `.gitkeep`).
- **O que estabelece `docs/TECHNICAL_DESIGN.md` (§4 L241–296):**
  - Move `Config/` para dentro de `src/ReplicatedStorage/Shared/Config/` (junto de `Types/`, `Contracts/`, `Constants/`, `Utilities/`) e prevê `src/ReplicatedStorage/Remotes/`.
  - Agrupa os serviços em `src/ServerScriptService/Services/` (incluindo `Companion/`, `Progression/`, `Inventory/`, `Event/`, `Monetization/`), ao lado de `Bootstrap/`, `Core/`, `Infrastructure/` e `Jobs/`.
  - Afirma em §4 L296: *"Não criar todos os diretórios e módulos antecipadamente se ainda não existir uma implementação correspondente."*
- **Impacto:** Existe desalinhamento de caminhos entre o mapeamento Rojo atual da Fase 0 e a arquitetura de pastas proposta no TDD §4 (incluindo `src/ReplicatedStorage/Config/ProjectInfo.luau`).
- **Ação na Fase 0:** Nenhuma pasta da Fase 0 foi apagada e nenhuma pasta/módulo vazio do TDD §4 foi criado.
- **Decisão necessária do usuário:** Definir (em ADR antes da Fase 1) se o projeto migrará `src/` e `default.project.json` para a árvore do TDD §4 progressivamente na Fase 1 (e o destino das pastas vazias da Fase 0).

### CONT-004 — Decisões Marcadas como Pendentes no GDD §21 / Roadmap §22 vs. Redação Afirmativa no TDD

- **O que dizem `docs/GDD.md` (§21 L1427–1458) e `docs/DEVELOPMENT_ROADMAP.md` (§22 L1730–1742):**
  - `DEC-001` (*Simulação do mundo sem jogadores: modelo híbrido recomendado*), `DEC-002` (*Recuperação de regiões após crises*) e `DEC-006` (*Progressão híbrida / fórmula de progressão*) constam formalmente em **Decisões Pendentes** (com recomendação, não aprovação final).
- **O que diz `docs/TECHNICAL_DESIGN.md` (§10.1–10.2 L627–640, §10.5 L669–674, §12.3 L753–762):**
  - Já adota afirmativamente o **modelo híbrido em 3 níveis** (`ativo`, `reduzido`, `histórico`), determina recuperação obrigatória impedindo colapso irreversível e especifica os 4 eixos da **progressão híbrida** (embora sem fixar a fórmula numérica).
  - *(Nota: o próprio GDD §8.4 L666 também já afirmava que o mundo deverá possuir mecanismos de recuperação, criando tensão interna com §21.2.)*
- **Impacto:** Risco de tratar recomendações preliminares como decisões fechadas sem aprovação formal em ADR.
- **Decisão necessária do usuário:** Confirmar se `DEC-001`, `DEC-002` e o modelo conceitual de `DEC-006` já podem ser formalizados em ADR (mantendo a fórmula exata de `DEC-006` e os protótipos do TDD §23 abertos) ou se permanecem integralmente pendentes.

---

## 4. Divergências de Escopo, Sequenciamento e Cobertura (Alinhamento Recomendado)

Os itens abaixo não constituem contradições de princípios, mas apresentam assimetrias estruturais ou de cobertura entre os três documentos que merecem esclarecimento antes das fases impactadas:

### DIV-001 — Granularidade das Etapas de Produção (GDD §18 vs. Roadmap §3 / TDD §25) e Posição do Vertical Slice

- `docs/GDD.md` §18 (L1217–1341) organiza a produção em **8 Etapas (`0` a `7`)**, onde a Etapa 0 é pré-produção de design (World Bible, catálogo, modelo econômico) e a Etapa 4 ("Primeira região jogável") inclui **comércio básico**.
- `docs/DEVELOPMENT_ROADMAP.md` §3 e `docs/TECHNICAL_DESIGN.md` §25 organizam a execução em **17 Fases (`0` a `16`)**, onde a Fase 0 é infraestrutura de engenharia e a Economia está na **Fase 11**.
- Além disso, o Roadmap §23 (Vertical Slice, L1767) afirma que o vertical slice será desenvolvido *"após a implementação das bases de personagens, personalidade, NPCs, mundo, missões e combate"* (Fases 1–8), mas sua lista de conteúdo obrigatório (L1784 e L1816–1820) inclui **uma dungeon** (Fase 9) e **dois jogadores no mesmo ambiente com consequência compartilhada** (Fases 6 e 10).
- **Recomendação para validação do usuário:** Confirmar que a ordem oficial de execução é a sequência de **17 Fases (`0`–`16`)** do Roadmap/TDD §25 e definir explicitamente após qual fase (ou marcos parciais) o Vertical Slice será fechado.

### DIV-002 — Lista de Documentos em `docs/` e `DECISIONS.md` vs. `docs/decisions/`

- `docs/DEVELOPMENT_ROADMAP.md` §21 (L1725) cita um arquivo único `DECISIONS.md`, enquanto o próprio Roadmap §22 (L1757), o TDD §4 (L239) e a infraestrutura da Fase 0 adotam o diretório **`docs/decisions/`** (com ADRs individuais).
- O diagrama `docs/` no TDD §4 (L227–239) inclui `DATA_MODEL.md`, `NETWORKING.md`, `PERSISTENCE.md` e `PERFORMANCE.md` (ainda a criar nas fases futuras), mas omite documentos já criados na Fase 0 e previstos no Roadmap §21 (`DEPENDENCIES.md`, `ASSET_PIPELINE.md`, `ENVIRONMENT_SETUP_REPORT.md`, além de `API_INTEGRATIONS.md` e os 12 documentos de design especializados do Roadmap §21).

### DIV-003 — Moeda Premium e Conversão de Robux (GDD §14.2 / Roadmap `MON-003`–`MON-004` vs. TDD §18)

- `docs/GDD.md` §14.2 (L999–1001) e `docs/DEVELOPMENT_ROADMAP.md` (`MON-003` e `MON-004`, L1376–1390) preveem **moeda premium** separada da economia regional e regras/limites para conversão de Robux em moeda interna.
- `docs/TECHNICAL_DESIGN.md` §18 (L1045–1066) cobre Game Passes, Developer Products, cosméticos, slots adicionais, validação no servidor e conformidade do distrito recreativo, mas ainda não detalha o contrato técnico da moeda premium e sua conversão com a economia regional.

### DIV-004 — Cobertura Técnica de Organizações/Facções, Ciclo Ambiental e Morte Contextual no TDD

- **Organizações e Facções** (`docs/GDD.md` §9; Roadmap `WOR-004`, `MUL-006`), **Ciclo Ambiental** (Roadmap `WOR-010`: dia/noite, clima, estações) e **Morte Contextual** (`docs/GDD.md` §12; Roadmap `COM-010`) estão especificados no GDD/Roadmap, porém ainda não possuem seção técnica dedicada nem serviço explícito na listagem do TDD §3.3/§4 (ex.: definir se organizações pertencem ao `World Service`, `Social Service` ou a um serviço dedicado).

### DIV-005 — Posicionamento de `Persistence Service` no TDD §3.3 vs. TDD §4

- `docs/TECHNICAL_DESIGN.md` §3.3 (L191) e §6.6 (L426) listam `Persistence Service` na camada de **Game Services**.
- No diagrama de pastas do TDD §4 (L257–274), `Persistence/` não aparece dentro de `ServerScriptService/Services/` (enquanto `Infrastructure/` aparece ao lado de `Services/` e a Fase 0 possui `ServerScriptService/Persistence/`).

### DIV-006 — Variação na Contagem de Etapas do Fluxo de Entrega

- `AGENTS.md` §3 lista **13 etapas** (especificação da Fase 0); `docs/DEVELOPMENT_ROADMAP.md` §26 lista **15 etapas** (adicionando inspeção do Git, commit e relatório de 15 campos); `docs/TECHNICAL_DESIGN.md` §22 lista **16 etapas** (adicionando identificação do ID da tarefa do roadmap, definição de contratos e validação no Roblox Studio). Os fluxos são complementares e podem ser unificados mediante confirmação do usuário.

---

## 5. Inventário de Decisões Ainda Pendentes (Preservadas como PENDENTES)

Nenhuma das decisões abaixo foi convertida em decisão definitiva. Todas permanecem abertas para validação futura ou prototipagem.

### 5.1. Decisões Técnicas que Exigem Protótipo (`docs/TECHNICAL_DESIGN.md` §23 + Roadmap §6)

| ID Temporário | Decisão Técnica Pendente | Fonte |
| --- | --- | --- |
| TDD-PEND-01 | Framework comportamental dos NPCs (ex.: validação de Utility AI via protótipo) | TDD §9.1 (L575–577), §23 (L1255) |
| TDD-PEND-02 | Estratégia de simulação econômica fora de regiões ativas | TDD §23 (L1256) |
| TDD-PEND-03 | Modelo definitivo de memória de NPCs (estrutura e compactação) | TDD §9.3, §23 (L1257) |
| TDD-PEND-04 | Arquitetura de dimensões com geometria não euclidiana simulada | TDD §13.2, §23 (L1258) |
| TDD-PEND-05 | Estratégia de instanciamento de dungeons | TDD §13, §23 (L1259) |
| TDD-PEND-06 | Distribuição, persistência e deduplicação de eventos globais entre servidores | TDD §17, §23 (L1260) |
| TDD-PEND-07 | Estratégia de armazenamento e particionamento do histórico narrativo | TDD §16.6, §23 (L1261) |
| TDD-PEND-08 | Limites de NPCs ativos e orçamentos de desempenho (via benchmarks reais) | TDD §20.4, §23 (L1262) |
| TDD-PEND-09 | Limites de participantes em party | TDD §14.4 (L870), §23 (L1263) |
| TDD-PEND-10 | Estratégia de replicação de estados complexos | TDD §23 (L1264) |
| TDD-PEND-11 | Avaliação da biblioteca `ProfileStore` para perfis individuais (vs. solução própria) | Roadmap §6 (L368) |

### 5.2. Decisões de Produto e Design Pendentes (`docs/GDD.md` §21 e `docs/DEVELOPMENT_ROADMAP.md` §22)

| ID | Decisão Pendente | Prioridade (GDD) | Etapa Afetada (Roadmap) |
| --- | --- | --- | --- |
| `DEC-001` | Simulação do mundo sem jogadores *(recomendação: modelo híbrido; ver `CONT-004`)* | Alta | Fase 6 |
| `DEC-002` | Colapso e recuperação de regiões após crises *(ver `CONT-004`)* | Alta | Fase 6 |
| `DEC-003` | Comércio entre jogadores: mercados, trocas diretas, leilões, contratos e propriedades | Alta | Fase 11 |
| `DEC-004` | Limite máximo de integrantes da party *(recomendação provisória: 5)* | Alta | Fase 10 |
| `DEC-005` | Regras de decisão coletiva e divergência em grupo | Alta | Fase 10 |
| `DEC-006` | Distribuição e fórmula exata de progressão *(recomendação: híbrida; ver `CONT-004`)* | Alta | Fase 8 |
| `DEC-007` | Consequências exatas da morte por contexto (incluindo morte permanente ou não) | Alta | Fases 8 e 9 |
| `DEC-008` | Catálogo de personagens: quantidade inicial, raridades, probabilidades e secretos | Alta | Fase 3 |
| `DEC-009` | Escala do universo no lançamento (quantidade de continentes e dimensões) e ritmo de expansão | Alta | Fases 6 e 12 |
| `DEC-010` | Biologia, envelhecimento e cultura das raças | Intermediária | Fase 3 |
| `DEC-011` | Criação de organizações diretamente por jogadores e cargos políticos | Intermediária | Fase 10 |
| `DEC-012` | Romance, família e relações sociais avançadas | Intermediária | Fases 5 e 10 |
| `DEC-013` | Morte permanente, afastamento e limites de autonomia de companheiros | Intermediária | Fases 5 e 10 |
| `DEC-014` | Construção e propriedades comerciais/pessoais de jogadores | Intermediária | Fases 10 e 11 |
| `DEC-015` | Frequência e duração de eventos globais (e eventos sazonais / ciclo dia-noite / clima) | Intermediária | Fases 6 e 16 |
| `DEC-016` | Quantidade de finais e critérios de encerramento narrativo | Intermediária | Fase 7 |
| `DEC-017` | Conteúdo após a conclusão da campanha | Intermediária | Fases 7 e 16 |
| `DEC-018` | Regras de PvP, guerras, conflitos entre jogadores e recompensas | Intermediária | Fases 8 e 10 |
| `DEC-019` | Comunicação e ferramentas sociais / segurança | Intermediária | Fase 10 |
| `DEC-020` | Idiomas e localização | Intermediária | Fases 14 e 15 |

*(Observação: GDD §21 também lista na prioridade intermediária "Ciclo de dia e noite", "Clima e estações", "Eventos sazonais" e "Métricas de desempenho e telemetria", que não possuem ID separado na tabela `DEC-001`–`DEC-020` do Roadmap §22, sendo parcialmente cobertos em `WOR-010`, `LIVE-002` e TDD §20.4.)*

---

## 6. Confirmação de Limites da Etapa

- **Nenhuma mecânica de gameplay foi implementada.**
- **A Fase 1 não foi iniciada.**
- **Nenhum módulo ou diretório vazio futuro foi criado em `src/`.**
- **Os arquivos `docs/GDD.md`, `docs/DEVELOPMENT_ROADMAP.md` e `docs/TECHNICAL_DESIGN.md` foram preservados integralmente.**
- **O histórico do Git foi preservado e nenhum `git push` foi executado.**
