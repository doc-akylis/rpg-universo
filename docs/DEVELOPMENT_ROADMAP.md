# **ROADMAP MESTRE DE DESENVOLVIMENTO**

## **RPG Multiplayer de Mundo Vivo — Roblox**

**Versão:** 1.0  
**Documento relacionado:** GDD 2.0  
**Status inicial:** Planejamento aprovado / Desenvolvimento não iniciado  
**IDE:** Antigravity  
**Ambiente:** VS Code  
**Linguagem:** Luau  
**Motor:** Roblox  
**Versionamento:** Git \+ GitHub

---

# **1\. OBJETIVO DO ROADMAP**

Este documento estabelece o planejamento oficial de desenvolvimento do RPG.

Seu objetivo é garantir que todas as funcionalidades definidas no GDD sejam implementadas de maneira organizada, verificável e progressiva.

O projeto possui escopo ambicioso. Portanto, não deverá ser desenvolvido como uma sequência de scripts independentes, mas como um conjunto de sistemas interligados.

O roadmap deverá orientar:

* A ordem de implementação.  
* As dependências entre sistemas.  
* A divisão de funcionalidades.  
* A produção de conteúdo.  
* A arquitetura técnica.  
* Os testes.  
* A documentação.  
* A integração.  
* A auditoria.  
* A preparação para lançamento.  
* A expansão futura.

**Regra principal:** nenhuma funcionalidade aprovada no GDD poderá desaparecer silenciosamente durante o desenvolvimento.

Caso uma funcionalidade precise ser modificada, adiada, substituída ou removida, a alteração deverá ser registrada e aprovada.

# **2\. PRINCÍPIOS DE DESENVOLVIMENTO**

## **2.1. Desenvolvimento por etapas**

Cada etapa deverá possuir:

1. Objetivo.  
2. Funcionalidades.  
3. Dependências.  
4. Entregáveis.  
5. Testes.  
6. Critérios de aprovação.  
7. Riscos e pendências.

Não avançar automaticamente apenas porque os arquivos foram criados.

## **2.2. Desenvolvimento vertical**

Sempre que possível, desenvolver funcionalidades completas de ponta a ponta.

Exemplo: um sistema de NPC não estará concluído apenas porque existe uma classe de NPC. Ele precisará demonstrar comportamento, memória, persistência quando necessária, interação com o jogador e testes.

## **2.3. Arquitetura expansível**

O jogo deverá ser preparado para receber novos personagens, regiões, raças, organizações, habilidades, dungeons e eventos sem exigir reescrita constante dos sistemas centrais.

## **2.4. Servidor como autoridade**

Operações críticas deverão ser validadas no servidor.

O cliente não poderá decidir unilateralmente:

* Sorteios.  
* Dano.  
* Recompensas.  
* Compras.  
* Inventário.  
* Moedas.  
* Progressão.  
* Resultados de missões.  
* Consequências compartilhadas.

## **2.5. Testes independentes**

Relatórios gerados pela IA não serão considerados prova suficiente de funcionamento.

Cada sistema deverá apresentar evidências de execução, testes e revisão das alterações.

## **2.6. Rastreabilidade**

Toda funcionalidade terá um identificador único e um status.

Status oficiais:

* NÃO INICIADO.  
* PLANEJADO.  
* EM DESENVOLVIMENTO.  
* IMPLEMENTADO.  
* TESTADO.  
* APROVADO.  
* BLOQUEADO.  
* ADIADO.  
* DESCARTADO COM APROVAÇÃO.

Uma funcionalidade só será considerada aprovada depois de atender aos critérios de aceitação.

---

# **3\. VISÃO GERAL DAS FASES**

| Fase | Nome | Objetivo |
| ----- | ----- | ----- |
| 0 | Infraestrutura | Preparar IDE, ferramentas, Git e CI |
| 1 | Fundação arquitetural | Criar a estrutura central do jogo |
| 2 | Dados e persistência | Contas, slots, salvamento e recuperação |
| 3 | Motor de personagens | Sorteio, atributos, raças e habilidades |
| 4 | Motor de personalidade | Temperamento e evolução comportamental |
| 5 | Motor de NPCs | Comportamento, memória e relações |
| 6 | Mundo e consequências | Regiões, eventos e estado compartilhado |
| 7 | Missões e narrativa | Missões alternativas e histórias emergentes |
| 8 | Combate e progressão | Combate técnico, habilidades e evolução |
| 9 | Dungeons e dimensões | Exploração, puzzles, terror e arquitetura mutável |
| 10 | Multiplayer e social | Party, companheiros e interação compartilhada |
| 11 | Economia global | Mercados, moedas, inflação e comércio |
| 12 | Produção de conteúdo | Continentes, raças, NPCs, criaturas e assets |
| 13 | Monetização | Cosméticos, slots e sistemas recreativos |
| 14 | Experiência e otimização | Interface, acessibilidade, desempenho e segurança |
| 15 | Testes e lançamento | Beta, validação final e publicação |
| 16 | Operação e expansão | Eventos, atualizações e novos conteúdos |

As fases podem possuir atividades paralelas, especialmente produção visual, áudio e documentação. Entretanto, suas dependências técnicas deverão ser respeitadas.

## **3.1. Matriz de correspondência — Macroetapas do GDD (§18) × Fases do Roadmap (`DIV-001`)**

A sequência oficial de execução técnica do projeto é composta pelas **17 Fases (`0` a `16`)** acima. A tabela abaixo estabelece a correspondência formal com as **8 macroetapas conceituais do GDD (§18)** sem suprimir requisitos:

| Macroetapa no GDD (§18) | Fases Correspondentes no Roadmap (§3) | Escopo e Observações de Alinhamento |
| --- | --- | --- |
| **Etapa 0 — Pré-produção** | **Fase 0** (infraestrutura) + documentação de design contínua (§21) | A Fase 0 prepara a engenharia (IDE, Rokit, Rojo, Git, CI); os entregáveis de pré-produção de design do GDD (World Bible, catálogo, modelos) são elaborados progressivamente antes de suas respectivas fases técnicas. |
| **Etapa 1 — Fundação técnica** | **Fases 1, 2, 3** e base da **Fase 4** | Estrutura modular, perfis, slots, persistência, sorteio de personagens, atributos, personalidade inicial e comunicação cliente-servidor autoritativa. |
| **Etapa 2 — Protótipo de comportamento** | **Fases 4, 5, 6 (base)** e **7 (base)** | Personalidade evolutiva, NPCs com memória/relações/reputação, missões alternativas e consequências individuais/compartilhadas. |
| **Etapa 3 — Protótipo de combate** | **Fase 8** | Combate técnico, habilidades, compatibilidade e balanceamento inicial. |
| **Etapa 4 — Primeira região jogável** *(e GDD §19 Primeiro Protótipo Jogável)* | **Marco Vertical Slice (§23)** *(integra Fases 1–8 + base das Fases 9, 10, 12 e 14)* | Integra cidade, área de exploração, 10 NPCs, 1 missão com 3 soluções, combate, persistência, 1 consequência regional compartilhada e 1 dungeon inicial. *Nota:* o "comércio básico" citado em GDD §18 Etapa 4 permanece opcional/adiado até a Fase 11 (não exigido no núcleo do GDD §19 nem no Vertical Slice §23 salvo autorização explícita). |
| **Etapa 5 — Multiplayer e mundo compartilhado** | **Fases 6** (estado global/eventos) e **10** (multiplayer, party, organizações, anti-griefing) | Consolida cooperação, comunicação entre servidores, persistência compartilhada e organizações (`DEC-004`/`ADR 0005` e `DEC-005`/`ADR 0006` aprovadas; sujeito a `DEC-011`, `DEC-018` e pendências operacionais). |
| **Etapa 6 — Economia e monetização** | **Fases 11** (Economia global) e **13** (Monetização) | Mercados regionais, moedas, câmbio, inflação, caravanas, proteção contra duplicação, slots adicionais, cosméticos e moeda premium. |
| **Etapa 7 — Expansão** | **Fase 16** *(após Fases 12, 14 e 15)* | Expansão contínua de continentes, raças, personagens, dimensões, eventos e arcos narrativos após produção de conteúdo (Fase 12), otimização/UX/segurança (Fase 14) e lançamento (Fase 15). |

---

# **4\. FASE 0 — INFRAESTRUTURA DE DESENVOLVIMENTO**

**Objetivo:** preparar o ambiente para que toda a implementação seja realizada pelo Antigravity de maneira organizada e auditável.

## **Funcionalidades e tarefas**

### **INF-001 — Configuração do VS Code**

