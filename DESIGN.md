---
name: VTES
description: Bancada escura de montagem de decks de Vampire - The Eternal Struggle; laranja só onde há decisão.
colors:
  graphite-canvas: "#0d0d0e"
  graphite-surface: "#141416"
  graphite-raised: "#1c1c1f"
  graphite-lit: "#242428"
  hairline: "#26262a"
  hairline-strong: "#38383e"
  control-edge: "#6d6d71"
  tangerine: "#ff5a1f"
  tangerine-lit: "#ff6e38"
  chalk: "#f4f4f6"
  pencil: "#a1a1aa"
  slate-label: "#8a8a93"
  ink-on-tangerine: "#0d0d0e"
  coral-alert: "#f87171"
  mint-confirm: "#4ade80"
  amber-notice: "#fbbf24"
typography:
  headline:
    fontFamily: "system-ui, -apple-system, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "1.375rem"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.01em"
  title:
    fontFamily: "system-ui, -apple-system, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "1.125rem"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.01em"
  subtitle:
    fontFamily: "system-ui, -apple-system, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "1rem"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.01em"
  body:
    fontFamily: "system-ui, -apple-system, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "0.875rem"
    fontWeight: 400
    lineHeight: 1.5
  small:
    fontFamily: "system-ui, -apple-system, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "0.75rem"
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: "system-ui, -apple-system, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "0.6875rem"
    fontWeight: 600
    letterSpacing: "0.06em"
    fontFeature: "\"tnum\""
  code:
    fontFamily: "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
    fontSize: "0.8125rem"
    fontWeight: 400
rounded:
  xs: "6px"
  sm: "8px"
  lg: "12px"
spacing:
  "1": "4px"
  "2": "8px"
  "3": "12px"
  "4": "16px"
  "6": "24px"
  "8": "32px"
components:
  button-primary:
    backgroundColor: "{colors.tangerine}"
    textColor: "{colors.ink-on-tangerine}"
    rounded: "{rounded.sm}"
    padding: "0 16px"
    height: "2.5rem"
  button-primary-hover:
    backgroundColor: "{colors.tangerine-lit}"
    textColor: "{colors.ink-on-tangerine}"
  button-secondary:
    backgroundColor: "{colors.graphite-raised}"
    textColor: "{colors.chalk}"
    rounded: "{rounded.sm}"
    padding: "0 16px"
    height: "2.5rem"
  button-secondary-hover:
    backgroundColor: "{colors.graphite-lit}"
    textColor: "{colors.chalk}"
  input:
    backgroundColor: "{colors.graphite-raised}"
    textColor: "{colors.chalk}"
    rounded: "{rounded.sm}"
    padding: "0 12px"
    height: "2.5rem"
  flash:
    backgroundColor: "{colors.graphite-surface}"
    rounded: "{rounded.sm}"
    padding: "12px 16px"
  nav-bar:
    backgroundColor: "{colors.graphite-surface}"
    textColor: "{colors.pencil}"
    height: "56px"
    padding: "0 24px"
---

# Design System: VTES

<!-- Linguagem qualitativa (nome-guia, nomes das cores, filosofia de elevação e de componentes): proposta do Designer na T14, aprovada pelo usuário no UAT em 2026-12-14 (pergunta P3). Os valores do frontmatter são os de app/assets/stylesheets/tokens.css e não dependem dessa revisão. -->

## Overview

**Creative North Star: "A Bancada de Montagem"**

O VTES é uma bancada de trabalho para quem monta decks à noite, em sessões longas: a carta, a coleção e o deck ficam lado a lado, em tabelas densas sobre grafite. Nada disputa a atenção com o conteúdo. A superfície é chapada, as camadas se separam por fios de 1px e o texto claro carrega a leitura.

A cor tem uma só tarefa: marcar decisão. O laranja mandarina aparece na ação principal da página (no máximo uma), no contorno de foco e no traço que marca onde você está. As cores de estado (coral, menta, âmbar) só aparecem onde carregam significado. Tudo o mais é grafite e giz.

O sistema recusa o dashboard de cards genérico e o "neon sobre preto" de bordas brilhantes. É CSS puro aplicado por elemento sobre o markup semântico, com tema só escuro e a pilha de fontes do sistema.

**Key Characteristics:**
- Grafite chapado em quatro degraus, separado por fios de 1px, sem sombra.
- Laranja só na ação principal, no foco e no lugar atual.
- Micro-rótulos em caixa alta e algarismos tabulares nos cabeçalhos de tabela.
- Contraste WCAG 2.2 AA verificado por teste em todos os pares obrigatórios.
- Densidade alta, sem onboarding: o público é pessoal ou um grupo fechado.

