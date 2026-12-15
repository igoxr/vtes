# Design System v2 Design

> **Nota de vigência (2026-12-15):** documento histórico. O design system vigente é Bootstrap 5.3 (gem `bootstrap`, Sass compilado pelo `dartsass-rails`, tema escuro por `data-bs-theme="dark"`, componentes ViewComponent em `app/shared`), definido em `.specs/features/bootstrap-design-system/` e na AD-028 de `.specs/STATE.md`. As afirmações normativas abaixo sobre CSS puro sem framework, sem Sass ou gem nova, cascata por `@layer` e o kit de componentes ERB anterior (AD-017, AD-024) foram superadas pela AD-028; os requisitos ficam como registro histórico e para a rastreabilidade das demandas.

**Spec**: `.specs/features/design-system-v2/spec.md`
**Status**: Draft (aguarda aprovação do usuário junto com `tasks.md`)

## Direção visual (impeccable)

**Modo:** Operate (ferramenta de trabalho) com uma entrada Persuade só na home. **Mundo:** a bancada de montagem de decks da v1, agora com as duas metades do jogo à vista: a **Biblioteca** (verde-azulado, em cima, à esquerda, clara) e a **Cripta** (âmbar e vinho, embaixo, à direita, escura). O gradiente diagonal é a assinatura: lê-se como "da biblioteca à cripta".

**Craft floor respeitado:** sem texto em gradiente; sem blur decorativo; raio de card 12 a 16px e pílulas para controles pequenos; elevação declarada uma vez (borda); sem ilustração sketch; o fundo texturizado vem do mundo do assunto (as costas das cartas). Prefere cores explícitas a cadeias de transparência quando o contraste dependeria do contexto: por isso cards, tabelas e caixas ficam opacos e só a camada de fundo é translúcida. **Revisão da T11 (decisão do usuário de 2026-12-14):** o fundo passa a ser o gradiente do usuário, visível atrás da página, com texto em tintas próprias para ele, e só as caixas de filtro levam o vidro do usuário (T11b). Esse vidro é pedido explícito do usuário, desvio consciente do craft floor, e o contraste é medido no pior caso composto (seção Fundo da página).

## Tokens novos (`tokens.css`)

| Token | Valor | Origem |
| ----- | ----- | ------ |
| `--library-dark / -mid / -light` | `#162e22` / `#4f9f7c` / `#5fb889` | verde do mármore de `card-library.jpg` (o cinza-azulado `#96aba2` medido antes saiu escuro demais na camada; ajuste pedido pelo usuário em 2026-12-14) |
| `--crypt-dark / -mid / -light` | `#3d2d22` / `#89612e` / `#c4a984` | medido de `card-crypt.png` |
| `--gradient-brand` | `linear-gradient(135deg, var(--library-light) 0%, var(--library-mid) 32%, var(--crypt-mid) 68%, var(--crypt-dark) 100%)` | decisão 3 |
| `--page-base`, `--page-glow`, `--page-teal`, `--page-teal-deep`, `--page-brown`, `--page-brown-deep`, `--page-gradient` | `#161914`; brilho `rgba(31, 138, 126, 0.45)` no canto superior esquerdo até 45%; diagonal `#1b6e64` 0%, `#114740` 28%, `#161914` 55%, `#22170f` 80%, `#2b1b11` 100% | proposta do usuário (T11, 2026-12-14); substitui `--wash-alpha` |
| `--text-on-wash`, `--text-on-wash-secondary` | `#ffffff`, `#fbf4e8` | T11b: texto direto sobre o gradiente (5,10 e 4,66 no ponto mais claro) |
| `--panel-floor`, `--panel-tint`, `--box-shadow`, `--box-blur` | piso `rgba(0, 0, 0, 0.78)` sob a tinta `linear-gradient(145deg, rgba(17, 71, 64, 0.35), rgba(0, 0, 0, 0.52))`; `0 25px 50px -12px rgba(0, 0, 0, 0.55)`; `24px` | `studio-box-tinted` do usuário, só nas caixas de filtro (T11b); o piso é o pior caso medido |