* Instalar e validar extensões.  
* Configurar Luau Language Server.  
* Configurar GitLens.  
* Configurar GitHub Pull Requests.  
* Configurar Error Lens.  
* Preparar configurações compartilhadas do projeto.

### **INF-002 — Ferramentas Roblox**

* Instalar Rokit.  
* Instalar Rojo.  
* Configurar Wally.  
* Instalar StyLua.  
* Instalar Selene.  
* Instalar Lune.  
* Validar versões e comandos.

### **INF-003 — Estrutura inicial**

* Criar estrutura de diretórios.  
* Criar configuração Rojo.  
* Preparar pastas de código.  
* Preparar pastas de assets.  
* Preparar pastas de testes.  
* Preparar pastas de documentação.

### **INF-004 — Git**

* Inicializar repositório.  
* Configurar `.gitignore`.  
* Criar branches.  
* Configurar histórico de commits.  
* Preparar integração com GitHub.

### **INF-005 — GitHub**

* Criar ou conectar repositório privado.  
* Configurar branches.  
* Configurar Pull Requests.  
* Preparar proteção da branch principal.  
* Preparar GitHub Actions.

### **INF-006 — Pipeline de validação**

* StyLua.  
* Selene.  
* Testes.  
* Build Rojo.  
* Verificação de dependências.  
* Verificação de segredos.

### **INF-007 — Regras para agentes**

* Criar AGENTS.md.  
* Criar GEMINI.md.  
* Definir regras de implementação.  
* Definir processo de auditoria.  
* Definir processo de aprovação.

## **Entregáveis**

* Ambiente funcional.  
* Repositório organizado.  
* Build Rojo validado.  
* Pipeline inicial.  
* Relatório de configuração.

## **Critério de aprovação**

O projeto deverá conseguir executar um build válido, validar arquivos Luau e registrar alterações no Git.

---

# **5\. FASE 1 — FUNDAÇÃO ARQUITETURAL**

**Objetivo:** construir a estrutura central sobre a qual todos os sistemas serão desenvolvidos.

## **Funcionalidades e tarefas**

### **ARC-001 — Estrutura modular**

* Definir módulos.  
* Delimitar responsabilidades.  
* Definir dependências permitidas.  
* Definir interfaces entre módulos.  
* Evitar dependências circulares.

### **ARC-002 — Game Core**

* Inicialização do jogo.  
* Ciclo de vida dos sistemas.  
* Registro de serviços.  
* Configuração central.  
* Tratamento de erros.  
* Inicialização ordenada.

### **ARC-003 — Comunicação cliente-servidor**

* Padronizar RemoteEvents.  
* Padronizar RemoteFunctions quando necessárias.  
* Validar dados recebidos.  
* Controlar frequência de chamadas.  
* Evitar exposição de operações internas.  
* Padronizar respostas e erros.

### **ARC-004 — Sistema de eventos interno**

* Eventos entre módulos.  
* Inscrição e cancelamento.  
* Controle de ciclo de vida.  
* Prevenção de vazamentos.  
* Rastreamento de eventos importantes.

### **ARC-005 — Configuração**

* Configurações de desenvolvimento.  
* Configurações de teste.  
* Configurações de produção.  
* Feature flags.  
* Parâmetros centralizados.

### **ARC-006 — Logging e diagnóstico**

* Logs estruturados.  
* Níveis de severidade.  
* Identificação de erros.  
* Rastreamento de operações.  
* Ferramentas administrativas de desenvolvimento.

### **ARC-007 — Segurança inicial**

* Validação de entrada.  
* Rate limiting.  
* Verificação de permissões.  
* Proteção de operações sensíveis.  
* Separação de código cliente e servidor.

## **Entregáveis**

* Game Core.  
* Estrutura modular.  
* Comunicação padronizada.  
* Sistema de configuração.  
* Logging.  
* Documentação arquitetural.

## **Critério de aprovação**

Um projeto mínimo deverá inicializar, carregar seus módulos, comunicar cliente e servidor e registrar erros sem depender de sistemas de gameplay.

---

# **6\. FASE 2 — DADOS E PERSISTÊNCIA**

**Objetivo:** implementar a base de dados necessária para sustentar as jornadas individuais e o mundo compartilhado.

## **Funcionalidades e tarefas**

### **DAT-001 — Perfil de conta**

* Identidade da conta.  
* Data de criação.  
* Configurações.  
* Cosméticos de conta.  
* Saldo premium.  
* Histórico de slots adquiridos.

### **DAT-002 — Sistema de slots**

* Primeiro slot gratuito.  
* Slots adicionais.  
* Identificação independente.  
* Criação de jornada.  
* Seleção de jornada.  
* Carregamento e descarregamento.  
* Proteção contra seleção simultânea inconsistente.

### **DAT-003 — Perfil de personagem**

* Identidade.  
* Atributos.  
* Raça.  
* Personalidade.  
* Habilidades.  
* Inventário.  
* Progressão.  
* Relações.  
* Histórico.  
* Reputação.

### **DAT-004 — Salvamento**

* Salvamento periódico.  
* Salvamento em eventos importantes.  
* Recuperação de falhas.  
* Controle de concorrência.  
* Session locking.  
* Tratamento de limites de armazenamento.

### **DAT-005 — Integridade**

* Validação de dados.  
* Versionamento de esquema.  
* Migrações.  
* Recuperação de dados.  
* Proteção contra duplicação.  
* Proteção contra corrupção.

### **DAT-006 — Estado compartilhado**

* Dados de regiões.  
* Organizações.  
* Eventos globais.  
* Economia.  
* Estados persistentes do mundo.

### **DAT-007 — Histórico**

* Registro de acontecimentos significativos.  
* Histórico de alterações importantes.  
* Auditoria de operações críticas.

## **Diretrizes técnicas**

Avaliar ProfileStore para perfis individuais.

Não utilizar o sistema de perfil individual como substituto de um serviço de economia global.

Separar dados permanentes, temporários e compartilhados.

## **Entregáveis**

* Conta persistente.  
* Slots independentes.  
* Perfil de personagem.  
* Salvamento confiável.  
* Migração de dados.  
* Recuperação de falhas.

## **Critério de aprovação**

Criar personagens, desconectar, reconectar e verificar que os dados permanecem consistentes. Testar falhas de carregamento e concorrência.

---

# **7\. FASE 3 — MOTOR DE PERSONAGENS**

**Objetivo:** implementar a identidade e as características fundamentais dos personagens.

## **Funcionalidades e tarefas**

### **CHAR-001 — Catálogo de personagens**

* Registro central de personagens.  
* Identificadores únicos.  
* História.  
* Raça.  
* Atributos iniciais.  
* Temperamento.  
* Habilidades.  
* Características especiais.  
* Compatibilidades.

### **CHAR-002 — Categorias de raridade**

* Categorias.  
* Probabilidades.  
* Regras de distribuição.  
* Transparência das probabilidades.  
* Equilíbrio de potencial.

### **CHAR-003 — Sorteio inicial**

* Sorteio autoritativo no servidor.  
* Seleção de personagem do catálogo.  
* Registro do resultado.  
* Proteção contra manipulação.  
* Garantia de identidade permanente no slot.

### **CHAR-004 — Revelação cinematográfica**

* Revelação da personalidade.  
* Revelação dos atributos físicos.  
* Revelação dos atributos mentais.  
* Revelação dos atributos mágicos.  
* Revelação da raça.  
* Revelação da identidade.  
* Apresentação da história e características especiais.

### **CHAR-005 — Atributos**

* Físicos.  
* Mentais.  
* Mágicos.  
* Valores iniciais.  
* Limites.  
* Fórmulas.  
* Modificadores.  
* Compatibilidades.

### **CHAR-006 — Raças**

* Identidade.  
* Biologia.  
* Características.  
* Vantagens.  
* Limitações.  
* Cultura.  
* Compatibilidade com habilidades.

### **CHAR-007 — Habilidades**

* Habilidades exclusivas.  
* Habilidades compartilhadas.  
* Requisitos.  
* Compatibilidade.  
* Consumo de recursos.  
* Escalonamento.  
* Aprendizado.

### **CHAR-008 — Inventário e equipamentos**

* Armas.  
* Armaduras.  
* Acessórios.  
* Itens consumíveis.  
* Equipamentos especiais.  
* Requisitos.  
* Compatibilidade.  
* Durabilidade, se aplicável.

### **CHAR-009 — Identidade visual**

* Aparência inicial.  
* Personalização permitida.  
* Aparências raciais.  
* Equipamentos visuais.  
* Cosméticos.  
* Efeitos de personagem.

## **Critério de aprovação**

Criar uma jornada, sortear um personagem, apresentar a revelação, carregar seus atributos e salvar a identidade sem possibilidade de alteração indevida.

