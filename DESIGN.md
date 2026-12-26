---
name: VTES
description: Bancada escura de montagem de decks de Vampire - The Eternal Struggle; carmesim só onde há decisão.
colors:
  wine-canvas: "#0a0708"
  wine-surface: "#150a0d"
  wine-raised: "#1e1012"
  wine-lit: "#2a1418"
  hairline: "#38080f"
  hairline-strong: "#5b0714"
  control-edge: "#8a6a71"
  crimson: "#ff5e6f"
  crimson-lit: "#ff7a88"
  action-crimson: "#d60f35"
  action-crimson-deep: "#c40025"
  selected-wine: "#3a0b12"
  selected-edge: "#8d051a"
  parchment: "#f3e8d4"
  pencil: "#cdbca5"
  slate-label: "#9a8a79"
  ink-on-crimson: "#0a0708"
  white-on-action: "#ffffff"
  wash-ink: "#ffffff"
  wash-ink-secondary: "#fbf4e8"
  coral-alert: "#ff9a7a"
  brick-danger: "#7a1a14"
  brick-danger-lit: "#8f2018"
  mint-confirm: "#4ade80"
  amber-notice: "#fbbf24"
  library-green: "#4f9f7c"
  crypt-brown: "#89612e"
  type-master: "#a78bfa"
  type-action: "#38bdf8"
  type-political: "#34d399"
  type-modifier: "#fb7185"
  type-combat: "#ff4d6d"
  type-reaction: "#f59e0b"
  type-equipment: "#94a3b8"
  type-retainer: "#f472b6"
  type-ally: "#60a5fa"
typography:
  display:
    fontFamily: "system-ui, -apple-system, \"Segoe UI\", Roboto, \"Helvetica Neue\", Arial, sans-serif"
    fontSize: "1.875rem"
    fontWeight: 700
    lineHeight: 1.25
    letterSpacing: "-0.01em"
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
  md: "10px"
  lg: "12px"
  xl: "16px"
  pill: "9999px"
spacing:
  "1": "4px"
  "2": "8px"
  "3": "12px"
  "4": "16px"
  "6": "24px"
  "8": "32px"
components:
  button-primary:
    backgroundColor: "{colors.action-crimson}"
    textColor: "{colors.white-on-action}"
    rounded: "{rounded.md}"
    padding: "8px 16px"
    height: "2.5rem"
  button-primary-hover:
    backgroundColor: "{colors.action-crimson-deep}"
    textColor: "{colors.white-on-action}"
  button-outline:
    backgroundColor: "{colors.wine-lit}"
    textColor: "{colors.parchment}"
    rounded: "{rounded.md}"
    padding: "8px 16px"
    height: "2.5rem"
  button-outline-hover:
    backgroundColor: "{colors.hairline}"
    textColor: "{colors.parchment}"
  button-destructive:
    backgroundColor: "{colors.brick-danger}"
    textColor: "{colors.white-on-action}"
    rounded: "{rounded.md}"
    padding: "8px 16px"
    height: "2.5rem"
  input:
    backgroundColor: "{colors.wine-raised}"
    textColor: "{colors.parchment}"
    rounded: "{rounded.sm}"
    padding: "8px 12px"
    height: "2.5rem"
  chip:
    backgroundColor: "{colors.wine-raised}"
    textColor: "{colors.pencil}"
    rounded: "{rounded.pill}"
    padding: "4px 16px"
  chip-selected:
    backgroundColor: "{colors.selected-wine}"
    textColor: "{colors.crimson}"
  alert:
    backgroundColor: "{colors.wine-surface}"
    rounded: "{rounded.md}"
    padding: "16px"
  nav-bar:
    backgroundColor: "{colors.wine-surface}"
    textColor: "{colors.pencil}"
    height: "56px"
    padding: "0 24px"
---

# Design System: VTES

<!-- Linguagem qualitativa (nome-guia, nomes das cores, filosofia de elevação e de componentes): proposta do Designer na T14 da v2, aprovada pelo usuário no UAT em 2026-12-14 (pergunta P3), mantida no refinamento da migração para Bootstrap (bootstrap-design-system, S11, 2026-12-15). Os valores do frontmatter são os de app/assets/stylesheets/tokens.css, repetidos como literais em app/assets/stylesheets/_bootstrap_variables.scss. -->

## Overview

**Creative North Star: "A Bancada de Montagem"**

O VTES é uma bancada de trabalho para quem monta decks à noite, em sessões longas: a carta, a coleção e o deck ficam lado a lado, em tabelas densas sobre vinho. Nada disputa a atenção com o conteúdo. A superfície é chapada, as camadas se separam por fios de 1px e o texto claro carrega a leitura.

