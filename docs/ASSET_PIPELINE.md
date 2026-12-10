# ASSET_PIPELINE — Pipeline de Produção, Organização e Validação de Assets

Este documento define a organização, ferramentas previstas, etapas de produção e requisitos de licenciamento e rastreabilidade para todos os assets do **`rpg-universo`**.

> **Regra obrigatória:** Não baixar nem importar assets aleatórios de terceiros. Todo asset incorporado ao projeto deve ter origem, licença e propósito documentados.

---

## 1. Diagnóstico de Ferramentas Visuais e de Áudio (Fase 0)

Inspeção realizada na máquina local (Windows 11 Pro x64) durante a Fase 0:

| Ferramenta Planejada | Categoria | Status na Fase 0 | Recomendação |
| --- | --- | --- | --- |
| **Blender** | Modelagem 3D, UV, rigging e animação | **AUSENTE** | Instalar versão LTS oficial (`blender.org`) quando iniciar produção de modelos 3D. |
| **Roblox Blender Plugin** | Exportação/importação de rigs e animações para Roblox | **AUSENTE** | Instalar complemento oficial da Roblox após instalação do Blender. |
| **Blockbench** | Modelagem low-poly / estilizada | **AUSENTE** | Instalar caso a direção de arte definida no GDD adote estética low-poly/blocky. |
| **Krita** | Concept art, pintura digital e texturas 2D | **AUSENTE** | Instalar via site oficial (`krita.org`) para concept art e texturização. |
| **Figma** | UI/UX, HUD, wireframes e ícones | **AUSENTE** (app desktop) | Pode ser utilizado via web ou app desktop oficial quando iniciar design de interface. |
| **Audacity** | Edição e normalização rápida de SFX | **AUSENTE** | Instalar via site oficial (`audacityteam.org`) para edição básica de efeitos sonoros. |
| **REAPER ou LMMS** | Composição musical e mixagem (DAW) | **AUSENTE** | Escolher conforme necessidade da trilha sonora (LMMS é gratuito/open-source; REAPER possui licença acessível). |

*(Nenhuma dessas ferramentas é pré-requisito bloqueante da Fase 0.)*

---

## 2. Estrutura de Diretórios (`assets/`)

```text
assets/
├── concepts/       # Concept arts, moodboards e estudos visuais
├── characters/     # Arquivos-fonte de personagens, roupas e rigs (.blend, .bbmodel, texturas fonte)
├── environments/   # Props, arquitetura, biomas, módulos de cenário e texturas PBR
├── audio/          # Trilhas musicais, ambientes e efeitos sonoros (fontes e masterizações)
├── animations/     # Arquivos-fonte de animações e referências de movimento
├── models/         # Exportações intermediárias revisadas (.fbx, .glb) prontas para importação controlada
└── references/     # Referências visuais organizadas (com registro de origem quando aplicável)
```

> **Atenção sobre tamanho no Git:** arquivos binários pesados (`.blend`, `.wav`, texturas 4K) exigirão avaliação futura de **Git LFS** ou armazenamento externo versionado antes de acumular grandes volumes no repositório.

---

## 3. Fluxo Previsto de Produção

```text
1. Concept Art / Referência
        ↓
2. Modelagem 3D / Criação 2D ou Áudio
        ↓
3. Rigging & Skinning (quando aplicável)
        ↓
4. Animação / Masterização de Áudio
        ↓
5. Otimização (contagem de triângulos, LOD, compressão de texturas/áudio, pivôs e escala)
        ↓
6. Importação controlada no Roblox Studio (ambiente de teste/staging, sem publicação direta)
        ↓
7. Validação no Roblox Studio (escala, colisão, materiais, iluminação, performance e replicação)
```

---

## 4. Formatos Recomendados

| Tipo | Formatos Fonte | Formatos de Importação no Roblox |
| --- | --- | --- |
| Modelos 3D / Rigs | `.blend`, `.bbmodel` | `.fbx`, `.glb` (preferencial para PBR / malhas com rigging) |
| Texturas / UI | `.kra`, `.fig`, `.svg` | `.png` (dimensões potência de 2, ex.: 256, 512, 1024; máximo adequado ao uso) |
| Áudio (SFX / Música) | `.wav`, `.flac`, `.rpp`, `.mmpz` | `.ogg` ou `.mp3` / `.wav` conforme limites do Roblox Studio |
| Animações | `.blend` (com rig compatível R15/Rthro/custom) | `.fbx` importado via Animation Editor / Roblox Blender Plugin |

---

## 5. Rastreabilidade, Licenças e Registro de IDs

Todo asset importado para o Roblox deverá ser catalogado (em tabela/manifesto versionado a ser criado quando houver assets reais) com os seguintes campos obrigatórios:

- **ID Interno:** identificador semântico estável (ex.: `env_tree_oak_01`, `sfx_ui_click_01`).
- **Arquivo Fonte:** caminho em `assets/` ou referência externa controlada.
- **Origem / Autoria:** criação própria, equipe ou biblioteca explicitamente aprovada.
- **Licença:** termos exatos (ex.: Proprietário, CC0, CC-BY 4.0 com atribuição registrada).
- **Roblox Asset ID (`rbxassetid://...`):** preenchido somente após upload autorizado em etapa futura.
- **Status de Validação:** `rascunho`, `otimizado`, `validado_studio`, `aprovado`.