---

# **8\. FASE 4 — MOTOR DE PERSONALIDADE**

**Objetivo:** permitir que a personalidade original do personagem evolua de acordo com a jornada do jogador.

## **Funcionalidades e tarefas**

### **PER-001 — Temperamento original**

* Características iniciais.  
* Tendências.  
* Preferências.  
* Aversões.  
* Reações prováveis.

### **PER-002 — Personalidade desenvolvida**

* Características adquiridas.  
* Influência das experiências.  
* Alterações graduais.  
* Persistência.  
* Histórico de desenvolvimento.

### **PER-003 — Comportamento contextual**

* Reações a situações.  
* Influência em diálogos.  
* Influência em relações.  
* Influência em missões.  
* Influência em combate.  
* Influência em decisões específicas.

### **PER-004 — Autonomia do jogador**

* Não bloquear ações comuns sem justificativa.  
* Não executar decisões importantes pelo jogador.  
* Não transformar personalidade em controle automático.  
* Permitir comportamentos contrários às tendências.

### **PER-005 — Interação com sistemas**

* Personalidade e NPCs.  
* Personalidade e missões.  
* Personalidade e combate.  
* Personalidade e companheiros.  
* Personalidade e narrativa final.

### **PER-006 — Testes de coerência**

* Reações consistentes.  
* Evolução gradual.  
* Ausência de mudanças arbitrárias.  
* Compatibilidade com a identidade original.

## **Critério de aprovação**

Dois personagens com personalidades diferentes deverão reagir de maneira diferente a situações específicas, sem retirar a liberdade de escolha do jogador.

---

# **9\. FASE 5 — MOTOR DE NPCs E SIMULAÇÃO SOCIAL**

**Objetivo:** construir NPCs com comportamento, memória, relações e objetivos próprios.

Esta é uma das etapas mais importantes do projeto.

## **Funcionalidades e tarefas**

### **NPC-001 — Estrutura de NPC**

* Identidade.  
* Tipo.  
* Personalidade.  
* Objetivos.  
* Rotina.  
* Estado.  
* Função.  
* Relações.

### **NPC-002 — Hierarquia de complexidade**

* NPC de ambiente.  
* NPC funcional.  
* NPC social.  
* NPC central.  
* NPC global.

### **NPC-003 — Sistema de comportamento**

* Estados.  
* Prioridades.  
* Objetivos.  
* Rotinas.  
* Necessidades.  
* Reações.  
* Interrupções.  
* Retomada de atividades.

### **NPC-004 — Sistema de memória**

* Eventos significativos.  
* Memórias individuais.  
* Memórias compartilhadas quando apropriado.  
* Compactação de acontecimentos.  
* Relevância.  
* Esquecimento ou redução de importância quando coerente.

### **NPC-005 — Sistema de relações**

* Amizade.  
* Confiança.  
* Rivalidade.  
* Medo.  
* Respeito.  
* Inimizade.  
* Lealdade.  
* Dependência.

### **NPC-006 — Diálogos**

* Diálogos contextuais.  
* Condições.  
* Histórico.  
* Personalidade.  
* Reputação.  
* Memórias.  
* Alternativas de resposta.

### **NPC-007 — Rotinas**

* Trabalho.  
* Descanso.  
* Alimentação, quando relevante.  
* Deslocamento.  
* Atividades sociais.  
* Reação a eventos.

### **NPC-008 — Simulação otimizada**

* Atualização por prioridade.  
* Simulação resumida.  
* Estados persistentes.  
* Redução de cálculos.  
* Controle de NPCs ativos.  
* Simulação fora da presença do jogador.

### **NPC-009 — Reputação**

* Reputação pessoal.  
* Reputação regional.  
* Reputação organizacional.  
* Fama.  
* Infâmia.  
* Rumores.

### **NPC-010 — Companheiros**

* Recrutamento.  
* Preferências.  
* Habilidades.  
* Relações.  
* Evolução própria e independente (`DEC-006` / `ADR 0007`: atributos, habilidades, objetivos, especializações e decisões autônomas, sem nivelamento automático obrigatório ao poder do jogador), **controlada por escolha explícita do jogador (`DEC-013` / `ADR 0014`)**.  
* Morte permanente por escolhas/riscos assumidos, abandono por objetivos/personalidade/conflitos graves/quebra de confiança e tentativa circunstancial de resgate ou reencontro (`DEC-013` / `ADR 0014`).
* Discordância.  
* Afastamento.  
* Abandono.

A morte permanente de companheiros dependerá de decisão específica.

## **Critério de aprovação**

NPCs deverão possuir comportamento observável, registrar acontecimentos significativos e reagir posteriormente a eles. A persistência deverá funcionar após desconexão e reconexão, conforme o nível do NPC.

---

# **10\. FASE 6 — MOTOR DO MUNDO E CONSEQUÊNCIAS**

**Objetivo:** construir o mundo persistente e suas alterações individuais, coletivas e globais.

## **Funcionalidades e tarefas**

### **WOR-001 — Estrutura geográfica**

* Universo.  
* Continentes.  
* Regiões.  
* Localidades.  
* Áreas especiais.  
* Dungeons.  
* Dimensões.

### **WOR-002 — Estado individual**

* Decisões.  
* Descobertas.  
* Missões.  
* Relações.  
* Histórico.  
* Reputação.

### **WOR-003 — Estado de grupo**

* Acontecimentos de party.  
* Decisões coletivas.  
* Objetivos compartilhados.  
* Consequências.

### **WOR-004 — Estado regional**

* Cidades.  
* Recursos.  
* Organizações.  
* Segurança.  
* Economia.  
* Eventos.  
* Alterações físicas e políticas.

### **WOR-005 — Estado global**

* Acontecimentos históricos.  
* Conflitos entre regiões.  
* Eventos de grande escala.  
* Alterações persistentes.

### **WOR-006 — Simulação sem jogadores**

* Eventos periódicos.  
* Evolução resumida.  
* Atualização de estados.  
* Recuperação de regiões.  
* Avanço de acontecimentos.

### **WOR-007 — Consequências**

* Consequências individuais.  
* Consequências compartilhadas.  
* Consequências regionais.  
* Consequências globais.  
* Registro histórico.

### **WOR-008 — Recuperação**

* Reconstrução.  
* Recuperação econômica.  
* Recuperação política.  
* Reposição de recursos.  
* Encerramento de crises.

### **WOR-009 — Transições**

* Passagens naturais.  
* Cavernas.  
* Túneis.  
* Corredores.  
* Transições disfarçadas.  
* Carregamento antecipado.  
* Streaming.

### **WOR-010 — Ciclo ambiental**

* Dia e noite.  
* Clima.  
* Estações.  
* Efeitos ambientais.  
* Influência sobre NPCs.  
* Influência sobre criaturas.  
* Influência sobre atividades econômicas.

## **Critério de aprovação**

Uma ação significativa deverá alterar o estado esperado do mundo e permanecer consistente para outros jogadores e servidores quando classificada como consequência compartilhada.

---

# **11\. FASE 7 — MISSÕES E NARRATIVA EMERGENTE**

**Objetivo:** criar um sistema narrativo capaz de oferecer experiências diferentes a partir das escolhas e dos acontecimentos.

## **Funcionalidades e tarefas**

### **QST-001 — Motor de missões**

* Definição.  
* Objetivos.  
* Condições.  
* Estados.  
* Recompensas.  
* Falhas.  
* Conclusões alternativas.

### **QST-002 — Soluções alternativas**

* Combate.  
* Negociação.  
* Furtividade.  
* Investigação.  
* Persuasão.  
* Uso de recursos.  
* Soluções específicas por personagem.

### **QST-003 — Missões dinâmicas**

* Eventos regionais.  
* Problemas de NPCs.  
* Necessidades de organizações.  
* Crises econômicas.  
* Descobertas.  
* Ameaças.

### **QST-004 — Consequências narrativas**

* Alteração de relações.  
* Alteração de reputação.  
* Mudanças regionais.  
* Mudanças organizacionais.  
* Registro histórico.

### **QST-005 — Narrativa emergente**

* Histórias dos jogadores.  
* Rumores.  
* Lendas.  
* Relatos de NPCs.  
* Versões diferentes de acontecimentos.  
* Reconhecimento regional.

### **QST-006 — Histórico da jornada**

* Eventos importantes.  
* Decisões relevantes.  
* Relações marcantes.  
* Desafios superados.  
* Impacto no mundo.

### **QST-007 — Sistema de encerramento narrativo**

* Coleta de acontecimentos.  
* Seleção de momentos relevantes.  
* Avaliação das entidades.  
* Preferências dos deuses.  
* Cutscene individual.  
* Registro da conclusão.