## Colors

Paleta contida: quatro degraus de grafite, giz para o texto, um acento mandarina e três cores de estado separadas do acento.

### Primary
- **Mandarina** (#ff5a1f): o botão primário (`.button--primary`), o contorno de foco de 2px, o traço do item atual (`aria-current`), a seleção de texto, o cursor de texto e o checkbox marcado. Nunca em texto corrido nem em superfície grande.
- **Mandarina Acesa** (#ff6e38): o hover do botão primário.
- **Tinta sobre Mandarina** (#0d0d0e): o texto sobre o acento (6,23:1); texto branco sobre o mandarina reprova (3,12:1).

### Neutral
- **Grafite Noturno** (#0d0d0e): o fundo da página (`body`).
- **Grafite de Bancada** (#141416): a barra de navegação e o fundo do flash.
- **Grafite Elevado** (#1c1c1f): campos, selects, botões secundários e `code`.
- **Grafite Aceso** (#242428): o hover do botão secundário.
- **Fio Discreto** (#26262a): divisores de linha de tabela, bordas de `fieldset` e da navegação.
- **Fio Firme** (#38383e): a borda sob o cabeçalho da tabela, a borda da coluna fixada em telas estreitas e a sombra que indica rolagem.
- **Contorno de Controle** (#6d6d71): a borda de campos, selects, checkbox e botões (3:1 ou mais sobre os fundos).
- **Giz** (#f4f4f6): texto principal e links.
- **Lápis** (#a1a1aa): texto secundário, `small`, links da navegação e o hover das bordas de controles.
- **Ardósia de Rótulo** (#8a8a93): cabeçalhos de tabela, `dt`, `legend` e placeholder (4,52:1 ou mais).

### Estado
- **Coral de Alerta** (#f87171): `.flash--alert`, `.error` e o texto do botão que exclui (`button_to` com `method: :delete`).
- **Menta de Confirmação** (#4ade80): `.flash--notice`.
- **Âmbar de Aviso** (#fbbf24): o selo ⚠ de origem TWDA (`.twda-origin-badge`).

### Named Rules
**The Decision Rule.** O mandarina marca só decisão: a única ação principal da página, o foco e o lugar atual. Se um elemento laranja não for nenhum dos três, ele está errado.

**The Separate States Rule.** Estado nunca usa o acento: erro é coral, sucesso é menta, aviso é âmbar.

## Typography

**Body Font:** a pilha do sistema (`system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`), sem fonte web nem download.
**Mono Font:** `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace`, só em `code`.

A tipografia é a do sistema operacional, por decisão do usuário (sem Inter ou Geist). O caráter vem da escala curta, do peso 600 nos títulos e dos micro-rótulos espaçados.

### Hierarchy
- **Headline** (600, 1.375rem, 1.25, -0.01em): o `h1` de cada página, com `text-wrap: balance`.
- **Title** (600, 1.125rem, 1.25, -0.01em): `h2`, as seções (Cripta, Biblioteca, Impressões).
- **Subtitle** (600, 1rem, 1.25, -0.01em): `h3`.
- **Body** (400, 0.875rem, 1.5): o corpo da aplicação e das 5 páginas estáticas; parágrafos e listas limitados a 72ch.
- **Small** (400, 0.75rem): `small`, em Lápis; explicações e detalhes de afinidade.
- **Label** (500–600, 0.6875rem, +0.06em, caixa alta): `th`, `dt` e `legend`, em Ardósia de Rótulo. 0.6875rem (11px) é o piso de todo o sistema.

### Named Rules
**The Rem Floor Rule.** Todo tamanho de fonte é em `rem`, e nenhum fica abaixo de 0.6875rem.

## Layout

Fluxo de documento, sem grid de página. A barra de navegação tem 56px de altura mínima, rola com a página e quebra em linhas quando falta largura. O `main` tem `padding` de 24px × 32px; até 40rem de largura cai para 16px. O ritmo usa a escala de 4px (4, 8, 12, 16, 24, 32px). Títulos têm mais espaço acima (24px) que abaixo (12px).

Tabelas largas não ganham wrapper: quem rola na horizontal é o `main`, e o texto fora da tabela reflui até 320px. Até 40rem:
- as células apertam o recuo lateral para 8px;
- a última coluna de uma tabela com formulário (ações do deck, adicionar à coleção) fica fixada na borda direita, com um fio de 1px;
- uma sombra em Fio Firme aparece na borda do `main` enquanto houver tabela além dela.

## Elevation & Depth

**Plano, camadas por borda.** Não há `box-shadow` de elevação. A profundidade vem dos quatro degraus de grafite e dos fios de 1px. As únicas sombras são funcionais: o anel decorativo de foco dos campos (`0 0 0 3px` em mandarina a 14%) e o fio interno da coluna fixada (`inset 1px 0 0` em Fio Firme).

### Named Rules
**The Hairline Rule.** Uma camada se separa da outra por um fio de 1px ou por um degrau de grafite, nunca por sombra.

## Shapes

Cantos discretos: 8px nos controles (campos, botões, flash, atalho "Pular para o conteúdo"), 12px nos `fieldset` e 6px em `code`. Não há pílulas nem cantos vivos.

## Components

### Buttons
Discretos por padrão; só um por página fala alto.
- **Secundário** (`button`, `input[type=submit]`): Grafite Elevado, borda de 1px em Contorno de Controle, texto Giz 500, altura de 2.5rem, recuo de 16px, canto de 8px. No hover, o fundo vira Grafite Aceso e a borda vira Lápis. Desabilitado: texto Ardósia e cursor `not-allowed`.
- **Primário** (`.button--primary`): Mandarina com Tinta sobre Mandarina, peso 600, borda transparente (que reaparece em `forced-colors`). Hover em Mandarina Acesa. No máximo um por página, e nenhum em página sem formulário principal.
- **Destrutivo**: o secundário com texto Coral, aplicado por seletor a todo `button_to` com `method: :delete`. Isso inclui o "Cancelar" da importação da coleção, porque ele descarta o rascunho.

### Inputs
Campos, selects e textarea em Grafite Elevado, borda de 1px em Contorno de Controle, altura de 2.5rem e canto de 8px. No hover, a borda vira Lápis. No foco, a borda vira Mandarina e ganha o anel decorativo de 3px. O indicador real é o contorno de foco do sistema. E-mail e senha têm 20rem de largura. O checkbox é nativo, com 20px e `accent-color` mandarina. Um `label` que envolve o seu controle vira `inline-flex` e nunca se separa dele numa quebra de linha.

### Navigation
A barra fica em Grafite de Bancada com fio inferior. "VTES" vem primeiro, em peso 700. Os demais links ficam em Lápis, sem sublinhado, com 2.5rem de altura.

### Signature Component: o traço do lugar atual
O item com `aria-current` (`"page"` na página exata, `"true"` na seção; na barra e nas abas Cripta/Biblioteca) ganha texto Giz, peso 600 e um traço inferior de 2px em Mandarina. Forma e peso marcam o lugar, não só a cor. Em `forced-colors`, o traço usa `Highlight`.

### Tables
`border-collapse`, algarismos tabulares, cabeçalho em micro-rótulo sobre o Fio Firme, linhas separadas pelo Fio Discreto, `vertical-align: top` e quebra de palavra longa dentro da célula. Formulários dentro de células ficam lado a lado.

### Feedback
- `.flash`: Grafite de Bancada, borda de 1px em volta toda na cor do estado (sem barra lateral), canto de 8px, largura máxima de 72ch.
- `.error`: texto Coral.
- `.twda-origin-badge`: o glifo ⚠ em Âmbar, com área de 24×24px.

### Links
Giz sublinhado, com afastamento de 0,2em; no hover viram Mandarina. Links de ação vizinhos num parágrafo ganham 12px entre si.

## Do's and Don'ts

### Do:
- **Do** usar Mandarina (#ff5a1f) só na ação principal (`.button--primary`, no máximo uma por página), no contorno de foco de 2px com afastamento de 2px e no traço de 2px do `aria-current`.
- **Do** escrever texto sobre o acento em Tinta sobre Mandarina (#0d0d0e).
- **Do** separar camadas com fios de 1px (#26262a, #38383e) e degraus de grafite.
- **Do** manter todo tamanho de fonte em `rem`, com corpo de 0.875rem e piso de 0.6875rem.
- **Do** manter cada par de contraste coberto por `test/integration/design_tokens_contrast_test.rb`. Ao mudar um token, atualizar também as 5 cópias em `public/*.html`.
- **Do** estilizar por elemento sobre o markup semântico; classes novas só quando o elemento não basta (`.button--primary`, `.flash`, `.error`).

### Don't:
- **Don't** usar sombra de elevação, brilho ou borda neon.
- **Don't** usar o acento para estado (erro, sucesso, aviso) nem em texto corrido.
- **Don't** remover o `outline` de foco sem um substituto que cumpra 2px em Mandarina (`Highlight` em `forced-colors`).
- **Don't** envolver tabela em wrapper nem trocar o `display` dela; a rolagem fica no `main`.
- **Don't** adicionar fonte web, ícone, npm, Sass ou Tailwind.
- **Don't** usar barra lateral grossa em caixa arredondada; use borda completa.
