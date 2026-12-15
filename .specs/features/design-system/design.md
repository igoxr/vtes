# Design System Design

> **Nota de vigência (2026-12-15):** documento histórico. O design system vigente é Bootstrap 5.3 (gem `bootstrap`, Sass compilado pelo `dartsass-rails`, tema escuro por `data-bs-theme="dark"`, componentes ViewComponent em `app/shared`), definido em `.specs/features/bootstrap-design-system/` e na AD-028 de `.specs/STATE.md`. As afirmações normativas abaixo sobre CSS puro sem framework, sem Sass ou gem nova, cascata por `@layer` e o kit de componentes ERB anterior (AD-017, AD-024) foram superadas pela AD-028; os requisitos ficam como registro histórico e para a rastreabilidade das demandas.

**Spec**: `.specs/features/design-system/spec.md` (aprovada; DSY-60 ampliado por Q4 da verificação = A em 2026-11-30)
**Context**: `.specs/features/design-system/context.md`
**Coverage**: `.specs/features/design-system/coverage-matrix.md`
**Produto**: `PRODUCT.md`
**Status**: Draft (aguarda aprovação do usuário junto com `tasks.md`)

Restrições de projeto respeitadas (STATE.md): **AD-007** (todo texto novo vem de `config/locales/pt-BR.yml`, chaves em inglês) e **AD-014** (sem teste de sistema em navegador; aparência só por DSY-60). Nenhuma AD ativa é substituída.

---

## Direção visual (impeccable, new-work)

**Enquadramento.** Modo da superfície: **Operate**. Autoridade visual atual: nenhuma (CSS vazio, padrão do navegador), então é um mundo novo. A direção está **fixada por inteiro pelo brief** (o documento do usuário nomeia mundo, paleta, tipografia, componentes e regras), o que pela new-work §3 dispensa `concept-seed` e a página de decisão. O caminho é **code-led**, porque superfície Operate é sempre code-led, e não há comp. O `context.md` já registra "Sem `concept-seed`. Build code-led", e o usuário aprovou isso junto com a spec. A ratificação explícita do pin consta como pergunta não bloqueante.

**Cena física (claro × escuro):** um jogador num desktop, em sessões longas de montagem e estudo de decks, muitas vezes à noite e ao lado das cartas físicas. O tema escuro (Q3 = A) atende essa cena.

**Estratégia de cor:** Restrained. As camadas de grafite são tintadas e separadas por bordas de 1px. O acento mandarina faz trabalho real: ação principal, foco e item atual. As cores de estado (`--danger`, `--success`, `--warning`) só aparecem onde carregam significado (Q8 = A).

**Signature move:** o **traço mandarina de 2px marca onde você está e onde você age**. A mesma espessura e a mesma cor aparecem como barra inferior no item atual da navegação e na aba Cripta/Biblioteca selecionada (`aria-current`), e também como contorno de foco. É o único ornamento do sistema. Ele não depende só de cor: é forma (barra e contorno) mais peso 600, e por ser borda e `outline`, sobrevive a `forced-colors`.

### Direction contract

Seis blocos para o surface brief. A tarefa T1 os grava com `impeccable surface-brief write`. Eles nunca vão para o código servido ao navegador (new-work §5).

- **THESIS:** uma bancada de montagem de decks. Tabelas densas e legíveis em grafite, e laranja só onde há decisão: a ação principal, o foco e o lugar atual. Recusa o dashboard de cards genérico e o "neon sobre preto" com bordas brilhantes.
- **OWN-WORLD:** camadas de grafite `#0d0d0e` → `#141416` → `#1c1c1f` → `#242428`, separadas por bordas de 1px e sem sombras. Texto em `#f4f4f6`, `#a1a1aa` e `#8a8a93`. Acento mandarina `#ff5a1f` com texto escuro `#0d0d0e`. Cabeçalhos de tabela e labels em micro-label caixa alta com +0,06em. Algarismos tabulares. Raio de 8px nos controles. Pilha sans do sistema.
- **STORY:** o jogador acha a carta, compara com a coleção e decide o que entra no deck. Sabe sempre em que página está e qual é a única ação principal da página.
- **FIRST VIEWPORT (catálogo, 1440px):**
  - Barra de 56px em `--bg-surface` com borda inferior de 1px: "VTES" à esquerda, seguido dos links Catálogo, Decks vencedores, Minha coleção e Meus decks. O item atual tem a barra mandarina.
  - Abaixo vêm o h1 de 22px, as abas Cripta/Biblioteca (a atual com a mesma barra) e o formulário de busca, com o único botão laranja.
  - Por fim, a tabela de resultados em largura total, com cabeçalho em micro-label.
- **FORM:** `seed: none (pinned)`. Palavras do brief que fixam a direção: "*Dark Mode* monocromático em tons de carvão e grafite profundo"; "Laranja vibrante/mandarina aplicado com parcimônia exclusivamente para estados ativos, foco, ações primárias e indicadores de progresso"; "Técnica, modular, limpa e orientada à produtividade".
- **FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