## **Critério de aprovação**

Uma missão importante deverá permitir diferentes soluções e produzir consequências verificáveis. O histórico deverá ser capaz de recuperar os acontecimentos necessários para uma futura narrativa personalizada.

---

# **12\. FASE 8 — COMBATE E PROGRESSÃO**

**Objetivo:** implementar o sistema técnico de combate e o desenvolvimento dos personagens.

## **Funcionalidades e tarefas**

### **COM-001 — Sistema de combate**

* Estados de combate.  
* Ataques.  
* Defesa.  
* Esquiva.  
* Contra-ataques.  
* Combos.  
* Interrupções.  
* Recuperação.

### **COM-002 — Habilidades**

* Técnicas básicas.  
* Técnicas especiais.  
* Habilidades exclusivas.  
* Habilidades compartilhadas.  
* Requisitos.  
* Compatibilidade.  
* Consumo de recursos.

### **COM-003 — Física e movimentação**

* Movimento.  
* Colisões.  
* Detecção de ataques.  
* Alcance.  
* Posicionamento.  
* Interações ambientais.

### **COM-004 — Atributos no combate**

* Força.  
* Velocidade.  
* Resistência.  
* Coordenação.  
* Inteligência.  
* Estratégia.  
* Afinidade.  
* Controle energético.

### **COM-005 — Equipamentos**

* Armas.  
* Armaduras.  
* Acessórios.  
* Modificadores.  
* Compatibilidade.  
* Efeitos.

### **COM-006 — Chefes e inimigos**

* Estados de combate.  
* Padrões.  
* Fases.  
* Habilidades.  
* Resistências.  
* Vulnerabilidades.  
* Recompensas.

### **COM-007 — Progressão (`DEC-006` / `ADR 0007`)**

* Progressão híbrida multidimensional (nível geral coexistindo com atributos, habilidades/domínio, personalidade e potencial individual; ritmo lento; sem limite numérico tradicional, com limites práticos e raciais).  
* Evolução natural + distribuição de pontos em atributos e árvores de especialização.  
* Aquisição de habilidades por treinamento, uso, mestres, livros, descobertas e acontecimentos; estágios de domínio, transformações significativas, habilidades raras/incompatíveis e perda/bloqueio condicional.  
* Desenvolvimento passivo consolidável pelo jogador; mudança de especialização e redistribuição controlada; títulos contextuais e regionais.  
* Evolução individual preservada em atividades cooperativas com recompensas ajustadas por participação e contribuição (`DEC-005`).  
* Subordinação obrigatória às 8 diretrizes fundamentais da `DEC-006` *(11 parâmetros operacionais — fórmulas, escalas, pontos por nível, árvores definitivas e probabilidades — permanecem pendentes conforme `ADR 0007` §10)*.

### **COM-008 — PvE**

* Balanceamento.  
* Escalonamento.  
* Dificuldade.  
* Variedade de inimigos.

### **COM-009 — PvP**

* Regras próprias.  
* Normalização contextual.  
* Balanceamento.  
* Modos competitivos.  
* Proteção contra exploração.  
* Recompensas adequadas.

### **COM-010 — Morte**

* Derrota.  
* Recuperação.  
* Penalidades contextuais.  
* Perda ou preservação de recursos.  
* Consequências de dungeons.  
* Consequências de PvP.

As regras de morte permanente, perda de equipamentos e penalidades finais deverão ser aprovadas antes da implementação definitiva.

## **Critério de aprovação**

O combate deverá ser responsivo, validado pelo servidor e funcional em diferentes personagens, com diferenças relevantes de estilo e compatibilidade.

---

# **13\. FASE 9 — DUNGEONS E DIMENSÕES**

**Objetivo:** implementar experiências de exploração, combate, terror e arquitetura espacial especial.

## **Funcionalidades e tarefas**

### **DUN-001 — Estrutura de dungeon**

* Entrada.  
* Saída.  
* Estados.  
* Progressão.  
* Recompensas.  
* Reinicialização.  
* Persistência quando necessária.

### **DUN-002 — Dungeons convencionais**

* Inimigos.  
* Chefes.  
* Salas.  
* Recompensas.  
* Exploração.

### **DUN-003 — Dungeons de exploração**

* Segredos.  
* Rotas alternativas.  
* Descobertas.  
* Mecanismos.

### **DUN-004 — Dungeons de combate**

* Ondas.  
* Desafios.  
* Chefes.  
* Combates especiais.

### **DUN-005 — Dungeons de puzzle**

* Lógica.  
* Observação.  
* Mecanismos.  
* Regras ambientais.  
* Soluções alternativas.

### **DUN-006 — Dungeons de sobrevivência**

* Recursos.  
* Resistência.  
* Ameaças.  
* Condições ambientais.

### **DUN-007 — Dungeons de terror**

* Atmosfera.  
* Perseguição.  
* Eventos.  
* Ameaças.  
* Áudio contextual.  
* Suspense.

### **DUN-008 — Dimensões de arquitetura mutável**

* Espaço não euclidiano.  
* Gravidade variável.  
* Salas móveis.  
* Corredores reconfiguráveis.  
* Estruturas infinitas aparentes.  
* Ambientes invertidos.  
* Espaços sobrepostos.  
* Regras espaciais específicas.

### **DUN-009 — Aprendizado das regras**

* Pistas.  
* Testes.  
* Interações.  
* Progressão de dificuldade.  
* Feedback ambiental.

### **DUN-010 — Otimização**

* Geração controlada.  
* Limites de complexidade.  
* Carregamento.  
* Persistência.  
* Desempenho multiplayer.

## **Critério de aprovação**

Uma dimensão especial deverá apresentar regras compreensíveis, comportamento consistente e desafios que dependam da interpretação dessas regras, não apenas de efeitos visuais aleatórios.

---

# **14\. FASE 10 — MULTIPLAYER E SISTEMAS SOCIAIS**

**Objetivo:** integrar jornadas individuais e experiências compartilhadas.

## **Funcionalidades e tarefas**

### **MUL-001 — Party (`DEC-005` / `ADR 0006`)**

* Formação exclusivamente manual por convite ou solicitação (pública ou privada; sem sistema de matchmaking automático no escopo da `DEC-005`; 1 party por jogador; sem sistema próprio de histórico de atividades da party).  
* Convites, solicitações e requisitos definidos pelo líder.  
* Entrada e saída voluntária ou por remoção (sem prejuízo artificial).  
* Liderança, transferência voluntária, sucessão automática e cargos funcionais auxiliares.  
* Limite padrão de 6 jogadores (expansível em atividades especiais; NPCs companheiros fora da cota).  
* Desconexões involuntárias com período de tolerância e reentrada (distintas de abandono deliberado).  
* Controle de distância/separação, confirmação individual para dungeons e ferramentas de comunicação/marcação tática.  
* Distribuição configurável de recompensas, sorteio automático de itens raros e inventário coletivo opcional com permissões e salvaguardas de bens individuais.

### **MUL-002 — Missões cooperativas**

* Objetivos compartilhados.  
* Participação individual.  
* Recompensas.  
* Conclusão.  
* Divergências.

### **MUL-003 — Decisões coletivas (`DEC-005` / `ADR 0006`)**

* Votação de expulsão por maioria simples (sem participação do alvo; quórum/desempate pendentes).  
* Escolhas e poderes delimitados do líder.  
* Consentimento e confirmação individual para entrada em dungeons.  
* Regras e salvaguardas contra sabotagem e apropriação de itens/patrimônio individual.  
* Consequências compartilhadas e individuais proporcionais.

### **MUL-004 — Interação entre jogadores**

* Trocas.  
* Interações sociais.  
* Convites.  
* Sistemas de grupo.

### **MUL-005 — Companheiros NPC**

* Participação em grupo.  
* Combate.  
* Relações com integrantes.  
* Discordância.  
* Afastamento.

### **MUL-006 — Organizações de jogadores**

* Guildas.  
* Grupos.  
* Hierarquias.  
* Identidade.  
* Recursos compartilhados.

A criação de organizações políticas independentes pelos jogadores dependerá de uma decisão posterior.

### **MUL-007 — Conflitos entre jogadores**

* Duelo.  
* Arena.  
* Conflitos organizacionais.  
* Guerras.  
* Regras de participação.  
* Proteção contra griefing.

### **MUL-008 — Comunicação**

* Chat.  
* Ferramentas sociais.  
* Segurança.  
* Moderação.  
* Restrições aplicáveis à faixa etária.

## **Critério de aprovação**

Jogadores deverão conseguir cooperar e compartilhar consequências sem que uma pessoa consiga destruir injustamente a jornada de outra.