A cor tem uma só tarefa: marcar decisão. O carmesim aparece na ação principal da página (no máximo uma), no contorno de foco e no traço que marca onde você está. As cores de estado (coral, menta, âmbar) só aparecem onde carregam significado. Tudo o mais é vinho e pergaminho.

O sistema recusa o dashboard de cards genérico e o "neon sobre preto" de bordas brilhantes. É Bootstrap 5.3 (gem `bootstrap`) compilado de Sass pelo `dartsass-rails`, com o tema escuro ligado por `data-bs-theme="dark"` no `<html>` e as variáveis do Bootstrap alimentadas pelos tokens do app. Os componentes reutilizáveis são ViewComponents em `app/shared/components` e os partials compartilhados ficam em `app/shared/partials`. A pilha de fontes é a do sistema.

**Key Characteristics:**
- Vinho chapado em quatro degraus, separado por fios de 1px, sem sombra.
- Carmesim só na ação principal, no foco e no lugar atual.
- Micro-rótulos em caixa alta e algarismos tabulares nos cabeçalhos de tabela.
- Contraste WCAG 2.2 AA verificado por teste em todos os pares obrigatórios.
- Densidade alta, sem onboarding: o público é pessoal ou um grupo fechado.

## Colors

Paleta contida: quatro degraus de vinho, pergaminho para o texto, um acento carmesim com o seu preenchimento de ação e três cores de estado separadas do acento.

**Onde os valores moram.** `app/assets/stylesheets/tokens.css` é a fonte das custom properties (`--bg-*`, `--text-*`, `--accent-*` etc.), lidas pelas parciais do app. `app/assets/stylesheets/_bootstrap_variables.scss` repete cada valor como literal Sass (as funções de cor do Bootstrap precisam de cores reais, não de `var()`), com o nome do token em comentário; `test/integration/design_tokens_contrast_test.rb` falha se um literal divergir do token. O mapeamento principal:

| Token (`tokens.css`) | Variável Sass | Saída no tema escuro |
| --- | --- | --- |
| `--bg-canvas` | `$body-bg-dark` | `--bs-body-bg` |
| `--bg-surface` | `$body-secondary-bg-dark` | `--bs-secondary-bg` (barra, sidebar, alertas) |
| `--bg-surface-elevated` | `$body-tertiary-bg-dark`, `$input-bg` | `--bs-tertiary-bg`, fundo de campo |
| `--bg-surface-hover` | `$secondary`, `$table-hover-bg` | `.btn-secondary`, `--bs-table-hover-bg` |
| `--border-subtle` | `$border-color-dark` | `--bs-border-color` |
| `--border-control` | `$input-border-color` | borda de `.form-control`/`.form-select` (só borda, nunca texto) |
| `--accent-primary` | `$link-color-dark`, `$focus-ring-color`, `$input-focus-border-color` | `--bs-link-color`, borda de campo em foco |
| `--accent-primary-hover` | `$link-hover-color-dark` | `--bs-link-hover-color` |
| `--action-primary` | `$primary` | `.btn-primary` |
| `--text-primary` / `--text-secondary` / `--text-muted` | `$body-color-dark` / `$body-secondary-color-dark` / `$body-tertiary-color-dark` | `--bs-body-color` / `--bs-secondary-color` / `--bs-tertiary-color` |
| `--text-on-action` / `--text-on-accent` | `$color-contrast-light` / `$color-contrast-dark` | texto calculado sobre as cores do tema |
| `--danger` / `--success` / `--warning` | `$danger` / `$success` / `$warning` | `.alert-*`, `.text-*` |
| `--library-mid` / `--crypt-mid` | `$library-mid` / `$crypt-mid` (em `$theme-colors`) | `.text-bg-library`, `.border-crypt`, `--bs-library` |

Tokens sem equivalente no Bootstrap (`--selected-*`, `--action-primary-hover`, `--page-*`, `--panel-*`, `--text-on-wash*`, `--kind-*`) ficam como custom properties e entram nos componentes do Bootstrap por `--bs-*` em `_bootstrap_theme.scss`.