### Conflitos entre o craft floor e o brief aprovado (resolvidos)

| Ponto | Craft floor | Decisão |
| ----- | ----------- | ------- |
| Selo "⚠" | Recusa glifo Unicode no lugar de ícone | **Mantido.** O Test Contract fixa o glifo (`decks_helper_test.rb:19-20,40`) e a spec exclui biblioteca de ícones. |
| Flash com "borda à esquerda" | Recusa `border-left` colorida acima de 1px em alertas | Borda de **1px em volta toda** na cor do estado. Ela inclui a borda esquerda pedida e fica dentro do limite. Sem ícone, pois um glifo por CSS cairia na regra acima. |
| Pilha sans do sistema | Recusa face do sistema como voz de display num mundo próprio | **Mantida** (Q4 = A). Em Operate, a new-work §4 diz que pilhas de sistema servem bem, e não há display. |
| Mono | Recusa mono como fantasia de "técnico" | Mono **só em `code`** (DSY-12). Micro-labels ficam na sans, diferente da referência. |
| Superfícies do navegador | Pede tematizá-las | `::selection`, `caret-color`, `scrollbar-color`, `text-underline-offset` e `tabular-nums` entram na base. |

---

## Architecture Overview

CSS puro em custom properties, servido pelo Propshaft por `stylesheet_link_tag :app` (DSY-03), que inclui todo arquivo de `app/assets/stylesheets/`. A ordem da cascata é fixada por `@layer`, declarada no manifesto, e não depende da ordem alfabética dos arquivos. O markup muda o mínimo: atributos de acessibilidade e quatro classes. As páginas `public/*.html` recebem uma cópia dos tokens e da base, e um teste guarda a paridade dessa cópia.

```mermaid
graph TD
    L[layouts/application.html.erb<br/>stylesheet_link_tag :app] --> A[application.css<br/>@layer base, controls, components]
    A --> T[tokens.css<br/>:root custom properties]
    A --> B[base.css<br/>@layer base: documento, tipografia, tabelas, nav, main, foco, movimento]
    A --> C[controls.css<br/>@layer controls: campos, checkbox, botões]
    A --> K[components.css<br/>@layer components: .flash, .error, .twda-origin-badge, aria-current]
    T -. cópia guardada por teste .-> P[public/*.html<br/>style próprio]
    V[views + helpers + pt-BR.yml] -->|classes e atributos| K
    TT[design_tokens_contrast_test.rb] -->|lê| T
    TT -->|lê| P
    MT[design_system_markup_test.rb] -->|GET nas páginas| V
```

### Organização de arquivos

| Arquivo | Camada | Conteúdo |
| ------- | ------ | -------- |
| `app/assets/stylesheets/application.css` | - | O comentário atual do manifesto, mais uma linha: `@layer base, controls, components;`. |
| `app/assets/stylesheets/tokens.css` | sem layer (só `:root`) | Todos os tokens. Custom properties só valem no valor computado, então a ordem de carga não importa. |
| `app/assets/stylesheets/base.css` | `@layer base` | Seletores de elemento: documento, tipografia, links, listas, `dl`, `fieldset`, `details`, tabelas, `nav`, `main`, atalho, foco, movimento, `forced-colors` e superfícies do navegador. |
| `app/assets/stylesheets/controls.css` | `@layer controls` | Campos, `select`, `textarea`, checkbox, botão secundário, `.button--primary` e botão destrutivo. |
| `app/assets/stylesheets/components.css` | `@layer components` | `.flash`, `.flash--alert`, `.flash--notice`, `.error`, `.twda-origin-badge` e o destaque de `[aria-current="page"]`. |

A ordem alfabética dos arquivos (`application`, `base`, `components`, `controls`, `tokens`) não afeta a cascata. `application.css` é o primeiro a carregar e declara a ordem das camadas, de modo que `components` vence `controls`, que vence `base`, mesmo com `components.css` vindo antes de `controls.css`.

---

## Tokens (`tokens.css`)

São os nomes do documento §2, com os valores da Contrast Matrix (DSY-01) e as escalas de DSY-02. Todo valor de cor é hexadecimal, com uma exceção: `--accent-subtle` mantém o `rgba` do documento.