---

# **15\. FASE 11 — ECONOMIA GLOBAL**

**Objetivo:** construir uma economia interligada, com inflação, mercados regionais e participação ativa dos jogadores.

Esta etapa dependerá da persistência e da arquitetura de estado compartilhado.

## **Funcionalidades e tarefas**

### **ECO-001 — Serviço econômico central**

* Estado econômico.  
* Serviços regionais.  
* Consistência.  
* Transações.  
* Recuperação.  
* Auditoria.

### **ECO-002 — Moedas**

* Moedas regionais.  
* Saldos.  
* Câmbio.  
* Taxas.  
* Conversão.  
* Regras de circulação.

### **ECO-003 — Mercados**

* Oferta.  
* Demanda.  
* Estoques.  
* Preços.  
* Limites.  
* Histórico.

### **ECO-004 — Inflação**

* Emissão monetária.  
* Destruição monetária.  
* Indicadores.  
* Controle de inflação.  
* Variações regionais.

### **ECO-005 — Produção**

* Mineração.  
* Agricultura.  
* Fabricação.  
* Coleta.  
* Recursos.  
* Capacidade produtiva.

### **ECO-006 — Comércio inter-regional**

* Transporte.  
* Caravanas.  
* Rotas.  
* Tarifas.  
* Bloqueios.  
* Contratos.

### **ECO-007 — Comércio entre jogadores**

* Trocas diretas.  
* Mercados.  
* Leilões.  
* Contratos.  
* Propriedades comerciais.

### **ECO-008 — Eventos econômicos**

* Escassez.  
* Crises.  
* Roubo de caravanas.  
* Guerras.  
* Bloqueios.  
* Descobertas de recursos.  
* Alterações de produção.

### **ECO-009 — Reputação econômica**

* Reputação comercial.  
* Contratos cumpridos.  
* Histórico de transações.  
* Contrabando.  
* Roubo.  
* Influência regional.

### **ECO-010 — Segurança econômica**

* Anti-duplicação.  
* Validação de transações.  
* Controle de concorrência.  
* Histórico.  
* Limites de variação.  
* Detecção de manipulação.  
* Recuperação.

### **ECO-011 — Integração com o mundo**

* NPCs comerciantes.  
* Organizações.  
* Guerras.  
* Eventos.  
* Missões.  
* Reputação.  
* Consequências regionais.

## **Critério de aprovação**

Uma alteração de oferta, demanda ou transporte deverá produzir mudanças econômicas coerentes, persistentes e observáveis por jogadores diferentes.

---

# **16\. FASE 12 — PRODUÇÃO DE CONTEÚDO E ASSETS**

**Objetivo:** produzir o conteúdo visual, sonoro e narrativo necessário para transformar os sistemas em uma experiência completa.

Esta fase deverá começar em paralelo com as anteriores, mas a integração final respeitará as dependências técnicas.

## **Funcionalidades e tarefas**

### **ART-001 — Identidade visual**

* Direção artística.  
* Paleta.  
* Materiais.  
* Proporções.  
* Estilo de personagens.  
* Estilo arquitetônico.  
* Diretrizes de criaturas.

### **ART-002 — Personagens**

* Modelos.  
* Roupas.  
* Armaduras.  
* Rostos.  
* Acessórios.  
* Variações raciais.  
* Cosméticos.

### **ART-003 — Criaturas**

* Criaturas comuns.  
* Inimigos especiais.  
* Chefes.  
* Criaturas dimensionais.  
* Animações.

### **ART-004 — Ambientes**

* Cidades.  
* Vilarejos.  
* Florestas.  
* Montanhas.  
* Ruínas.  
* Oceanos.  
* Dungeons.  
* Dimensões.

### **ART-005 — Animações**

* Locomoção.  
* Combate.  
* Habilidades.  
* Interações.  
* Expressões.  
* NPCs.  
* Criaturas.  
* Chefes.

### **ART-006 — Efeitos visuais**

* Magia.  
* Energia.  
* Impactos.  
* Habilidades.  
* Transições.  
* Ambientes.  
* Efeitos dimensionais.

### **ART-007 — Áudio**

* Música ambiente.  
* Trilhas regionais.  
* Combate.  
* Habilidades.  
* Ambiência.  
* Terror.  
* Efeitos de interação.  
* Vozes de personagens centrais.

### **ART-008 — Interface**

* HUD.  
* Inventário.  
* Personagem.  
* Habilidades.  
* Missões.  
* Mapa.  
* Relações.  
* Comércio.  
* Configurações.

### **ART-009 — Pipeline de assets**

* Arquivos-fonte.  
* Modelos 3D.  
* Texturas.  
* Rigging.  
* Animações.  
* Exportação.  
* Importação.  
* Identificadores Roblox.  
* Licenças.  
* Versionamento.

### **ART-010 — Consistência**

* Guia de arte.  
* Padrões de qualidade.  
* Revisão de assets.  
* Otimização.  
* Compatibilidade com dispositivos.

## **Critério de aprovação**

Assets deverão possuir origem, licença, formato, otimização e integração verificáveis. Não utilizar assets sem autorização adequada.

---

# **17\. FASE 13 — MONETIZAÇÃO**

**Objetivo:** implementar monetização sem comprometer o equilíbrio e a integridade do jogo.

## **Funcionalidades e tarefas**

### **MON-001 — Slots adicionais**

* Compra única.  
* Validação no servidor.  
* Registro de propriedade.  
* Recuperação de compras.

### **MON-002 — Cosméticos**

* Aparências.  
* Efeitos.  
* Roupas.  
* Acessórios.  
* Personalizações.  
* Decoração.

### **MON-003 — Moeda premium**

* Compra.  
* Saldo.  
* Histórico.  
* Validação.  
* Proteção contra duplicação.  
* Conversão permitida.

### **MON-004 — Integração com economia**

* Separação de moedas.  
* Regras de conversão.  
* Limites.  
* Proteção contra exploração.

### **MON-005 — Distrito recreativo**

* Minijogos de habilidade.  
* Desafios.  
* Pontuação.  
* Placares.  
* Recompensas cosméticas.  
* Atividades sociais.

### **MON-006 — Conformidade**

* Políticas Roblox.  
* Restrições etárias.  
* Transparência.  
* Compras aleatórias.  
* Proteção de menores.  
* Revisão de monetização.

## **Restrições**

Não implementar apostas pagas, jogos de azar comprados com Robux ou prêmios de valor econômico transferível.

Não implementar pay-to-win.

Qualquer sorteio associado a pagamento deverá passar por análise das políticas aplicáveis antes de ser disponibilizado.

## **Critério de aprovação**

Compras deverão ser validadas no servidor, registradas corretamente e não poderão produzir vantagens competitivas indevidas.

---

# **18\. FASE 14 — EXPERIÊNCIA, ACESSIBILIDADE, OTIMIZAÇÃO E SEGURANÇA**

**Objetivo:** garantir que o jogo seja utilizável, seguro e eficiente em diferentes dispositivos.

## **Funcionalidades e tarefas**

### **UX-001 — Interface**

* Navegação.  
* HUD.  
* Inventário.  
* Mapas.  
* Menus.  
* Feedback.  
* Notificações.

### **UX-002 — Mobile**

* Controles por toque.  
* Layout adaptativo.  
* Botões.  
* Câmera.  
* Combate.  
* Inventário.

### **UX-003 — Gamepad**

* Navegação.  
* Seleção.  
* Combate.  
* Menus.  
* Mapeamento de comandos.

### **UX-004 — Acessibilidade**

* Legendas.  
* Escala de interface.  
* Configuração de áudio.  
* Configuração visual.  
* Alternativas para informação transmitida apenas por cor ou som.

### **PERF-001 — Desempenho**

* FPS.  
* Memória.  
* Carregamento.  
* Streaming.  
* Física.  
* NPCs.  
* Efeitos.  
* Áudio.  
* Scripts.

### **PERF-002 — Escalabilidade**

* Quantidade de jogadores.  
* Quantidade de NPCs.  
* Limites de simulação.  
* Comunicação entre servidores.  
* Carga econômica.

### **SEC-001 — Segurança**

* Validação de remotes.  
* Anti-exploit.  
* Proteção de inventário.  
* Proteção econômica.  
* Proteção de compras.  
* Rate limiting.

### **SEC-002 — Moderação**

* Comunicação.  
* Denúncias.  
* Controles administrativos.  
* Segurança social.  
* Ferramentas de intervenção.

### **SEC-003 — Auditoria**

* Logs.  
* Histórico administrativo.  
* Registro de operações sensíveis.  
* Monitoramento.  
* Detecção de anomalias.

