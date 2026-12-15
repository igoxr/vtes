---
version: 1
slug: "app-views-layouts-application-html-erb"
primary_target: "app/views/layouts/application.html.erb"
related_targets: ["app/shared/partials/_sidebar.html.erb", "app/views/layouts/mailer.html.erb", "public/404.html"]
---

## Escopo

- Superfície: layout da aplicação (`app/views/layouts/application.html.erb`), que alcança todas as views HTML. O e-mail (`layouts/mailer.html.erb`) e as páginas estáticas de erro (`public/*.html`) têm folhas próprias, descritas em `DESIGN.md` ("Superfícies fora do layout").
- Modo: **Operate**. Build code-led, sem comp.
- Visitante: jogador de VTES no desktop, em sessões longas de montagem e estudo de decks, muitas vezes à noite. Tarefa: achar a carta, comparar com a coleção e decidir o que entra no deck.
- Restrições: WCAG 2.2 AA; tema escuro nas telas web (`<html lang="pt-BR" data-bs-theme="dark">`); pilha de fontes do sistema; Bootstrap 5.3 (gem `bootstrap`) compilado de Sass por `dartsass-rails` para `app/assets/builds/application.css`, servido pelo Propshaft, e JS do Bootstrap por importmap; componentes ViewComponent em `app/shared/components` e partials em `app/shared/partials`; sem npm, fonte web ou ícone além das fontes locais do KRCG.

## Direction contract

- **THESIS:** uma bancada de montagem de decks. Tabelas densas e legíveis em vinho, e carmesim só onde há decisão: a ação principal, o foco e o lugar atual. Recusa o dashboard de cards genérico e o "neon sobre preto" com bordas brilhantes.
- **OWN-WORLD:** camadas de vinho `#0a0708` → `#150a0d` → `#1e1012` → `#2a1418`, separadas por fios de 1px (`#38080f`, `#5b0714`) e sem sombras, sobre o gradiente verde-água e marrom do usuário (base `#161914`, `#1b6e64` → `#2b1b11`). Texto em pergaminho `#f3e8d4`, `#cdbca5` e `#9a8a79` dentro de caixas; `#ffffff` e `#fbf4e8` sobre o gradiente. Acento carmesim `#ff5e6f` (foco, traço do lugar atual, chip marcado) e ação carmesim `#d60f35` (hover `#c40025`) com texto `#ffffff` no `.btn-primary`. Chip marcado e aba atual em `#3a0b12` com borda `#8d051a`. Estados em coral `#ff9a7a`, menta `#4ade80` e âmbar `#fbbf24`. Lados do jogo em verde `#4f9f7c` e marrom `#89612e` (cores de tema `library` e `crypt`). Contorno de controle `#8a6a71`. Cabeçalhos de tabela e legendas em micro-rótulo caixa alta com +0,06em. Algarismos tabulares. Cantos de 8px nos campos, 10px nos botões, pílula nos chips. Pilha sans do sistema.
- **Tokens → Bootstrap:** `tokens.css` define as custom properties; `_bootstrap_variables.scss` repete os valores como literais Sass (`$primary`, `$body-bg-dark`, `$body-color-dark`, `$link-color-dark`, `$border-color-dark`, `$input-border-color` etc.), guardados por teste de paridade; `_bootstrap_theme.scss` liga os tokens sem variável Sass às variáveis `--bs-*` dos componentes. A ordem da cascata é Bootstrap, depois `tokens.css` e as parciais do app, sem `@layer`.
- **STORY:** o jogador acha a carta, compara com a coleção e decide o que entra no deck. Sabe sempre em que página está e qual é a única ação principal da página.
- **FIRST VIEWPORT (catálogo, 1440px):**
  - Barra `nav.navbar.sticky-top` de 56px em `#150a0d` com fio inferior de 1px: a moeda e "VTES" à esquerda, o gatilho da sidebar (`ButtonComponent` outline `sm`) e os links Biblioteca, Cripta, Decks vencedores, Meus decks e Minha coleção (`.nav-link`). O item atual tem o traço carmesim.
  - Sidebar (`partials/_sidebar`, `aside#sidebar.offcanvas-start`) ao lado do `main`, com os grupos Cartas e Decks; recolhe pelo gatilho e lembra a escolha.
  - No `main`, o h1 de 22px, as caixas de filtro (`FilterGroupComponent`, chips em pílula) ao lado da listagem, o único `.btn-primary` e a tabela `.table.table-hover` com cabeçalho em micro-rótulo.
- **FORM:** `seed: none (pinned)`. Direção fixada pela v2 (vinho e carmesim, gradiente e tema por tipo do usuário) e mantida na migração para Bootstrap.
- **FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Momento memorável

Signature move: o traço carmesim de 2px marca onde você está e onde você age. A mesma espessura e cor aparecem como traço inferior no item atual da barra, da sidebar e da aba Cripta/Biblioteca (`aria-current`) e como contorno de foco (com halo `#0a0708` de 6px dentro do `main`). Não depende só de cor (forma mais peso 600) e sobrevive a `forced-colors`.

## Comportamentos do layout

- Skip link `a.visually-hidden-focusable` para `#conteudo`.
- Sidebar: `sidebar_controller.js` é o único dono (sem `data-bs-toggle` nem o JS de Offcanvas). A partir de 48rem recolhe e expande com `aria-expanded` e `localStorage.sidebar`; abaixo de 48rem, com JS, abre como folha (`.offcanvas-md` + `.show`), foca o link atual, prende o Tab, põe `inert` nos irmãos e fecha por Esc, clique fora e "Fechar menu", devolvendo o foco ao gatilho. Sem JS, fica no fluxo.
- Flash: `div.alert.alert-danger` e `div.alert.alert-success` no topo do `main`.
- Tema por tipo: `body[data-kind="library|crypt"]` troca os realces do catálogo para verde ou marrom; a ação e o foco seguem carmesim.

## Decisões em aberto

- Nenhuma para o layout.