| Grupo | Tokens |
| ----- | ------ |
| Fundos | `--bg-canvas #0d0d0e`, `--bg-surface #141416`, `--bg-surface-elevated #1c1c1f`, `--bg-surface-hover #242428` |
| Bordas | `--border-subtle #26262a`, `--border-strong #38383e`, `--border-focus #ff5a1f`, **`--border-control #6d6d71`** |
| Acento | `--accent-primary #ff5a1f`, `--accent-primary-hover #ff6e38`, `--accent-subtle rgba(255, 90, 31, 0.14)` |
| Texto | `--text-primary #f4f4f6`, `--text-secondary #a1a1aa`, **`--text-muted #8a8a93`**, **`--text-on-accent #0d0d0e`** |
| Estado | `--danger #f87171`, `--success #4ade80`, `--warning #fbbf24` |
| Espaço | `--space-1 4px`, `--space-2 8px`, `--space-3 12px`, `--space-4 16px`, `--space-6 24px`, `--space-8 32px` |
| Raio | `--radius-xs 6px`, `--radius-sm 8px`, `--radius-md 10px`, `--radius-lg 12px`, `--radius-xl 16px`, `--radius-pill 9999px` |
| Movimento | `--duration-fast 150ms`, `--ease-standard ease` |
| Fonte | `--font-sans: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif`; `--font-mono: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` |
| Tamanho (rem, DSY-04) | `--text-xs 0.6875rem` (11px, piso), `--text-sm 0.75rem`, `--text-base 0.875rem` (corpo), `--text-md 1rem`, `--text-lg 1.125rem`, `--text-xl 1.375rem` |
| Controles | `--control-height 2.5rem` (40px) |

`color-scheme: dark` fica em `:root`, em `base.css` (DSY-11). O parser do teste lê só declarações `--nome: valor;` dentro do bloco `:root { … }`.

---

## Base por elemento (`base.css`)

| Seletor | Regra | Requisito |
| ------- | ----- | --------- |
| `:root` | `color-scheme: dark`; `font-size` não muda (16px do navegador, para respeitar o zoom do usuário) | DSY-11, DSY-04 |
| `body` | `margin: 0`; `background: var(--bg-canvas)`; `color: var(--text-primary)`; `font: 400 var(--text-base)/1.5 var(--font-sans)` | DSY-11 |
| `h1` / `h2` / `h3` | 600; `--text-xl` / `--text-lg` / `--text-md`; `letter-spacing: -0.01em`; `margin: var(--space-6) 0 var(--space-3)` (mais espaço acima que abaixo); `text-wrap: balance` | DSY-12 |
| `p`, `li`, `dd` | `max-width: 72ch` fora de tabela; `p` com cor `--text-primary`; `small` com `--text-sm` e `--text-secondary` | DSY-12 |
| `a` | `color: var(--text-primary)`; sublinhado com `text-underline-offset: 0.2em`; hover em `--accent-primary` | DSY-12 |
| `code` | `font-family: var(--font-mono)`; 0.8125rem; fundo `--bg-surface-elevated`; raio `--radius-xs` | DSY-12 |
| `dl` / `dt` / `dd` | `dt` como micro-label (`--text-xs`, 500, caixa alta, +0.06em, `--text-muted`); `dd` com `margin: 0 0 var(--space-3)` | DSY-12 |
| `ul` / `li` | `padding-left: var(--space-6)`; `li + li` com `margin-top: var(--space-1)` | DSY-12 |
| `fieldset` / `legend` | borda 1px `--border-subtle`, raio `--radius-lg`, padding `--space-4`; `legend` como micro-label | DSY-12 |
| `details` / `summary` | `summary` com `cursor: pointer`, `min-height: 1.5rem` e `display: list-item` (o marcador nativo continua); `details[open] > summary` com margem inferior | DSY-12, DSY-25 |
| `table` | `border-collapse: collapse`; `font-variant-numeric: tabular-nums`; `display` intacto (DSY-13: sem wrapper e sem `display: block`) | DSY-13 |
| `th` | micro-label: `--text-xs`, 600, caixa alta, +0.06em, `--text-muted`; `text-align: start`; borda inferior `--border-strong` | DSY-13 |
| `td` | `padding: var(--space-2) var(--space-3)`; borda inferior `--border-subtle`; `vertical-align: top`; `overflow-wrap: break-word` (quebra o nome longo sem cortar; edge case) | DSY-13, DSY-28 |
| `body > a[href="#conteudo"]` (atalho) | fora da tela até o foco (`position: absolute; transform: translateY(-120%)`); em `:focus-visible`, volta ao topo à esquerda, com fundo `--bg-surface-elevated` e o contorno de DSY-17 | DSY-21 |
| `body > nav` | `display: flex; flex-wrap: wrap; align-items: center; gap: var(--space-1) var(--space-4)`; `min-height: 56px`; `padding: 0 var(--space-6)`; fundo `--bg-surface`; borda inferior 1px `--border-subtle`; rola com a página (não é `fixed` nem `sticky`) | DSY-19, DSY-27 |
| `body > nav a` | `display: inline-flex; align-items: center; min-height: 2.5rem`; sem sublinhado; `--text-secondary`, que passa a `--text-primary` no hover; o primeiro link ("VTES") com 700, `--text-primary` e +0.04em | DSY-19, DSY-25 |
| `main` | `display: block`; `padding: var(--space-6) var(--space-8)` (em `max-width: 40rem` cai para `var(--space-4)`); `overflow-x: auto` (só tabela larga rola); o padding horizontal de no mínimo 16px impede que o contorno de 2px + 2px seja cortado pelo `overflow` | DSY-27, DSY-17 |
| `:focus-visible` | `outline: 2px solid var(--accent-primary); outline-offset: 2px` | DSY-17 |
| `:focus:not(:focus-visible)` | **não** zera `outline` (DSY-18). A única regra de `outline` é a de cima | DSY-18 |
| `::selection` | fundo `--accent-primary`, texto `--text-on-accent` (6,23:1) | craft floor |
| `:root` | `caret-color: var(--accent-primary)`; `scrollbar-color: var(--border-control) var(--bg-surface)` | craft floor |
| `@media (prefers-reduced-motion: reduce)` | `*, *::before, *::after { transition-duration: 0s !important; scroll-behavior: auto !important }` | DSY-26 |
| `@media (forced-colors: active)` | `:focus-visible { outline-color: Highlight }`; `[aria-current="page"] { border-bottom-color: Highlight }` | DSY-17 (edge case) |