## **Critério de aprovação**

O jogo deverá funcionar de maneira estável nos dispositivos definidos como alvo, sem vulnerabilidades críticas conhecidas e com controles adequados para os diferentes métodos de entrada.

---

# **19\. FASE 15 — TESTES, BETA E LANÇAMENTO**

**Objetivo:** validar o produto completo antes de disponibilizá-lo ao público.

## **Funcionalidades e tarefas**

### **REL-001 — Testes unitários**

* Personagens.  
* Atributos.  
* Personalidade.  
* Economia.  
* Combate.  
* Missões.  
* Persistência.

### **REL-002 — Testes de integração**

* Perfil e slots.  
* Personagens e personalidade.  
* NPCs e memória.  
* NPCs e mundo.  
* Missões e consequências.  
* Combate e progressão.  
* Economia e eventos.  
* Party e persistência.

### **REL-003 — Testes de cenário**

* Criar personagem.  
* Desconectar e retornar.  
* Alterar região.  
* Realizar missão.  
* Afetar NPC.  
* Provocar evento.  
* Participar de dungeon.  
* Comprar item.  
* Realizar transação.  
* Compartilhar consequências.

### **REL-004 — Testes multiplayer**

* Dois jogadores.  
* Grupos.  
* Eventos compartilhados.  
* Desconexões.  
* Reconexões.  
* Concorrência.  
* Servidores diferentes.

### **REL-005 — Testes de economia**

* Escassez.  
* Inflação.  
* Transporte.  
* Roubo.  
* Recuperação.  
* Transações simultâneas.  
* Anti-duplicação.

### **REL-006 — Testes de desempenho**

* Dispositivos móveis.  
* Computadores modestos.  
* Carga de NPCs.  
* Combates.  
* Dungeons.  
* Regiões.  
* Eventos.

### **REL-007 — Beta fechado**

* Grupo limitado.  
* Coleta de problemas.  
* Telemetria.  
* Feedback.  
* Correções.

### **REL-008 — Preparação de lançamento**

* Experiência.  
* Descrição.  
* Ícones.  
* Imagens.  
* Tutorial.  
* Configurações.  
* Políticas.  
* Monetização.  
* Plano de suporte.

### **REL-009 — Aprovação final**

* Auditoria técnica.  
* Auditoria de conteúdo.  
* Auditoria econômica.  
* Auditoria de segurança.  
* Verificação de persistência.  
* Verificação de desempenho.

## **Critério de aprovação**

Não publicar como versão estável enquanto houver falhas críticas em persistência, compras, segurança, combate ou integridade econômica.

---

# **20\. FASE 16 — OPERAÇÃO E EXPANSÃO**

**Objetivo:** manter o mundo vivo após o lançamento.

## **Funcionalidades e tarefas**

### **LIVE-001 — Monitoramento**

* Erros.  
* Desempenho.  
* Economia.  
* Retenção.  
* Atividade.  
* Uso de recursos.

### **LIVE-002 — Eventos**

* Eventos regionais.  
* Eventos globais.  
* Eventos sazonais.  
* Eventos narrativos.  
* Eventos econômicos.

### **LIVE-003 — Conteúdo**

* Novos personagens.  
* Novas raças.  
* Novos NPCs.  
* Novas regiões.  
* Novas dungeons.  
* Novas dimensões.  
* Novas organizações.

### **LIVE-004 — Balanceamento**

* Personagens.  
* Habilidades.  
* Economia.  
* Recompensas.  
* Dificuldade.  
* PvP.

### **LIVE-005 — Suporte e manutenção**

* Correções.  
* Migrações.  
* Segurança.  
* Recuperação.  
* Compatibilidade.  
* Documentação.

### **LIVE-006 — Expansão do universo**

* Continentes.  
* Civilizações.  
* Mitologias originais.  
* Novas dimensões.  
* Arcos narrativos.  
* Novos encerramentos.

---

# **21\. DOCUMENTOS COMPLEMENTARES OBRIGATÓRIOS**

O roadmap não substitui a documentação especializada.

Os seguintes documentos deverão ser criados e atualizados ao longo do projeto.

## **Documentos de design**

* GDD.md — visão geral e regras do jogo.  
* WORLD\_BIBLE.md — cosmologia, história, deuses, raças e universo.  
* CHARACTER\_DESIGN.md — catálogo e regras de personagens.  
* PERSONALITY\_DESIGN.md — personalidade e evolução.  
* NPC\_DESIGN.md — memória, relações e comportamento.  
* WORLD\_SIMULATION.md — simulação e consequências.  
* QUEST\_DESIGN.md — missões e narrativa emergente.  
* COMBAT\_DESIGN.md — combate e progressão.  
* DUNGEON\_DESIGN.md — dungeons e dimensões.  
* ECONOMY\_DESIGN.md — economia e comércio.  
* MONETIZATION\_DESIGN.md — monetização.  
* ART\_DIRECTION.md — identidade visual.  
* AUDIO\_DESIGN.md — áudio e música.

## **Documentos técnicos**

* TECHNICAL\_DESIGN.md.  
* ARCHITECTURE.md.  
* DATA\_MODEL.md.  
* NETWORKING.md.  
* PERSISTENCE.md.  
* SECURITY.md.  
* PERFORMANCE.md.  
* TEST\_STRATEGY.md.  
* ASSET\_PIPELINE.md.  
* DEPENDENCIES.md.  
* API\_INTEGRATIONS.md.

## **Documentos de acompanhamento**

* DEVELOPMENT\_ROADMAP.md.  
* IMPLEMENTATION\_STATUS.md.  
* CHANGELOG.md.  
* KNOWN\_ISSUES.md.  
* `docs/decisions/README.md` (índice único oficial de ADRs no diretório `docs/decisions/` — substitui qualquer referência anterior a `DECISIONS.md`).  
* RELEASE\_NOTES.md.  
* DOCUMENTATION\_COMPATIBILITY\_REPORT.md e DOCUMENTATION\_HARMONIZATION\_REPORT.md.

---

# **22\. DECISÕES PENDENTES QUE BLOQUEIAM OU INFLUENCIAM ETAPAS**

As decisões abaixo precisam ser resolvidas antes de determinadas implementações definitivas.

