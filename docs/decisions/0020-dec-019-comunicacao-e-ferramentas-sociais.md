# 0020 — DEC-019: Comunicação e Ferramentas Sociais

- **Identificador:** `DEC-019` (`ADR 0020`)
- **Status:** **APROVADA** *(decisão de produto aprovada pelo usuário; subordinada integralmente aos recursos, permissões e regras de moderação da plataforma Roblox; complementa `DEC-005`; parâmetros operacionais pendentes)*
- **Data de aprovação:** `2026-12-11`
- **Responsável:** Usuário (aprovação de produto) / Antigravity (formalização documental e análise de impacto)
- **Documentos Afetados:** `docs/GDD.md` (§11.5, §17, §21), `docs/TECHNICAL_DESIGN.md` (§14, §19, §23), `docs/DEVELOPMENT_ROADMAP.md` (§14 Fase 10 `MUL-008`, §18 Fase 14 `SEC-002`, §22), `docs/IMPLEMENTATION_STATUS.md`, `docs/decisions/README.md`
- **Distinção Produto × Arquitetura:** Formaliza a **decisão de produto `DEC-019`** sobre canais contextuais de texto, voz integrada via plataforma Roblox, ferramentas sociais e moderação ampla, complementando o chat/tática de party da `DEC-005` sem definir limites de mensagens ou arquitetura detalhada de voz.

---

## 1. Contexto e Problema

A `DEC-005` (`ADR 0006`) definiu o chat exclusivo e ferramentas táticas de party, mas mantinha pendente (`DEC-019`) o conjunto amplo de canais de comunicação do mundo aberto, o suporte a voz, as ferramentas sociais permanentes (amigos, bloqueio, denúncia, perfis) e o escopo de segurança e moderação.

---

## 2. Objetivo

Estabelecer os canais contextuais de comunicação, a integração segura de voz, as ferramentas sociais essenciais e os requisitos obrigatórios de segurança e moderação em conformidade com a plataforma Roblox.

---

## 3. Alternativas Consideradas

Não há registro histórico de alternativas adicionais além das opções do questionário oficial respondido pelo usuário (`DEC-019`), que aprovou seis canais contextuais, voz integrada respeitando permissões Roblox, conjunto completo de ferramentas sociais e sistema amplo de segurança e moderação.

---

## 4. Decisão Aprovada (`DEC-019`)

Respostas integralmente aprovadas pelo usuário:

1. **1-d:** Canais contextuais de **proximidade, região, organização, facção, privado e global**.
2. **2-c:** **Voz integrada à experiência**, respeitando os **recursos e permissões da plataforma Roblox**.
3. **3-c:** **Amigos, convites, bloqueio, denúncia, grupos sociais e perfis públicos**.
4. **4-d:** **Sistema amplo de segurança e moderação**.

---

## 5. Diretrizes Obrigatórias

- A comunicação textual oferece canais contextuais claros: **proximidade**, **região**, **organização**, **facção**, **privado** e **global** (complementando o chat exclusivo e sinais táticos de party já aprovados na `DEC-005`).
- A comunicação por voz utiliza exclusivamente os recursos e permissões oficiais da plataforma Roblox (respeitando elegibilidade de conta, idade e controles parentais).
- O ecossistema social oferece lista de amigos, convites, bloqueio efetivo, denúncia acessível, grupos sociais e perfis públicos.
- Segurança e moderação são pilares obrigatórios: filtros de texto oficiais (`TextChatService` / filtragem Roblox), anti-spam, controles de privacidade, trilhas de auditoria de denúncias e conformidade integral com as políticas da plataforma.

---

## 6. Regras que Não Devem Ser Inferidas

- Não presumir que o jogo possa contornar, substituir ou ignorar restrições de chat, filtragem ou voz da plataforma Roblox.
- Não duplicar nem remover as ferramentas exclusivas de party já aprovadas na `DEC-005`.
- Não definir ainda limites exatos de mensagens, *rate limits*, tempo de retenção de logs de moderação, filtros customizados ou implementação técnica detalhada de voz.

---

## 7. Relação com Outras DECs

- **`DEC-005` ([`ADR 0006`](./0006-dec-005-grupos-e-parties-temporarias.md)):** `DEC-019` complementa sem duplicar nem remover o chat exclusivo, marcadores e sinais táticos de party (e preserva a ausência de histórico próprio de atividades da party). *(Compatível.)*
- **`DEC-004` ([`ADR 0005`](./0005-dec-004-faccoes-organizacoes-e-autoridade-coletiva.md)) e `DEC-011` ([`ADR 0012`](./0012-dec-011-regras-operacionais-e-politicas-das-organizacoes.md)):** canais de organização e facção respeitam a filiação e cargos validados no servidor. *(Compatível.)*
- **`DEC-012` ([`ADR 0013`](./0013-dec-012-romance-familia-e-relacoes-avancadas.md)):** bloqueio, denúncia e moderação protegem interações sociais e afetivas entre jogadores. *(Compatível.)*

---

## 8. Consequências para o GDD

- Atualiza [`docs/GDD.md`](../GDD.md) §17 (adicionando formalmente os canais contextuais, voz integrada via plataforma, ferramentas sociais e sistema amplo de segurança/moderação da `DEC-019`) e §21 (`DEC-019` **APROVADA** via `ADR 0020`).

---

## 9. Consequências para o TDD

- Atualiza [`docs/TECHNICAL_DESIGN.md`](../TECHNICAL_DESIGN.md) §14 e §19 exigindo:
  - Roteamento autoritativo de canais contextuais (`Social Service`), validando proximidade espacial, região, filiação a organização/facção, privacidade e lista de bloqueios no servidor.
  - Integração estrita com APIs oficiais de texto/filtragem e voz da plataforma Roblox, respeitando `PolicyService`/permissões do jogador.
  - Proteção contra spam/flood, abuso de canais globais e registro auditável de denúncias.

---

## 10. Consequências para o Roadmap

- Atualiza **Fase 10 (`MUL-008`)** e **Fase 14 (`SEC-002`)** incorporando os 6 canais contextuais, voz integrada via plataforma, ferramentas sociais e moderação ampla.
- Atualiza §22 registrando `DEC-019` como aprovada (fases permanecem `NÃO INICIADAS`).

---

## 11. Pendências Operacionais

- Limites de taxa (*rate limits*), tamanho de mensagens e políticas de silenciamento/punição por abuso.
- Campos exibidos em perfis públicos e controles granulares de privacidade.
- Política de retenção e triagem de denúncias e logs de moderação.

---

## 12. Pendências Técnicas

- Estratégia de roteamento cross-server (`MessagingService` / cotas) para canais de organização, facção, privado e global sem exceder limites do Roblox.
- Configuração técnica de áudio espacial/proximidade compatível com os recursos oficiais de voz do Roblox.

---

## 13. Critérios de Aceitação da Futura Implementação

1. Todos os 6 canais contextuais (mais o canal de party da `DEC-005`) operam com validação server-side de escopo e filtragem obrigatória da plataforma Roblox.
2. Bloqueio impede comunicações diretas e interações indesejadas entre os usuários envolvidos.
3. Voz funciona exclusivamente quando habilitada e permitida pela plataforma e pelas configurações do usuário.
4. Denúncias e proteções anti-spam operam com registro auditável e sem expor dados sensíveis.

---

## 14. Histórico de Revisão

| Revisão | Data | Resumo das Alterações |
| --- | --- | --- |
| `1.0` | 2026-12-11 | Formalização inicial da decisão de produto `DEC-019` (Comunicação e Ferramentas Sociais). |