Toda transição usa `var(--duration-fast) var(--ease-standard)`, só em `color`, `background-color` e `border-color` (documento §6.4). Nenhuma largura fixa em px acima de 320 (DSY-27). Nenhum `font-size` em px (DSY-04).

## Controles (`controls.css`)

| Seletor | Regra | Requisito |
| ------- | ----- | --------- |
| `input:is([type=text],[type=search],[type=email],[type=password],[type=number],[type=file],:not([type])), select, textarea` | fundo `--bg-surface-elevated`; borda 1px `--border-control`; raio `--radius-sm`; `min-height: var(--control-height)`; `padding: 0 var(--space-3)` (`textarea`: `var(--space-2) var(--space-3)`); cor `--text-primary`; `font: inherit`; `max-width: 100%` | DSY-14, DSY-27 |
| idem `:hover` | `border-color: var(--text-muted)` | estado hover |
| idem `:focus-visible` | borda `--accent-primary` mais o anel decorativo `box-shadow: 0 0 0 3px var(--accent-subtle)`. O contorno de DSY-17 continua valendo | DSY-14, DSY-17 |
| `::placeholder` | `--text-muted` (4,97 sobre elevated) | contraste |
| `input[type=file]::file-selector-button` | aparência do botão secundário | DSY-14 |
| `input[type=checkbox]` | nativo; `accent-color: var(--accent-primary)`; `inline-size: 1.25rem; block-size: 1.25rem; margin: 0.125rem` (alvo de 20px + 2px de cada lado = 24px, pela exceção de espaçamento) | DSY-15, DSY-25 |
| `button, input[type=submit]` (secundário) | fundo `--bg-surface-elevated`; borda 1px `--border-control`; cor `--text-primary`; 500; raio `--radius-sm`; `min-height: var(--control-height)`; `padding: 0 var(--space-4)`; hover com fundo `--bg-surface-hover`; `:disabled` com `--text-muted` e `cursor: not-allowed` | DSY-16, DSY-25 |
| `.button--primary` | fundo `--accent-primary`; cor `--text-on-accent`; 600; **borda 1px `transparent`**, para que um contorno exista sob `forced-colors`; hover com `--accent-primary-hover` | DSY-16 |
| `form.button_to:has(input[name="_method"][value="delete"]) button` | botão secundário com cor `--danger` (5,59–7,02) | default "ação destrutiva" |

O laranja só aparece em `.button--primary`, `:focus-visible`, `accent-color`, `::selection`, `caret-color` e no destaque de `aria-current`. Uma `grep` de `--accent-primary` em `controls.css` deve achá-lo só nessas regras (prova S de DSY-16).

**Markup de `button_to` conferido:** `config.load_defaults 8.1` (`config/application.rb:12`) liga `button_to_generates_button_tag`, então `button_to` gera `<form class="button_to" method="post">` com um `<button>` dentro e, com `method: :delete`, o `<input type="hidden" name="_method" value="delete">`. `button_to …, class: "button--primary"` põe a classe no `<button>`.

**Consequência explícita do seletor destrutivo:** ele pinta de `--danger` todo `button_to` com `method: :delete`. Isso inclui "Cancelar" em `collection_imports/show.html.erb:28`, que descarta o rascunho da importação. A decisão é aceitar: descartar o rascunho é destrutivo e o botão já é secundário.

## Componentes (`components.css`)

| Seletor | Regra | Requisito |
| ------- | ----- | --------- |
| `.flash` | `max-width: 72ch`; padding `--space-3 --space-4`; raio `--radius-sm`; fundo `--bg-surface`; borda 1px; margem inferior `--space-4` | DSY-22 |
| `.flash--alert` / `.flash--notice` | cor e borda `--danger` / `--success` | DSY-22 |
| `.error` | `color: var(--danger)`; em `ul.error`, a mesma margem das listas | DSY-23 |
| `.twda-origin-badge` | `color: var(--warning)`; sem sublinhado; `display: inline-flex; min-inline-size: 1.5rem; min-block-size: 1.5rem; justify-content: center` | DSY-24, DSY-25 |
| `body > nav [aria-current="page"]`, `nav strong[aria-current="page"]` | `color: var(--text-primary)`; 600; `border-bottom: 2px solid var(--accent-primary)`. É o signature move: forma mais peso, não só cor | DSY-20 |