| ID | Decisão | Etapa afetada |
| ----- | ----- | ----- |
| DEC-001 | Simulação do mundo sem jogadores — **APROVADA (`ADR 0002`)**; motor híbrido em 3 níveis sujeito a `PROTO-001` | Fases 2, 5, 6 *(principal)*, 7, 10, 11, 14, 15 e 16 |
| DEC-002 | Colapso e recuperação regional — **APROVADA (`ADR 0003` — Modelo misto)**; seleção de regiões elegíveis e mecanismos técnicos sujeitos às fases correspondentes | Fases 2, 5, 6 *(principal)*, 7, 10, 11, 12, 14, 15 e 16 |
| DEC-003 | Propriedades, negócios e renda passiva — **APROVADA (`ADR 0004` — Operação autônoma com manutenção periódica)**; 13 parâmetros operacionais e detalhes de trocas/leilões/contratos permanecem pendentes | Fases 2, 5, 6, 7, 10, 11 *(principal)*, 12, 14 e 15 |
| DEC-004 | Facções, organizações e autoridade coletiva — **APROVADA (`ADR 0005`)**; 10 pendências operacionais e hipóteses técnicas permanecem abertas *(limite padrão de party formalizado posteriormente em `DEC-005` / `ADR 0006`)* | Fases 2, 5, 6 *(co-principal)*, 7, 8, 10 *(co-principal)*, 11, 12, 14, 15 e 16 |
| DEC-005 | Grupos e parties temporárias — **APROVADA (`ADR 0006`)**; limite padrão de 6 jogadores e regras aprovadas; 12 parâmetros operacionais permanecem pendentes | Fases 2, 5, 6, 7, 8, 9, 10 *(principal)*, 11, 14 e 15 |
| DEC-006 | Sistema de progressão dos personagens — **APROVADA (`ADR 0007`)**; modelo híbrido multidimensional e 8 diretrizes fundamentais aprovados; 11 parâmetros operacionais permanecem pendentes | Fases 2, 3, 4, 5, 7, 8 *(principal)*, 9, 10, 14 e 15 |
| DEC-007 | Morte e consequências dos personagens — **APROVADA (`ADR 0008`)**; morte permanente excepcional, perda de recursos/equipamentos temporários/progresso da atividade, recuperação podendo exigir missão/atividade e consequências por contexto; parâmetros numéricos pendentes | Fases 2, 7, 8 *(principal)*, 9 e 10 |
| DEC-008 | Catálogo inicial de personagens e raridades — **APROVADA (`ADR 0009`)**; 21–50 personagens iniciais, crescimento por grandes atualizações, 5 raridades sem limitar potencial, categoria + pesos individuais e exclusividade por conta; taxas e estatísticas pendentes | Fases 2, 3 *(principal)* e 12 |
| DEC-009 | Escala do universo no lançamento — **APROVADA (`ADR 0010`)**; 1 continente principal + regiões menores/dimensões, acesso condicional/narrativo a dimensões, expansão híbrida + eventos do mundo e exploração de áreas perigosas sem bloqueio artificial; quantidades exatas pendentes | Fases 6 *(principal)*, 9, 12 e 16 |
| DEC-010 | Envelhecimento e biologia das raças — **APROVADA (`ADR 0011`)**; efeitos graduais em atributos/aparência/comportamento, expectativas de vida moderadamente distintas, regras próprias integradas ao tempo do mundo e sem influência direta na progressão *(ambiguidade `1-c` × `3-a` registrada)* | Fases 3 *(principal)*, 5, 6 e 8 |
| DEC-011 | Regras operacionais e políticas das organizações — **APROVADA (`ADR 0012`)**; requisitos combinados de criação, hierarquia ampla em 4 eixos, sucessão personalizável com limites, regras distintas de fusão/dissolução com oficiais e independentes desvinculadas *(ambiguidade registrada)* | Fases 10 *(principal)*, 11 e 14 |
| DEC-012 | Romance, família e relações avançadas — **APROVADA (`ADR 0013`)**; sistema social completo (amizade, rivalidade, romance, casamento, família, descendentes), NPCs e jogadores com regras distintas, evolução contextual, impacto no mundo e conformidade Roblox | Fases 5 *(co-principal)*, 10 *(co-principal)* e 14 |
| DEC-013 | Morte, afastamento e autonomia dos companheiros — **APROVADA (`ADR 0014`)**; morte permanente por risco/escolhas, abandono por objetivos/personalidade/conflitos/quebra de confiança, resgate/reencontro circunstancial e evolução independente opcional controlada pelo jogador *(refina `DEC-006`)* | Fases 5 *(principal)*, 7, 8 e 10 |
| DEC-014 | Construção de propriedades e estabelecimentos — **APROVADA (`ADR 0015`)**; construção ampla e detalhada (pessoal e coletiva) em áreas próprias/coletivas/territoriais, preservando separação frente à gestão simplificada da `DEC-003`; protótipo espacial pendente | Fases 10, 11 *(principal)* e 14 |
| DEC-015 | Ciclo ambiental e eventos globais — **APROVADA (`ADR 0016`)**; dia/noite variável, clima dinâmico com extremos regionais, estações completas e eventos globais (calendário/condições/imprevisíveis; pequenos frequentes + grandes raros) integrados a `DEC-001`/`DEC-002` | Fases 6 *(principal)*, 11 e 16 |
| DEC-016 | Finais e encerramento da jornada — **APROVADA (`ADR 0017`)**; finais personalizados em estrutura aberta composicional avaliando toda a trajetória, impacto no mundo e legado | Fases 2 e 7 *(principal)* |
| DEC-017 | Conteúdo após o encerramento da campanha — **APROVADA (`ADR 0018`)**; continuidade no mesmo mundo com consequências do final, novos arcos/eventos/regiões/desafios e novas jornadas independentes com compartilhamento limitado de recursos *(sem violar `CONT-002`)* | Fases 2, 7 *(co-principal)* e 16 *(co-principal)* |
| DEC-018 | PvP e conflitos entre jogadores — **APROVADA (`ADR 0019`)**; PvP em grande parte do mundo com zonas seguras/regras contextuais, duelos personalizáveis, consequências respeitando `DEC-007`, criminalidade contextual e guerras territoriais persistentes | Fases 8 *(co-principal)*, 10 *(co-principal)* e 14 |
| DEC-019 | Comunicação e ferramentas sociais — **APROVADA (`ADR 0020`)**; 6 canais contextuais, voz integrada via plataforma Roblox, amigos/bloqueio/denúncia/grupos/perfis e moderação ampla *(complementa `DEC-005`)* | Fases 10 *(principal)* e 14 |
| DEC-020 | Idiomas e localização — **APROVADA (`ADR 0021`)**; `pt-BR`, `en` e `es` no lançamento, estrutura `i18n` desde a Fase 1, expansão contínua e localização cultural completa | Fases 1, 14 *(co-principal)* e 15 *(co-principal)* |

Recomendação: registrar as decisões em `docs/decisions/`, sem bloquear o trabalho que não dependa delas.

Não utilizar valores provisórios como regras definitivas.

---

# **23\. PRIMEIRA VERSÃO JOGÁVEL — VERTICAL SLICE (`DIV-001` revisado)**

Antes de tentar construir todo o universo, será necessário produzir uma experiência pequena que represente os pilares do jogo.

## **Dependências técnicas e de gameplay obrigatórias**

O Vertical Slice **não poderá ser declarado concluído** antes que todas as dependências abaixo estejam implementadas e validadas:

* **Fase 0** (Infraestrutura, build Rojo e pipeline de validação).  
* **Fase 1** (Fundação arquitetural: Core, Remotes validados, eventos internos, logging e segurança inicial).  
* **Fase 2** (Persistência: perfis de conta, slots isolados, salvamento, carregamento e histórico).  
* **Fase 3** (Motor de personagens: 3 personagens distintos, sorteio autoritativo, atributos e compatibilidade de habilidades).  
* **Fase 4** (Motor de personalidade: temperamento original e evolução comportamental básica).  
* **Fase 5** (Motor de NPCs: 10 NPCs com memória, relações e rotinas básicas).  
* **Fase 6** (Motor do mundo: 1 cidade, 1 área natural/exploração, transições e 1 consequência regional observável e compartilhada).  
* **Fase 7** (Missões: 1 missão com 3 soluções alternativas, reputação e consequências persistentes).  
* **Fase 8** (Combate básico: ataques, defesa, esquiva, habilidades e compatibilidade).  
* **Subconjunto mínimo da Fase 9 (`DUN-001` e `DUN-002`):** 1 dungeon convencional inicial (não exige dimensões de arquitetura mutável nem todas as seis categorias de dungeon).  
* **Subconjunto mínimo da Fase 10 (presença e estado compartilhado entre 2 jogadores):** 2 jogadores no mesmo ambiente observando uma consequência compartilhada persistente entre sessões (não exige guildas, guerras nem todos os sistemas sociais).  
* **Subconjunto mínimo das Fases 12 e 14:** interface funcional básica, áudio mínimo, assets representativos (ou blockout validado) e desempenho aceitável em validação no Roblox Studio.

*(Nota sobre economia: em alinhamento com o GDD §19, a economia global completa pertence à Fase 11 e não bloqueia o Vertical Slice; o "comércio básico" citado no GDD §18 Etapa 4 só entra no Vertical Slice mediante autorização específica.)*

## **Conteúdo obrigatório**

### **Personagens**

* Três personagens distintos.  
* Sorteio inicial.  
* Atributos diferentes.  
* Temperamentos diferentes.  
* Habilidades com compatibilidade.

### **Mundo**

* Uma cidade.  
* Uma área de exploração.  
* Uma região natural.  
* Uma dungeon.

### **NPCs**

* Dez NPCs importantes.  
* Personalidades diferentes.  
* Memórias relevantes.  
* Relações.  
* Rotinas básicas.

### **Missões**

* Uma missão com três soluções.  
* Consequências diferentes.  
* Alteração de reputação.  
* Efeitos observáveis no mundo.

### **Combate**

* Ataques.  
* Defesa.  
* Esquiva.  
* Habilidades.  
* Compatibilidade.

### **Persistência**

* Slots.  
* Salvamento.  
* Carregamento.  
* Histórico.

### **Multiplayer**

* Dois jogadores no mesmo ambiente.  
* Uma consequência compartilhada.  
* Persistência entre sessões.

### **Experiência**

* Interface funcional.  
* Transição entre áreas.  
* Áudio básico.  
* Desempenho aceitável.

## **Critério de aprovação**

O vertical slice deverá demonstrar, em uma experiência jogável, que os três pilares — personalidade, NPCs e mundo — funcionam juntos.

---

# **24\. MATRIZ DE RASTREABILIDADE DO GDD**

Cada requisito do GDD deverá estar associado a uma ou mais tarefas do roadmap.