**Contraste do fundo (T11b, pior caso):** o ponto mais claro da página é o brilho sobre `#1b6e64`, `#1d7b70` (conservador: o `main` começa abaixo da barra; o pixel real mais claro medido nas capturas foi `#1c776d`, a 1440 com o sidebar recolhido). Ali as tintas de superfície reprovam (primário 4,20, secundário 2,75, mudo 1,53) e o carmesim dá 1,72; por isso o texto de `main` fora de caixas usa `--text-on-wash` (5,10) e `--text-on-wash-secondary` (4,66), nunca o mudo, e o foco ganha um halo `--bg-canvas` (carmesim sobre ele, 6,77). Dentro de uma caixa de filtro (tinta sobre piso 0,78), no pior canto com a marca-d'água, o fundo compõe `#0c2a27`: primário 12,57, secundário 8,24, mudo 4,57, acento 5,15. O `studio-box` sozinho (preto 0,45) daria mudo 3,28, a tinta sem piso 1,95 e um piso de 0,76 dá 4,47.

## Fundo da página (DSV-16)

**Revisado na T11 (decisão do usuário de 2026-12-14).** O `body` pinta `--page-base` com `--page-gradient` (`background-attachment: fixed`), no lugar da lavagem `body::before` com `--wash-alpha`. A marca-d'água continua em `body::after` (emblema do logo, canto inferior direito, opacidade 0,06). Em `forced-colors` e `prefers-contrast: more` o `body` volta a `--bg-canvas` chapado e a marca-d'água some. Sem animação.

**T11b (decisão do usuário de 2026-12-14, substitui o painel da T11):** o `main` é transparente e o gradiente aparece inteiro atrás da página. O `main` troca as tintas de texto pelas de gradiente (`--text-primary` → `--text-on-wash`; secundário e mudo → `--text-on-wash-secondary`); `.ui-card`, `.landing-search`, `.flash` e a tabela com formulário opaca em telas estreitas recuperam as tintas de superfície, capturadas no `:root` (`--surface-text-*`). Sobre o gradiente o hover de link engrossa o sublinhado em vez de virar carmesim. O vidro do usuário (tinta sobre piso preto, raio 16px, sombra) fica só nas caixas de filtro (grupos do catálogo e caixas da TWDA); os demais cards voltam ao vinho opaco. Blur de 24px só nas caixas da TWDA a partir de 48rem. Medido com CPU ×4: o blur em cada grupo do catálogo levou a rolagem a 1440 a p50 de 38,8 ms (34,5 ms sem limitar a CPU), contra 16,5 ms sem blur; a 390 dobrava o tempo de quadro. Fallbacks: sem `backdrop-filter` ou com `prefers-reduced-transparency: reduce`, as caixas ficam em `--bg-surface`; `forced-colors` e `prefers-contrast: more` tiram blur e sombra. O texto segue em `--text-primary` (pergaminho), não em `rgba(255, 255, 255, 0.9)`.

Desvio do craft floor: vidro e blur, pedidos explicitamente pelo usuário. Ficam restritos às caixas de filtro.

## Tema por tipo (T13, decisão do usuário de 2026-12-14)

O catálogo (`/cards?kind=`, cripta por padrão) e a página da carta (pelo tipo da carta) põem `data-kind="library|crypt"` no `body`. Assim o sidebar também herda o tipo. Em `tokens.css`, `[data-kind]` liga `--kind-dark` e `--kind-light` aos tokens do lado. Ficam no tom do tipo:
- borda e legenda das caixas de filtro (a legenda ganhou um fundo opaco em pílula, porque metade dela fica sobre o gradiente);
- chips marcados (fundo escuro, borda e texto claros);
- cabeçalho da tabela (fundo escuro, fio claro e texto secundário, porque o mudo reprova no fundo escuro: 3,94 na cripta);
- hover de linha (fundo escuro);
- sublinhado do nome em hover;
- borda decorativa do campo em foco;
- item atual do sidebar.