A aba atual de `cards/index` é um `<strong>`, e o seletor de foco não se aplica a ela porque não é focável. As abas de status de `collection_imports/show` também usam `<strong>`, mas sem `aria-current`, porque DSY-20 limita o destaque às abas Cripta/Biblioteca e à navegação principal.

---

## Mudanças de markup

### Layout (`app/views/layouts/application.html.erb`)

```erb
<html lang="pt-BR">
…
<body>
  <a href="#conteudo"><%= t(".skip_link") %></a>
  <nav aria-label="<%= t(".nav_label") %>">
    <%= main_nav_link t("app.name"), root_path %>
    <%= main_nav_link t(".catalog"), cards_path %>
    <%= main_nav_link t(".twda"), twda_decks_path %>
    <%= main_nav_link t(".collection"), collection_path if authenticated? %>
    <%= main_nav_link t(".decks"), decks_path if authenticated? %>
  </nav>
  <main id="conteudo">
    <%= tag.div(flash[:alert], class: "flash flash--alert") if flash[:alert] %>
    <%= tag.div(flash[:notice], class: "flash flash--notice") if flash[:notice] %>
    <%= yield %>
  </main>
</body>
```

- `nav` continua filho direto de `body` (`cards_controller_test.rb:526,530`). O atalho é o primeiro focável e fica fora do `nav`.
- O flash vai para dentro de `main`, para que o atalho chegue às mensagens. O `div` continua com o texto exato da mensagem (12 asserções).
- `<title>` e `content_for :title` ficam intocados (`cards_controller_test.rb:107,509`).

### Helper (`app/helpers/application_helper.rb`)

```ruby
# Main navigation link; aria-current="page" marks the exact page and "true" marks the section by path prefix (DSY-20).
def main_nav_link(label, path)
  link_to label, path, aria: { current: ("page" if current_page?(path)) }
end
```

`current_page?` compara o caminho e ignora a query string quando o `path` não tem uma. Assim, `/cards?kind=library` marca "Catálogo" e `/` marca "VTES". Subpáginas (`/decks/1`, `/cards/:id`, `/collection/import`) marcam a seção com `aria-current="true"` quando o caminho começa com `<link>/` (a raiz fica de fora), adendo T13b aprovado pelo usuário. Isso também evita o falso positivo de prefixo (`/collection` × `/collection/import`). A asserção "exatamente 1" vale só para `body > nav`.

### Navegações com `aria-label` (DSY-29)

O código tem **8** elementos `nav` em 7 views, não 7: `collection_imports/show` tem dois. Todos recebem rótulo, e os da mesma página são distintos.

| View:linha | `nav` | Chave (`pt-BR.yml`) | Texto |
| ---------- | ----- | ------------------- | ----- |
| `layouts/application.html.erb:27` | principal | `layouts.application.nav_label` | "Navegação principal" |
| `cards/index.html.erb:4` | abas | `cards.index.tabs_label` | "Tipo de carta" |
| `cards/_results.html.erb:28` | paginação | `cards.results.pagination_label` | "Paginação do catálogo" |
| `collections/show.html.erb:48` | paginação | `collections.show.pagination_label` | "Paginação da coleção" |
| `collection_imports/show.html.erb:30` | filtro de status | `collection_imports.show.filter_label` | "Filtrar linhas por situação" |
| `collection_imports/show.html.erb:40` | paginação | `collection_imports.show.pagination_label` | "Paginação da prévia" |
| `deck_suggestions/show.html.erb:122` | paginação | `deck_suggestions.show.pagination_label` | "Paginação das sugestões" |
| `twda_decks/index.html.erb:85` | paginação | `twda_decks.index.pagination_label` | "Paginação dos decks vencedores" |

Outras chaves novas: `layouts.application.skip_link` ("Pular para o conteúdo"). "VTES" reutiliza `app.name`. O texto final das chaves pode ser ajustado na execução. A restrição é que fiquem distintas entre si.

**Aba atual (DSY-20):** em `cards/index.html.erb:6-7`, o `<strong>` atual passa a `tag.strong(t(".tabs.#{kind}"), aria: { current: "page" })`. O elemento continua `strong` (`cards_controller_test.rb:109`).

### Classe de erro (DSY-23): `.error`

Os 13 estilos inline viram `class="error"` (ou `class: "error"`), sem mudar elemento, papel nem texto:

`registrations/new.html.erb:4`, `twda_deck_copies/new.html.erb:9`, `twda_decks/index.html.erb:9`, `decks/_form.html.erb:4`, `decks/show.html.erb:20`, `cards/_deck_form.html.erb:12`, `cards/_search_form.html.erb:7`, `cards/_printings.html.erb:31`, `collection_items/edit.html.erb:6`, `collection_imports/new.html.erb:4`, `collection_imports/show.html.erb:24`, `deck_imports/new.html.erb:5`, `deck_imports/preview.html.erb:49`. Os 2 do layout viram as classes do flash.

