# Design System v2 Tasks

> **Nota de vigência (2026-12-15):** documento histórico. O design system vigente é Bootstrap 5.3 (gem `bootstrap`, Sass compilado pelo `dartsass-rails`, tema escuro por `data-bs-theme="dark"`, componentes ViewComponent em `app/shared`), definido em `.specs/features/bootstrap-design-system/` e na AD-028 de `.specs/STATE.md`. As afirmações normativas abaixo sobre CSS puro sem framework, sem Sass ou gem nova, cascata por `@layer` e o kit de componentes ERB anterior (AD-017, AD-024) foram superadas pela AD-028; os requisitos ficam como registro histórico e para a rastreabilidade das demandas.

## Execution Protocol (MANDATORY -- do not skip)

Implemente estas tarefas com a skill `tlc-spec-driven`: **ative-a pelo nome e siga o fluxo Execute e as Critical Rules.** Não procure os arquivos da skill pelo caminho no sistema de arquivos. As tarefas de UI e CSS também seguem a skill `impeccable` (leia `reference/craft-floor.md` antes de editar UI).

**Se a skill não puder ser ativada, PARE e avise o usuário - não prossiga sem ela.**

---

**Spec**: `.specs/features/design-system-v2/spec.md`
**Design**: `.specs/features/design-system-v2/design.md`
**Status**: Aprovado em 2026-12-14; T1 a T9 e adendos T9b, T11 a T14 executados; T10 (fechamento) e verificação final em andamento

**Convenções:** AD-007 (chaves I18n em inglês, texto novo só em `pt-BR.yml`); AD-014 (sem teste de sistema em navegador); Test Contract da spec intocado, sem asserção removida ou afrouxada; sem npm, Tailwind, React, gem, push, MR, merge ou deploy; commits Conventional pt-BR validados com `check_commit.py`.

## Gate Check Commands

| Gate | Quando usar | Comando |
| ---- | ----------- | ------- |
| Quick (N2) | Só CSS e teste de tokens | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/design_tokens_contrast_test.rb` |
| Full (N2) | View, helper, locale ou `public/` | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Build (N3) | Última tarefa de cada fase | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Só documentação | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/design-system-v2/spec.md --strict && python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_tasks.py .specs/features/design-system-v2/tasks.md --strict` |

---

## Execution Plan

10 tarefas em 5 fases, em sequência. Designer: T1 a T8 e T10; Validador: T9.

---

## Test Coverage Matrix

| Requisito | Tipo de teste | Onde | Tarefa |
| --------- | ------------- | ---- | ------ |
| DSV-01, DSV-04, DSV-16 | unit (contraste e paridade) | `test/integration/design_tokens_contrast_test.rb` | T1, T3 |
| DSV-02, DSV-03 | helper | `test/helpers/ui_helper_test.rb` | T4 |
| DSV-05 | integration | `test/integration/design_system_markup_test.rb` | T5 |
| DSV-06, DSV-07 | controller | `test/controllers/home_controller_test.rb` | T6 |
| DSV-08, DSV-09 | controller, integration | suíte existente | T7, T8 |
| DSV-10, DSV-15 | visual manual e `cmp` | capturas e backup | T2 |
| DSV-11, DSV-12 | visual manual | `validation.md` | T9 |
| DSV-13 | revisão (só cores) | `git diff` sem imagens novas além do selo | T1, T2 |
| DSV-14 | integration | `design_system_markup_test.rb` | T3 |

---

## Task Breakdown

### Phase 1: Fundação (cores, logo, fundo, rodapé)

```
T1 → T2 → T3
```

#### T1: Tokens de cripta e biblioteca, gradiente e teste de contraste

**What**: Declarar `--library-*`, `--crypt-*`, `--gradient-brand` e `--wash-alpha: 0.18` em `tokens.css`, copiar nas 5 páginas de `public/`, e estender o teste de contraste com a composição de cada parada sobre `--bg-canvas` (texto primário, secundário e mudo ≥ 4,5:1).
**Where**: `app/assets/stylesheets/tokens.css`
**Also**: `test/integration/design_tokens_contrast_test.rb`, `public/*.html`
**Depends on**: None
**Requirement**: DSV-01, DSV-04, DSV-13

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Tokens declarados e iguais nas 5 páginas estáticas (teste de paridade)
  - Evidence: `app/assets/stylesheets/tokens.css:44-58` (inclui `--watermark-alpha: 0.06`, usado na T3); `test/integration/design_tokens_contrast_test.rb:193-198` (valores e gradiente) e `:274` `assert_equal @tokens, page` nas 5 páginas; os 5 blocos `<style>` têm o mesmo md5
