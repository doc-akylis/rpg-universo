# 0001 — Adoção da Toolchain Fixada via Rokit e Fundação sem Knit (Fase 0)

- **Status:** Aceita
- **Data:** 2026-12-07

## 1. Contexto

O projeto `rpg-universo` será desenvolvido em Luau para o motor Roblox, prioritariamente no Antigravity IDE (Windows) com auxílio contínuo de agentes de IA, utilizando Roblox Studio como ambiente complementar de sincronização, validação visual/física e testes de integração. Na inspeção inicial do ambiente local, verificou-se a presença de um shim legado de `aftman` sem configuração ativa e ausência das demais ferramentas de formatação, análise estática, gerenciamento de pacotes e execução standalone.

## 2. Problema

É necessário estabelecer uma infraestrutura reproduzível, auditável e sustentável para versionar ferramentas CLI, gerenciar bibliotecas Luau futuras e manter código modular sem depender de frameworks arquivados ou instalações manuais inconsistentes entre máquina local e CI.

## 3. Alternativas

1. **Instalação manual global de cada CLI (Rojo, Wally, StyLua, Selene, Lune):**
   - *Prós:* não exige gerenciador adicional.
   - *Contras:* alta divergência de versões entre máquinas e GitHub Actions; difícil reprodutibilidade.
2. **Uso do Aftman legado:**
   - *Prós:* já estava presente no ambiente local.
   - *Contras:* suplantado oficialmente pelo Rokit no ecossistema Rojo; menor manutenção e recursos inferiores.
3. **Adoção do Knit como framework central:**
   - *Prós:* convenções conhecidas em projetos antigos de Roblox.
   - *Contras:* repositório oficial arquivado, sem manutenção ativa, gerando acoplamento estrutural desnecessário.
4. **Rokit com versões fixadas (`rokit.toml`) + Wally sob demanda sem Knit:**
   - *Prós:* gerenciador moderno mantido por `rojo-rbx`, versões fixadas reproduzíveis no local e no CI, separação modular limpa em Luau estrito (`--!strict`).
   - *Contras:* exige ajuste de precedência no `PATH` do usuário quando `.aftman\bin` já existe localmente.

## 4. Decisão

Adotar **Rokit `1.2.0`** com `rokit.toml` fixando `rojo@7.7.1`, `wally@0.3.2`, `stylua@2.6.0`, `selene@0.33.0` e `lune@0.11.2`, utilizando **Wally** apenas para pacotes individualmente auditados em fases futuras e **proibindo a adoção do Knit** como framework central.

## 5. Justificativa

O Rokit garante paridade exata entre desenvolvimento local e GitHub Actions com verificação de confiança explícita (`rokit trust`). Evitar o Knit impede dependência de projeto arquivado e mantém a arquitetura aberta para módulos pequenos, coesos e fortemente tipados em Luau.

## 6. Consequências

- **Positivas:** ambiente 100% reproduzível, validação automatizada de estilo/lint/testes no CI e ausência de acoplamento a framework legado.
- **Trade-offs:** novos contribuidores devem instalar o Rokit e rodar `rokit install`; no ambiente local atual foi necessário posicionar `%USERPROFILE%\.rokit\bin` antes de `%USERPROFILE%\.aftman\bin` no `PATH` do usuário (mantendo o Aftman intacto).

## 7. Sistemas Afetados

- `rokit.toml`, `wally.toml`, `default.project.json`, `selene.toml`, `.stylua.toml`, `.luaurc`
- `.github/workflows/validate.yml` e `.github/workflows/build.yml`
- `tools/validation/validate_repo.luau` e `tests/unit/environment_smoke.luau`
- `docs/DEPENDENCIES.md` e `docs/ARCHITECTURE.md`