### Botão primário (DSY-16): no máximo um por página

| Página (GET) | Envio | Estilo |
| ------------ | ----- | ------ |
| `sessions#new` | `sessions/new.html.erb:6` `form.submit` | primário |
| `registrations#new` | `registrations/new.html.erb:20` | primário |
| `passwords#new` / `#edit` | `passwords/new.html.erb:5` / `edit.html.erb:6` | primário |
| `confirmations#new` | `confirmations/new.html.erb:6` | primário |
| `cards#index` | `cards/_search_form.html.erb:64` (buscar) | primário |
| `cards#show` | `cards/_deck_form.html.erb:24` (adicionar ao deck) | primário |
| `cards#show` | `cards/_printings.html.erb:47` (adicionar à coleção, por linha) | secundário |
| `collection_items#edit` | `collection_items/edit.html.erb:22` | primário |
| `collection_imports#new` | `collection_imports/new.html.erb:24` | primário |
| `collection_imports#show` | `:27` confirmar (`button_to`) | primário |
| `collection_imports#show` | `:28` cancelar | secundário destrutivo |
| `decks#new` / `#edit` | `decks/_form.html.erb:16` | primário |
| `deck_imports#new` | `deck_imports/new.html.erb:26` | primário |
| `deck_imports#preview` | `:66` confirmar | primário |
| `deck_imports#preview` | `:65` atualizar | secundário |
| `twda_decks#index` | `twda_decks/index.html.erb:39` (buscar) | primário |
| `twda_deck_copies#new` | `twda_deck_copies/new.html.erb:36` confirmar | primário |
| `deck_suggestions#show` | `:26` filtrar, `:37` salvar estilo (`noscript`) | secundários |
| `decks#show` | `:15` excluir; `_section.html.erb:37` alterar; `:39` remover | nenhum primário (destrutivos e linha) |
| `collections#show` | `:39` remover por linha | nenhum primário (destrutivo) |
| `home#show`, `accounts#show`, `decks#index`, `deck_comparisons#show`, `twda_decks#show`, `style_profiles#show`, `cards`/`twda_decks` `not_found` | sem formulário | nenhum |

**Frame de sugestões:** o painel `deck_suggestions#show` entra por frame lazy em `decks#show`. Como os dois botões do painel são secundários, `decks#show` continua com zero primários também depois que o frame carrega. Assim, a regra "no máximo um por página" vale mesmo para o que o teste de `decks#show` não vê. Justificativa: o painel é um filtro dentro da página do deck, e a spec manda filtros secundários para o estilo secundário.

### Páginas estáticas (`public/*.html`, DSY-30)

Cada uma das 5 páginas já tem um único `<style>`, com tema claro (`background: #FFF`) e uma `@media (prefers-color-scheme: dark)` própria. A estrutura é `body > main > header > svg#error-id/#error-description` + `article > p`, com `lang="en"` e texto em inglês.

- O **conteúdo** desse `<style>` é substituído por inteiro por:
  - (a) o bloco `:root` copiado de `tokens.css`, byte a byte nas declarações de cor;
  - (b) `color-scheme: dark`, `body` com `--bg-canvas`, `--text-primary` e a pilha sans;
  - (c) as regras de layout da página reescritas com tokens (`main`, `header`, `article`, `p`, `strong`, `a`, `:focus-visible`);
  - (d) `svg #error-id { fill: var(--accent-primary) }` e `#error-description { fill: var(--text-primary) }`;
  - (e) o bloco `prefers-reduced-motion`.
- O texto, as tags fora do `<style>` e o `lang="en"` não mudam (o texto continua em inglês). A prova de DSY-30 é um `git diff main -- public/` sem nenhuma linha alterada fora de `<style>…</style>`. A `coverage-matrix.md` fala em "só acrescenta o `<style>`". Aqui o `<style>` é **substituído**, mas o texto visível fica intacto, que é o que a linha protege.
- **Guarda de deriva:** o teste de contraste também afirma que o `:root` de cada página tem os mesmos pares nome→valor de cor que `tokens.css`.

---

## Testes