A ação principal e o contorno de foco continuam carmesim (P5). As cores do tipo nunca tocam o gradiente nu: a `--library-light` dá 2,11 no ponto mais claro. O meio-tom da cripta (`#89612e`) não é usado: dá 2,39 sobre `--crypt-dark`. Pares medidos:

| Par | Biblioteca | Cripta |
| --- | ---------- | ------ |
| `--kind-light` sobre `--kind-dark` | 6,01 | 5,86 |
| `--kind-light` numa caixa de filtro (`#0c2a27`) | 6,33 | 6,80 |
| `--kind-light` sobre `--bg-surface` | 8,05 | 8,65 |

As tintas de gradiente e de superfície (primária e secundária) ficam todas ≥ 4,5 sobre `--kind-dark`.

## Componentes (shadcn em ERB, DSV-02/03)

Partials em `app/views/components/`, chamadas por helpers (`ui_button`, `ui_card`, `ui_badge`, `ui_input`, `ui_toggle_group`, `ui_tabs`, `ui_separator`) em `app/helpers/ui_helper.rb`. Classes em `components.css` com prefixo `ui-` e `data-slot` iguais aos do shadcn (`card`, `card-header`, `card-title`, `card-description`, `card-content`, `card-footer`, `button`, `badge`, `input`, `toggle-group`, `toggle-group-item`, `tabs`, `separator`, `sidebar`, `sheet`).

| Componente | Variantes / anatomia | Substitui |
| ---------- | -------------------- | --------- |
| button | `default` (ação carmesim), `secondary`, `outline`, `ghost`, `destructive`; `sm`, `default`, `lg` | `.button--primary`, botões nus |
| card | header, title, description, content, footer; variante `library` e `crypt` com borda e realce da cor do lado | caixas `.filter-group`, `.filter-box` |
| badge | `default`, `secondary`, `outline`; tom `library`/`crypt` | selo ⚠ e rótulos |
| input | campo com rótulo, descrição e erro (`aria-describedby`) | `search_field`, `text_field` |
| toggle group | itens checkbox/radio com o estado `data-state=on` (os chips de hoje) | `.chips` |
| tabs | `role=tablist` links com `aria-current` | `nav` de abas |
| separator | `hr` com `role=separator` | `hr`/bordas |
| sidebar + sheet | seções, recolher, drawer em telas estreitas | nada: soma-se à barra superior, que continua (revisão de 2026-12-14) |

Os chips mantêm o `input` nativo (Test Contract): o toggle group é CSS e markup, não um widget novo.

## Sidebar e landing (DSV-05/06/07)

**Revisado em 2026-12-14 por decisão do usuário (manter os dois menus).** A barra superior continua sendo `body > nav` (a mesma marca e a mesma lista de links da v1, com um botão Menu no início), presa no topo (`position: sticky`, fundo opaco `--bg-surface`). Abaixo dela, à esquerda, o sidebar é um `<aside id="sidebar">` com o próprio `<nav aria-label="Seções">` (Início; Cartas: Cripta, Biblioteca; Decks vencedores; autenticado: Minha coleção, Meus decks), também preso (sticky) entre a barra e o rodapé; assim `body > nav` segue um só, com um só `aria-current`. O botão Menu recolhe o sidebar (offcanvas) e grava a preferência em `localStorage` via Stimulus (`sidebar_controller.js`, importmap; o `<head>` reaplica a preferência antes da primeira pintura); abaixo de 48rem o mesmo `aside` vira sheet aberto pelo Menu, com o resto da página `inert`, Tab circular e `Esc` para fechar. O rodapé fica preso na base, compacto (selo Dark Pack 44px e o aviso de fã em uma linha); "Créditos e direitos" (`<details>`) abre para cima os demais avisos. Sticky em vez de fixed: barra e rodapé mantêm o lugar no fluxo, então o `main` nunca fica coberto, seja qual for a altura deles em 390 ou 320px. Abaixo de 40rem a barra rola de lado numa linha só (56px). Motivo: o usuário quis manter a barra superior que conhece e somar o sidebar proposto.

