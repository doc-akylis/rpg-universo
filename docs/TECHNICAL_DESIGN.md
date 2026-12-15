# **TECHNICAL DESIGN DOCUMENT (TDD)**

# **RPG Multiplayer de Mundo Vivo — Roblox**

**Versão:** 1.8 (Harmonizado + ADRs 0002–0021 / DEC-001–DEC-020)  
**Status:** Documento técnico inicial harmonizado  
**Linguagem principal:** Luau  
**Plataforma:** Roblox  
**Ambiente principal de desenvolvimento:** Antigravity IDE / VS Code  
**Sincronização:** Rojo  
**Versionamento:** Git / GitHub  
**Arquitetura:** Modular, orientada a serviços e autoritativa no servidor

---

# **1\. OBJETIVO DO DOCUMENTO**

Este documento define a arquitetura técnica, os padrões de implementação, os contratos entre sistemas e as estratégias de persistência, comunicação, segurança, desempenho e testes do RPG.

O objetivo é estabelecer uma fundação técnica capaz de suportar:

* Mundo aberto persistente.  
* Multiplayer com consequências individuais, coletivas e globais.  
* Personagens com identidades, atributos e personalidades próprias.  
* NPCs com objetivos, rotinas, memória e relações.  
* Companheiros NPC autônomos.  
* Missões dinâmicas e consequências narrativas.  
* Combate técnico e progressão híbrida multidimensional (`DEC-006` / `ADR 0007`; 11 parâmetros operacionais pendentes).  
* Dungeons convencionais e dimensões com regras espaciais especiais.  
* Economia regional interligada.  
* Eventos independentes dos jogadores.  
* Múltiplos slots de personagens.  
* Persistência de jornadas e acontecimentos importantes.  
* Expansão contínua de conteúdo.

O documento também estabelece limites para impedir que a complexidade dos sistemas comprometa a estabilidade, a segurança e o desempenho do jogo.

## **1.1. Relação com outros documentos e governança de ADRs**

A hierarquia oficial de documentação e autoridade é:

1. **GDD** (`docs/GDD.md`): visão, regras e requisitos do produto.  
2. **Roadmap** (`docs/DEVELOPMENT_ROADMAP.md`): fases, prioridades, dependências e entregáveis.  
3. **TDD** (`docs/TECHNICAL_DESIGN.md`): arquitetura técnica geral.  
4. **ADRs aprovados** (`docs/decisions/`): decisões técnicas específicas, podendo substituir o TDD **somente no escopo explicitamente documentado**.  
5. **Código** (`src/`, `tests/`): implementação subordinada aos documentos vigentes.  
6. **Relatórios** (`docs/`): evidências e registros, sem autoridade para modificar decisões.

Nenhuma decisão técnica poderá alterar silenciosamente uma regra aprovada do GDD.

Quando uma limitação técnica exigir uma mudança de design, deverá ser apresentada uma proposta ao usuário antes da implementação.

### **Ciclo de vida de um ADR (`docs/decisions/`)**

1. **Proposta (`Proposta`):** qualquer decisão arquitetural relevante é redigida em `docs/decisions/NNNN-titulo-curto.md` usando o template oficial (incluindo contexto, problema, alternativas, decisão proposta, justificativa, consequências, sistemas afetados, responsável, data e eventual escopo exato do TDD a substituir).  
2. **Revisão (`Em Revisão`):** verifica-se compatibilidade com GDD, Roadmap, TDD, segurança, desempenho e ADRs existentes, sem implementar previamente a mudança.  
3. **Aprovação (`Aceita`):** somente o responsável pelo projeto (usuário) aprova um ADR. Ao ser aprovado, o ADR é registrado no índice único (`docs/decisions/README.md`) e passa a vigorar; caso substitua parte do TDD, a substituição vale **exclusivamente no escopo documentado**, devendo o TDD referenciar o ADR na próxima atualização.  
4. **Rejeição (`Rejeitada`):** ADRs recusados são preservados no diretório com a justificativa da rejeição para manter rastreabilidade histórica.  
5. **Substituição (`Substituída por NNNN`):** ADRs aprovados nunca são apagados; um novo ADR aprovado declara explicitamente o anterior que substitui e o status do anterior é atualizado para `Substituída por NNNN`.

---

# **2\. PRINCÍPIOS ARQUITETURAIS**

## **2.1. Modularidade**

Cada sistema deverá possuir uma responsabilidade delimitada.

Os módulos não devem conhecer detalhes internos de outros sistemas quando uma interface pública for suficiente.

Exemplo:

O sistema de combate poderá consultar atributos e habilidades de um personagem, mas não deverá manipular diretamente o armazenamento de dados do jogador.

## **2.2. Autoridade do servidor**

O servidor será a autoridade final sobre:

* Dano.  
* Combate.  
* Inventário.  
* Recompensas.  
* Compras.  
* Economia.  
* Sorteios de personagens.  
* Progressão.  
* Persistência.  
* Missões concluídas.  
* Consequências importantes.  
* Relações e reputação.  
* Alterações no mundo.

O cliente poderá solicitar ações, mas não determinar seus resultados.

## **2.3. Separação entre simulação e apresentação**

A lógica de jogo deverá funcionar independentemente da interface visual.

A apresentação será responsável por:

* Interface.  
* Câmera.  
* Animações.  
* Efeitos visuais.  
* Áudio.  
* Feedback de ações.  
* Controles.

Uma alteração na interface não deverá exigir uma reescrita dos sistemas centrais.

## **2.4. Persistência seletiva**

Nem toda interação precisa ser armazenada permanentemente.

O sistema deverá diferenciar:

* Estado temporário.  
* Estado de sessão.  
* Estado persistente individual.  
* Estado persistente de grupo.  
* Estado persistente regional.  
* Estado global.

Eventos narrativamente importantes deverão ser registrados de maneira estruturada e compactada.

## **2.5. Desempenho previsível**

Nenhum sistema poderá depender de processamento ilimitado por frame.

NPCs, simulação econômica, eventos e comportamentos deverão utilizar prioridades, intervalos de atualização e processamento por lotes.

## **2.6. Desenvolvimento incremental**

A arquitetura deverá permitir que cada módulo seja implementado, testado e integrado isoladamente.

Não criar módulos vazios apenas para representar sistemas futuros.

---

# **3\. VISÃO GERAL DA ARQUITETURA**

A arquitetura será dividida em quatro grandes camadas.

## **3.1. Camada de apresentação — Client**

Responsável pela experiência do jogador.

Componentes previstos:

* Input Controller.  
* UI Controller.  
* Camera Controller.  
* Animation Controller.  
* VFX Controller.  
* Audio Controller.  
* Character Presentation.  
* Combat Presentation.  
* World Presentation.  
* Dialogue Presentation.

O cliente não terá autoridade sobre operações críticas.

## **3.2. Camada de comunicação — Networking**

Responsável pela comunicação segura entre cliente e servidor.

Componentes:

* Remote Event Registry.  
* Remote Function Registry.  
* Request Validation.  
* Rate Limiting.  
* Payload Validation.  
* Response Dispatcher.  
* Network State Replication.

Toda comunicação deverá utilizar contratos definidos.

## **3.3. Camada de aplicação — Game Services**

Contém os sistemas principais do jogo.

Serviços previstos:

* Character Service.  
* Personality Service.  
* NPC Service.  
* Companion Service.  
* World Service (incluindo submódulos coesos `Organizations` para facções/organizações do mundo e `EnvironmentCycle` para ciclo ambiental).  
* Quest Service.  
* Combat Service (incluindo resolução contextual de derrota/morte via submódulo `DeathResolver`).  
* Progression Service *(conceito lógico / proposta arquitetural provisória; a `DEC-006` exige modularidade sem impor que toda a progressão seja implementada em um único serviço, conforme `ADR 0007`)*.  
* Dungeon Service.  
* Economy Service.  
* Inventory Service.  
* Social Service (incluindo party, interações sociais e guildas de jogadores).  
* Event Service.  
* Monetization Service.  
* Persistence Service (ponto único de orquestração de perfis, slots, sessões e migrações sobre os adaptadores de infraestrutura).  

Esses serviços coordenam as regras de negócio. A separação entre `Services/Persistence/` (orquestração de domínio e contratos de persistência) e `Infrastructure/` (adaptadores técnicos de baixo nível como `DataStoreAdapter`, `MemoryStoreAdapter`, `ProfileRepository` e `TransactionRepository`) impede que sistemas de gameplay acessem diretamente APIs de armazenamento.

## **3.4. Camada de infraestrutura — Infrastructure**

Responsável pelos recursos técnicos utilizados pelos serviços.

Componentes:

* DataStore Adapter.  
* MemoryStore Adapter.  
* Messaging Adapter.  
* Teleport Adapter.  
* Profile Repository.  
* Transaction Repository.  
* Logging.  
* Metrics.  
* Configuration.  
* Time Provider.  
* Random Provider.  
* Serialization.

Os sistemas de gameplay não deverão depender diretamente de detalhes de implementação da infraestrutura quando uma abstração adequada puder ser utilizada.

---

# **4\. ESTRUTURA DO PROJETO**

A estrutura abaixo é a **referência arquitetural definitiva a partir da Fase 1**. Ela deve ser materializada progressivamente conforme cada fase do Roadmap entra em implementação, **sem criar diretórios ou módulos vazios antecipadamente**.