- [x] Teste de pior caso falha se `--wash-alpha` subir para 0,25 (discriminação)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:201-218` lê o alfa e as paradas do token (`:204` teto 0,18; mudo 4,65 na parada mais clara), `:221-233` marca-d'água só na metade da cripta (mudo mínimo 4,72) e `:235-247` rejeita 0,25 (mudo 4,02). Mutação real `--wash-alpha: 0.25` → 4 falhas, EXIT=1; restaurado (valores após o verde do card, pedido do usuário em 2026-12-14)
- [x] Gate Quick (N2) verde
  - Evidence: `Gate: T1 | base 3733e29 | exigido N2 (Full, por tocar public/) | executado Quick 15 runs, 880 assertions, 0 failures, EXIT=0 e Full 965 runs, 6537 assertions, 0 failures, 0 errors, 0 skips, EXIT=0`

**Tests**: unit
**Gate**: Quick (N2)

**Commit**: `feat(design-system): declarar os tokens de cripta, biblioteca e gradiente`

---

#### T2: Logo e favicon novos, com backup

**What**: Copiar os arquivos atuais para `public/branding/v1/` com `REVERTER.md`; criar o logo v2 (moeda `#360511`, anel em verde-azulado e âmbar, emblema carmesim), `icon.svg`, PNGs, maskable, apple-touch, favicon simplificado, `theme-color` e manifest.
**Where**: `public/icon.svg`
**Also**: `public/icon.png`, `public/icon-maskable.png`, `public/apple-touch-icon.png`, `public/branding/v1/`, `app/views/layouts/application.html.erb`, `app/views/pwa/manifest.json.erb`
**Depends on**: T1
**Requirement**: DSV-10, DSV-13, DSV-15

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`

**Done when**:
- [x] `public/branding/v1/` contém os 4 arquivos atuais byte a byte (`cmp`) e `REVERTER.md` com os comandos
  - Evidence: `cp -p` + `cmp` sem diferença em `icon.svg`, `icon.png`, `icon-maskable.png` e `apple-touch-icon.png`; `public/branding/v1/REVERTER.md:12-17` restaura os arquivos, o `theme-color` e as cores do manifest
- [x] Logo v2 legível a 16, 32 e 512px (captura)
  - Evidence: captura no Chrome headless (16, 24 na navegação, 32, 180 e 512; fora do git): moeda `#360511`, metade da biblioteca `#4fb3a3` em cima à esquerda, metade da cripta `#dda15a` embaixo à direita, emblema `#ff5e6f`. Fonte detalhada (anel duplo) em `public/branding/logo.svg` e `logo-maskable.svg` (zona segura 80%), rasterizada em `icon-maskable.png` 512 e `apple-touch-icon.png` 180; favicon simplificado (anel único, traço grosso) em `public/icon.svg`, que também é a marca de 24px da navegação, e rasterizado em `icon.png` 512 (o fallback PNG do favicon; correção no commit seguinte ao da T3). Anéis ≥ 7:1 sobre a moeda. `theme-color` `#150a0d` (`app/views/layouts/application.html.erb:20`) e manifest `theme_color` `#150a0d`, `background_color` `#0a0708` (`app/views/pwa/manifest.json.erb:20-21`)
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T2 | base 97b6c3a | exigido N2 | executado Full 965 runs, 6537 assertions, 0 failures, 0 errors, 0 skips, EXIT=0`

**Tests**: unit, visual manual
**Gate**: Full (N2)

**Commit**: `feat(design-system): renovar logo e favicon com backup da versão anterior`

---

#### T3: Fundo em gradiente, marca-d'água e rodapé legal

**What**: Camada fixa `body::before` com o gradiente e o emblema em marca-d'água, sem efeito em `forced-colors`; partial `shared/_legal.html.erb` com selo Dark Pack, aviso de trabalho de fã, crédito KRCG e aviso em inglês; textos em `pt-BR.yml`; copiar `dark-pack.png` para `public/img/`.
**Where**: `app/assets/stylesheets/base.css`
**Also**: `app/views/shared/_legal.html.erb`, `app/views/layouts/application.html.erb`, `config/locales/pt-BR.yml`, `public/img/dark-pack.png`, `test/integration/design_system_markup_test.rb`
**Depends on**: T2
**Requirement**: DSV-14, DSV-16

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Teste: rodapé tem o selo com `rel=noopener`, o aviso de fã, o crédito KRCG e `p[translate=no]`
  - Evidence: `test/integration/design_system_markup_test.rb:395-410` (`:399` link do selo com `target=_blank`, `rel~=noopener` e `aria-label`, `:403-406` aviso de fã e créditos KRCG, `:407` `p[translate=no][lang=en]`, `:409` `public/img/dark-pack.png`); partial `app/views/shared/_legal.html.erb`, renderizada em `app/views/layouts/application.html.erb:42`; textos em `config/locales/pt-BR.yml` (`shared.legal`). O crédito das fontes de ícones ficou num parágrafo próprio que cita o acordo Dark Pack, então `:392` (`body > footer`, `text: /Dark Pack/`) segue intocado
- [x] Captura em 1440 e 390 mostra o texto legível sobre a parte mais clara do fundo (registrar)
  - Evidence: capturas Chrome headless em 1440×900, 390×844 e 320×700 de `/` e `/cards?kind=crypt` (servidor próprio na porta 3462, anônimo, encerrado; fora do git): rodapé e título legíveis; a parte mais clara (canto superior esquerdo) fica sob a navegação opaca e sob o título da home. Camada em `app/assets/stylesheets/base.css:27-31`, marca-d'água `:35-43` (`app/assets/images/watermark.svg`, máscara de 50vmin no canto inferior direito), sem efeito em `forced-colors` e `prefers-contrast: more` (`:45-50`); selo sem distorção por `object-fit: contain` (`app/assets/stylesheets/components.css:227`). Resíduo: em ≤ 40rem as capas opacas da dica de rolagem do `main` (`base.css`, bloco `max-width: 40rem`) aparecem como faixas escuras nas bordas
- [x] Gate Full (N2) e depois Build (N3) verdes
  - Evidence: `Gate: T3 | base ca73aa3 | exigido N3 | executado Full 966 runs, 6555 assertions, 0 failures, 0 errors, 0 skips, EXIT=0 e bin/ci (Setup, rubocop, bundler-audit, importmap audit, Brakeman, 966 runs 0 failures, seeds) EXIT=0`

**Tests**: integration, visual manual
**Gate**: Build (N3)

**Commit**: `feat(design-system): aplicar o gradiente de fundo e o rodapé de fã`

---

### Phase 2: Componentes

```
T4 → T5
```

#### T4: Kit de componentes ERB (button, card, badge, input, toggle group, tabs, separator)

**What**: Criar `ui_helper.rb`, os partials em `app/views/components/` e as classes `ui-*` em `components.css` com as variantes e os `data-slot` do shadcn; teste de helper por componente.
**Where**: `app/helpers/ui_helper.rb`
**Also**: `app/views/components/`, `app/assets/stylesheets/components.css`, `test/helpers/ui_helper_test.rb`
**Depends on**: T3
**Requirement**: DSV-02, DSV-03

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Cada componente renderiza com as variantes e `data-slot` esperados (teste)
  - Evidence: `test/helpers/ui_helper_test.rb` (14 testes): button `:10-39` (5 variantes × 3 tamanhos, link com `href`, `type=submit`, variante desconhecida levanta `ArgumentError`), card `:42-62` (slots `card-header/title/description/content/footer`, tons `library`/`crypt`), badge `:65-73`, input `:76-94` (`label[for]`, `aria-describedby` com descrição e erro, `aria-invalid`), toggle group `:97-113` (checkbox/radio nativos, `checked` e `data-state` pelo selecionado), tabs `:116-121`, separator `:124-130`, partial + regra `.ui-*` por componente `:134-142`. Helpers em `app/helpers/ui_helper.rb`, partials em `app/views/components/` (7), classes em `app/assets/stylesheets/components.css:480-824` (`@layer components`, depois de `controls`). SPEC_DEVIATION: tabs são `nav` de links com `aria-current="page"`, não `role=tablist` (um tablist exige `role=tab`, `aria-selected` e setas; essas abas trocam de página), anotado em `app/views/components/_tabs.html.erb:1-3`
- [x] Nenhuma dependência nova (`git diff Gemfile Gemfile.lock` vazio)
  - Evidence: `git diff 595b6ef -- Gemfile Gemfile.lock package.json` vazio; sem Tailwind/`@apply` (`test/helpers/ui_helper_test.rb:141`)
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T4 | base 3b8861d | exigido N2 | executado Full 980 runs, 6629 assertions, 0 failures, 0 errors, 0 skips, EXIT=0` (966 + 14 novos); rubocop sem ofensas nos 2 arquivos Ruby

**Tests**: helper
**Gate**: Full (N2)

**Commit**: `feat(design-system): criar o kit de componentes em ERB no padrão shadcn`

---

#### T5: Sidebar e sheet