| Arquivo | Classe base | Cobre |
| ------- | ----------- | ----- |
| `test/integration/design_tokens_contrast_test.rb` (novo) | `ActiveSupport::TestCase`, sem requisição | DSY-01, DSY-02, DSY-04 (piso em rem), DSY-05 (todos os pares obrigatórios, com tolerância de 0,01 contra a Contrast Matrix), discriminação na própria suíte (`#71717a` reprova nos 4 fundos; `#ffffff` sobre `#ff5a1f` reprova com 3,12), composição de alfa (`--accent-subtle` sobre elevated = 1,20). Na T10, também os 5 `public/*.html` e a paridade com `tokens.css` (DSY-30) |
| `test/integration/design_system_markup_test.rb` (novo) | `ActionDispatch::IntegrationTest` com `sign_in_as` | DSY-10, DSY-19, DSY-20, DSY-21, DSY-22, DSY-23 (`[style]` = 0), DSY-16 (`.button--primary` com `maximum: 1` e `count: 0` em `decks#show`), DSY-29, DSY-03 (`link[rel=stylesheet]`), DSY-30 (404 com `with_production_error_pages` traz o `<style>` com `--bg-canvas`), na lista de páginas da `coverage-matrix.md` |
| Testes existentes | - | Test Contract (spec, linhas 231–240), sem edição. Nenhum deve precisar mudar. Se algum mudar, o motivo vai no commit |

Função pura de contraste dentro do teste (sem lib nova): `luminance(hex)` linearizada (0,04045; 2,4) e `ratio(a, b) = (L1 + 0,05) / (L2 + 0,05)`. `composite(rgba, bg)` arredonda ao inteiro de 8 bits. A spec manda o teste ficar em `test/`. Não existe `test/lib`, por isso o teste fica em `test/integration`, como a `coverage-matrix.md` prevê.

Dados do teste de markup: usuário de `test/fixtures/users.yml`, cartas por `import_catalog_fixture` (`test/test_helpers/catalog_import_helper.rb`) ou `Card.create!`, decks e decks TWDA criados no próprio teste, no padrão de `test/models/twda/deck_copy_test.rb`. Sem fixture nova.

---

## Code Reuse Analysis

| Existente | Local | Uso |
| --------- | ----- | --- |
| `stylesheet_link_tag :app` | `layouts/application.html.erb:22` | Serve os 4 arquivos novos sem mudar o layout (DSY-03) |
| `t("app.name")` | `pt-BR.yml:3` | Texto "VTES" do primeiro link |
| `sign_in_as` | `test/test_helpers/session_test_helper.rb:2` | Páginas autenticadas no teste de markup |
| `with_production_error_pages` | `test/test_helpers/production_error_pages_helper.rb:4` | 404 estático real no teste de DSY-30 |
| `import_catalog_fixture` | `test/test_helpers/catalog_import_helper.rb:30` | Cartas para `cards#index`/`#show` com resultados |
| `twda_origin_badge` | `app/helpers/decks_helper.rb:5` | Classe `.twda-origin-badge` já existe; só ganha estilo |
| Clone descartável por `createdb -T` | STATE.md, medição T12 | Padrão possível para `vtes_design_review` (pergunta ao usuário) |

## Integration Points

| Sistema | Integração |
| ------- | ---------- |
| Propshaft | Arquivos novos em `app/assets/stylesheets/` entram sozinhos em `:app`; sem `config/initializers` novo |
| Turbo frames | Respostas de frame usam o layout de frame do turbo-rails, então `main`, o atalho e o `nav` não se repetem dentro do frame. Os `nav` de paginação do frame trazem o próprio `aria-label` |
| CSP | `config/initializers/content_security_policy.rb` está todo comentado: os `<style>` de `public/*.html` e o CSS do Propshaft não são bloqueados |
| I18n | `raise_on_missing_translations` em teste: chave ausente quebra o teste (AD-007) |

---

## Error Handling Strategy

