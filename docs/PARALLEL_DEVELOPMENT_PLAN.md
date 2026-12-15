# Fluxo de Desenvolvimento com Gemini e Codex

**Projeto:** RPG Universo — Roblox  
**Estado:** Proposta de organização para as Fases 1+; não altera o Roadmap nem autoriza o início de uma fase.  
**Referências obrigatórias:** [`GDD.md`](GDD.md), [`DEVELOPMENT_ROADMAP.md`](DEVELOPMENT_ROADMAP.md), [`TECHNICAL_DESIGN.md`](TECHNICAL_DESIGN.md), [`IMPLEMENTATION_STATUS.md`](IMPLEMENTATION_STATUS.md), [`DEVELOPMENT_RULES.md`](DEVELOPMENT_RULES.md) e ADRs aprovados em [`decisions/`](decisions/).

## 1. Objetivo

Organizar o trabalho entre Gemini, que implementa principalmente no Antigravity, e Codex, que revisa as entregas. O Gemini conduz as mudanças de código em entregas pequenas; o Codex verifica alinhamento com os documentos, contratos, segurança, qualidade e critérios de aceitação, e devolve apontamentos claros quando houver ajustes necessários.

Este plano é uma proposta operacional. O GDD, Roadmap, TDD e ADRs continuam sendo as fontes de requisitos e decisões. Se este plano parecer divergir deles, vale a documentação oficial.

## 2. Princípios de trabalho

1. **Entregas verticais:** cada tarefa deve resultar em algo observável, como um fluxo jogável, uma regra de domínio utilizável ou uma integração demonstrável, não apenas em uma camada técnica isolada.
2. **Papéis claros:** Gemini implementa; Codex revisa. O usuário mantém a autoridade sobre decisões de produto, parâmetros ainda em aberto e autorização de fase.
3. **Tamanho equilibrado:** dividir tarefas em partes que caibam em poucos dias e comparar esforço, risco e incerteza, não apenas contar tarefas ou arquivos.
4. **Integração frequente:** integrar ao fim de cada entrega pequena, sem acumular várias semanas de trabalho em branches divergentes.
5. **Interfaces antes de dependências:** antes de dois módulos se conectarem, combinar tipos, entradas, resultados, erros e autoridade de cada lado. Enquanto isso, desenvolver com dados falsos simples que respeitem o contrato.
6. **Revisão com propósito:** decisões de produto, contratos entre sistemas e dúvidas de escopo são trazidos ao usuário. Codex aponta problemas e recomenda correções; Gemini aplica as mudanças no Antigravity. Evitar alterações simultâneas no mesmo escopo.
7. **Pendências continuam pendências:** decisões de produto aprovadas não definem automaticamente números, fórmulas ou parâmetros operacionais. Consultar Roadmap §22, TDD §23 e ADRs antes de assumir valores.

## 3. Como avaliar equilíbrio sem burocracia

No início de cada ciclo, selecionar de duas a quatro entregas pequenas do Roadmap. Para cada uma, marcar esforço **P / M / G** e uma incerteza principal. P significa curta e conhecida; M, alguns passos ou uma integração; G, maior risco ou investigação e deve ser quebrada antes de começar.

Gemini registra o escopo implementado e as evidências; Codex revisa e retorna uma lista priorizada de correções ou aprovações. Ao fim do ciclo, verificar o que foi concluído, o que ficou bloqueado e quais itens precisam ser reestimados. Não é necessário apontamento de horas.

Testes, documentação, revisão, correção de integração e investigação contam como trabalho. Essas tarefas também rodam entre os dois.

## 4. Divisão inicial por fase

As listas abaixo agrupam IDs existentes do Roadmap em lotes de implementação para o Gemini e foco de revisão do Codex; não mudam os escopos oficiais. Antes de cada fase, confirmar dependências, decisões pendentes e critérios de aceitação.

### Fase 1 — Fundação arquitetural (`ARC-001`–`ARC-007`)

| Responsável | Escopo | Entrega em termos práticos |
|---|---|---|
| Gemini implementa | `ARC-001`, `ARC-002`, `ARC-003`, `ARC-004`, `ARC-005`, `ARC-006` | Construir a fundação em entregas verticais pequenas, iniciando por um fluxo mínimo executável e contratos claros entre os módulos. |
| Codex revisa | Cada entrega e `ARC-007` | Revisar estrutura, fronteiras cliente-servidor, tratamento de erros, segurança, testes e compatibilidade com TDD/Roadmap; devolver apontamentos verificáveis. |
| Usuário decide | Pendências que afetem produto ou autorização | Resolver dúvidas de produto e autorizar formalmente o início de fase quando aplicável. |

Há dependência entre estrutura, inicialização e comunicação. O Gemini deve começar com um caminho mínimo executável e ampliar em PRs pequenos. Codex revisa cada fatia antes de avançar sobre dependências importantes, sem duplicar a implementação.

### Fase 2 — Dados e persistência (`DAT-001`–`DAT-007`)

| Responsável | Escopo | Entrega em termos práticos |
|---|---|---|
| Gemini implementa | `DAT-001`–`DAT-007` em entregas pequenas | Implementar modelo de conta/personagem, slots, salvamento, integridade, estado compartilhado e histórico, respeitando os limites de persistência do TDD. |
| Codex revisa | Cada entrega | Conferir isolamento de slots, concorrência, recuperação, testes e o contrato entre gameplay e persistência. |
| Usuário decide | Biblioteca/estratégia ou parâmetro ainda não aprovado | Aprovar decisões que os documentos reservam ao responsável do projeto. |