**What**: Trocar a barra superior por `body > nav` lateral com seções, recolhível (Stimulus por importmap, preferência em `localStorage`), sheet abaixo de 48rem com foco preso e `Esc`; `aria-current` pelo helper atual. **Revisão do usuário (2026-12-14):** manter os dois menus. A barra superior (`body > nav`, mesma marca e mesma lista) fica presa no topo com o botão Menu; o sidebar vira `<aside>` com `<nav aria-label="Seções">`, preso abaixo dela, recolhível, e sheet abaixo de 48rem; o rodapé fica preso na base, compacto, com "Créditos e direitos" abrindo para cima.
**Where**: `app/views/layouts/application.html.erb`
**Also**: `app/javascript/controllers/sidebar_controller.js`, `app/assets/stylesheets/components.css`, `config/importmap.rb`, `test/integration/design_system_markup_test.rb`, `test/controllers/cards_controller_test.rb`, `app/views/components/_sidebar.html.erb`, `app/views/shared/_legal.html.erb`, `app/assets/stylesheets/base.css`, `config/locales/pt-BR.yml`
**Depends on**: T4
**Requirement**: DSV-05

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] `body > nav` continua filho direto e com `aria-label`; um só item com `aria-current`
  - Evidence: `test/integration/design_system_markup_test.rb:40-47` (`body > nav` 1, `aria-label`, mesma lista e ordem da v1: VTES, Cripta, Biblioteca, Decks vencedores e, autenticado, Minha coleção e Meus decks), `:56`, `:74`, `:99` e `:270` (um só `body > nav a[aria-current]`), `:81-100` (`body > aside#sidebar` com `nav[aria-label=Seções]`: Início; Cartas com Cripta e Biblioteca sob `#sidebar-cards`; Decks vencedores; autenticado, Minha coleção e Meus decks, com `aria-current` próprio), `:102-111` (botão Menu dentro da barra, depois do link de pulo, `aria-controls=sidebar`, `aria-expanded`; Esc e Fechar menu), `:113-117` (`controllers/sidebar_controller` no importmap; `config/importmap.rb` não muda porque `app/javascript/controllers/index.js:4` usa `eagerLoadControllersFrom`), `:119-126` (rodapé compacto: aviso de fã na linha, "Créditos e direitos" com os outros dois avisos; o teste DSV-14 do rodapé segue intocado). Layout em `app/views/layouts/application.html.erb:24-47` (script no `<head>` reaplica a preferência antes da primeira pintura; barra; `render "components/sidebar"`), partial `app/views/components/_sidebar.html.erb` (SPEC_DEVIATION do sheet anotada nas linhas 1-5), `app/views/shared/_legal.html.erb`; comportamento em `app/javascript/controllers/sidebar_controller.js` (preferência `:37`, fecha antes do cache do Turbo `:20`, Tab circular `:59-70`, clique fora `:72-75`, `inert` `:86-90`); CSS em `app/assets/stylesheets/base.css:201-303` (barra, aside e rodapé `sticky`, grid do body) e `app/assets/stylesheets/components.css:38-175` (sidebar e sheet) e `:328-413` (rodapé). Verificação no Chrome headless (clone descartável `vtes_shot_dsv`, porta 3463): em 1440, 390 e 320 a barra fica em `top: 0` e o rodapé em `bottom = altura da tela` depois de rolar, e no fim da página o `main` termina exatamente no topo do rodapé (839/783/639); barra de 56px também em 390 e 320 (uma linha com rolagem lateral); 1440 recolhe (`aside` `display: none`) e reabre, e a escolha sobrevive a visita Turbo e recarga; 390 e 320 abrem o sheet com `main.inert = true`, 9 Tabs ficam no `aside`, Esc fecha com foco no Menu, link do sheet + voltar não restaura sheet aberto; "Créditos e direitos" abre para cima em 1440 e 320. Faixas escuras do `main` em ≤ 40rem corrigidas em `ee936a3` e `f910d28` (máscara da dica de rolagem por cima das tabelas opacas)
- [x] Teste de ordem dos links ajustado só para as seções novas, com o motivo no commit
  - Evidence: com a revisão de 2026-12-14 a barra volta à lista da v1, então `test/integration/design_system_markup_test.rb:12-22` (`main_links`) e `:38-48` voltam a ser os de antes de `674ab69`; o que muda são as listas de todos os `nav` da página (`assert_nav_labels`, `:175` e as chamadas em `:219-261`), que ganham "Seções", o `nav` novo do sidebar. O sidebar usa `div`, não `ul/li`, para não alterar `twda_decks_controller_test.rb:237` (`li a` da página)
- [x] Gate Full (N2) e depois Build (N3) verdes
  - Evidence: `Gate: T5 | base ee936a3 | exigido N3 | executado Full 983 runs, 6650 assertions, 0 failures, 0 errors, 0 skips, EXIT=0 e bin/ci (Setup, rubocop 221 arquivos sem ofensas, bundler-audit, importmap audit, Brakeman sem avisos, 983 runs 0 failures, seeds) EXIT=0`; revisão dos dois menus: `Gate: T5 (revisão) | base f910d28 | exigido N3 | executado Full 984 runs, 6652 assertions, 0 failures, 0 errors, 0 skips, EXIT=0 e bin/ci (rubocop 221 arquivos sem ofensas, Brakeman sem avisos, 984 runs 0 failures) EXIT=0`; correção do grid (rodapé esticado em página curta abaixo de 48rem): `Gate: T5 (grid) | base aa02185 | exigido N3 | executado Full 984 runs, 6652 assertions, 0 failures, 0 errors, 0 skips, EXIT=0 e bin/ci EXIT=0`. Conferido no Chrome headless: rodapé com 61px em `/` e `/session/new` a 390 e 320, com e sem `html[data-js]`; 22 Tabs em `/decks/1` a 390 sem foco coberto pela barra nem pelo rodapé (WCAG 2.4.11)

**Tests**: integration
**Gate**: Build (N3)

**Commit**: `feat(design-system): trocar a barra superior por sidebar recolhível`

---

### Phase 3: Telas

```
T6 → T7 → T8
```

#### T6: Landing na home

**What**: Hero com logo, busca central que envia ao catálogo e dois cards (Cripta âmbar, Biblioteca verde-azulado) com seta, usando os componentes da T4.
**Where**: `app/views/home/index.html.erb`
**Also**: `config/locales/pt-BR.yml`, `test/controllers/home_controller_test.rb`
**Depends on**: T5
**Requirement**: DSV-06, DSV-07

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`

**Done when**:
- [x] A busca da home vai a `GET /cards` com `q` (teste)
  - Evidence: `test/controllers/home_controller_test.rb:17-23` (dentro de `main#conteudo`: `form[action=/cards][method=get]` com `label[for=q]` "Buscar cartas", `input#q[type=search][name=q]`, rádios `kind` com Cripta marcada, `input.button--primary[type=submit][value=Buscar]` sem `name`), `:31-38` (o mesmo para visitante e autenticado), `:40-46` (o catálogo recebe `q` e `kind` da home). A view é `app/views/home/show.html.erb` (`HomeController#show`), não `index.html.erb` como diz o **Where**: o arquivo da tarefa estava com o nome errado. Hero com o logo `public/branding/logo.svg` (`alt=""`, porque o `h1` já diz VTES), `h1` e boas-vindas de antes mantidos (`app/views/home/show.html.erb:3-5`). O rádio Cripta/Biblioteca existe porque `/cards` sem `kind` cai na cripta, e uma carta da biblioteca procurada pela home não seria achada
