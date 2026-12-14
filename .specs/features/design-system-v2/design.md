# Design System v2 Design

**Spec**: `.specs/features/design-system-v2/spec.md`
**Status**: Draft (aguarda aprovação do usuário junto com `tasks.md`)

## Direção visual (impeccable)

**Modo:** Operate (ferramenta de trabalho) com uma entrada Persuade só na home. **Mundo:** a bancada de montagem de decks da v1, agora com as duas metades do jogo à vista: a **Biblioteca** (verde-azulado, em cima, à esquerda, clara) e a **Cripta** (âmbar e vinho, embaixo, à direita, escura). O gradiente diagonal é a assinatura: lê-se como "da biblioteca à cripta".

**Craft floor respeitado:** sem texto em gradiente; sem blur decorativo; raio de card 12 a 16px e pílulas para controles pequenos; elevação declarada uma vez (borda); sem ilustração sketch; o fundo texturizado vem do mundo do assunto (as costas das cartas). Prefere cores explícitas a cadeias de transparência quando o contraste dependeria do contexto: por isso cards, tabelas e caixas ficam opacos e só a camada de fundo é translúcida.

## Tokens novos (`tokens.css`)

| Token | Valor | Origem |
| ----- | ----- | ------ |
| `--library-dark / -mid / -light` | `#162e22` / `#4f9f7c` / `#5fb889` | verde do mármore de `card-library.jpg` (o cinza-azulado `#96aba2` medido antes saiu escuro demais na camada; ajuste pedido pelo usuário em 2026-12-14) |
| `--crypt-dark / -mid / -light` | `#3d2d22` / `#89612e` / `#c4a984` | medido de `card-crypt.png` |
| `--gradient-brand` | `linear-gradient(135deg, var(--library-light) 0%, var(--library-mid) 32%, var(--crypt-mid) 68%, var(--crypt-dark) 100%)` | decisão 3 |
| `--wash-alpha` | `0.18` | pior caso medido |

**Contraste do fundo (medido, alfa 0,18 sobre `#0a0708`):** parada mais clara `#19271f` (`--library-light` `#5fb889`): primário 12,81, secundário 8,39, mudo 4,65. A `crypt-light` compõe `#2b241e` (mudo 4,58). Com alfa 0,25 o mudo cai a 3,88: o teto de 0,18 é um requisito, não gosto.

## Fundo da página (DSV-16)

`body::before { position: fixed; inset: 0; z-index: -1; background: var(--gradient-brand); opacity: var(--wash-alpha); pointer-events: none }` mais uma segunda camada fixa com o emblema do logo (SVG em `public/branding/`), grande, no canto inferior direito, opacidade ~0,06, `aria-hidden` (é CSS, sem elemento). `body` mantém `--bg-canvas`. Em `forced-colors` e `prefers-contrast: more` as duas camadas somem. Sem animação.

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