```
rpg-universo/
│
├── .github/
│   └── workflows/
│
├── docs/
│   ├── GDD.md
│   ├── DEVELOPMENT_ROADMAP.md
│   ├── TECHNICAL_DESIGN.md
│   ├── ARCHITECTURE.md
│   ├── DEVELOPMENT_RULES.md
│   ├── DEPENDENCIES.md
│   ├── ASSET_PIPELINE.md
│   ├── TEST_STRATEGY.md
│   ├── SECURITY.md
│   ├── IMPLEMENTATION_STATUS.md
│   ├── ENVIRONMENT_SETUP_REPORT.md
│   ├── DOCUMENTATION_COMPATIBILITY_REPORT.md
│   ├── DOCUMENTATION_HARMONIZATION_REPORT.md
│   ├── DATA_MODEL.md                # (a criar antes/na Fase 2)
│   ├── NETWORKING.md                # (a criar na Fase 1)
│   ├── PERSISTENCE.md               # (a criar na Fase 2)
│   ├── PERFORMANCE.md               # (a criar na Fase 14 / benchmarks)
│   ├── API_INTEGRATIONS.md          # (a criar quando houver integrações externas)
│   ├── decisions/
│   │   └── README.md                # Índice único de ADRs
│   └── prototypes/
│       └── PROTO-001-hybrid-world-simulation.md
│
├── src/
│   │
│   ├── ReplicatedStorage/
│   │   ├── Shared/
│   │   │   ├── Types/
│   │   │   ├── Contracts/
│   │   │   ├── Constants/
│   │   │   ├── Config/
│   │   │   └── Utilities/
│   │   │
│   │   ├── Packages/
│   │   └── Remotes/
│   │
│   ├── ServerScriptService/
│   │   ├── Bootstrap/
│   │   ├── Core/
│   │   ├── Services/
│   │   │   ├── Persistence/
│   │   │   ├── Character/
│   │   │   ├── Personality/
│   │   │   ├── NPC/
│   │   │   ├── Companion/
│   │   │   ├── World/               # inclui submódulos Organizations/ e EnvironmentCycle/ na Fase 6
│   │   │   ├── Quest/
│   │   │   ├── Combat/              # inclui submódulo DeathResolver na Fase 8
│   │   │   ├── Progression/
│   │   │   ├── Dungeon/
│   │   │   ├── Economy/
│   │   │   ├── Inventory/
│   │   │   ├── Social/
│   │   │   ├── Event/
│   │   │   └── Monetization/
│   │   │
│   │   ├── Infrastructure/          # adaptadores técnicos (DataStore, MemoryStore, Messaging, Teleport, Logging, etc.)
│   │   └── Jobs/
│   │
│   ├── ServerStorage/
│   │   ├── Assets/
│   │   ├── Templates/
│   │   └── ServerOnlyData/
│   │
│   └── StarterPlayer/
│       └── StarterPlayerScripts/
│           ├── Bootstrap/
│           ├── Controllers/
│           ├── UI/
│           └── Presentation/
│
├── assets/
├── tests/
├── tools/
└── README.md
```

A estrutura deverá crescer conforme as fases do roadmap.

Não criar todos os diretórios e módulos antecipadamente se ainda não existir uma implementação correspondente.

## **4.1. Transição da estrutura provisória da Fase 0 (Bootstrap) para a arquitetura da Fase 1+**

A árvore atualmente presente em `src/` e mapeada em `default.project.json` na **Fase 0** constitui exclusivamente **infraestrutura provisória de bootstrap e validação do Rojo**, não representando a arquitetura final. A migração física ocorrerá somente a partir da **Fase 1**, conforme cada sistema for implementado:

| Diretório atual (Fase 0) | Ação planejada | Destino / Observação na Fase 1+ |
| --- | --- | --- |
| `src/ReplicatedStorage/Shared/` | **Mantido** | Receberá `Types/`, `Contracts/`, `Constants/`, `Config/`, `Utilities/` sob demanda. |
| `src/ReplicatedStorage/Packages/` | **Mantido** | Mantido até eventual remapeamento para `Packages/` do Wally ao adicionar o primeiro pacote compartilhado. |
| `src/ReplicatedStorage/Config/` | **Movido** *(e pasta original removida após migração)* | Mover `ProjectInfo.luau` para `src/ReplicatedStorage/Shared/Config/` na Fase 1, atualizando `default.project.json` e `tests/unit/environment_smoke.luau`. |
| `src/ServerScriptService/Core/` | **Mantido** | Receberá o núcleo da Fase 1 (`ARC-002`, `ARC-004`, `ARC-006`). |
| `src/ServerScriptService/Persistence/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 2** | Destino definitivo: `src/ServerScriptService/Services/Persistence/`. |
| `src/ServerScriptService/Character/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 3** | Destino definitivo: `src/ServerScriptService/Services/Character/`. |
| `src/ServerScriptService/Personality/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 4** | Destino definitivo: `src/ServerScriptService/Services/Personality/`. |
| `src/ServerScriptService/NPC/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 5** | Destino definitivo: `src/ServerScriptService/Services/NPC/`. |
| `src/ServerScriptService/World/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 6** | Destino definitivo: `src/ServerScriptService/Services/World/`. |
| `src/ServerScriptService/Quest/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 7** | Destino definitivo: `src/ServerScriptService/Services/Quest/`. |
| `src/ServerScriptService/Combat/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 8** | Destino definitivo: `src/ServerScriptService/Services/Combat/`. |
| `src/ServerScriptService/Dungeon/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 9** | Destino definitivo: `src/ServerScriptService/Services/Dungeon/`. |
| `src/ServerScriptService/Social/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 10** | Destino definitivo: `src/ServerScriptService/Services/Social/`. |
| `src/ServerScriptService/Economy/` | **Removido (vazio na Fase 0) → Criado sob `Services/` na Fase 11** | Destino definitivo: `src/ServerScriptService/Services/Economy/`. |
| `src/ServerStorage/` | **Mantido** | Receberá `Assets/`, `Templates/`, `ServerOnlyData/` sob demanda. |
| `src/StarterPlayer/StarterPlayerScripts/` | **Mantido** | Receberá `Bootstrap/`, `Controllers/`, `UI/`, `Presentation/` a partir da Fase 1. |
| *(Renomeações)* | **Nenhuma** | Nenhuma pasta da Fase 0 exige renomeação de nome-base; apenas realocação hierárquica sob `Shared/` e `Services/`. |

Diretórios novos previstos no TDD (`Remotes/`, `Bootstrap/`, `Services/`, `Infrastructure/`, `Jobs/`, `Companion/`, `Progression/`, `Inventory/`, `Event/`, `Monetization/`) **não devem ser criados na Fase 0** e serão criados somente na respectiva fase do Roadmap.

---

# **5\. PADRÃO DE IMPLEMENTAÇÃO DOS MÓDULOS**

Cada sistema deverá apresentar uma interface pública clara.

Estrutura recomendada:

```
Character/
├── CharacterService.luau
├── CharacterRepository.luau
├── CharacterValidator.luau
├── CharacterFactory.luau
├── CharacterTypes.luau
└── Tests/
```

Responsabilidades:

* Service: coordena operações e regras de negócio.  
* Repository: acessa os dados.  
* Validator: verifica entradas e invariantes.  
* Factory: cria estruturas válidas.  
* Types: define contratos e tipos.  
* Tests: verifica comportamento.

Nem todo módulo precisará de todos esses arquivos. A divisão deverá refletir a complexidade real do sistema.

## **5.1. Tipagem**

Utilizar Luau com `--!strict` sempre que viável.

Tipos públicos deverão ser explícitos.

Evitar:

* `any` sem justificativa.  
* Conversões de tipo desnecessárias.  
* Dependência excessiva de tabelas sem contrato.  
* Variáveis globais.  
* Estado compartilhado sem controle.

## **5.2. Injeção de dependências**

Os serviços deverão receber suas dependências de forma explícita sempre que isso melhorar a testabilidade e reduzir acoplamento.

Evitar que cada módulo exija outros módulos diretamente de maneira circular.

## **5.3. Ciclo de vida**

Serviços complexos poderão utilizar métodos padronizados:

* `Init()`  
* `Start()`  
* `Stop()`

O Bootstrap será responsável por inicializar os serviços na ordem correta.

A inicialização deverá respeitar as dependências entre sistemas.

---

# **6\. CONTRATOS ENTRE SISTEMAS**

Os sistemas deverão se comunicar por interfaces documentadas.

Exemplos de contratos:

## **6.1. Character Service**

Responsabilidades:

* Criar personagem.  
* Validar identidade.  
* Consultar atributos.  
* Atualizar progressão.  
* Gerenciar slots.  
* Consultar compatibilidade de habilidades.

Não será responsável por salvar diretamente os dados em DataStore.

## **6.2. Personality Service**

Responsabilidades:

* Consultar temperamento original.  
* Atualizar traços desenvolvidos.  
* Avaliar tendências comportamentais.  
* Calcular modificadores contextuais.  
* Registrar experiências relevantes.

Não poderá executar ações gerais do personagem sem autorização do sistema responsável.

## **6.3. NPC Service**

Responsabilidades:

* Criar e gerenciar NPCs.  
* Controlar estados comportamentais.  
* Coordenar objetivos e rotinas.  
* Atualizar relações.  
* Consultar memórias relevantes.  
* Gerenciar prioridades de simulação.

## **6.4. World Service**

Responsabilidades:

* Consultar regiões.  
* Gerenciar estados regionais.  
* Aplicar consequências.  
* Coordenar eventos mundiais.  
* Coordenar **Organizações e Facções do Mundo** (submódulo `World/Organizations/`, Fase 6): territórios, hierarquia, recursos, diplomacia, influência, conflitos e histórico organizacional, expondo contratos de leitura/reputação para `NPC Service`, `Quest Service` e `Economy Service`.  
* Coordenar o **Ciclo Ambiental** (submódulo `World/EnvironmentCycle/`, Fase 6 — `WOR-010`): dia/noite, clima e estações sobre o `Time Provider` da infraestrutura, publicando eventos padronizados para NPCs, criaturas, economia e apresentação do cliente.  
* Expor informações necessárias aos demais sistemas.

> **Justificativa arquitetural (`DIV-004` + `ADR 0005`):** manter facções globais permanentes e ciclo ambiental como submódulos coesos dentro do `World Service` evita fragmentação prematura em múltiplos serviços top-level e previne dependências circulares com o estado regional. Organizações criadas por jogadores (afiliadas e independentes — `DEC-004` / `MUL-006`) permanecem sob coordenação do `Social Service` (Fase 10), integrando-se por contrato ao `World Service`, `Economy Service` e `Persistence Service` *(mantendo abertas as 10 pendências operacionais do `ADR 0005` §5.4 e `DEC-011`)*.

## **6.5. Economy Service**

Responsabilidades:

* Processar transações.  
* Atualizar saldos.  
* Gerenciar mercados.  
* Calcular preços.  
* Registrar histórico econômico.  
* Controlar emissão e destruição monetária.  

Não permitirá alteração direta de saldo por outros sistemas.

## **6.6. Persistence Service (`ServerScriptService/Services/Persistence/`)**

Responsabilidades:

* Carregar perfis de conta e isolar o carregamento do slot ativo.  
* Salvar perfis com controle de integridade e isolamento entre slots.  
* Controlar sessões e `session locking`.  
* Versionar estruturas (`SchemaVersion`).  
* Executar migrações explícitas.  
* Coordenar gravações periódicas e por eventos críticos.  
* Recuperar falhas utilizando exclusivamente os adaptadores de `Infrastructure/` (`DataStoreAdapter`, `MemoryStoreAdapter`, `ProfileRepository`, `TransactionRepository`).  

Nenhum outro serviço de gameplay deverá criar sua própria lógica independente de DataStore nem chamar adaptadores de armazenamento diretamente fora dos contratos do `Persistence Service`.

---

# **7\. SISTEMA DE PERSONAGENS**

## **7.1. Identidade**

Cada personagem deverá possuir uma identidade permanente dentro de seu slot.

Estrutura conceitual:

```
type CharacterIdentity = {
    CharacterId: string,
    SlotId: string,
    TemplateId: string,
    RaceId: string,
    OriginId: string,
    CreatedAt: number,
    IdentityVersion: number,
}
```

A identidade não poderá ser substituída por um reroll comum.

## **7.2. Atributos**

Separar atributos em categorias:

* Físicos.  
* Mentais.  
* Mágicos.

Os atributos deverão possuir definições centralizadas e regras de validação.

Não implementar valores arbitrários espalhados pelos sistemas.

## **7.3. Catálogo de personagens**

Os personagens iniciais deverão ser gerados a partir de um catálogo controlado.

O servidor deverá:

1. Consultar o catálogo válido.  
2. Aplicar as probabilidades aprovadas.  
3. Executar o sorteio.  
4. Validar o resultado.  
5. Associar o personagem ao slot.  
6. Persistir a identidade.

As probabilidades e regras de distribuição deverão ser transparentes.

A raridade não deverá representar um teto de potencial inferior.

## **7.4. Habilidades**

Cada habilidade deverá definir:

* Identificador.  
* Categoria.  
* Requisitos.  
* Compatibilidades.  
* Custo.  
* Tempo de recarga.  
* Efeito.  
* Restrições.  
* Parâmetros de balanceamento.

A compatibilidade deverá ser consultada pelo Character Service e validada pelo servidor.

---

# **8\. MOTOR DE PERSONALIDADE**

O sistema deverá separar três conceitos:

1. Temperamento original.  
2. Personalidade desenvolvida.  
3. Comportamento contextual.

## **8.1. Temperamento original**

Características iniciais relativamente estáveis do personagem.

Exemplos:

* Impulsividade.  
* Cautela.  
* Curiosidade.  
* Disciplina.  
* Empatia.  
* Ambição.

## **8.2. Personalidade desenvolvida**

Características influenciadas por experiências, decisões e acontecimentos.

A atualização deverá ocorrer a partir de eventos relevantes, e não de cada interação trivial.

## **8.3. Comportamento contextual**

Representa como a personalidade influencia uma situação específica.

Exemplo:

Um personagem impulsivo poderá ter uma tendência maior a reagir agressivamente diante de uma provocação.

Isso não significa que o sistema poderá retirar o controle geral do jogador.

## **8.4. Arquitetura**

O Personality Service receberá eventos relevantes e atualizará os traços.

Outros sistemas consultarão modificadores contextuais.

O motor não deverá depender de chamadas de IA generativa em tempo real.

O comportamento deverá ser determinístico, testável e baseado em regras e dados.

---

# **9\. MOTOR DE NPCs E COMPANHEIROS**

## **9.1. Arquitetura comportamental**

NPCs deverão utilizar uma combinação de:

* Máquina de estados.  
* Objetivos.  
* Prioridades.  
* Rotinas.  
* Percepção.  
* Memória.  
* Relações.  
* Eventos.

Uma implementação futura poderá utilizar Utility AI para selecionar ações conforme prioridades e condições.

A escolha de tecnologia deverá ser validada com protótipos antes de se tornar obrigatória.

## **9.2. Hierarquia de NPCs**

A arquitetura deverá reconhecer:

* Ambiente: existência temporária.  
* Funcional: serviços e atividades.  
* Social: interações e relações.  
* Central: histórico e memória persistentes.  
* Global: participação em acontecimentos compartilhados.

A categoria determinará o orçamento de processamento e a necessidade de persistência.

## **9.3. Memória**

A memória deverá ser estruturada em:

* Eventos importantes.  
* Relações.  
* Conhecimentos.  
* Objetivos.  
* Percepções.  
* Reputação.

Eventos antigos poderão ser compactados em resumos estruturados.

Não armazenar conversas completas indefinidamente.

## **9.4. Companheiros**

Companheiros serão NPCs com estado próprio.

Deverão possuir:

* Personalidade.  
* Habilidades.  
* Objetivos.  
* Preferências.  
* Relações.  
* Histórico.  
* Reações a acontecimentos.  
* Possibilidade de discordar, afastar-se ou abandonar o jogador.

A autonomia deverá respeitar limites de desempenho e regras de gameplay.

---

# **10\. SIMULAÇÃO DO MUNDO (`DEC-001` APROVADA VIA ADR 0002)**

## **10.1. Requisitos obrigatórios aprovados (`DEC-001` — [`ADR 0002`](./decisions/0002-dec-001-evolucao-do-mundo-sem-jogadores.md))**

A decisão de produto **`DEC-001` está formalmente aprovada pelo usuário**:

* **Evolução contínua independente de presença:** o mundo **deve** continuar evoluindo mesmo quando não houver jogadores em uma região ou conectados na experiência.  
* **Domínios que não congelam:** economia (estoques, preços, rotas comerciais), acontecimentos regionais, objetivos de organizações/facções e evolução macro dos NPCs relevantes.  
* **Restrições arquiteturais obrigatórias:**
  * Não manter servidores ativos exclusivamente para simular regiões vazias.  
  * Não depender de execução contínua de scripts quando não existem servidores ativos.  
  * Não simular individualmente todas as ações de todos os NPCs durante longos períodos offline.  
  * Não permitir que falhas técnicas no processamento offline gerem consequências irreversíveis ou inconsistentes.  
  * Não alterar decisões de produto já aprovadas (`DEC-001` a `DEC-020`) nem fixar parâmetros operacionais ou técnicos ainda pendentes.

## **10.2. Diretriz arquitetural recomendada: simulação híbrida em três níveis *(Detalhes técnicos sujeitos ao protótipo [`PROTO-001`](./prototypes/PROTO-001-hybrid-world-simulation.md))***

> **Separação de governança:** os requisitos da Seção 10.1 são obrigatórios (`ADR 0002`). Já os mecanismos específicos abaixo (intervalos de época, TTLs, limites de passos, fórmula de amortecimento e orçamentos de cotas) são **diretriz técnica recomendada** e permanecem sujeitos à validação empírica em `PROTO-001` antes da implementação definitiva na Fase 6.

**1. Simulação ativa:** regiões com jogadores presentes no servidor. Comportamento detalhado de NPCs ativos (com prioridade/LOD), interações e eventos locais dentro do orçamento de desempenho.

**2. Simulação reduzida:** regiões sem jogadores, mas com servidores da experiência ativos e atividade regional relevante. Atualização simplificada e agregada de estoques, preços, rotas comerciais, metas macro de organizações, eventos agendados e estado macro de NPCs relevantes em intervalos discretos, executada apenas pelo servidor detentor do lease regional.

**3. Simulação histórica:** regiões após períodos prolongados de ausência (inclusive 0 servidores ativos). Cálculo determinístico *catch-up* sob demanda entre `LastSimulatedAt` e o relógio do servidor (`workspace:GetServerTimeNow()`), usando passos fixos limitados, amortecimento temporal e compactação em resumo histórico estruturado.

### **Mecanismos técnicos propostos (compatibilidade Roblox — detalhados no ADR 0002 Rev. 1.1)**

* **Checkpoint durável regional (`DataStoreService`):** chaves particionadas por região (`region:<regionId>:state`, alvo `< 256 KB` frente ao limite de `4 MB`), contendo `SchemaVersion`, `StateVersion` (inteiro monotônico), `LastAppliedEpochIndex` (índice monotônico de época), `LastSimulatedAt`, `EventWatermark` (rejeição estrutural de eventos antigos em $O(1)$, sem depender de janela circular isolada), `PendingScheduledEvents`, `HistoricalSummaryRing` e `InvariantChecksum`.  
* **Concorrência, idempotência e recuperação (`MemoryStoreService` + `DataStoreService` + `MessagingService`):** lease curto em `MemoryStoreService` apenas como *advisory lock* (cota oficial `1000 + 120 × usuários` RU/min, memória `64 KB + 1,2 KB × usuários`, TTL máx. 45 dias — usado com TTL curto de 30–60s; **nunca** como barreira única de integridade); commit atômico otimista via `DataStoreService:UpdateAsync` validando `StateVersion`/`LastAppliedEpochIndex`; reconciliação por releitura durável diante de gravação com resultado desconhecido (*indeterminate write*); notificação *best-effort* compacta (`< 256 bytes`, abaixo de `1 KB`) em `MessagingService` com reconciliação periódica de versão.  
* **Limites da simulação histórica e determinismo:** horizonte máximo por ativação, teto de passos detalhados (`MaxDetailedStepsPerActivation`) com transição para agregação/amortecimento analítico em saltos longos (sem simular cada evento intermediário), orçamento de CPU (`MaxExecutionBudgetMs`), ordenação determinística de chaves e semente baseada apenas em `(RegionId, EpochIndex, EventId)`, relógio exclusivo do servidor (`workspace:GetServerTimeNow()`), rejeição de recuos temporais e descarte atômico em caso de violação de invariantes.  
* **Custos e monitoramento operacional:** arquitetura planejada para operar inicialmente dentro das cotas padrão dos serviços Roblox, sem infraestrutura externa dedicada (custos adicionais podem ocorrer caso sejam utilizados serviços estendidos ou ultrapassadas as cotas padrão), equipada com telemetria de consumo e alertas operacionais amarelo (`>= 50%`) e vermelho (`>= 75%`) com degradação graciosa.  
* **Evolução offline de NPCs por hierarquia:** NPCs de Ambiente não evoluem offline; Funcionais refletem o estado regional/horário ao reativar; apenas Sociais, Centrais e Globais avançam metas macro e memórias relevantes sem simulação individual frame-a-frame.

## **10.3. Eventos**

Acontecimentos importantes deverão ser representados como eventos estruturados.

Exemplos:

* Caravana desaparecida.  
* Mina interrompida.  
* Guerra iniciada.  
* Região bloqueada.  
* Descoberta de recurso.  
* Crise alimentar.

Os eventos poderão afetar economia, NPCs, missões e reputação.

## **10.4. Consequências**

Classificar consequências em:

* Individual.  
* Party.  
* Regional.  
* Global.

Toda consequência deverá declarar seu escopo.

A arquitetura deverá impedir que acontecimentos privados sejam propagados globalmente sem uma regra explícita.

## **10.5. Colapso e recuperação regional — Modelo misto (`DEC-002` APROVADA VIA [`ADR 0003`](./decisions/0003-dec-002-modelo-misto-colapso-e-recuperacao-regional.md))**

### **Requisitos de produto aprovados (`DEC-002`)**

* **Modelo misto:** o mundo suporta simultaneamente **regiões recuperáveis** (capazes de atravessar crises econômicas, políticas, sociais e militares e posteriormente se reconstruir sem apagar a memória histórica) e **regiões/cidades centrais permanentemente colapsáveis** (capazes de sofrer destruição ou transformação histórica irreversível por acontecimentos narrativos importantes ou eventos globais).  
* **Impacto narrativo real:** destruições permanentes modificam geografia, fronteiras, rotas comerciais, poder, organizações e relações de NPCs — não sendo apenas alterações cosméticas de mapa — e **não** são revertidas automaticamente por mecanismos comuns de recuperação.  
* **Continuidade da experiência:** toda transformação preserva a continuidade das jornadas individuais, histórico, possibilidades de refúgio/deslocamento/novas oportunidades narrativas, tratamento coerente de NPCs sobreviventes/desaparecidos/mortos e preservação de itens, conquistas e progressos pessoais (salvo regra específica futura ainda não aprovada).  
* **Coexistência obrigatória com `DEC-001` (`ADR 0002`):** destruições permanentes decorrem exclusivamente de acontecimentos narrativos/históricos válidos em localidades planejadas como elegíveis; falhas técnicas, saltos de relógio ou bugs no processamento offline **continuam estritamente proibidos** de disparar colapsos irreversíveis.

### **Implicações arquiteturais e hipóteses ainda NÃO convertidas em contrato técnico definitivo**

> **Separação de governança:** os pontos abaixo são implicações de arquitetura e hipóteses técnicas derivadas de `DEC-002` que exigirão design detalhado e prototipagem antes da implementação nas Fases 2, 5, 6, 7, 10, 11 e 12 — nenhum parâmetro numérico, probabilidade, frequência de evento ou regra de morte/recuperação foi definido aqui.

* Classificação explícita do perfil de durabilidade por região/localidade nos metadados de mundo (`World Service`).  
* Suporte conceitual a estados/variantes geográficas de localidades elegíveis (compatibilidade com `StreamingEnabled`, planejamento de mapas na Fase 12 e pontos seguros de spawn/teleporte para jogadores reconectados).  
* Registro durável imutável de marcos históricos transformadores no estado compartilhado (`Persistence Service`), separado de estados transitórios de crise.  
* Resiliência de NPCs (`NPC Service`), missões ativas (`Quest Service`), rotas comerciais (`Economy Service`) e sincronização multi-servidor (`Event Service`) diante da perda permanente de uma cidade central.

## **10.6. Organizações, Facções e Ciclo Ambiental (`DIV-004`)**

* **Organizações e Facções do Mundo (`World/Organizations/` — `DEC-004` aprovada via [`ADR 0005`](./decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)):** facções globais permanentes com liderança máxima mantida por NPCs, hierarquia, território, recursos, diplomacia, reputação, histórico e evolução autônoma offline (`DEC-001`), sujeitas a decadência, cisões, golpes e desaparecimento em grandes eventos históricos (`DEC-002`). Organizações criadas por jogadores (afiliadas ou independentes) são coordenadas pelo `Social Service` via contratos (ver §14.5); parâmetros operacionais detalhados permanecem pendentes no `ADR 0005` §5.4 e em `DEC-011`.  
* **Ciclo Ambiental (`World/EnvironmentCycle/` — `WOR-010`):** controla dia/noite, clima e estações de forma determinística a partir do `Time Provider` da infraestrutura, emitindo eventos tipados (`EnvironmentPhaseChanged`, `WeatherChanged`, `SeasonChanged`) consumidos por `NPC Service`, criaturas, `Economy Service` e camada de apresentação. A parametrização fina de duração/frequência permanece vinculada às pendências do GDD §21 e `DEC-015`.

---

# **11\. SISTEMA DE MISSÕES E NARRATIVA**

Missões deverão utilizar definições orientadas a dados.

Cada missão deverá possuir:

* ID.  
* Versão.  
* Requisitos.  
* Objetivos.  
* Etapas.  
* Alternativas.  
* Condições de conclusão.  
* Consequências.  
* Recompensas.  
* Estado de persistência.

O Quest Service deverá consultar os sistemas responsáveis pelos requisitos e aplicar as consequências por meio de contratos.

Missões não deverão depender de scripts monolíticos.

## **11.1. Histórico narrativo**

O sistema deverá registrar acontecimentos relevantes da jornada.

Esses registros poderão alimentar:

* Diálogos.  
* Reputação.  
* Histórias contadas por NPCs.  
* Missões futuras.  
* Reações de facções.  
* Avaliação final dos deuses.

## **11.2. Avaliação final**

A avaliação divina deverá consumir um histórico estruturado da jornada.

Não será uma simples soma de nível, força ou riqueza.

O resultado deverá considerar decisões, relações, acontecimentos, desafios e impacto no mundo, de acordo com regras narrativas aprovadas.

A cutscene individual será construída a partir desses dados.

---

# **12\. COMBATE E PROGRESSÃO**

## **12.1. Combate autoritativo**

O cliente poderá antecipar animações e efeitos para reduzir a sensação de atraso.

Entretanto, o servidor será responsável por validar:

* Alcance.  
* Tempo de execução.  
* Cooldowns.  
* Custos.  
* Alvos.  
* Dano.  
* Defesa.  
* Esquiva.  
* Resultado final.

## **12.2. Pipeline de combate**

Fluxo conceitual:

1. Cliente solicita ação.  
2. Servidor valida a solicitação.  
3. Combat Service verifica o estado do personagem.  
4. A ação é processada.  
5. O resultado é calculado.  
6. O estado autoritativo é atualizado.  
7. Os clientes recebem a replicação necessária.

## **12.3. Progressão híbrida *(Decisão de produto aprovada: `DEC-006` / [`ADR 0007`](./decisions/0007-dec-006-sistema-de-progressao-dos-personagens.md))***

> **Classificação de governança (`ADR 0007`):** A decisão de produto `DEC-006` foi **aprovada** pelo usuário em 2026-12-10, estabelecendo a progressão híbrida multidimensional, seus sete eixos e suas oito diretrizes fundamentais (`GDD §4.3.1`). Os **11 parâmetros operacionais** (fórmulas de XP, quantidade/definição definitiva de atributos, escalas, pontos por nível, árvores definitivas, estágios de domínio, custos de redistribuição, probabilidades extraordinárias, fórmulas de recompensa multiplayer, frequência/intensidade de perdas e fórmulas de evolução de companheiros) permanecem **pendentes** e não devem ser fixados prematuramente em código ou estruturas de dados definitivas.

### **Requisitos arquiteturais obrigatórios (`DEC-006`)**

* **Arquitetura modular de progressão (`Progression Service` como conceito lógico / proposta arquitetural provisória):** a progressão deve ser arquitetada de forma modular para combinar nível geral, evolução natural + distribuição de pontos em atributos (com árvores de especialização), aquisição e estágios de domínio/transformação de habilidades, experiências significativas, desenvolvimento passivo consolidável pelo jogador e reconhecimento/títulos contextuais e regionais — sem limite máximo numérico tradicional, porém respeitando limites práticos e raciais. A `DEC-006` **não** estabelece que toda a progressão deva obrigatoriamente residir em um único serviço nem fixa antecipadamente módulos, interfaces ou responsabilidades técnicas definitivas.
* **Separação explícita de dimensões:** atributos, habilidades/domínio, personalidade, potencial individual e evolução autônoma de NPCs companheiros devem permanecer dimensões distintas, porém interligadas; a distribuição definitiva de responsabilidades técnicas e interfaces entre serviços ou módulos será definida na etapa técnica correspondente, sem acoplamento prematuro.
* **Evolução independente de NPCs companheiros:** o estado de progressão de companheiros NPC opera independentemente do nível ou poder do jogador, permitindo desenvolvimento próprio de atributos, habilidades, objetivos, especializações e decisões autônomas — **subordinado à escolha explícita do jogador (`DEC-013` / [`ADR 0014`](./decisions/0014-dec-013-morte-afastamento-e-autonomia-dos-companheiros.md))** quanto a habilitar ou não essa evolução independente.
* **Separação frente ao envelhecimento (`DEC-010` / [`ADR 0011`](./decisions/0011-dec-010-envelhecimento-e-biologia-das-racas.md)):** a idade biológica não altera diretamente ganho de experiência, aquisição ou domínio de habilidades; eventuais modificadores biológicos etários devem operar em camada separada da progressão permanente *(ambiguidade `1-c` × `3-a` sujeita à validação do usuário)*.
* **Autoridade exclusiva do servidor:** todo cálculo e concessão de evolução, consolidação de desenvolvimento passivo, mudança de especialização, redistribuição controlada, desbloqueio/alteração de potencial ou habilidades raras, perdas excepcionais de progressão e ajuste de recompensas multiplayer por participação/contribuição (`DEC-005`) devem ser validados e persistidos exclusivamente no servidor, isolados por `PlayerProfile.Slots[SlotId]` (`CONT-002`).
* **Preservação das oito diretrizes fundamentais:** a arquitetura e o futuro balanceamento devem garantir que nível geral não equivalha a poder absoluto, que vantagens de jornada não gerem invencibilidade absoluta (permitindo compensação por estratégia, domínio, compatibilidade e circunstâncias) e que perdas permanentes ocorram apenas em situações excepcionais justificadas narrativa e mecanicamente.

## **12.4. PvP e PvE (`DEC-018` APROVADA VIA [`ADR 0019`](./decisions/0019-dec-018-pvp-e-conflitos-entre-jogadores.md))**

O balanceamento deverá permitir regras diferentes para PvP e PvE.

Personagens muito poderosos poderão receber normalização contextual em situações competitivas.

As regras não deverão prejudicar artificialmente a experiência narrativa. Conforme `DEC-018` (`ADR 0019`), o `Combat Service` e o `Social Service` devem suportar autoritativamente:
* Classificação de zonas e contextos (`SafeZone`, `OpenPvP`, `Duel`, `WarZone`) para PvP permitido em grande parte do mundo com zonas seguras claras.
* Duelos consensuais com regras personalizáveis e recompensas opcionais, isolados do sistema de criminalidade.
* Sistema contextual de criminalidade, investigação, punições e consequências políticas para ataques injustificados.
* Guerras organizadas por territórios e recursos com consequências persistentes (`DEC-004` / `DEC-011`), sempre respeitando as políticas contextuais de morte da `DEC-007`. *(Recompensas, percentuais de perda, tempos de punição e fórmulas permanecem pendentes no `ADR 0019` §11.)*

## **12.5. Morte Contextual (`COM-010` — `DIV-004` · `DEC-007` APROVADA VIA [`ADR 0008`](./decisions/0008-dec-007-morte-e-consequencias-dos-personagens.md))**

* **Responsabilidade arquitetural:** a detecção autoritativa de derrota e a classificação do contexto (`OpenWorld`, `Combat`, `Dungeon`, `PvP`, `PvPDuel`, entre outros) pertencem a um submódulo dedicado **`Combat/DeathResolver`** coordenado pelo **`Combat Service`**, distinguindo formalmente **derrota, incapacitação, morte, resgate, recuperação e morte permanente excepcional**.  
* **Desacoplamento por contratos e eventos:** ao confirmar uma derrota no servidor, `DeathResolver` emite o evento estruturado `PlayerDied` (contendo `UserId`, `SlotId`, contexto e causa) e aciona políticas parametrizadas de consequência por meio de contratos dos serviços responsáveis (`Inventory Service` para recursos/equipamentos temporários, `Quest Service` para progresso da atividade e eventuais missões/atividades de recuperação, `Dungeon Service`, `World Service` / reputação), sem que o `Combat Service` manipule diretamente inventário ou persistência.  
* **Justificativa:** evita criar um serviço isolado redundante para um evento intrinsecamente originado no combate/sobrevivência, preservando fronteiras limpas entre domínios e garantindo que falhas técnicas ou desconexões involuntárias nunca acionem morte permanente.  
* **Pendências operacionais preservadas:** probabilidades de morte permanente excepcional, percentuais de perda, durações de recuperação e critérios de morte permanente de companheiros (`DEC-013` / `ADR 0014`) permanecem como pendências operacionais e não devem ser fixados em código sem especificação formal.

---

# **13\. DUNGEONS E DIMENSÕES ESPECIAIS**

O Dungeon Service deverá controlar:

* Criação de instâncias.  
* Entrada e saída.  
* Participantes.  
* Progressão.  
* Objetivos.  
* Recompensas.  
* Condições de encerramento.

## **13.1. Categorias**

A arquitetura deverá permitir:

* Dungeons convencionais.  
* Exploração.  
* Combate.  
* Puzzle.  
* Sobrevivência.  
* Terror.

## **13.2. Dimensões mutáveis**

Dimensões especiais poderão possuir:

* Gravidade variável.  
* Rotas reconfiguráveis.  
* Ambientes sobrepostos.  
* Geometria não euclidiana simulada.  
* Salas que mudam de posição.  
* Regras espaciais próprias.

A implementação deverá priorizar técnicas compatíveis com o motor Roblox.

Não assumir que o motor oferece geometria não euclidiana nativa.

O efeito deverá ser construído por composição de ambientes, transformações, portais, instâncias e regras espaciais controladas.

---

# **14\. MULTIPLAYER E COMUNICAÇÃO**

## **14.1. Modelo de servidor**

O jogo deverá utilizar servidores Roblox autoritativos.

A comunicação entre servidores será necessária para:

* Eventos globais.  
* Atualizações regionais.  
* Economia compartilhada.  
* Reputação global.  
* Coordenação de atividades.

## **14.2. Ferramentas Roblox**

Utilizar conforme a necessidade:

* RemoteEvents e RemoteFunctions.  
* DataStoreService.  
* MemoryStoreService.  
* MessagingService.  
* TeleportService.  
* PolicyService.

Cada serviço deverá possuir um adaptador e regras claras de utilização.

## **14.3. Comunicação cliente-servidor**

Toda solicitação deverá passar por:

1. Validação de origem.  
2. Validação de tipo.  
3. Validação de tamanho.  
4. Verificação de permissão.  
5. Rate limiting.  
6. Verificação do estado do jogo.  
7. Execução autorizada.

Nunca confiar em valores críticos enviados pelo cliente.

## **14.4. Party (`DEC-005` APROVADA VIA [`ADR 0006`](./decisions/0006-dec-005-grupos-e-parties-temporarias.md))**

O sistema de party deverá permanecer independente dos sistemas de combate e de missões, representando **grupos temporários de sessão** distintos de organizações permanentes (`DEC-004`).

### **Requisitos de produto aprovados (`DEC-005`)**

* **Composição e formação:** limite padrão de **6 jogadores** (variável/expansível em atividades especiais); NPCs companheiros não ocupam vagas de jogadores; **não haverá sistema de matchmaking automático no escopo da DEC-005 — a formação de parties ocorrerá manualmente, por convite ou solicitação de entrada**; cada jogador participa de apenas uma party por vez; parties públicas ou privadas com requisitos definidos pelo líder; sem restrições gerais por nível/raça/poder/função fixa.  
* **Liderança, votação e ciclo de sessão:** transferência voluntária, sucessão automática na saída do líder (ou dissolução se não houver sucessor elegível), cargos funcionais auxiliares sem autoridade sobre bens pessoais, votação de expulsão por **maioria simples** (excluindo o integrante alvo), tolerância para desconexões involuntárias (distinta de abandono deliberado) e confirmação individual obrigatória após solicitação do líder para entrada em dungeons.  
* **Recompensas, comunicação e mundo:** regras de distribuição configuráveis pelo líder por atividade, sorteio automático para itens raros, inventário coletivo opcional com permissões, ferramentas táticas (chat, marcadores, sinalizações, painel), funções de combate opcionais com sinergias, e possibilidade de fundação formal (nunca automática) de organização permanente. **A party não possui sistema próprio de histórico de atividades** (histórico operacional da party não previsto; permanecem distintos e preservados o registro de eventos importantes no mundo persistente quando previsto por outras decisões aprovadas e o histórico individual do personagem conforme as regras próprias do sistema de personagem).

### **Implicações técnicas obrigatórias**

* **Autoridade exclusiva do servidor (`Social Service`):** toda operação de criação, entrada, limite de integrantes, liderança, sucessão, remoção, votação, tolerância de reconexão, confirmação de dungeon, distribuição/sorteio de recompensas, inventário coletivo e estado da party é validada e executada exclusivamente no servidor.  
* **Proteção contra manipulação, duplicação e abuso:** validação rigorosa de requisições remotas, permissões e concorrência para impedir duplicação de itens no inventário coletivo/sorteio, bloqueio estrutural contra retirada retroativa de itens individuais já atribuídos e impedimento de uso de remoção ou votação para apropriação de bens pessoais.  
* **Separação entre estado temporário e persistência individual:** o estado da party (membros, chat, marcadores, votos, inventário coletivo temporário) reside em estado de sessão/temporário e **não** se mistura a `PlayerProfile.Slots[SlotId]`; apenas consequências individuais legítimas (recompensas atribuídas, progresso individual, reputação e marcos relevantes) são gravadas via `Persistence Service`.

*(Os 12 parâmetros operacionais ainda não definidos — quórum/desempate de votação, fórmulas de distribuição/sinergia, tolerância de reconexão, distância de separação, critérios de sucessão, permissões específicas de inventário coletivo, limites por atividade especial e regras de fundação de organização — permanecem pendentes no [`ADR 0006` §8](./decisions/0006-dec-005-grupos-e-parties-temporarias.md).)*

## **14.5. Facções globais, organizações de jogadores e autoridade coletiva (`DEC-004` / [`ADR 0005`](./decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) e `DEC-011` / [`ADR 0012`](./decisions/0012-dec-011-regras-operacionais-e-politicas-das-organizacoes.md))**

### **Requisitos de produto aprovados (`DEC-004` e `DEC-011`)**

* **Modelo dual:** convivência entre **facções globais permanentes** (liderança máxima mantida por NPCs para garantir continuidade institucional mesmo sem jogadores online — `DEC-001`) e **organizações criadas por jogadores** (afiliadas a uma facção global ou independentes — totalmente desvinculadas das facções globais conforme `DEC-011`, com ambiguidade sobre interações diplomáticas/comerciais registrada no `ADR 0012` §7).  
* **Fundação, hierarquia e governança (`DEC-011`):** criação exige requisitos combinados de progressão, participantes e custo; estrutura hierárquica ampla abrangendo funções políticas, militares, econômicas e administrativas; sucessão personalizável pelo líder respeitando limites e funções obrigatórias; fusão e dissolução com regras distintas podendo exigir aprovação de oficiais.
* **Participação, autoridade e limites:** jogadores podem filiar-se diretamente a facções globais, integrar organizações afiliadas ou independentes, trocar de filiação (com consequências possíveis proporcionais à posição, histórico e circunstâncias da saída — não punições automáticas, conforme `ADR 0005` §4.3.1 Rev. `1.1`) e conquistar cargos estratégicos; a autonomia administrativa das organizações **nunca** concede controle arbitrário sobre personagens, decisões individuais, inventários ou patrimônio particular dos membros.  
* **Conflitos, patrimônio coletivo e ciclos de vida:** organizações podem declarar guerras, formar alianças e disputar territórios/recursos inclusive dentro da mesma facção global; **patrimônio coletivo** (sedes, instalações, construções coletivas `DEC-014`, territórios) é estritamente separado do **patrimônio particular** (`DEC-003`), de modo que perdas coletivas não removem bens pessoais; perdas isoladas não causam dissolução automática; facções globais podem sofrer decadência, cisões, golpes, rupturas e desaparecimento histórico (`DEC-002`).

### **Implicações arquiteturais e pendências técnicas *(não convertidas em contratos finais)***

> **Separação de governança:** as pendências operacionais listadas nos [`ADR 0005` §5.4](./decisions/0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md) e [`ADR 0012` §11](./decisions/0012-dec-011-regras-operacionais-e-politicas-das-organizacoes.md) (custos, limites, quóruns de oficiais, fórmulas de sucessão, guerra/conquista e alcance exato da desvinculação de independentes) permanecem **abertas**.

* **Fronteira de serviços:** `World/Organizations/` coordena facções globais, lideranças NPC, território e diplomacia macro; `Social Service` coordena fundação atômica, RBAC de cargos nos 4 eixos, fila de sucessão configurável, votações de oficiais para fusão/dissolução e comunicação social (`DEC-019`); `Economy Service` isola tesouraria/patrimônio coletivo do patrimônio pessoal (`DEC-003`); `Persistence Service` mantém chaves compartilhadas organizacionais separadas de `PlayerProfile.Slots[SlotId]`.  
* **Concorrência e propagação:** alterações de tesouraria coletiva, controle territorial, construções coletivas (`DEC-014`), guerras (`DEC-018`) e cisões exigem controle otimista em `DataStoreService`, reconciliação entre servidores (`Event Service`) e auditoria server-side contra abuso administrativo.

---

# **15\. ECONOMIA GLOBAL**

## **15.1. Arquitetura**

A economia será centralizada no Economy Service.

Nenhum outro serviço poderá alterar diretamente saldos ou estoques.

## **15.2. Transações**

Cada transação deverá possuir:

* TransactionId.  
* Origem.  
* Destino.  
* Quantidade.  
* Tipo.  
* Data.  
* Referência.  
* Estado.

As operações deverão ser idempotentes sempre que aplicável.

O sistema deverá evitar duplicação de recompensas e transferências.

## **15.3. Consistência**

Operações envolvendo saldos deverão utilizar mecanismos de atualização atômica e controle de concorrência compatíveis com a infraestrutura Roblox.

Não assumir que DataStore fornece transações ACID entre múltiplas chaves.

Operações complexas deverão utilizar registros de intenção, estados de transação, recuperação e reconciliação.

## **15.4. Mercados**

Os mercados deverão considerar:

* Oferta.  
* Demanda.  
* Estoque.  
* Região.  
* Transporte.  
* Eventos.  
* Custos.  
* Impostos.  
* Restrições.

A economia não deverá depender de preços fixos universais.

## **15.5. Proteção econômica**

Implementar mecanismos para:

* Detectar duplicação.  
* Controlar emissão monetária.  
* Limitar manipulações.  
* Detectar variações anormais.  
* Registrar histórico.  
* Recuperar transações incompletas.

## **15.6. Propriedades, negócios e renda passiva (`DEC-003` APROVADA VIA [`ADR 0004`](./decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md))**

### **Requisitos de produto aprovados (`DEC-003`)**

* Jogadores podem comprar propriedades e administrar negócios acessíveis e relativamente simples (sem microgestão de simulador empresarial complexo) que geram renda passiva inclusive offline.  
* Operação autônoma com manutenção periódica: problemas operacionais podem se acumular e reduzir produtividade, recuperável por missões e atividades variadas e contextualizadas; sem obrigação de login diário nem perda automática e integral do patrimônio por ausências prolongadas.  
* Integração com a economia dinâmica regional, evolução offline (`DEC-001`) e eventos de recuperação ou destruição permanente de cidades (`DEC-002`), preservando a continuidade das jornadas dos jogadores.

### **Implicações arquiteturais e pendências técnicas *(não convertidas em contratos finais)***

> **Separação de governança:** todas as definições numéricas, limites de posse (por personagem/slot vs. conta), preços, fórmulas de lucro, frequência/penalidades de manutenção, venda/transferência, negócios compartilhados, contratação de NPCs, categorias definitivas, regras de falência, compensação após `DEC-002` e monetização associada permanecem **pendentes** (ver [`ADR 0004` §5.4](./decisions/0004-dec-003-propriedades-negocios-e-renda-passiva.md)).

* **Autoridade no servidor:** aquisição, apuração de rendimentos, resgate de saldo e conclusão de manutenção ocorrem exclusivamente via `Economy Service` e `Persistence Service` com transações idempotentes (`TransactionId`) e controles anti-inflação/anti-duplicação.  
* **Apuração *lazy* e limitada para operação offline:** alinhada ao `ADR 0002`, sem loops contínuos para jogadores offline; rendimentos e problemas operacionais são apurados sob demanda a partir de `LastSettledAt` cruzado com o histórico resumido das épocas regionais, sob teto de execução e armazenamento.  
* **Integração por contratos:** `World Service` (estado regional, segurança e `DEC-002`), `Quest Service` (missões de manutenção), `NPC Service` (fornecedores/prestadores) e `Social Service` (sincronização multiplayer / eventual compartilhamento futuro).

---

# **16\. PERSISTÊNCIA E DADOS**

## **16.1. Organização dos dados (`CONT-002` resolvido)**

Separar estritamente os dados **de conta** (compartilhados entre todos os slots de um `UserId`) dos dados **de jornada** (isolados dentro de cada `SlotId`), garantindo a Diretriz Inegociável #3 do GDD (*"Cada slot representa uma jornada independente"*).

Estrutura conceitual corrigida do perfil:

```luau
type AccountSettings = {
	Language: string?,
	Audio: {},
	Accessibility: {},
	Controls: {},
}