- [x] Os dois cards linkam a `cards_path(kind: crypt|library)` (teste)
  - Evidence: `test/controllers/home_controller_test.rb:25-28` (`main#conteudo .ui-card[data-tone=crypt|library] h2 a[href=/cards?kind=…]` com o texto Cripta/Biblioteca, e seta `svg[aria-hidden=true]`; o escopo em `main` impede que os links da barra e do sidebar satisfaçam o teste). CSS `app/assets/stylesheets/components.css:826-983`: card inteiro clicável por `::after` esticado do link do título, contorno de foco no card, borda em diagonal clara→escura do lado sobre a tinta opaca (texto nunca sobre o gradiente), seta SVG própria que anda 4px no hover (sem movimento em `prefers-reduced-motion`), `forced-colors` com `CanvasText`/`Highlight`. Um botão primário na home: `ui_button_attributes` (`app/helpers/ui_helper.rb:16-22`) dá `.button--primary` à variante `default`, então `ui_button` e os `submit_tag` do kit seguem contados pelo DSY-16 (`test/helpers/ui_helper_test.rb:34-46`); `home#show` saiu de `WITHOUT_PRIMARY` (`test/integration/design_system_markup_test.rb:356-359`), o que aperta a asserção de 0 para exatamente 1. Capturas (clone `vtes_shot_dsv2`, porta 3464): 1440 com os dois cards lado a lado e 390 empilhados, com o botão Buscar na linha do campo
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T6 | base d8c1320 | exigido N2 | executado Full 987 runs, 6725 assertions, 0 failures, 0 errors, 0 skips, EXIT=0` (984 + 3 novos); rubocop sem ofensas nos 4 arquivos Ruby

**Tests**: controller
**Gate**: Full (N2)

**Commit**: `feat(design-system): criar a landing com busca e atalhos de cripta e biblioteca`

---

#### T7: Catálogo com os componentes

**What**: Migrar filtros (grupos para card, chips para toggle group, botões e campos para os helpers), tabela e paginação do catálogo, sem mudar rotas, textos nem parâmetros.
**Where**: `app/views/cards/_search_form.html.erb`
**Also**: `app/views/cards/_results.html.erb`, `app/helpers/cards_helper.rb`, `app/assets/stylesheets/components.css`
**Depends on**: T6
**Requirement**: DSV-08, DSV-09

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Suíte do catálogo verde sem asserção removida
  - Evidence: nenhum teste existente alterado nesta tarefa; os seletores congelados seguem verdes: `test/integration/design_system_markup_test.rb:437-441` (`fieldset.filters > legend`, `fieldset.filter-group > legend`, `.chips label input[name='clans[]']`, ícones `aria-hidden`), `test/controllers/cards_controller_test.rb:180` (`input[type=submit][value=Buscar]`), `test/integration/design_system_markup_test.rb:214-220` (paginação nomeada) e `:347-351` (`p.error[role=alert]`). Teste novo `test/integration/design_system_markup_test.rb:445-460`: grupo como `fieldset.filter-group.ui-card[data-slot=card]` com a `legend`; itens `label.ui-toggle-group-item` com `data-state` on/off sobre `input` nativo checkbox e radio; `label.ui-label[for=q] + input.ui-input#q[type=search]` e `label[for=scope] + select#scope`; `input.ui-button.button--primary[type=submit]` "Buscar"; "Limpar critérios" como `a.ui-button[data-variant=ghost]`; `nav.ui-pagination` com `a.ui-button[data-variant=outline]`. Implementação: `app/helpers/cards_helper.rb:140-170` (`filter_checkboxes`/`filter_radios` emitem os itens do toggle group por `filter_chip`; `filter_group` dá ao `fieldset` as classes `filter-group ui-card` e ao `div` `chips ui-toggle-group`; os nomes de parâmetro, o padrão "any"/"ANY" e o primeiro rádio marcado não mudam), `app/views/cards/_search_form.html.erb:13-18,55-58`, `app/views/cards/_results.html.erb:25-28`. CSS `app/assets/stylesheets/components.css`: `.filter-group.ui-card` (`:227`) mantém a `legend` na borda na cor da legenda (decisão de `8418053`), as regras `.chips > label` saíram porque `.ui-toggle-group-item` as cobre, `.chips--scroll` (`:248`) fica, `.ui-pagination` (`:741`). A tabela continua `shared/_table` sem wrapper. Capturas no clone (porta 3464): cripta e biblioteca em 1440 (filtros e listagem 40/60, nome em negrito sem sublinhado) e 390 (empilhado), paginação com Anterior/Próxima em botões outline de 32px
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T7 | base 181fb1b | exigido N2 | executado Full 988 runs, 6741 assertions, 0 failures, 0 errors, 0 skips, EXIT=0` (987 + 1 novo); rubocop sem ofensas

**Tests**: controller, integration
**Gate**: Full (N2)

**Commit**: `refactor(design-system): migrar o catálogo para os componentes`

---

#### T8: TWDA, decks e coleção com os componentes

**What**: Migrar formulários, botões, abas e tabelas de TWDA, decks, coleção e importação para os componentes.
**Where**: `app/views/twda_decks/index.html.erb`
**Also**: `app/views/decks/`, `app/views/collections/`, `app/views/collection_imports/`
**Depends on**: T7
**Requirement**: DSV-08, DSV-09

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Suíte completa verde; tabelas irmãs sem wrapper
  - Evidence: nenhum teste existente alterado nesta tarefa. Os seletores do Test Contract seguem verdes: `table:nth-of-type(N)` e `td:nth-child(N)` do deck (`decks_controller_test.rb`, `deck_cards_controller_test.rb`), `tbody tr form input[type=submit]`, `input[type=submit][formaction]`, `css_select("nav").last` com um só link na paginação da TWDA (`twda_decks_controller_test.rb:135`), `assert_nav_labels` com o `filter_label` da importação (`test/integration/design_system_markup_test.rb:232-240`), e um botão primário por página (`:361-372`). Teste novo `test/integration/design_system_markup_test.rb:461-485`: TWDA com as duas caixas `.filter-bar.filter-box.ui-card`, campos `label.ui-label + input.ui-input`/`select`, Buscar como `input.ui-button.button--primary` e "Limpar critérios" ghost; deck com as ações da página em `.page-actions` (outline e `button_to` destructive) e, nas linhas, Alterar outline e Remover destructive; coleção com Editar outline e Remover destructive na última coluna; importação com o filtro de status em `ui_tabs` (`nav.ui-tabs`, um `aria-current=page`) e Confirmar como o único primário. Tabelas: `decks/index`, `collections/show`, `collection_imports/_rows` e a lista de omitidas de `twda_deck_copies/new` passam a `shared/_table` (mesma ordem de colunas, sem wrapper); `decks/_section` mantém o `table` próprio (cabeçalhos condicionais e formulários por linha), só com os botões do kit. Botões primários por `ui_button_attributes` em `decks/_form`, `collection_items/edit`, `collection_imports/new` e `show`, `twda_deck_copies/new` e `twda_decks/index`; paginação em `nav.ui-pagination` de botões outline (TWDA, coleção, importação). CSS: `app/assets/stylesheets/components.css:212-229` (`.ui-card:is(.filter-group, .filter-box)` e a caixa da TWDA em linha), `:733` (`.page-actions`), regras órfãs de `label` com `search` removidas; `app/assets/stylesheets/controls.css:38-48` (só o formulário de linha com botão do kit, `td > form:has(.ui-button)`, fica em `inline-flex` centrado com o número de 2rem, alinhado aos botões sm; os demais formulários de linha, como Adicionar em `cards/_printings`, mantêm o layout de antes, conferido na captura da carta). Decisão: links de navegação ("Voltar…") continuam links; viram botões só as ações (Novo deck, Exportar, Comparar, Editar, Importar, Copiar) e os cancelamentos de formulário (ghost). Capturas no clone (porta 3464), 1440 e 390: TWDA, deck (ações da linha alinhadas depois do ajuste de `td > form`), coleção, Meus decks, home, cripta e biblioteca
- [x] Gate Full (N2) e depois Build (N3) verdes
  - Evidence: `Gate: T8 | base 2517b21 | exigido N3 | executado Full 989 runs, 6765 assertions, 0 failures, 0 errors, 0 skips, EXIT=0 e bin/ci (Setup, rubocop 221 arquivos sem ofensas, bundler-audit, importmap audit, Brakeman sem avisos, 989 runs 0 failures, seeds) EXIT=0`; escopo de `td > form`: `Gate: T8 (escopo td > form) | base 5c7ff9a | exigido N3 | executado Full 989 runs, 6765 assertions, 0 failures, 0 errors, 0 skips, EXIT=0 e bin/ci (rubocop 221 arquivos sem ofensas, Brakeman sem avisos, 989 runs 0 failures) EXIT=0`

**Tests**: controller, integration
**Gate**: Build (N3)

**Commit**: `refactor(design-system): migrar TWDA, decks e coleção para os componentes`

---

### Phase 4: Verificação visual

```
T9 → T11 → T12 → T13 → T14
```

#### T9: Capturas e veredito (Validador)

**What**: Capturar home, catálogo (cripta e biblioteca), TWDA, deck, coleção e login em 1440, 390 e 320, com foco, hover, `forced-colors` e `prefers-reduced-motion`; registrar achados em `validation.md`. Base populada por clone de `vtes_development`, sem gravar nela.
**Where**: `.specs/features/design-system-v2/validation.md`
**Depends on**: T8
**Requirement**: DSV-11, DSV-12

**Tools**:
- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Capturas das telas listadas, com achados por severidade
  - Evidence: `.specs/features/design-system-v2/validation.md`, seção T9 (148 capturas fora do git em `.impeccable/review/t9/`; medições de foco, sticky, sidebar/sheet, forced-colors, reduced-motion, contrast more e legibilidade). Veredito PARTIAL: M1 (DSV-07, `app/assets/stylesheets/components.css:854-862`) e M2 (DSV-08, `app/views/deck_imports/new.html.erb:26`, `app/views/cards/_deck_form.html.erb:24` e outros) bloqueiam o fechamento desses dois requisitos, não a T9
- [ ] Gate Docs verde
  - Evidence (não cumprido): `validate_tasks.py --strict` EXIT=0, mas `validate_spec.py --strict` EXIT=1 (0 erros, 1 aviso preexistente: o validador não reconhece `.specs/features/design-system-v2/spec.md:120` "Open questions: nenhuma pendente" como a linha de perguntas resolvidas). O `spec.md` fica a cargo da T10 e não foi alterado na T9. N3 de fase: `bin/ci` 989 runs, 6765 assertions, 0 failures, 0 errors, 0 skips, EXIT=0 em `9c3b9c5`

**Tests**: doc-checks
**Gate**: Docs

**Commit**: `docs(design-system): registrar a verificação visual da v2`

---

#### T9b: Correção de M1 e M2 da T9 (adendo)

**What**: Fechar os achados M2 (envios fora do kit) e M1 (gradiente ligando os dois atalhos da home) da T9, sem alterar o veredito do Validador em `validation.md`.
**Where**: `app/views/`
**Also**: `deck_imports/`, `deck_suggestions/`, `cards/` e `home/` em `app/views/`, `app/assets/stylesheets/components.css`, `test/integration/design_system_markup_test.rb`, `test/controllers/home_controller_test.rb`
**Origem**: achados M1 e M2 da T9 (adendo, sem ID numérico próprio)
**Requirement**: DSV-07, DSV-08

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] M2: os envios de `deck_imports`, `deck_suggestions` e `cards#show` passam por `ui_button_attributes`, com teste
  - Evidence: `app/views/deck_imports/new.html.erb:26` (primário), `app/views/deck_imports/preview.html.erb:65` (Atualizar, outline; também era envio nu, fora da lista da T9) e `:66` (Confirmar, primário, `formaction` mantido), `app/views/deck_suggestions/show.html.erb:26,37` (outline e `name: nil`; a página segue sem primário, `WITHOUT_PRIMARY`), `app/views/cards/_deck_form.html.erb:24` (primário), `app/views/cards/_printings.html.erb:47` (outline sm, ação de linha como em `decks/_section`). `type=submit` nativo, textos e nomes de parâmetro intactos. Teste novo `test/integration/design_system_markup_test.rb:487-506` (`input.ui-button[data-slot=button][data-variant=…][type=submit][value=…]` nas quatro telas, inclusive o botão dentro de `noscript`), vermelho antes da migração (`found 0` em "Pré-visualizar") e verde depois. Restam envios nus só em autenticação (`sessions`, `registrations`, `passwords`, `confirmations`), fora do escopo do DSV-08 (B1 da T9). Capturas no clone `vtes_t9b_shot` (porta 3466): carta (Adicionar sm alinhado na linha pelo `td > form:has(.ui-button)`), importação e sugestões (Filtrar outline)