### Primary
- **Carmesim** (#ff5e6f): o contorno de foco de 2px, o traço do item atual (`aria-current`), a borda do campo em foco, o texto do chip marcado, a seleção e o cursor de texto e o hover dos links fora de `main`. Nunca em texto corrido nem em superfície grande.
- **Carmesim Acesa** (#ff7a88): só `--bs-link-hover-color` do Bootstrap (`$link-hover-color-dark`); nenhuma regra do app a usa hoje.
- **Ação Carmesim** (#d60f35, hover e ativo em **Ação Profunda** #c40025): o preenchimento do `.btn-primary`, com **Branco de Ação** (#ffffff) por cima (5,28:1 e 6,22:1). O acento claro fica para foco, sublinhado, ícones e chips marcados.
- **Tinta sobre Carmesim** (#0a0708): o texto sobre o acento claro (6,77:1); texto branco sobre o acento claro reprova (2,97:1).
- **Vinho Selecionado** (#3a0b12) com **Fio Selecionado** (#8d051a): o fundo e a borda do chip marcado e da aba atual de `.nav-tabs`.

### Neutral
- **Vinho Noturno** (#0a0708): o fundo chapado da página em `forced-colors` e `prefers-contrast: more`, e o halo de 6px do foco em `main`. Fora deles, o `body` pinta o gradiente do usuário (`--page-gradient`, verde-água no canto superior esquerdo até marrom no inferior direito, sobre `#161914`). O texto de `main` sobre o gradiente usa **Tinta de Lavagem** (#ffffff) e **Tinta de Lavagem Secundária** (#fbf4e8), nunca o mudo; as caixas de filtro levam o vidro do usuário (`--panel-tint` sobre `--panel-floor` preto 0,78).
- **Vinho de Bancada** (#150a0d): a barra de navegação, a sidebar, o rodapé e o fundo dos alertas e do botão destrutivo.
- **Vinho Elevado** (#1e1012): campos, selects e chips.
- **Vinho Aceso** (#2a1418): o preenchimento neutro de botões, chips, links da paginação, abas e do "Histórico" (`.btn-secondary`), e o hover de linhas de tabela.
- **Fio Discreto** (#38080f): divisores de linha de tabela, bordas da navegação e das abas.
- **Fio Firme** (#5b0714): a borda sob o cabeçalho da tabela, a borda da coluna fixada em telas estreitas e a sombra que indica rolagem.
- **Contorno de Controle** (#8a6a71): a borda de campos, selects e checkbox (3:1 ou mais sobre os fundos); as caixas (`.card`, `.filter-group`) e os cabeçalhos de tabela mantêm as bordas, só controles com cara de botão ficam sem contorno em repouso.
- **Pergaminho** (#f3e8d4): texto principal dentro de caixas e o texto do hover.
- **Lápis** (#cdbca5): texto secundário, `.form-label`, `small`, links da barra e da sidebar, e a borda das caixas de filtro.
- **Ardósia de Rótulo** (#9a8a79): cabeçalhos de tabela, `dt`, `legend` e placeholder (5,19:1 ou mais).

### Estado
- **Coral de Alerta** (#ff9a7a): `.alert-danger`, `.error` (o `.btn-danger` não usa o coral: tem o Tijolo de Perigo).
- **Menta de Confirmação** (#4ade80): `.alert-success`.
- **Âmbar de Aviso** (#fbbf24): o selo ⚠ de origem TWDA (`.twda-origin-badge`).

### Lados do jogo
- **Verde da Biblioteca** (#4f9f7c) e **Marrom da Cripta** (#89612e): cores de tema do Bootstrap (`library`, `crypt`), usadas por `.border-library`/`.border-crypt` nos atalhos da landing e por `BadgeComponent` com `tone:`. As variantes escuras e claras (`--library-*`, `--crypt-*`, `--kind-*`) seguem como custom properties do tema por tipo.

### Named Rules
**The Decision Rule.** O carmesim marca só decisão: a única ação principal da página, o foco e o lugar atual. Se um elemento carmesim não for nenhum dos três, ele está errado. Exceção do tema por tipo (decisão do usuário de 2026-12-14): no catálogo e na página da carta (`body[data-kind]`), o lugar atual na sidebar, os chips marcados, as bordas e legendas das caixas de filtro e o cabeçalho e o hover da tabela usam o verde da biblioteca ou o marrom da cripta (`--kind-dark`, `--kind-light`); a ação principal e o contorno de foco continuam carmesim.

**The Card Type Rule.** As nove cores `--type-*` marcam só o tipo da carta de biblioteca (barra de distribuição, ícones das pílulas, dos painéis e das linhas do detalhe de deck); o texto ao lado continua dizendo o tipo (LAY-23).

**The Separate States Rule.** Estado nunca usa o acento: erro é coral, sucesso é menta, aviso é âmbar.

## Typography

**Body Font:** a pilha do sistema (`system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`), em `$font-family-sans-serif`, sem fonte web nem download.
**Mono Font:** `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` (`$font-family-monospace`), só em `code`.

A tipografia é a do sistema operacional, por decisão do usuário (sem Inter ou Geist). O caráter vem da escala curta, do peso 600 nos títulos e dos micro-rótulos espaçados. O corpo do Bootstrap é `$font-size-base` 0.875rem e o pequeno, `$font-size-sm` 0.75rem. Os títulos herdam a cor do contexto (`$headings-color-dark: inherit`): Tinta de Lavagem sobre o gradiente, Pergaminho dentro de caixas.

### Hierarchy
- **Display** (700, 1.875rem, 1.25, -0.01em): o `h1` das telas redesenhadas (`.page-title`, `--text-2xl`): precon, TWDA, coleção, decks e novo deck.
- **Headline** (600, 1.375rem, 1.25, -0.01em): o `h1` das demais páginas, com `text-wrap: balance`.
- **Title** (600, 1.125rem, 1.25, -0.01em): `h2`, as seções (Cripta, Biblioteca, Impressões).
- **Subtitle** (600, 1rem, 1.25, -0.01em): `h3`.
- **Body** (400, 0.875rem, 1.5): o corpo da aplicação; parágrafos e listas limitados a 72ch.
- **Small** (400, 0.75rem): `small` e `.form-label`, em Lápis; explicações e detalhes de afinidade.
- **Label** (500–600, 0.6875rem, +0.06em, caixa alta): `th`, `dt` e `legend`, em Ardósia de Rótulo; também os rótulos dos cartões de atributo (`dt`) e dos badges do detalhe de deck (`.deck-detail-badge-label`), pela mesma regra (LRF-28, AD-051). 0.6875rem (11px) é o piso de todo o sistema.

### Named Rules
**The Rem Floor Rule.** Todo tamanho de fonte é em `rem`, e nenhum fica abaixo de 0.6875rem.

## Layout

Fluxo de documento. A barra de navegação (`nav.navbar.sticky-top`) tem 56px de altura mínima e fica presa ao topo; abaixo de 40rem os links rolam na horizontal sem quebrar. A sidebar (`aside#sidebar.offcanvas-start`, até 18rem) fica ao lado do `main` a partir de 48rem e recolhe pelo gatilho da barra; abaixo de 48rem, com JS, vira uma folha (`.offcanvas-md`) que abre por cima da página. O rodapé é fixo e compacto. O `main` tem `padding` de 24px × 32px; até 40rem cai para 16px. O ritmo usa a escala de 4px (4, 8, 12, 16, 24, 32px; `$spacer` 1rem para os utilitários `.p-*`, `.gap-*`). Títulos têm mais espaço acima (24px) que abaixo (12px).

**Barra do breadcrumb** (`.page-bar`, LRF-24, decisão do usuário de 2026-12-16): em toda página com trilha, o layout põe uma barra logo abaixo da barra de navegação, só sobre a coluna de conteúdo (área `crumbs` da grade do `body`, ao lado da sidebar a partir de 48rem; largura total com a sidebar recolhida ou abaixo de 48rem; LRF-26, AD-050), presa ao topo com `top: var(--bar-height)` e altura de uma linha (`--crumbs-height`, 44px), em Vinho de Bancada com fio inferior. Ela leva o breadcrumb e, à direita, as ações da página (ID e decks vencedores da carta, copiar o deck vencedor); trilha longa rola na horizontal sem crescer a barra. A sidebar ocupa toda a altura abaixo da barra de navegação, ao lado da trilha e do conteúdo. A partir de 48rem o estado final da sidebar está no CSS de `.sidebar` (sem o cabeçalho "Fechar menu" e sem rolagem extra), sem esperar o `sidebar_controller` acrescentar `offcanvas-md` (LRF-27). Os itens, a casa incluída, ficam centrados na mesma linha (`align-items: center`).

**Moldura de detalhe** (`content_for :page_frame, "lean"`: detalhe de carta, de precon e de deck vencedor; decisões do usuário de 2026-12-15 e 2026-12-16 em `layout-refinements`, AD-049): a moldura do app inteira (barra de navegação, sidebar responsiva com o seu gatilho e rodapé), com o conteúdo do `main` centrado em até 66rem. Nela o rodapé legal segue o conteúdo, no fluxo, em vez de ficar preso sobre a janela; o `body` tem no mínimo uma janela mais o rodapé, e a sidebar presa ocupa a janela menos a barra de navegação. O título do detalhe fica no degrau Headline; ao lado dele, os badges (o ID da carta por último) formam um grupo (`.card-detail-badges`) em `--text-xs`, com 4px entre si e 6px de recuo, para que os cinco badges da carta de cripta caibam na linha do nome a 1344px (decisão do usuário: badges ao lado do nome); sem espaço, o grupo desce inteiro para a linha de baixo em vez de deixar o ID sozinho. As duas colunas da carta ficam a 24px uma da outra. As listagens não usam esta moldura. Na página da carta, a capacidade no selo do título é uma pílula com o preenchimento de `.btn-primary` (`BadgeComponent` padrão), exceção à Decision Rule pedida pelo usuário.

Tabelas (`.table.table-hover`, largura automática, sem fundo) não ganham wrapper: quem rola na horizontal é o `main`, e o texto fora da tabela reflui até 320px. Até 40rem:
- as células apertam o recuo lateral para 8px;
- a última coluna de uma tabela com formulário (ações do deck, adicionar à coleção) fica fixada na borda direita, com um fio de 1px;
- uma sombra em Fio Firme aparece na borda do `main` enquanto houver tabela além dela.

## Elevation & Depth

**Plano, camadas por borda, com uma exceção pedida pelo usuário (2026-12-14):** as caixas de filtro (`.card.filter-group`, `.card.filter-box`) levam a sombra `--box-shadow`, e as da TWDA também `backdrop-filter: blur(24px)` a partir de 48rem. O foco em `main` ganha um halo Vinho Noturno de 6px em volta do contorno carmesim. Fora disso não há `box-shadow` de elevação: o anel translúcido de foco do Bootstrap está desligado (`$focus-ring-width: 0`). A profundidade vem dos quatro degraus de vinho e dos fios de 1px. A única outra sombra é funcional: o fio interno da coluna fixada (`inset 1px 0 0` em Fio Firme).

### Named Rules
**The Hairline Rule.** Uma camada se separa da outra por um fio de 1px ou por um degrau de vinho, nunca por sombra.

## Shapes

Cantos discretos: 8px nos campos e no atalho "Pular para o conteúdo" (`$input-border-radius`, `$border-radius-sm`), 10px nos botões e alertas (`$border-radius`), 12px nos atalhos da landing (`$border-radius-lg`), 16px nas caixas de filtro (`$border-radius-xl`) e 6px em `code`. A pílula (`$border-radius-pill`) fica só para os chips de filtro e a legenda das caixas de filtro. Não há cantos vivos.

## Components

Os componentes são ViewComponents em `app/shared/components` (namespace `Components`, base `Components::ApplicationComponent`, que rejeita variante desconhecida com `ArgumentError`), cada um com teste em `test/components` e preview em `test/components/previews`. Os partials compartilhados ficam em `app/shared/partials` e são chamados por `render "partials/<nome>"`: `_sidebar`, `_account_card`, `_account_menu`, `_table`, `_legal` e `_deck_views` (os modos de exibição de um deck).

| Componente | Bootstrap | Uso |
| --- | --- | --- |
| `ButtonComponent` | `.btn` + `primary`, `secondary`, `outline`, `ghost`, `destructive`; `sm`, `default`, `lg` | botão ou link com cara de botão; `icon:` põe o ícone de ação antes do texto, que segue como nome acessível, e o botão só com ícone exige `aria-label` e `title` (senão `ArgumentError`) |
| `IconComponent` | `svg.icon.icon-<nome>` inline em `currentColor` | ícone de ação decorativo (`aria-hidden`, `focusable="false"`) dos arquivos de `app/assets/icons`; nome fora da pasta levanta `ArgumentError`; fora do `ButtonComponent`, `action_label(ícone, texto)` monta ícone + texto de `button_to` e botões de formulário |
| `KrcgIconComponent` | `svg.icon.icon-krcg.icon-krcg--<kind>` inline em `currentColor` | ícone KRCG de disciplina (`discipline`) ou tipo de carta (`card_type`) dos arquivos de `app/assets/krcg`; decorativo ao lado do texto, `role="img"` com `aria-label` quando recebe rótulo; sem arquivo devolve `nil` e a view mostra só o texto |
| `BadgeComponent` | `.badge`, `tone: :library`/`:crypt` | rótulo curto, nunca controle |
| `CardComponent` | `.card` com `with_header`, `with_body`, `with_footer` | atalhos da landing, caixas |
| `FormFieldComponent` | `.form-label` + `.form-control` | campo com rótulo, descrição e erro |
| `NavTabsComponent` | `.nav-tabs` ou `.nav-pills` | filtro de status da importação |
| `PaginationComponent` | `.pagination` | anterior e próxima, preenchidos como os botões; a página atual em Vinho Selecionado com texto Carmesim |
| `ToggleChipComponent`, `ToggleGroupComponent`, `FilterGroupComponent` | `.btn-check` + `.btn`, `.btn-group`, `fieldset.card` | chips de filtro sobre inputs nativos |
| `BreadcrumbComponent` | `.breadcrumb` em `nav[aria-label=Trilha]` | trilha de toda página do app, chamada por `breadcrumb(...)` e mostrada pelo layout em `.page-bar`: casa ("Início") ligada à home, ancestrais com link e o item atual com `aria-current="page"`; substitui o "Voltar" dos detalhes |
| `DeckDetailComponent` | `.badge` + `dl` + `ul` | detalhe de uma lista de deck (deck vencedor e precon): título, badges no estilo da carta, resumo em cartões de atributo e listas de cripta e biblioteca no formato da TWDA, com o tipo de cada carta em badge |
| `DeckSectionComponent` | `.card` + `dl` + `ul` | uma lista do deck (cripta ou biblioteca), extraída do detalhe de precon e TWDA e usada também pela página do deck: título com colchete, descrição, resumos, barra e pílulas de tipo, grupos por tipo e linhas com o botão de prévia; as ações da linha (`actions`) entram no lugar da quantidade |
| `DistributionComponent` | `.deck-detail-distribution` + `svg` + `ul` | distribuição em barra: título, barra segmentada proporcional às cópias e, por item, nome, cópias e percentual sobre a seção (pode somar mais de 100%), com ícone KRCG ou glifo de clã; nenhum item é controle. Cores `deck-type--*` para tipo e `deck-tone--1` a `9` por posição para o resto, sem token novo; um bloco no lugar da legenda recebe as pílulas de tipo da biblioteca; `note:` põe ao lado do título “N ocorrências · P%”, com a soma das cópias sobre o total da seção |
| `StatBoxComponent` | `section.stat-box` + `.deck-tile` + `.stat-badge` | caixa de números de “Estatísticas” e de “Meu estilo”: ladrilho com ícone, título e badges no cabeçalho (o total da seção em badge, não entre colchetes; a capacidade média no selo `.deck-line-capacity`), um texto de apoio mudo opcional e o conteúdo abaixo; quadros `.stat-tile` e distribuições dentro dela; nunca é controle |
| `CardPreviewComponent` | `.card` + `template` | o painel de prévia da carta e um `template` por carta, com rodapé de rótulo e valor ("Cópias no deck", "Presença TWDA"); abre na imagem local e um botão só de ícone (`arrow-repeat`, `aria-pressed`) a troca pelo texto da carta, sem imagem abre só no texto; fecha ao sair do link e do painel; só existe com entradas e depende do `data-controller="card-preview"` da página |
| `DisciplineChipComponent` | `.btn-check` + `.btn` | um chip por disciplina que alterna não selecionado → básico → superior (`discipline_chip_controller.js`); um checkbox nativo por nível que os dados têm, só o atual visível; o estado vai em texto oculto. Sem `param`, pílula só de leitura de um nível (página da carta) |

### Buttons
Todos os botões são preenchidos, sem contorno em repouso (a borda de 1px é `transparent`; o contorno de foco de teclado fica). Altura de 2.5rem (32px no `sm`), recuo de 16px, canto de 10px, peso 500. Só um por página fala alto.
- **Primário** (`.btn-primary`): Ação Carmesim com Branco de Ação, peso 600. Hover e ativo em Ação Profunda. É só a ação principal da página, no máximo um, e nenhum em página sem formulário principal.
- **Neutro** (`.btn-secondary`): Vinho Aceso com texto Pergaminho; hover em Fio Discreto. É toda outra ação não destrutiva; as variantes `secondary`, `outline` e `ghost` do `ButtonComponent` usam este preenchimento (a ação "ghost" não é mais transparente). `.btn-link` fica só no gatilho do menu de conta da navbar, que continua link.
- **Destrutivo** (`.btn-danger`): Tijolo de Perigo (`--danger-fill`) com texto Branco de Ação (10,6:1; hover `--danger-fill-hover`, 8,8:1), diferente do neutro e do carmim de ação. Inclui o "Cancelar" da importação da coleção, porque ele descarta o rascunho, e o "Remover" da correção de estratégia.

### Inputs
`.form-control` e `.form-select` em Vinho Elevado, borda de 1px em Contorno de Controle, altura de 2.5rem, recuo de 8px × 12px e canto de 8px. No foco, a borda vira Carmesim e o indicador é o contorno de foco de 2px. `.form-label` fica acima do campo, em Lápis 0.75rem peso 500. Placeholder em Ardósia de Rótulo. E-mail e senha têm 20rem de largura. O checkbox (`.form-check-input`) tem 20px. Sem JS, todo controle continua um `input` nativo.

### Chips
Pílulas sobre inputs nativos (`input.btn-check` + `label.btn.btn-secondary`), preenchidas e sem contorno: em repouso o neutro de `.btn-secondary` (Vinho Aceso, texto Pergaminho, peso do corpo); no hover, Fio Discreto. Marcado: Vinho Selecionado com texto Carmesim peso 600 e a borda na cor do próprio fundo (verde ou marrom do lado no tema por tipo), nunca o carmim de ação. As abas de `NavTabsComponent` seguem o mesmo par no ativo. Em `forced-colors`, o marcado ganha borda de 2px em `Highlight`. Na landing, os dois lados formam um grupo segmentado (`.btn-group`). Os selos de total ("N cartas", "N decks") usam `.deck-badge`: Vinho Selecionado, texto Carmesim e borda Fio Selecionado de 1px, sem `border-secondary` nem `text-body`.

### Navigation
A barra (`nav.navbar.sticky-top.bg-body-secondary`) fica em Vinho de Bancada com fio inferior. A marca (moeda + "VTES") vem primeiro, em peso 700; depois o gatilho da sidebar (`ButtonComponent` outline `sm`, com `aria-controls`, `aria-expanded`) e os links `.nav-link` em Lápis, sem sublinhado, com 2.5rem de altura. A sidebar (`partials/_sidebar`) tem os grupos Cartas (Biblioteca, Cripta), Decks (Precons, Vencedores) e, só logado, Inventário (Minha coleção, Meus decks) em `.nav.flex-column`, com títulos de grupo em caixa alta, peso 700 e `--text-sm`; o seu comportamento (recolher, abrir como folha, foco preso, `inert` nos irmãos, Esc e clique fora) é só do `sidebar_controller.js`, sem o JS de Offcanvas do Bootstrap. O fim da barra é o `partials/_account_menu`: para visitante, o grupo "Conta" (`role="group"` com `aria-label`) só com os links `.nav-link` "Entrar" e "Cadastrar", sem dado de conta; logado, o dropdown de conta (`.dropdown.user-menu`, marcação do Bootstrap aberta e fechada só pelo `dropdown_controller.js`, sem o JS de Dropdown): o gatilho é um `button` `.nav-link` com o avatar de 40×40 ou as iniciais, o nome visível só a partir de `xl`, 75rem (`.user-menu-label`) e o nome acessível em `aria-label` ("Menu da conta de <nome>"), com `aria-expanded` e `aria-controls`; o painel `#account-menu` (`.dropdown-menu-end`, começa `hidden`) tem o cabeçalho em `--bg-canvas` com o avatar de 64×64 (`/account/avatar/menu`) ou as iniciais em 4rem, "nome - papel" e "Membro desde", o corpo com "Minha coleção" e "Meus decks" (`.dropdown-item`, `aria-current` marcado por peso e sublinhado carmesim) e o rodapé com "Perfil" e "Sair" (`button_to` DELETE `/session`), ambos `btn-outline-secondary btn-sm`. Esc fecha e devolve o foco ao gatilho sem fechar a sidebar; clique fora fecha. Na sidebar, acima de Início e fora das listas `.nav.flex-column`, o card de conta (`partials/_account_card`, `.account-card`, grupo "Conta" sem título) aparece só para quem está logado e é uma linha escura em `--bg-canvas`: a foto de 40×40 (`avatar_tag`, `.avatar-photo` com `object-fit: cover`, `alt` vazio, servida pela rota privada `/account/avatar/sidebar`) ou, sem foto processável, as iniciais num círculo (`.avatar-initials`, decorativo); o nome em destaque, o papel (Administrador, Moderador ou Usuário), "Membro desde <mês de ano>" e "Sair" no mesmo `button_to` cinza outline. Sem estrela, recado ou horário relativo. Para visitante não há card nem "Entrar"/"Cadastrar" na sidebar, que começa em Início; esses links ficam só na barra.

Exceção à regra de não adicionar ícones (decisão do usuário de 2026-12-16, `layout-refinements`, Q1 do LRF-22): a casa do breadcrumb é o ícone "house" do Bootstrap Icons (MIT), inline e decorativo (`icon_house`, `aria-hidden`), da mesma origem do `icon_list` do gatilho da sidebar; o nome acessível "Início" vem de texto oculto. Segunda exceção (`twda-admin-import`, TAI-29, Q23 = A e Q24 = B, 2026-12-19): todo botão de ação leva um ícone à esquerda do texto, da biblioteca local `app/assets/icons` (só os SVGs do catálogo de ação do Bootstrap Icons 1.11.3, MIT, com `LICENSE-bootstrap-icons.txt`, mais os próprios `log-out` e `style-profile` para ações sem equivalente), renderizada pelo `IconComponent`, sem gem, npm, CDN nem fonte de ícones; nenhum arquivo traz a palavra `none` (STY-08), por isso o traço do `log-out` usa `fill="transparent"`. Os chips, o `.btn-close`, a paginação e os `.nav-link` não levam ícone.

### Signature Component: o traço do lugar atual
O item com `aria-current` (`"page"` na página exata, `"true"` na seção; na barra, na sidebar e nas abas Cripta/Biblioteca) ganha texto Pergaminho, peso 600 e um traço inferior em Carmesim (4px na barra superior, que o estende 4px além do texto de cada lado e desliga o sublinhado do texto; na sidebar, uma linha arredondada de 2,5px 4px abaixo do rótulo (`.sidebar-link-label`, LAY-02); 2px nas abas). Os grupos da sidebar têm ícone decorativo de 18px, título em maiúsculas e um fio em degradê (`.sidebar-heading-rule`) no lugar do `<hr>` (LAY-01). Forma e peso marcam o lugar, não só a cor. Em `forced-colors`, o traço usa `Highlight`.

### Tables
`partials/_table` e as tabelas das telas usam `.table.table-hover`: sem fundo sobre o gradiente, largura automática, células de 8px × 12px, algarismos tabulares, cabeçalho em micro-rótulo sobre o Fio Firme, linhas separadas pelo Fio Discreto, `vertical-align: top` e quebra de palavra longa dentro da célula. Formulários dentro de células ficam lado a lado.

### Feedback
- `.alert-danger` / `.alert-success`: Vinho de Bancada, borda de 1px em volta toda e texto na cor do estado (sem barra lateral), canto de 10px, largura máxima de 72ch.
- `.error`: texto Coral.
- `.twda-origin-badge`: o glifo ⚠ em Âmbar, com área de 24×24px.

### Links
Na cor do texto do contexto, sublinhados com afastamento de 0,2em: Tinta de Lavagem sobre o gradiente de `main`, Pergaminho dentro de caixas. Em `main` o hover engrossa o sublinhado para 2px (o carmesim daria 1,72:1 sobre o gradiente); fora de `main` (barra, rodapé) o hover vira Carmesim. Links de ação vizinhos num parágrafo ganham 12px entre si.

### Superfícies fora do layout
- **E-mails** (`app/views/layouts/mailer.html.erb`): superfície clara por decisão do usuário (Q3 = A), exceção ao tema escuro. `app/assets/stylesheets/mailer.scss` importa só as funções e os literais do Bootstrap e compila classes planas `.email-*` (fundo #ffffff, texto Vinho Noturno, link em Ação Carmesim sublinhado, faixa superior de 4px em Ação Carmesim), aplicadas inline por `EmailHelper#email_style`; sem `var()`, `data-bs-theme`, script ou folha externa.
- **Páginas de erro estáticas** (`public/400.html`, `404.html`, `406-unsupported-browser.html`, `422.html`, `500.html`): tema escuro com `data-bs-theme="dark"` e `lang="pt-BR"`, um `.card` centrado com o ícone, o título, o texto e o `.btn-primary` "Voltar ao início" (menos no 406). O estilo vem de `public/bootstrap-errors.css`, compilado de `errors.scss` (subconjunto do Bootstrap com os mesmos literais) por `bin/rails error_pages:css` e servido estático, fora do Propshaft, para funcionar quando `app/assets` falha. Sem CSS inline nem script.

## Do's and Don'ts

### Do:
- **Do** usar Carmesim (#ff5e6f) só no contorno de foco de 2px com afastamento de 2px, no traço do `aria-current` e nos chips marcados, e Ação Carmesim (#d60f35) só no `.btn-primary`, no máximo um por página.
- **Do** escrever texto sobre o acento claro em Tinta sobre Carmesim (#0a0708) e sobre a Ação Carmesim em Branco de Ação (#ffffff).
- **Do** separar camadas com fios de 1px (#38080f, #5b0714) e degraus de vinho.
- **Do** manter todo tamanho de fonte em `rem`, com corpo de 0.875rem e piso de 0.6875rem.
- **Do** mudar uma cor em `tokens.css` e no literal de `_bootstrap_variables.scss` juntos; `test/integration/design_tokens_contrast_test.rb` cobre a paridade e cada par de contraste. Depois de mexer em `errors.scss` ou `_bootstrap_variables.scss`, rodar `bin/rails error_pages:css` e versionar `public/bootstrap-errors.css`.
- **Do** compor telas com as classes do Bootstrap e os componentes de `app/shared`; levar a cor de um token a um componente do Bootstrap pelas variáveis `--bs-*` em `_bootstrap_theme.scss`.

### Don't:
- **Don't** usar sombra de elevação, brilho ou borda neon fora das caixas de filtro.
- **Don't** usar o acento para estado (erro, sucesso, aviso) nem em texto corrido.
- **Don't** remover o `outline` de foco sem um substituto que cumpra 2px em Carmesim (`Highlight` em `forced-colors`); o Bootstrap zera o `outline` nos seus estados de foco e `_bootstrap_theme.scss` o devolve.
- **Don't** envolver tabela em wrapper nem trocar o `display` dela; a rolagem fica no `main`.
- **Don't** adicionar fonte web, ícone, npm, outro framework CSS ou gem de UI além de `bootstrap`, `dartsass-rails` e `view_component`.
- **Don't** usar `data-bs-toggle` nem o JS de Offcanvas na sidebar; o `sidebar_controller.js` é o único dono do comportamento.
- **Don't** usar barra lateral grossa em caixa arredondada; use borda completa.