type AccountEntitlements = {
	MaxSlots: number,
	PurchasedSlotIds: { string },
	OwnedGamePasses: { number },
	AccountCosmetics: { string },
	PremiumCurrencyBalance: number,
	PurchaseReceiptIds: { string },
}

type AccountData = {
	UserId: number,
	CreatedAt: number,
	LastSeenAt: number,
	Settings: AccountSettings,
	Entitlements: AccountEntitlements,
	AccountAchievements: {}, -- apenas conquistas explicitamente de conta, se aplicavel
}

type SlotJourneyState = {
	SlotId: string,
	SlotVersion: number,
	CreatedAt: number,
	UpdatedAt: number,

	Identity: CharacterIdentity, -- permanente dentro do slot
	Attributes: {},
	Personality: {},
	Skills: {},
	Inventory: {},
	Progression: {},
	Relationships: {},
	Reputation: {},
	Discoveries: {},
	Quests: {},
	JourneyHistory: {},
	SlotAchievements: {},
	EquippedCosmetics: {},
}

type PlayerProfile = {
	SchemaVersion: number,
	UserId: number,
	Account: AccountData,
	ActiveSlotId: string?,
	Slots: { [string]: SlotJourneyState },
}
```

Os campos internos deverão receber contratos detalhados em `docs/DATA_MODEL.md` (Entrega 3 / Fase 2) antes da implementação.

## **16.2. Slots e regras obrigatórias de isolamento**

Cada entrada em `PlayerProfile.Slots[SlotId]` armazena uma jornada completamente independente. A identidade (`Identity`) de um personagem permanece associada de forma imutável ao seu slot.

Regras obrigatórias de isolamento:

1. **Leitura:** qualquer consulta de inventário, atributos, personalidade, habilidades, progressão, relacionamentos, reputação, descobertas, missões, histórico ou conquistas de jornada deverá especificar o `SlotId` ativo validado e ler **exclusivamente** `Profile.Slots[slotId]`. É proibido realizar fallback silencioso para outro slot ou para `Account`.  
2. **Gravação:** mutações de gameplay só podem alterar o estado do `ActiveSlotId` validado para aquele `UserId`. Alterações em `Account` (configurações gerais, direitos de compra, quantidade de slots, cosméticos de conta e saldo premium) só podem ocorrer via contratos específicos (`Persistence Service` / `Monetization Service`), nunca por efeitos colaterais de um slot.  
3. **Carregamento e troca de slot:** a seleção ou troca de slot deverá: (a) verificar titularidade e existência do `SlotId` dentro de `Profile.Slots`; (b) persistir alterações pendentes do slot anterior; (c) descarregar integralmente o estado em memória do slot anterior (inventário, modificadores, referências de combate/missões/companheiros); (d) somente então carregar o novo slot como `ActiveSlotId`.  
4. **Salvamento:** toda operação de gravação deverá validar `SchemaVersion`, correspondência de `UserId`, integridade estrutural de cada slot e imutabilidade de `Slots[slotId].Identity` (rejeitando qualquer sobrescrita indevida de identidade já criada).  
5. **Operações simultâneas e concorrência:** o servidor deverá manter exclusão mútua (lock em memória por `UserId` somado ao `session lock` em DataStore) para impedir seleção simultânea de múltiplos slots, trocas concorrentes durante transações econômicas ou compras, ou gravações paralelas sobre o mesmo perfil. Durante uma transição de slot, solicitações de gameplay e transações econômicas do jogador deverão ser rejeitadas ou enfileiradas até a conclusão atômica da troca.

## **16.3. Versionamento**

Todo perfil deverá possuir `SchemaVersion`.

Mudanças de estrutura deverão possuir migrações explícitas.

Não alterar estruturas antigas sem verificar compatibilidade.

## **16.4. Sessões**

O sistema deverá controlar sessões de perfil e impedir gravações concorrentes indevidas.

Deverá considerar:

* Carregamento.  
* Lock de sessão.  
* Renovação.  
* Salvamento.  
* Encerramento.  
* Falhas.  
* Recuperação.

## **16.5. Estratégia de salvamento**

Utilizar gravações periódicas e salvamento em eventos importantes.

Não salvar a cada frame ou interação trivial.

O encerramento de sessão deverá tentar persistir os dados pendentes, mas a segurança não poderá depender exclusivamente de um evento de saída.

## **16.6. Limites**

Respeitar limites de tamanho, frequência e orçamento das APIs Roblox.

Dados históricos deverão ser compactados ou particionados quando necessário.

Não armazenar todo o histórico narrativo em uma única chave sem avaliar crescimento.

---

# **17\. EVENTOS E PROCESSAMENTO ASSÍNCRONO**

Os sistemas deverão utilizar eventos internos para reduzir dependências diretas.

Exemplos:

* CharacterCreated.  
* QuestCompleted.  
* NPCRelationshipChanged.  
* RegionStateChanged.  
* TradeCompleted.  
* DungeonCompleted.  
* PlayerDied.  
* CompanionDeparted.

Eventos deverão possuir:

* ID.  
* Tipo.  
* Versão.  
* Origem.  
* Timestamp.  
* Escopo.  
* Payload validado.

Eventos críticos não poderão depender de uma simples mensagem temporária sem registro durável.

Para eventos globais, deverá existir estratégia de persistência, repetição segura e deduplicação.

---

# **18\. MONETIZAÇÃO (`DIV-003` complementado)**

O `Monetization Service` será responsável por toda integração com os recursos oficiais de monetização da plataforma Roblox (`MarketplaceService` e `PolicyService`), preservando integralmente o princípio anti-pay-to-win definido no GDD (§14).

## **18.1. Separação de categorias de produtos e moedas**

* **Slots adicionais (`MON-001`):** compra única vinculada aos direitos de conta (`Account.Entitlements`), expandindo `MaxSlots` de forma permanente e auditável, sem conceder vantagem competitiva.  
* **Cosméticos (`MON-002`):** aparências, efeitos visuais, roupas, acessórios e decoração vinculados a `Account.Entitlements.AccountCosmetics` (com equipagem independente por slot), estritamente desacoplados de atributos, dano ou progressão.  
* **Moeda premium (`MON-003`):** mantida em saldo próprio na conta (`Account.Entitlements.PremiumCurrencyBalance`), **rigorosamente separada das moedas regionais** gerenciadas pelo `Economy Service`.  
* **Conversão de Robux / Moeda premium em moeda interna (`MON-004`):** quando ativada conforme regras de `MONETIZATION_DESIGN.md`, deverá ser estritamente unidirecional (sem conversão reversa para Robux ou valor monetário externo), sujeita a taxas transparentes, limites periódicos, controles anti-inflação e validação conjunta entre `Monetization Service` e `Economy Service`.  
* **Mecanismos Roblox utilizados:** Game Passes (direitos permanentes, quando aplicável), Developer Products (moeda premium e itens consumíveis/recorrentes permitidos) e validação server-side em todas as etapas.

## **18.2. Processamento, validação, idempotência e proteção contra duplicidade**

1. **Validação exclusiva no servidor:** o cliente pode apenas solicitar a exibição do prompt oficial do Roblox; toda confirmação e entrega de benefício ocorre no servidor (`MarketplaceService.ProcessReceipt` para Developer Products e verificação server-side de propriedade para Game Passes).  
2. **Idempotência obrigatória:** antes de conceder qualquer produto, o servidor verifica o `PurchaseId` (recibo oficial Roblox) no registro persistido (`Account.Entitlements.PurchaseReceiptIds` / `Transaction Repository`). Se o `PurchaseId` já tiver sido processado, o serviço não concede o benefício novamente e retorna `Enum.ProductPurchaseDecision.PurchaseGranted`.  
3. **Proteção contra duplicidade e falhas parciais:** a concessão do benefício e o registro do `PurchaseId` devem ocorrer dentro da mesma transação de persistência confirmada pelo `Persistence Service`. Somente após confirmação bem-sucedida da gravação o callback retorna `PurchaseGranted`; em caso de erro de armazenamento, retorna `NotProcessedYet` para permitir retentativa segura pela plataforma Roblox sem perda nem duplicação.  
4. **Registro auditável de transações:** toda compra, concessão de slot, entrega de cosmético ou conversão de moeda premium gera um registro estruturado imutável (`TransactionId`, `PurchaseId`, `UserId`, `ProductCategory`, `ProductId`, `Amount`, `Timestamp`, `Status`, `TargetSlotId?`), sem armazenar credenciais ou dados sensíveis.

## **18.3. Políticas Roblox, sorteios e distrito recreativo (`MON-005`, `MON-006`)**

* Consultar `PolicyService:GetPolicyInfoForPlayerAsync` para respeitar restrições regionais e etárias (incluindo restrições aplicáveis a itens aleatórios pagos).  
* A arquitetura não deverá depender de compra aleatória paga sem avaliação formal das políticas vigentes da Roblox.  
* O cassino ou distrito recreativo deverá utilizar exclusivamente mecânicas compatíveis com as regras da plataforma e proteção de menores (minijogos de habilidade, desafios, placares e recompensas cosméticas não transferíveis).  
* Não implementar apostas pagas com Robux, prêmios transferíveis de valor econômico ou sistemas que contornem restrições da plataforma.

---

# **19\. SEGURANÇA**

## **19.1. Regras obrigatórias**

* Cliente nunca é autoridade econômica.  
* Cliente nunca determina dano final.  
* Cliente nunca define recompensas.  
* Cliente nunca escolhe resultados de sorteios.  
* Cliente nunca altera diretamente dados persistentes.  
* Cliente nunca pode forçar conclusão de missão.  
* Cliente nunca pode conceder itens.  
* Cliente nunca pode definir a reputação final.

## **19.2. Proteção de remotes**

Validar parâmetros, frequência e contexto.

Não aceitar tabelas arbitrárias sem validação.

Evitar que chamadas remotas permitam manipulação de estado.

## **19.3. Auditoria**

Registrar operações importantes:

* Compras.  
* Transações.  
* Alterações de inventário.  
* Sorteios.  
* Progressão.  
* Consequências globais.  
* Alterações administrativas.

Os logs não deverão conter credenciais ou dados desnecessários.

## **19.4. Moderação**

Sistemas sociais deverão respeitar as ferramentas de moderação e políticas oficiais da Roblox.

Não criar mecanismos que permitam contornar filtros da plataforma.

---

# **20\. DESEMPENHO E ESCALABILIDADE**

O jogo deverá ser projetado considerando dispositivos móveis e computadores modestos.

## **20.1. NPCs**

Utilizar:

* Atualização por prioridade.  
* Distância de relevância.  
* Simulação simplificada.  
* LOD comportamental.  
* Processamento distribuído entre ciclos.  
* Limites de NPCs ativos.

Não executar lógica complexa de todos os NPCs em todos os frames.

## **20.2. Mundo**

Utilizar Roblox StreamingEnabled quando adequado.

Planejar:

* Streaming de regiões.  
* Pré-carregamento.  
* Instâncias.  
* Transições disfarçadas.  
* Carregamento progressivo.

Não prometer ausência absoluta de carregamento.

## **20.3. Física e combate**

Evitar cálculos redundantes.

Controlar a frequência de atualizações.

Usar a propriedade de rede de forma consciente e validar resultados críticos no servidor.

## **20.4. Monitoramento**

Medir:

* Tempo de execução dos sistemas.  
* Uso de memória.  
* Quantidade de NPCs ativos.  
* Frequência de eventos.  
* Tempo de carregamento.  
* Falhas de persistência.  
* Erros de rede.

Os limites de desempenho deverão ser definidos com benchmarks reais durante as fases de prototipagem.

---

# **21\. TESTES E VALIDAÇÃO**

## **21.1. Testes unitários**

Validar regras isoladas.

Exemplos:

* Cálculo de atributos.  
* Compatibilidade de habilidades.  
* Modificadores de personalidade.  
* Cálculo de preços.  
* Validação de transações.  
* Regras de progressão.

## **21.2. Testes de integração**

Validar comunicação entre serviços.

Exemplos:

* Personagem e personalidade.  
* NPC e memória.  
* Missão e consequências.  
* Combate e progressão.  
* Economia e inventário.  
* Persistência e slots.

## **21.3. Testes de cenário**

Simular sequências completas.

Exemplo:

1. Jogador recebe personagem.  
2. Cria identidade no slot.  
3. Interage com NPC.  
4. Desenvolve uma relação.  
5. Conclui missão por uma solução alternativa.  
6. Altera o estado de uma região.  
7. Sai do servidor.  
8. Retorna e verifica a persistência.

## **21.4. Testes Roblox Studio**

Testes que dependam de física, replicação, animações, DataStore real, Streaming e multiplayer deverão ser executados em ambiente Roblox compatível.

Lune poderá validar lógica independente do runtime Roblox, mas não deverá ser tratado como substituto do motor.

## **21.5. Testes de regressão**

Toda alteração deverá preservar comportamentos previamente aprovados.

Uma funcionalidade concluída não poderá ser considerada estável sem testes de regressão pertinentes.

---

# **22\. PIPELINE DE DESENVOLVIMENTO (FLUXO OFICIAL PADRONIZADO — `DIV-006`)**

O fluxo oficial padronizado (idêntico em `AGENTS.md`, `GEMINI.md`, `DEVELOPMENT_ROADMAP.md` e neste TDD) possui **5 macrofases e 15 passos obrigatórios**:

### **1. Planejamento**
1. Consultar GDD, Roadmap, TDD, ADRs vigentes e `docs/IMPLEMENTATION_STATUS.md`.  
2. Identificar a funcionalidade, seu ID oficial no Roadmap e verificar dependências e decisões pendentes (`DEC-*` e TDD §23).  
3. Inspecionar o código existente e o estado do Git antes de editar qualquer arquivo.  
4. Elaborar plano técnico identificando contratos, riscos e lista explícita de arquivos afetados.

### **2. Implementação**
5. Implementar em escopo estritamente delimitado, sem criar módulos vazios nem alterar sistemas fora da tarefa.

### **3. Validação**
6. Executar formatação (`stylua --check src tools tests`).  
7. Executar análise estática (`selene validate-config` e `selene src tools tests`).  
8. Executar validação estrutural/segurança (`lune run tools/validation/validate_repo.luau`) e testes aplicáveis fora do motor (`lune run ...`).  
9. Executar build real do Rojo (`rojo build default.project.json --output build/rpg-universo.rbxlx`).  
10. Validar no Roblox Studio quando a funcionalidade depender do runtime Roblox (registrando explicitamente caso não tenha sido executado).

### **4. Revisão**
11. Analisar o diff completo (`git status` e `git diff`) verificando escopo, segurança e ausência de segredos ou artefatos descartáveis.  
12. Atualizar documentação impactada (`docs/IMPLEMENTATION_STATUS.md`, `TECHNICAL_DESIGN.md`, `DEPENDENCIES.md`, ADRs em `docs/decisions/`, etc.).  
13. Registrar limitações, riscos e pendências de forma transparente.

### **5. Encerramento**
14. Produzir relatório final de implementação com evidências reais de execução (seguindo os campos obrigatórios do Roadmap §26).  
15. Registrar commit somente quando autorizado pelo fluxo/usuário (nunca executar `git push` nem avançar automaticamente de fase sem autorização explícita).

Não avançar automaticamente para outra fase.

Não marcar como concluído algo que foi apenas parcialmente implementado.

---

# **23\. DECISÕES TÉCNICAS QUE EXIGEM PROTÓTIPO OU APROVAÇÃO FORMAL**

As seguintes decisões técnicas **não** deverão ser consideradas definitivas sem testes/protótipos e registro formal em ADR *(todas as 20 decisões de produto `DEC-001` a `DEC-020` estão formalmente aprovadas via `ADR 0002` a `ADR 0021`, permanecendo abertas suas pendências operacionais e técnicas abaixo)*:

* Framework comportamental dos NPCs (ex.: validação de Utility AI).  
* Parâmetros e validação empírica da simulação híbrida em 3 níveis e da simulação econômica fora de regiões ativas (`DEC-001` / `ADR 0002`; implementação sujeita a [`PROTO-001`](./prototypes/PROTO-001-hybrid-world-simulation.md)).  
* Estratégia técnica de variantes geográficas, redirecionamento de NPCs/missões/rotas e eventos globais transformadores para localidades permanentemente colapsáveis (`DEC-002` / `ADR 0003`).  
* Modelo de apuração *lazy* limitada de renda passiva/problemas operacionais offline, representação espacial multiplayer de propriedades e equilíbrio anti-inflacionário (`DEC-003` / `ADR 0004`; 13 parâmetros operacionais pendentes).  
* Consistência distribuída de patrimônio coletivo, controle territorial, sedes defensivas, votações de oficiais, fusão/dissolução e resolução multi-servidor de guerras/cisões (`DEC-004` / `ADR 0005` e `DEC-011` / `ADR 0012`).  
* Consistência concorrente de inventário coletivo, sorteio de saque, tolerância de reconexão e limites por atividade especial de parties temporárias (`DEC-005` / `ADR 0006`; 12 parâmetros operacionais pendentes).  
* Parâmetros numéricos, curvas de experiência, escalas de limites práticos/raciais, árvores definitivas de atributos, estágios de domínio, custos de redistribuição e cadência de evolução independente opcional de companheiros (`DEC-006` / `ADR 0007` e `DEC-013` / `ADR 0014`).  
* Contrato de morte contextual, recuperação e auditoria anti-falha para morte permanente excepcional (`DEC-007` / `ADR 0008`).  
* Registro transacional de exclusividade do catálogo por conta em `Account` vs. `Slots` (`DEC-008` / `ADR 0009`).  
* Particionamento de places, streaming espacial do continente principal/regiões menores e desbloqueio condicional/narrativo de dimensões (`DEC-009` / `ADR 0010`).  
* Camada desacoplada de modificadores biológicos etários sincronizada com o relógio mundial (`DEC-010` / `ADR 0011` — sujeita à validação da ambiguidade `1-c` × `3-a`).  
* Grafo contextual de relações sociais/familiares, consentimento explícito jogador × jogador e conformidade integral com políticas Roblox (`DEC-012` / `ADR 0013`).  
* Protótipo de serialização compacta, validação territorial/colisão e streaming de construções físicas detalhadas individuais e coletivas (`DEC-014` / `ADR 0015`).  
* Distribuição, persistência e deduplicação multi-servidor do ciclo ambiental, clima sistêmico, estações e eventos globais (`DEC-015` / `ADR 0016`).  
* Compactação/particionamento do histórico narrativo para avaliação composicional de finais e fronteira transacional controlada de recursos compartilháveis pós-campanha sem violar `CONT-002` (`DEC-016` / `ADR 0017` e `DEC-017` / `ADR 0018`).  
* Validação server-side de zonas PvP/seguras, duelos, criminalidade contextual e guerras territoriais multi-servidor (`DEC-018` / `ADR 0019`).  
* Roteamento cross-server dos 6 canais contextuais dentro das cotas do `MessagingService`, integração oficial de voz/filtragem Roblox e moderação auditável (`DEC-019` / `ADR 0020`).  
* Arquitetura `i18n` baseada em chaves estruturadas desde a Fase 1 (suportando `pt-BR`, `en`, `es` no lançamento, textos composicionais e validação automatizada de chaves ausentes — `DEC-020` / `ADR 0021`).  
* Modelo definitivo de memória de NPCs e compactação histórica.  
* Arquitetura de dimensões com geometria não euclidiana simulada e estratégia de instanciamento de dungeons.  
* Limites de NPCs ativos, orçamentos de desempenho (benchmarks reais) e estratégia de replicação de estados complexos.  
* Avaliação de `ProfileStore` vs. solução dedicada para perfis individuais (Roadmap Fase 2).

Cada decisão relevante deverá ser registrada em ADR em `docs/decisions/`.

---

# **24\. CRITÉRIOS DE ACEITAÇÃO ARQUITETURAL**

A arquitetura será considerada tecnicamente validada quando:

1. Os serviços puderem ser inicializados de forma controlada.  
2. As dependências entre módulos forem explícitas.  
3. O servidor mantiver autoridade sobre operações críticas.  
4. Os contratos forem tipados e documentados.  
5. A persistência possuir versionamento e recuperação.  
6. A comunicação cliente-servidor possuir validação.  
7. Os sistemas puderem ser testados isoladamente.  
8. O build Rojo funcionar.  
9. A CI executar as validações configuradas.  
10. O projeto possuir documentação atualizada.  
11. Os principais fluxos puderem ser demonstrados em um vertical slice.  
12. Não houver dependência de funcionalidades não implementadas apresentada como se estivesse concluída.

---

# **25\. ESTRATÉGIA DE IMPLEMENTAÇÃO POR FASE**

O TDD será aplicado progressivamente ao roadmap.

| Fase | Área técnica | Resultado esperado |
| ----- | ----- | ----- |
| 0 | Infraestrutura | Ambiente reproduzível |
| 1 | Fundação arquitetural | Bootstrap, contratos e serviços |
| 2 | Persistência | Perfis, slots e migrações |
| 3 | Personagens | Identidade, atributos e catálogo |
| 4 | Personalidade | Traços e modificadores |
| 5 | NPCs | Estados, rotinas e memória |
| 6 | Mundo | Regiões e consequências |
| 7 | Missões | Objetivos e narrativa |
| 8 | Combate | Combate e progressão |
| 9 | Dungeons | Instâncias e dimensões |
| 10 | Multiplayer | Party e interação social |
| 11 | Economia | Mercados e transações |
| 12 | Conteúdo | Assets e integração |
| 13 | Monetização | Compras e produtos |
| 14 | Qualidade | Otimização, acessibilidade e segurança |
| 15 | Lançamento | Testes e beta |
| 16 | Operação | Eventos e expansão |

A ordem poderá ser ajustada somente mediante justificativa e registro.

## **25.1. Correspondência com as macroetapas do GDD (§18) e marco de Vertical Slice (`DIV-001`)**

A sequência oficial de execução técnica é a tabela de **17 Fases (`0` a `16`)** acima (alinhada ao Roadmap §3). A matriz completa de correspondência com as **8 macroetapas do GDD (§18)** e a lista explícita de dependências obrigatórias do **Vertical Slice** (incluindo subconjuntos mínimos das Fases 9, 10, 12 e 14) encontram-se padronizadas em `docs/DEVELOPMENT_ROADMAP.md` (§3.1 e §23). O Vertical Slice **não** poderá ser declarado concluído antes da conclusão e validação de todas as suas dependências técnicas e de gameplay.

---

# **26\. REGRAS FINAIS PARA AGENTES DE IA**

Qualquer agente que trabalhe no projeto deverá:

1. Ler este TDD antes de implementar sistemas relevantes.  
2. Consultar o GDD e o roadmap.  
3. Não inventar funcionalidades aprovadas.  
4. Não modificar regras de negócio sem autorização.  
5. Não criar dependências sem avaliar manutenção e compatibilidade.  
6. Não implementar múltiplos sistemas complexos em uma única alteração sem necessidade.  
7. Não ignorar falhas de testes.  
8. Não esconder erros com supressões globais.  
9. Não declarar validações que não executou.  
10. Não substituir sistemas existentes sem analisar impactos.  
11. Atualizar documentação e rastreabilidade.  
12. Registrar decisões arquiteturais.  
13. Apresentar evidências de execução.  
14. Aguardar autorização antes de avançar de fase.

**Princípio central:** construir um jogo grande por meio de sistemas pequenos, independentes, verificáveis e progressivamente integrados.

O TDD é uma referência técnica evolutiva. Ele deverá ser atualizado quando decisões forem aprovadas ou quando protótipos demonstrarem a necessidade de uma mudança arquitetural.