- [x] M1: gradiente diagonal da marca ligando os dois atalhos da home, com teste
  - Evidence: `app/assets/stylesheets/components.css:830-845`: `.landing-shortcuts` (a `section` que já agrupava os dois cards) vira uma moldura única com borda de 1px `var(--gradient-brand) border-box` e tinta de fundo opaca e sutil (`color-mix` de 30% de `--library-dark`/`--crypt-dark` sobre `--bg-surface`, em diagonal de 135°), sem blur e sem texto em gradiente. Como o gradiente pertence ao contêiner, ele segue contínuo lado a lado (1440) e empilhado (390). Os cards perderam o degradê próprio da borda e ficam com a tinta opaca e a borda média do tom (`.ui-card[data-tone]`, `:554-562`), então o texto nunca fica sobre o gradiente; hover sobe a borda ao tom claro (`:871`), além da seta; `forced-colors` dá `Canvas`/`CanvasText` à moldura (`:933`). Decisão: a ordem dos cards passou a Biblioteca e depois Cripta (`app/views/home/show.html.erb:18`), para cada card ficar na ponta do seu lado da diagonal (biblioteca clara em cima à esquerda, cripta escura embaixo à direita), como o pedido; a spec (`spec.md:72`) cita "Cripta e Biblioteca" só como lista, sem ordem testada, e a barra/sidebar mantêm Cripta antes. Teste novo `test/controllers/home_controller_test.rb:40-51` (contêiner com dois links, tons na ordem biblioteca/cripta, e a regra `.landing-shortcuts` com `var(--gradient-brand) border-box` e borda transparente; a regra falha contra o CSS de `33e5674`); as asserções de `assert_landing` seguem intactas. Capturas no clone `vtes_t9b_shot` (porta 3466): home 1440 e 390, normal e com hover