| Cenário | Tratamento | Impacto |
| ------- | ---------- | ------- |
| Navegador sem `:has()` | O botão destrutivo cai no estilo secundário neutro | Só perde a cor `--danger`. A ação e a confirmação (`turbo_confirm`) continuam |
| Navegador sem `@layer` (anterior a 2022) | As regras de layer são ignoradas e a página fica no padrão do navegador | Fora do público (desktop atual). A página `406-unsupported-browser` já filtra navegadores antigos |
| `forced-colors: active` | Bordas de 1px (incluindo a transparente do primário), contorno e barra de `aria-current` são forçados para cores do sistema | Controles, foco e item atual continuam visíveis (edge case de DSY-17) |
| Tabela mais larga que a janela | `main` rola na horizontal; `nav` e texto refluem | DSY-27 |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| A spec conta 7 `nav`, mas o código tem 8 | `collection_imports/show.html.erb:30,40` | DSY-29 pode ser lido como 7 rótulos e deixar um `nav` sem nome | O design rotula os 8; o teste afirma "todo `nav` tem `aria-label`" nas 7 views. O Orquestrador é avisado da contagem |
| A `coverage-matrix.md` diz que `public/` "só acrescenta o `<style>`" | `public/*.html:13-116` (404) | O Validador pode reprovar a substituição do CSS claro | Prova redefinida: nenhuma linha muda fora de `<style>`. Citado no retorno ao Orquestrador |
| Cópia de tokens em 5 páginas estáticas pode divergir | `public/*.html` | Contraste ou cor errada só nas páginas de erro | Teste de paridade com `tokens.css` (T10). Candidata a AD |
| Seletor destrutivo por `:has()` pega "Cancelar" da importação | `collection_imports/show.html.erb:28` | Botão de cancelar em vermelho | Decisão explícita (descarta rascunho). Revisável na captura |
| A cascata depende de `@layer` declarado no manifesto | `app/assets/stylesheets/application.css` | Se a declaração sumir, a ordem passa a ser alfabética (`components` antes de `controls`) | Comentário na linha, mais o teste que afirma a declaração `@layer base, controls, components` (T3) |
| `main { overflow-x: auto }` corta o contorno de foco nas bordas | `base.css` (novo) | Foco invisível em elemento colado à borda | Padding horizontal ≥ 16px em `main`; conferido na captura de foco |
| Alvo 24×24 e `prefers-reduced-motion` sem captura | `base.css`, `controls.css` | Regressão sem detecção | Risco aceito pelo usuário (Q4 da verificação = A); prova S (presença da regra) |
| Integração não aplica CSS | toda a suíte | Nenhuma asserção prova cor ou tamanho renderizados | DSY-60 com a lista ampliada; detector (T11); revisão de acabamento (T13) |
| `bin/ci` sem `RAILS_ENV=test` migra `vtes_development` | `bin/setup` (`db:prepare`) | Escrita no banco de desenvolvimento | Todo N3 usa o comando da `coverage-matrix.md`, com `RAILS_ENV=test` |
| `impeccable detect` pode baixar o binário na primeira execução | launcher `impeccable` | Download não autorizado | `impeccable context` já rodou nesta sessão (binário presente). Se pedir download, a T11 para e pergunta |
| `twda.json` anterior pode ter sumido do scratchpad | STATE.md (Ambiente) | DSY-60 sem dados | DSY-62: pedir os caminhos e marcar pendente, sem bloquear as tarefas |
| `rubocop` não analisa CSS nem ERB | `config/ci.rb` | CSS sem lint | Scripts de `grep` por tarefa e detector |

---

## Tech Decisions

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Arquivos CSS | 4 (`tokens`, `base`, `controls`, `components`) + manifesto | Uma tarefa por arquivo; ordem por `@layer`, não por nome |
| Classe de erro | `.error` | Curta, sem prefixo de componente; usada em `ul`, `p[role=alert]` e `span` |
| Atalho sem classe | `body > a[href="#conteudo"]` | O escopo A limita as classes novas a `.button--primary`, `.flash*` e erro |
| `aria-current` na nav | `"page"` por `current_page?`; `"true"` por prefixo de caminho (seção) | Adendo T13b: carta, deck e sugestões também marcam o item da seção; a raiz não casa por prefixo |
| Destrutivo | `:has()` sobre o `_method=delete` de `button_to` | Nenhuma classe nova nas views |
| Flash | Borda de 1px em volta, cor do estado, sem ícone | Concilia a "borda à esquerda" com o craft floor |
| `public/*.html` | Substituir o conteúdo do `<style>`, guardado por paridade | O CSS claro original brigaria com a base escura |

### Candidatas a AD (para STATE.md, tarefa T15, pelo Orquestrador)

- **AD-017** (AD-cand-1): design system em CSS puro, com custom properties e `@layer`, aplicado por seletores de elemento sobre o markup semântico, sem framework.
- **AD-018** (AD-cand-2): tokens divergem do documento para cumprir WCAG 2.2 AA (`--text-on-accent`, `--text-muted`, `--border-control`, foco de 2px).
- **AD-019** (AD-cand-3): pilha tipográfica do sistema, sem fonte web.
- **AD-020** (AD-cand-4): cores semânticas separadas do acento.
- **AD-021** (nova): `public/*.html` levam cópia dos tokens num `<style>` próprio, guardada por teste de paridade com `tokens.css`. Mudar um token exige atualizar as 5 cópias.

---

## Rastreabilidade (requisito → tarefa)

| DSY | Tarefas |
| --- | ------- |
| 01, 02 | T2 |
| 03 | T2 (sem dependência nova), T6 (`link[rel=stylesheet]`) |
| 04 | T2, T3 |
| 05 | T2, T10 |
| 10 | T6 |
| 11, 12, 13 | T3 |
| 14, 15 | T4 |
| 16 | T4 (estilo), T9 (markup e teste) |
| 17, 18 | T3, T11 |
| 19 | T3 (estilo), T6 (markup) |
| 20 | T5 (estilo), T6 (nav principal), T7 (abas) |
| 21 | T3 (estilo), T6 (markup) |
| 22 | T5 (estilo), T6 (markup) |
| 23 | T5 (classe), T8 (views) |
| 24 | T5 |
| 25 | T3, T4 |
| 26 | T3 |
| 27 | T3, T12 (320px) |
| 28 | T6, T7, T8, T9 (Test Contract e locale), T12 (nome longo) |
| 29 | T6 (layout), T7 (7 `nav` das views) |
| 30 | T10 |
| 60 | T12, T13 |
| 61, 62 | T12 |

São 29 de 29 requisitos mapeados.