Home (`/`): hero com o logo, uma caixa de busca (`GET /cards?q=`), e dois cards lado a lado: **Cripta** (âmbar) e **Biblioteca** (verde-azulado), cada um com título, descrição e seta, no padrão do bloco "Video | Image" da referência, sem copiar a arte.

**Menu (T14, decisão do usuário de 2026-12-14):** a barra superior e o sidebar seguem a mesma ordem.
- Barra: VTES, Biblioteca, Cripta, o grupo **Decks** e Minha coleção (autenticado). O grupo é um `span role="group"` com o rótulo "Decks" e os links **Vencedores** (`/twda`) e, autenticado, Meus decks. Os links continuam dentro do único `body > nav`.
- Sidebar: Início; Cartas (Biblioteca, Cripta); Decks (Vencedores, Meus decks), como seção com título; separador; Minha coleção.

O `aria-current` não muda: Vencedores marca `/twda`, e `/decks/:id` marca Meus decks como seção. O `h1` da TWDA continua "Decks vencedores (TWDA)".

## Logo e favicon (DSV-10/15)

Backup do atual em `public/branding/v1/` (`icon.svg`, `icon.png`, `icon-maskable.png`, `apple-touch-icon.png` e `REVERTER.md`). Novo logo: a moeda `#360511` ganha um anel duplo, o lado esquerdo/superior do anel em verde-azulado e o direito/inferior em âmbar (o gradiente da marca, em linhas finas), e o emblema em carmesim mantém o acento. O favicon usa a versão simplificada (anel único) para 16 e 32px.

## Rodapé (DSV-14)

Partial `shared/_legal.html.erb` com o selo Dark Pack (`public/img/dark-pack.png`, 44×44, link `rel="noopener"`), o aviso de trabalho de fã com o nome do app, o crédito KRCG e o aviso em inglês com `translate="no"`. Textos em `pt-BR.yml`. Substitui a linha atual de `icons_notice`.

## Mudanças de markup e testes

- Sidebar: `body > nav` continua a barra superior, com a mesma lista e ordem de links (o teste de ordem não muda); o sidebar é um `aside` com `nav` próprio, então os testes que listam todos os `nav` da página (`assert_nav_labels`) ganham o rótulo "Seções".
- Chips e tabelas: o markup interno (inputs nativos, `table` irmãs sem wrapper) não muda.
- Novos testes: contraste das paradas compostas do gradiente (função pura), paridade de tokens com `public/*.html`, presença do rodapé legal, sidebar com `aria-current`, home com busca e dois cards.
- `bin/ci` N3 em cada fase; capturas manuais em 1440, 390 e 320 (AD-014).

## Risks

| Risco | Efeito | Mitigação |
| ----- | ------ | --------- |
| Gradiente reduz legibilidade | Texto mudo abaixo de 4,5:1 | Alfa máximo 0,18 e teste de pior caso |
| Sidebar quebra testes de nav | Falha em `cards_controller_test` | Manter `body > nav` |
| Peso do SVG de fundo | Pintura lenta | SVG vetorial pequeno, fixo, sem filtro |
| Direitos do selo e do texto legal | Uso indevido | Copiar o texto do trecho fornecido e o selo da referência, com o nome do app |

## Candidatas a AD

AD-024 componentes shadcn em ERB sem Node; AD-025 gradiente de marca e camada de fundo translúcida; AD-026 logo v2 com backup.

## Rastreabilidade (requisito → tarefa)

| DSV | Tarefas |
| --- | ------- |
| 01, 04, 16 | T1, T3 |
| 02, 03 | T4 |
| 05 | T5 |
| 06, 07 | T6 |
| 08, 09 | T7, T8 |
| 10, 15 | T2 |
| 11, 12 | T9 |
| 13 | T1, T2 (só cores) |
| 14 | T3 |

São 16 de 16 requisitos mapeados.
