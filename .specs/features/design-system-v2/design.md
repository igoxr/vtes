# Design System v2 Design

**Spec**: `.specs/features/design-system-v2/spec.md`
**Status**: Draft (aguarda aprovação do usuário junto com `tasks.md`)

## Direção visual (impeccable)

**Modo:** Operate (ferramenta de trabalho) com uma entrada Persuade só na home. **Mundo:** a bancada de montagem de decks da v1, agora com as duas metades do jogo à vista: a **Biblioteca** (verde-azulado, em cima, à esquerda, clara) e a **Cripta** (âmbar e vinho, embaixo, à direita, escura). O gradiente diagonal é a assinatura: lê-se como "da biblioteca à cripta".

**Craft floor respeitado:** sem texto em gradiente; sem blur decorativo; raio de card 12 a 16px e pílulas para controles pequenos; elevação declarada uma vez (borda); sem ilustração sketch; o fundo texturizado vem do mundo do assunto (as costas das cartas). Prefere cores explícitas a cadeias de transparência quando o contraste dependeria do contexto: por isso cards, tabelas e caixas ficam opacos e só a camada de fundo é translúcida. **Revisão da T11 (decisão do usuário de 2026-12-14):** o fundo passa a ser o gradiente do usuário, e o conteúdo fica num painel translúcido com blur e sombra (`studio-box`). Esse vidro é pedido explícito do usuário, desvio consciente do craft floor, e o contraste é medido no pior caso composto (seção Fundo da página).

## Tokens novos (`tokens.css`)

| Token | Valor | Origem |
| ----- | ----- | ------ |
| `--library-dark / -mid / -light` | `#162e22` / `#4f9f7c` / `#5fb889` | verde do mármore de `card-library.jpg` (o cinza-azulado `#96aba2` medido antes saiu escuro demais na camada; ajuste pedido pelo usuário em 2026-12-14) |
| `--crypt-dark / -mid / -light` | `#3d2d22` / `#89612e` / `#c4a984` | medido de `card-crypt.png` |
| `--gradient-brand` | `linear-gradient(135deg, var(--library-light) 0%, var(--library-mid) 32%, var(--crypt-mid) 68%, var(--crypt-dark) 100%)` | decisão 3 |
| `--page-base`, `--page-glow`, `--page-teal`, `--page-teal-deep`, `--page-brown`, `--page-brown-deep`, `--page-gradient` | `#161914`; brilho `rgba(31, 138, 126, 0.45)` no canto superior esquerdo até 45%; diagonal `#1b6e64` 0%, `#114740` 28%, `#161914` 55%, `#22170f` 80%, `#2b1b11` 100% | proposta do usuário (T11, 2026-12-14); substitui `--wash-alpha` |
| `--panel-floor`, `--panel-tint`, `--panel-border` | piso `rgba(0, 0, 0, 0.78)` sob a tinta `linear-gradient(145deg, rgba(17, 71, 64, 0.35), rgba(0, 0, 0, 0.52))`; borda `rgba(45, 212, 191, 0.18)` | painel `studio-box-tinted` do usuário; o piso é o pior caso medido |
| `--box-bg`, `--box-border`, `--box-shadow`, `--box-blur` | `rgba(0, 0, 0, 0.45)`, `rgba(255, 255, 255, 0.15)`, `0 25px 50px -12px rgba(0, 0, 0, 0.55)`, `24px` | `studio-box` do usuário (cards e filtros) |

**Contraste do fundo (T11, medido no pior caso real):** o ponto mais claro da página é o brilho sobre `#1b6e64`, `#1d7b70`, onde o mudo dá 1,53 (o primário, 4,2): nenhum texto fica direto no gradiente. Sobre o painel, no pior canto (com a marca-d'água), o fundo compõe `#0c2a27`: primário 12,57, secundário 8,24, mudo 4,57, acento 5,15; um card por cima compõe `#071715` (mudo 5,50). O `studio-box` sozinho (preto 0,45) daria mudo 3,28, a tinta sem piso 1,95 e um piso de 0,76 dá 4,47: o piso de 0,78 é um requisito, não gosto. Blur só faz média de pontos vizinhos, então não passa do máximo medido.

## Fundo da página (DSV-16)

**Revisado na T11 (decisão do usuário de 2026-12-14).** O `body` pinta `--page-base` com `--page-gradient` (`background-attachment: fixed`), no lugar da lavagem `body::before` com `--wash-alpha`. A marca-d'água continua em `body::after` (emblema do logo, canto inferior direito, opacidade 0,06). Em `forced-colors` e `prefers-contrast: more` o `body` volta a `--bg-canvas` chapado e a marca-d'água some. Sem animação.

Painel de conteúdo: `body::before` vira um item de grid na área `main`, com a mesma margem do `main` (24px; 8px até 40rem), para o gradiente aparecer em volta. Ele leva o `studio-box-tinted` do usuário (tinta sobre o piso preto, borda verde-água, raio 16px, sombra, `backdrop-filter: blur(24px)` a partir de 48rem). Fica separado do `main` para a rolagem horizontal e o esmaecimento de borda do `main` não apagarem a borda do painel, e para o `backdrop-filter` não virar bloco de contenção. Abaixo de 48rem não há blur: o painel ocupa a tela sobre um gradiente liso e o blur dobrava o tempo de quadro da rolagem a 390 (CPU ×4: p50 29 ms com blur, 16,7 ms sem). Sem suporte a `backdrop-filter` ou com `prefers-reduced-transparency: reduce`, o painel e os cards ficam em `--bg-surface` opaco; `forced-colors` e `prefers-contrast: more` também tiram sombra e blur. Cards neutros e grupos de filtro usam o `studio-box` (preto 0,45, fio branco 0,15, raio 16px, sombra), sem blur próprio. Os cards de tom (cripta e biblioteca) seguem opacos. O texto continua em `--text-primary`, não em `rgba(255, 255, 255, 0.9)`: a paleta de texto inteira é pergaminho, e o branco frio destoaria do secundário e do mudo sem ganhar contraste.

Desvio do craft floor: vidro e blur, pedidos explicitamente pelo usuário. Ficam restritos ao painel e servem à legibilidade sobre um fundo variável.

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