Persistência e recuperação podem ser maiores que vários itens juntos; por isso, quebrar o trabalho e pedir revisão do Codex entre etapas, sem considerar a contagem de IDs uma medida de esforço.

### Fase 3 — Motor de personagens (`CHAR-001`–`CHAR-009`)

O Gemini implementa os fluxos completos de **catálogo/personagem** e **criação/sorteio/revelação**, seguindo os IDs e dependências exatos da Fase 3. Codex revisa os contratos de dados e a validação no servidor. Números de raridade, atributos e variantes não devem ser inventados quando os ADRs ainda os deixam em aberto.

### Fase 4 — Personalidade (`PER-001`–`PER-006`)

O Gemini implementa por comportamento ou componente de domínio conforme descrito no Roadmap, mantendo um único modelo de personalidade. Codex revisa a regra, os módulos puros, a integração com personagens/NPCs e os cenários observáveis.

### Fases 5–10 — Sistemas de gameplay e marco jogável

Para NPCs, mundo, missões, combate, dungeons e multiplayer, o Gemini implementa por fluxo jogável: ação, consequência e forma de verificar o resultado. Codex revisa cada fluxo e suas fronteiras. O trabalho não deve ficar preso a camadas de infraestrutura; priorizar resultados demonstráveis no jogo.

O Vertical Slice é implementado pelo Gemini e revisado por Codex em fatias integráveis. O marco deve demonstrar os fluxos centrais exigidos no Roadmap §23; a revisão não reduz requisitos nem substitui testes no Roblox Studio.

### Fases 11–16 — Economia, conteúdo, monetização, qualidade e operação

Gemini implementa os sistemas e conteúdo aprovados; Codex revisa economia, experiência, acessibilidade, desempenho, testes e operação usando os critérios oficiais. Trabalho artístico especializado pode ser registrado como dependência externa.

## 5. Contrato curto entre módulos

Antes de uma entrega que dependa de outro módulo, registrar no ticket/PR:

- propósito e IDs do Roadmap atendidos;
- módulo proprietário e quem pode alterar seus dados;
- tipos de entrada e saída (usar tipos Luau exportados nas fronteiras);
- erros ou estados de falha esperados;
- quais operações são servidor-autoritativas e quais dados o cliente pode apenas solicitar/apresentar;
- dependências, decisões pendentes e como a entrega será demonstrada;
- arquivos que a outra frente precisa consultar ou alterar.

Manter esse contrato pequeno junto da tarefa ou do módulo. Não criar uma camada genérica de interfaces apenas para preencher documentação.

## 6. Fluxo de uma entrega

1. Escolher um ID do Roadmap e confirmar pré-requisitos no `IMPLEMENTATION_STATUS.md`, TDD §23 e ADRs relacionados.
2. Escrever o resultado esperado e os critérios de aceitação em linguagem observável.
3. Definir o contrato mínimo se houver dependência entre módulos; usar stub/dados de exemplo até a integração.
4. Gemini implementa a entrega; Codex revisa e registra aprovação ou correções necessárias.
5. Integrar em PR pequeno para a branch de integração definida no fluxo de Git do projeto; seguir `DEVELOPMENT_RULES.md` e não presumir que `develop` já existe.
6. Executar as validações exigidas por `AGENTS.md` e `DEVELOPMENT_RULES.md`, mais o cenário no Roblox Studio quando necessário. Registrar o que realmente rodou.
7. Revisar o diff; atualizar documentação/status somente com evidência real de execução.

## 7. Regras simples de integração

- Uma branch por entrega pequena; evitar branches de longa duração e mudanças simultâneas nos mesmos arquivos.
- Abrir PR cedo, mesmo que pequeno, e deixar claro o que já está pronto e o que depende de contrato ou decisão.
- Codex revisa critérios de aceitação, segurança, contratos e testes; Gemini incorpora as correções no Antigravity.
- Fazer integração com frequência. Não juntar sistemas grandes em um único PR no fim da fase.
- Não fazer commit direto na branch principal nem criar/pushar branches remotas fora do fluxo autorizado do projeto.
- Se houver conflito, Gemini pausa a alteração concorrente e Codex aponta a origem do conflito; o Gemini mantém a implementação e incorpora a resolução acordada.

## 8. Critério para considerar uma entrega pronta

Uma entrega está pronta quando:

- atende ao resultado e aos critérios de aceitação da tarefa oficial;
- respeita GDD, Roadmap, TDD e ADRs aplicáveis, ou deixa bloqueio explícito sem inventar regra;
- tem testes e validações apropriados, incluindo Studio quando necessário;
- não confia no cliente para ações críticas;
- foi revisada por Codex e os apontamentos foram resolvidos ou registrados como bloqueio;
- documentação e status refletem evidência executada, não intenção.

Aplicam-se os portões completos de qualidade e o relatório previstos em `AGENTS.md` §3 e Roadmap §26. Este plano não reduz essas exigências.

## 9. Situação e próximo uso

O `IMPLEMENTATION_STATUS.md` consultado registra a Fase 1 como `NÃO INICIADA` e condicionada à autorização explícita do responsável pelo projeto. Este documento não altera esse estado e não inicia a Fase 1. Quando o início for autorizado, Gemini implementa as entregas da Fase 1 e Codex revisa cada uma, começando por escopo curto e critérios verificáveis.

Revisar este plano ao fim de cada fase ou quando a carga real mostrar desequilíbrio persistente. Uma mudança de organização não autoriza mudança em regras de produto nem nos critérios oficiais do Roadmap.