| Requisito do GDD | Fase principal |
| ----- | ----- |
| Universo original e narrativa divina | 7 e 12 |
| Slots independentes | 2 e 3 |
| Sorteio cinematográfico | 3 |
| Categorias de raridade | 3 |
| Atributos físicos, mentais e mágicos | 3 e 8 |
| Raças | 3 e 12 |
| Personalidade evolutiva | 4 |
| Habilidades compatíveis | 3 e 8 |
| Mundo aberto | 6 e 12 |
| Transições disfarçadas | 6 e 14 |
| Dungeons convencionais | 9 |
| Dimensões mutáveis | 9 |
| NPCs com memória | 5 |
| Hierarquia de NPCs | 5 |
| Companheiros | 5 e 10 |
| Estado individual | 2 e 6 |
| Estado de grupo | 6 e 10 |
| Estado global | 6 |
| Organizações | 6 e 10 |
| Consequências persistentes | 6 e 7 |
| Economia global | 11 |
| Moedas regionais | 11 |
| Inflação | 11 |
| Caravanas e comércio | 11 |
| Reputação econômica | 5 e 11 |
| Combate técnico | 8 |
| PvP balanceado | 8 e 10 |
| Progressão híbrida | 8 |
| Morte contextual | 8 e 9 |
| Missões alternativas | 7 |
| Lendas dos jogadores | 5 e 7 |
| Avaliação divina | 7 |
| Encerramento individual | 7 |
| Monetização cosmética | 13 |
| Slots pagos | 13 |
| Moeda premium | 13 |
| Distrito recreativo | 13 |
| Interface multiplataforma | 14 |
| Segurança e moderação | 14 e 15 |
| Otimização | 14 e 15 |
| Eventos globais | 6 e 16 |
| Expansão do universo | 16 |

Esta matriz deverá ser atualizada quando novos requisitos forem aprovados.

---

# **25\. DEFINIÇÃO DE CONCLUÍDO — DEFINITION OF DONE**

Uma tarefa só poderá ser marcada como APROVADA quando:

1. A funcionalidade estiver implementada.  
2. A arquitetura estiver coerente.  
3. O código estiver formatado.  
4. A análise estática estiver aprovada.  
5. Os testes aplicáveis estiverem passando.  
6. O build estiver funcionando.  
7. O comportamento tiver sido validado.  
8. A segurança tiver sido considerada.  
9. A documentação estiver atualizada.  
10. O diff tiver sido revisado.  
11. Não existirem regressões conhecidas não justificadas.  
12. As limitações restantes estiverem registradas.

Para funcionalidades que dependam do runtime Roblox, testes externos não substituem validação no Roblox Studio.

Uma funcionalidade poderá ser marcada como IMPLEMENTADA, mas não como APROVADA, se ainda não tiver sido validada no ambiente real.

---

# **26\. PROCESSO DE TRABALHO COM ANTIGRAVITY**

Cada etapa deverá ser executada em ciclos controlados.

## **Ciclo de implementação (Fluxo Oficial Padronizado — `DIV-006`)**

O fluxo oficial é idêntico em `AGENTS.md`, `GEMINI.md`, `TECHNICAL_DESIGN.md` (§22) e neste Roadmap, estruturado em **5 macrofases e 15 passos**:

**1. Planejamento**
1. Consultar GDD, Roadmap, TDD, ADRs vigentes e `docs/IMPLEMENTATION_STATUS.md`.  
2. Identificar a funcionalidade, seu ID oficial no Roadmap e verificar dependências e decisões pendentes (`DEC-*` e TDD §23).  
3. Inspecionar o código existente e o estado do Git antes de alterar qualquer arquivo.  
4. Elaborar plano técnico identificando contratos, riscos e lista explícita de arquivos afetados.

**2. Implementação**
5. Implementar a funcionalidade em escopo estritamente delimitado, sem módulos vazios nem alterações fora da tarefa.

**3. Validação**
6. Executar formatação (`stylua --check src tools tests`).  
7. Executar análise estática (`selene validate-config` e `selene src tools tests`).  
8. Executar validação estrutural/segurança (`lune run tools/validation/validate_repo.luau`) e testes aplicáveis fora do motor (`lune run ...`).  
9. Executar build real do Rojo (`rojo build default.project.json --output build/rpg-universo.rbxlx`).  
10. Validar no Roblox Studio quando a funcionalidade depender do runtime Roblox (registrando explicitamente caso não tenha sido executado).

**4. Revisão**
11. Analisar o diff completo (`git status` e `git diff`) verificando escopo, segurança e ausência de segredos ou artefatos descartáveis.  
12. Atualizar documentação impactada (`docs/IMPLEMENTATION_STATUS.md`, `TECHNICAL_DESIGN.md`, `DEPENDENCIES.md`, ADRs em `docs/decisions/`, etc.).  
13. Registrar limitações, riscos e pendências de forma transparente.

**5. Encerramento**
14. Produzir o relatório obrigatório de etapa com evidências reais de execução.  
15. Registrar commit somente quando autorizado pelo fluxo/usuário (nunca executar `git push` nem avançar de fase sem autorização explícita).

## **Relatório obrigatório de cada etapa**

O Antigravity deverá gerar um relatório contendo:

* Objetivo.  
* Funcionalidades previstas.  
* Funcionalidades implementadas.  
* Arquivos criados.  
* Arquivos alterados.  
* Dependências.  
* Testes executados.  
* Resultado de cada teste.  
* Problemas encontrados.  
* Riscos.  
* Pendências.  
* Funcionalidades adiadas.  
* Evidências.  
* Commit relacionado.  
* Próxima etapa recomendada.

## **Regra de continuidade**

Ao concluir uma etapa, o Antigravity não deverá começar a próxima automaticamente.

Deverá aguardar revisão e autorização.

---

# **27\. CONTROLE DE ESCOPO**

As seguintes regras deverão impedir que o projeto se desvie do GDD:

1. Não remover funcionalidades para simplificar a implementação sem aprovação.  
2. Não substituir sistemas centrais por soluções temporárias sem documentar.  
3. Não criar dependências desnecessárias.  
4. Não duplicar sistemas já existentes.  
5. Não implementar funcionalidades futuras antes de suas dependências.  
6. Não considerar protótipos como sistemas completos.  
7. Não alterar regras econômicas sem revisão.  
8. Não modificar a identidade dos personagens sem aprovação.  
9. Não transformar a avaliação divina em competição de força.  
10. Não transformar personalidade em controle automático do jogador.  
11. Não transformar NPCs em simples distribuidores de missões.  
12. Não permitir que a economia global dependa de um único servidor de jogo.  
13. Não permitir que o cliente controle operações críticas.  
14. Não utilizar IA generativa em tempo real para cada decisão de NPC como requisito arquitetural.  
15. Não comprometer segurança e desempenho em favor de funcionalidades visuais.

---

# **28\. PRIMEIRAS ENTREGAS APÓS A FASE 0**

Após a preparação do ambiente, a sequência recomendada é:

**Entrega 1 — Revisão da infraestrutura**

Auditar o relatório da Fase 0 e aprovar as ferramentas, configurações, repositório e CI.

**Entrega 2 — Technical Design Document**

Definir a arquitetura técnica real do jogo, incluindo módulos, dependências, serviços Roblox e persistência.

**Entrega 3 — Modelo de dados**

Definir os modelos de conta, slots, personagens, NPCs, relações, mundo e economia.

**Entrega 4 — Fundação arquitetural**

Implementar a Fase 1 com testes.

**Entrega 5 — Persistência**

Implementar a Fase 2\.

**Entrega 6 — Motor de personagens**

Iniciar a Fase 3\.

---

# **29\. REGRA FINAL DO PROJETO**

Este roadmap será o instrumento oficial de acompanhamento do desenvolvimento, subordinado à hierarquia documental oficial (`CONT-001`):

1. **GDD (`docs/GDD.md`):** visão, regras e requisitos do produto.  
2. **Roadmap (`docs/DEVELOPMENT_ROADMAP.md`):** fases, prioridades, dependências e entregáveis.  
3. **TDD (`docs/TECHNICAL_DESIGN.md`):** arquitetura técnica geral.  
4. **ADRs aprovados (`docs/decisions/`):** decisões técnicas específicas, podendo substituir o TDD somente no escopo explicitamente documentado.  
5. **Código (`src/`, `tests/`):** implementação subordinada aos documentos vigentes.  
6. **Relatórios (`docs/`):** evidências e registros, sem autoridade para modificar decisões.

O GitHub registra o que realmente foi alterado.

Os testes e as auditorias verificam se as implementações funcionam.

Nenhum relatório da IA, isoladamente, será suficiente para declarar o projeto concluído.

**Objetivo final: construir um RPG de mundo vivo, com sistemas integrados, identidade própria, mundo persistente e jornadas individuais, sem perder funcionalidades durante o desenvolvimento.**