- [x] Gate Full (N2) verde na M2
  - Evidence: `Gate: T9b-M2 | base 33e5674 | exigido N2 | executado Full 990 runs, 6779 assertions, 0 failures, 0 errors, 0 skips, EXIT=0` (989 + 1 novo); rubocop sem ofensas no teste
- [x] Gate Full (N2) verde na M1
  - Evidence: `Gate: T9b-M1 | base 435773c | exigido N2 | executado Full 991 runs, 6785 assertions, 0 failures, 0 errors, 0 skips, EXIT=0` (990 + 1 novo); rubocop sem ofensas no teste

**Tests**: integration, controller
**Gate**: Full (N2); Build (N3) ao final

**Commit**: `fix(design-system): passar os envios restantes do escopo pelo kit` e `fix(design-system): ligar os atalhos da home pelo gradiente da marca`

---

#### T11: Fundo em gradiente do usuário e painel de conteúdo (adendo)

**What**: Por decisão do usuário de 2026-12-14, trocar a lavagem `body::before` com `--wash-alpha` pelo gradiente proposto por ele no `body`, pôr todo o conteúdo de `main` num painel translúcido (`studio-box-tinted`) e os cards e filtros no `studio-box`, com o contraste medido no pior caso real.
**Where**: `app/assets/stylesheets/base.css`
**Also**: `app/assets/stylesheets/tokens.css`, `app/assets/stylesheets/components.css`, `public/*.html` (cópia dos tokens), `test/integration/design_tokens_contrast_test.rb`, `DESIGN.md`, `.specs/features/design-system-v2/design.md`
**Depends on**: T9
**Requirement**: DSV-16, DSV-02

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] (A) Fundo do usuário no `body`, com tokens, sem texto direto no gradiente
  - Evidence: `app/assets/stylesheets/tokens.css:55-66` (`--page-base` `#161914`, `--page-glow`, as quatro paradas e `--page-gradient` com os valores exatos da proposta; `--wash-alpha` removido); `app/assets/stylesheets/base.css:12-21` (`body` com `background-color`, `background-image: var(--page-gradient)`, `background-attachment: fixed`, `min-height: 100vh`; sem animação); `:38-46` (em `forced-colors` e `prefers-contrast: more` o `body` volta a `--bg-canvas` chapado e a marca-d'água `body::after` some, como antes). Barra, sidebar e rodapé já eram opacos (`--bg-surface`). As 5 páginas `public/*.html` receberam a mesma cópia dos tokens (paridade DSY-30) e mantêm o `body` chapado, porque o texto delas não tem painel
- [x] (B) Painel de conteúdo e cards com a proposta do usuário, com fallbacks (substituído pela T12: o painel saiu por nova decisão do usuário de 2026-12-14)
  - Evidence: `app/assets/stylesheets/base.css:229-290`: o painel é `body::before`, item de grid na área `main` com a mesma margem do `main` (`--panel-margin`: 24px; 8px até 40rem, `:372`), com `var(--panel-tint), var(--panel-floor)`, borda `--panel-border`, raio 16px, `--box-shadow` e `backdrop-filter: blur(24px)`; o `main` fica acima (`z-index: 1`). Separado do `main` para a rolagem horizontal e o esmaecimento de borda do `main` não apagarem a borda do painel (captura `deck-horizontal-390-rolado`), e para o `backdrop-filter` não virar bloco de contenção. Fallbacks: sem `backdrop-filter` (`@supports not`) e com `prefers-reduced-transparency: reduce` o painel fica em `--bg-surface` opaco; `forced-colors`/`prefers-contrast: more` tiram blur e sombra (borda `CanvasText` em `forced-colors`). `app/assets/stylesheets/components.css:507-540`: `.ui-card` (e por herança `.filter-group`/`.filter-box`, `:212`) com `--box-bg`, `--box-border`, raio 16px e `--box-shadow`, sem blur próprio, com os mesmos fallbacks opacos; os cards de tom seguem opacos. Valores finais e motivo: tinta do usuário mantida (0,35 → 0,52) sobre um piso preto de 0,78 (`tokens.css:68-77`), porque a parada clara da tinta, `#114740`, reprova o mudo mesmo opaca (3,14) e o preto 0,45 sozinho dá 3,28; com 0,78 o pior caso dá mudo 4,57 (0,76 reprova com 4,47). Texto em `--text-primary`, não `rgba(255, 255, 255, 0.9)`: a paleta de texto é pergaminho, e o branco frio destoaria do secundário e do mudo. Blur só a partir de 48rem (`base.css:255-260`): a 390 com CPU ×4, a rolagem do deck e da cripta tinha p50 de 29 ms com blur e 16,7 ms sem; depois do ajuste, p50 de 16,6 a 16,7 ms e p95 de 17,9 a 21,4 ms (deck vertical, deck horizontal, cripta)
- [x] Teste de contraste reescrito para o pior caso real, que discrimina
  - Evidence: `test/integration/design_tokens_contrast_test.rb:196-199` (valores do usuário e ausência de `--wash-alpha`); `:211-217` (cantos da página: cada parada × brilho 0 ou 0,45 × marca-d'água 0 ou 0,06; pela convexidade da luminância, o ponto mais claro, nu ou sob o painel, é um desses cantos, e o blur só faz média); `:233-249` (painel composto sobre o canto mais claro, `#0c2a27`: primário 12,57, secundário 8,24, mudo 4,57, todos ≥ 4,5, e acento 5,15 ≥ 3; card por cima `#071715`: 15,15, 9,92, 5,50 e 6,20); `:251-261` (a página nua `#1d7b70` dá mudo 1,53, o preto 0,45 sem piso 3,28, a tinta sem piso 1,95 e o piso de 0,76 4,47: todos < 4,5); `:263-270` (a regra do painel pinta `var(--panel-tint), var(--panel-floor)` com o blur, e `.ui-card` pinta `--box-bg`). Mutação: com `--panel-floor` em 0,45 o teste falha (`:239`). Os três testes da lavagem (`--wash-alpha` sobre as paradas, marca-d'água sobre a lavagem e rejeição do alfa 0,25) saíram junto com a lavagem, por decisão do usuário; todo mínimo de 4,5 (texto) e de 3 (acento) reaparece sobre o fundo real
- [x] Capturas em 1440, 390 e 320 (home, cripta, biblioteca, TWDA, deck), com sidebar recolhido a 1440 e foco
  - Evidence: clone descartável `vtes_t9b_shot` (`pg_dump` de `vtes_development`, sem gravar nela), porta 3466, Chrome local headless (Playwright do cache, sem download). Pixel real a 20px do canto superior esquerdo do painel, em todas as telas e larguras: de `#082623` a `#092924`, mudo de 4,64 a 4,79, primário de 12,78 a 13,19, acima do pior caso do modelo (4,57). Barra, sidebar e rodapé não cobrem o foco (deck a 390, 320 e 1440, "Voltar aos decks" com o contorno inteiro)
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T11 | base 6e28b42 | exigido N2 | executado Full 992 runs, 6772 assertions, 0 failures, 0 errors, 0 skips, EXIT=0` (991 − 3 testes da lavagem + 4 novos); rubocop sem ofensas no teste
  - Evidence (N3): `bin/ci` em `f326187`: rubocop 221 arquivos sem ofensas, bundler-audit e importmap sem vulnerabilidades, Brakeman sem avisos, 992 runs, 6772 assertions, 0 failures, 0 errors, 0 skips, seeds, EXIT=0

**Tests**: unit (contraste e paridade), visual manual
**Gate**: Full (N2); Build (N3) ao final

**Commit**: `feat(design-system): aplicar o fundo e o painel de conteúdo do usuário`

---

#### T12: Gradiente visível atrás da página, texto próprio para ele e vidro só nos filtros (adendo)

**What**: Por nova decisão do usuário de 2026-12-14, que substitui o (B) da T11: tirar o painel de `main` para o gradiente aparecer inteiro, criar tintas de texto para o gradiente (sem o mudo fora de caixas) e deixar o vidro do usuário só nas caixas de filtro.
**Where**: `app/assets/stylesheets/base.css`
**Also**: `app/assets/stylesheets/tokens.css`, `app/assets/stylesheets/components.css`, `public/*.html` (cópia dos tokens), `test/integration/design_tokens_contrast_test.rb`, `DESIGN.md`, `.specs/features/design-system-v2/design.md`
**Depends on**: T11
**Requirement**: DSV-16, DSV-04

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Painel removido e texto de `main` nas tintas de gradiente
  - Evidence: `app/assets/stylesheets/base.css:235-257`: sem `body::before` nem margem no `main`; o `main` troca `--text-primary` por `--text-on-wash` e o secundário e o mudo por `--text-on-wash-secondary`; `.ui-card`, `.landing-search` e `.flash` recuperam as tintas de superfície, capturadas no `:root` (`--surface-text-*`), assim como a tabela com formulário opaca até 40rem (`:380`). `:100-103`: sobre o gradiente o hover de link engrossa o sublinhado em vez de virar carmesim (1,72:1). `app/assets/stylesheets/tokens.css:68-70`: `--text-on-wash` `#ffffff` e `--text-on-wash-secondary` `#fbf4e8`; `--box-bg`, `--box-border`, `--panel-border` e `--panel-margin` saíram com o painel. `app/assets/stylesheets/components.css:987-993`: halo `--bg-canvas` de 6px em volta do contorno de foco carmesim em `main`, porque o carmesim (decisão P5, mantido) dá 1,72:1 no ponto mais claro; sobre o halo, 6,77. Auditoria de DOM (script fora do git): em 6 telas (home, biblioteca, cripta, TWDA, deck, carta) × 1440, 390, 320 e 1440 com o sidebar recolhido, nenhum texto visível de `main` sem fundo pintado até o `main` fica fora das duas tintas de gradiente (0 violações em 24 páginas); a auditoria acusa um `h1` forçado ao mudo
- [x] Vidro só nas caixas de filtro, com fallbacks e rolagem fluida
  - Evidence: `app/assets/stylesheets/components.css:210-260`: `.ui-card:is(.filter-group, .filter-box)` com `var(--panel-tint), var(--panel-floor)`, raio 16px e `--box-shadow`; blur de 24px só em `.filter-box` (TWDA) a partir de 48rem; fallbacks `@supports not`, `prefers-reduced-transparency` (opaco) e `forced-colors`/`prefers-contrast: more` (opaco, sem blur e sem sombra). Os demais `.ui-card` voltam ao vinho opaco de antes. Rolagem a 390 e 1440 com CPU ×4 (deck, cripta e TWDA): p50 de 16,6 a 18 ms e p95 de 17,6 a 27,4 ms. Com blur em cada grupo do catálogo, a cripta a 1440 ia a p50 de 38,8 ms (34,5 ms sem limitar a CPU), por isso os grupos do catálogo ficaram sem blur
- [x] Teste de contraste no pior caso, com discriminação
  - Evidence: `test/integration/design_tokens_contrast_test.rb:197-200` (valores do usuário e as tintas de gradiente); `:229-238` (no ponto mais claro `#1d7b70`, `--text-on-wash` 5,10 e `--text-on-wash-secondary` 4,66, ambos ≥ 4,5); `:240-250` (as tintas de superfície reprovam ali: primário 4,20, secundário 2,75, mudo 1,53; o carmesim dá 1,72 < 3 e passa sobre `--bg-canvas`, o halo); `:252-262` (caixa de filtro no pior canto `#0c2a27`: 12,57, 8,24, 4,57 e acento 5,15); `:264-273` (negativos: preto 0,45 sem piso 3,28, tinta sem piso 1,95, piso 0,76 4,47); `:275-290` (o CSS aplica as tintas de gradiente no `main`, as de superfície nas caixas, o piso nos filtros e o halo do foco). Os testes do painel da T11 saíram com o painel; todo mínimo de 4,5 e de 3 segue medido. Pixel real mais claro do `main` nas capturas: `#1c776d` (biblioteca a 1440, sidebar recolhido), onde as tintas dão 5,37 e 4,91
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T12 | base f326187 | exigido N2 | executado Full 994 runs, 6786 assertions, 0 failures, 0 errors, 0 skips, EXIT=0`; rubocop sem ofensas no teste

**Tests**: unit (contraste e paridade), visual manual
**Gate**: Full (N2); Build (N3) ao final

**Commit**: `fix(design-system): mostrar o gradiente atrás da página`

---

#### T13: Tema por tipo no catálogo e na página da carta (adendo)

**What**: Por decisão do usuário de 2026-12-14, aplicar o verde da biblioteca e o marrom da cripta aos destaques do catálogo e da página da carta, com `data-kind` no `body` e tokens `--kind-*`.
**Where**: `app/assets/stylesheets/components.css`
**Also**: `app/assets/stylesheets/tokens.css`, `app/views/layouts/application.html.erb`, `app/views/cards/index.html.erb`, `app/views/cards/show.html.erb`, `test/integration/design_tokens_contrast_test.rb`, `test/integration/design_system_markup_test.rb`, `DESIGN.md`, `.specs/features/design-system-v2/design.md`
**Depends on**: T12
**Requirement**: DSV-01, DSV-16

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] `data-kind` no `body` do catálogo (pelo `kind`, cripta por padrão) e da carta (pelo tipo dela); as demais páginas ficam sem
  - Evidence: `app/views/layouts/application.html.erb:33` (`tag.attributes(data: { kind: content_for(:kind).presence })`), `app/views/cards/index.html.erb:2` (`@search.kind`), `app/views/cards/show.html.erb:2` (`@card.kind`). Teste `test/integration/design_system_markup_test.rb:384-397`: `body[data-kind=library|crypt]` em `/cards?kind=library`, `?kind=crypt`, `/cards` (cripta) e na carta de cada tipo; nenhum na home e na TWDA
- [x] Destaques no tom do tipo; ação principal e foco continuam carmesim
  - Evidence: `app/assets/stylesheets/tokens.css:113-124` (`[data-kind]` liga `--kind-dark`/`--kind-light` aos tokens do lado, sem hex novo); `app/assets/stylesheets/components.css:999-1050`: borda e legenda das caixas de filtro, chips marcados, cabeçalho da tabela (fundo escuro, fio claro e texto secundário), hover de linha, sublinhado do nome em hover, borda do campo em foco e item atual do sidebar (`forced-colors` com `Highlight`). `:267-272`: a legenda ganhou fundo opaco em pílula, porque metade dela fica sobre o gradiente (achado nas capturas). Capturas a 1440, 390 e 320: biblioteca em verde, cripta e carta da cripta em marrom; auditoria de DOM com 0 violações em 24 páginas
- [x] Pares do tema medidos, com discriminação
  - Evidence: `test/integration/design_tokens_contrast_test.rb:292-316`: `--kind-light` sobre `--kind-dark` 6,01/5,86, numa caixa de filtro 6,33/6,80 e sobre `--bg-surface` 8,05/8,65, todos ≥ 4,5 (vale também para as bordas, ≥ 3); tintas de gradiente e de superfície ≥ 4,5 sobre `--kind-dark`. `:318-324` (negativos: `--crypt-mid` sobre `--crypt-dark` 2,39, o mudo sobre os fundos escuros 3,94 e 4,34, e a `--library-light` no gradiente nu, abaixo de 3)
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T13 | base 7f55d75 | exigido N2 | executado Full 997 runs, 6842 assertions, 0 failures, 0 errors, 0 skips, EXIT=0`; rubocop sem ofensas nos testes

**Tests**: unit (contraste), integration
**Gate**: Full (N2)

**Commit**: `feat(design-system): aplicar o tema da biblioteca e da cripta`

---

#### T14: Menu com Biblioteca antes de Cripta e o grupo Decks (adendo)

**What**: Por decisão do usuário de 2026-12-14, pôr Biblioteca antes de Cripta na barra e no sidebar e agrupar Vencedores (antes "Decks vencedores") e Meus decks sob o rótulo Decks, com Minha coleção fora do grupo.
**Where**: `app/views/layouts/application.html.erb`
**Also**: `app/views/components/_sidebar.html.erb`, `config/locales/pt-BR.yml`, `app/assets/stylesheets/components.css`, `test/integration/design_system_markup_test.rb`, `test/controllers/twda_decks_controller_test.rb`, `.specs/features/design-system-v2/design.md`
**Depends on**: T13
**Requirement**: DSV-05

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Barra e sidebar na nova ordem, com o grupo Decks; `aria-current` correto
  - Evidence: `app/views/layouts/application.html.erb:41-48`: Biblioteca, Cripta, o `span.nav-group[role=group][aria-labelledby=nav-decks]` com o rótulo "Decks" e os links Vencedores e Meus decks (autenticado), depois Minha coleção. Os links seguem dentro do único `body > nav`. `app/views/components/_sidebar.html.erb:15-33`: Cartas (Biblioteca, Cripta) e a seção Decks (`#sidebar-decks`, `role=group`) com Vencedores e Meus decks; Minha coleção sozinha depois do separador. `config/locales/pt-BR.yml:20-21` (`decks_group: "Decks"`, `twda: "Vencedores"`). `app/assets/stylesheets/components.css:82-102` (rótulo do grupo como os rótulos do sidebar, numa linha só abaixo de 40rem). Capturas a 1440, 390 e 320 (barra rola de lado abaixo de 40rem, como antes)
- [x] Testes ajustados só onde a ordem e os rótulos mudaram
  - Evidence: `test/integration/design_system_markup_test.rb:12-22` (`main_links`: Biblioteca antes de Cripta, Meus decks antes de Minha coleção); `:51-64` (teste novo: o grupo Decks da barra com o rótulo e os links); `:97-120` (sidebar: ordem, a seção Decks e, autenticado em `/decks`, Meus decks com `aria-current=page` no grupo e Minha coleção no último menu); `test/controllers/twda_decks_controller_test.rb:66` ("Decks vencedores" → "Vencedores", o rótulo do menu; o `h1` "Decks vencedores (TWDA)" segue testado em `:37`). Os testes de `aria-current` (`:66-93`) não mudaram e seguem verdes
- [x] Gate Full (N2) verde
  - Evidence: `Gate: T14 | base bb0199e | exigido N2 | executado Full 998 runs, 6853 assertions, 0 failures, 0 errors, 0 skips, EXIT=0`; rubocop sem ofensas nos testes

**Tests**: integration, controller
**Gate**: Full (N2); Build (N3) ao final

**Commit**: `feat(design-system): reorganizar o menu com o grupo Decks`

---

### Phase 5: Decisões

#### T10: ADs e fechamento

**What**: Registrar AD-024 a AD-026 em `STATE.md`, atualizar `DESIGN.md` e fechar a rastreabilidade.
**Where**: `.specs/STATE.md`
**Also**: `DESIGN.md`, `.specs/features/design-system-v2/spec.md`
**Depends on**: T9
**Requirement**: DSV-01 a DSV-16 (rastreabilidade)

**Tools**:
- MCP: NONE
- Skill: `tlc-spec-driven`

**Done when**:
- [x] AD-024 a AD-027 em sequência, sem alterar ADs anteriores
  - Evidence: `.specs/STATE.md` (AD-024 a AD-027, antes de `## Handoff`)
- [x] Gate Docs verde (`validate_spec`/`validate_tasks --strict` com 0 erros e 0 avisos); `validate_state.py` só aguarda o veredito PASS do Verifier final
  - Evidence: execução de 2026-12-14 após o commit de fechamento

**Tests**: doc-checks
**Gate**: Docs

**Commit**: `docs(specs): registrar as ADs da v2 do design system`
