# Bootstrap Design System Tasks

**Approved**: 2026-12-15 - user: "O usuario AUTORIZA retomar e executar. ... Execute as fatias em sequencia, Validador/Designer Opus ja autorizados. Isto nao aprova merge, encerramento nem push." (relayed via coordenador; apresentado como 13 fatias em 6 fases)

## Execution Protocol (MANDATORY -- do not skip)

Implemente estas fatias com a skill `tlc-spec-driven`: **ative-a pelo nome e siga o fluxo Execute e as Critical Rules.** As fatias de UI, CSS, e-mail e documentação de design também seguem a skill `impeccable` em modo refinamento (preserva a identidade v2): rodar `impeccable context` uma vez por sessão e ler `reference/craft-floor.md` antes de editar UI; `audit` na S8, `document` na S11. Quem roda gate carrega `dimensionar-gate-de-testes`.

**Se a skill não puder ser ativada, PARE e avise o usuário - não prossiga sem ela.**

---

**Approved**: [escrito quando o usuário aprovar - YYYY-MM-DD - user: "suas palavras"]
**Spec**: `.specs/features/bootstrap-design-system/spec.md`
**Design**: `.specs/features/bootstrap-design-system/design.md`
**Status**: Draft - aguarda revisão a frio do design (despacho do Orquestrador) e aprovação do usuário

**Convenções:** AD-007 (chaves I18n em inglês, texto novo só em `pt-BR.yml`); AD-014 (sem teste de sistema em navegador: comportamento JS vai para `## Checks`); nenhum teste removido, pulado ou afrouxado sem equivalente na mesma fatia; nome de teste novo termina com o ID, `test "… (BSD-NN)"`; só as gems `bootstrap`, `dartsass-rails`, `view_component` (e transitivas); sem npm, Tailwind, foreman, push, MR, merge ou deploy; commits Conventional pt-BR (cabeçalho até 72 caracteres) validados com `check_commit.py`; o Orquestrador commita.

**Ambiente de teste:** `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` só nos comandos de teste/CI (TCP em `localhost:5432` trava no sandbox); banco de teste compartilhado entre worktrees, então toda bateria roda sob `flock /tmp/vtes-test-db.lock`.

## Gate Check Commands

| Gate | Quando usar | Comando |
| ---- | ----------- | ------- |
| N2 (UI) | Toda fatia, antes do commit. A mudança toca layout/CSS/helpers/componentes compartilhados por todas as telas, então a fronteira é a suíte de UI inteira | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/components test/helpers test/integration test/controllers test/mailers` |
| N2 (estrutura) | Fatias que criam/movem `.rb`, initializers, `config/*` ou Gemfile (S1, S2, S5, S9, S13, S10) | `env RAILS_ENV=test bin/rails zeitwerk:check && bin/rubocop` |
| N3 | Última fatia de cada fase e S12 | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Só documentação (S12 parcial) | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/bootstrap-design-system/spec.md --strict && python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_tasks.py .specs/features/bootstrap-design-system/tasks.md --strict` |

Fatia que toca arquivo sem regra acima escala para N3 (falha segura). Relato do gate: `Gate: Sn | base <sha> | exigido N2/N3 | executado <runs>, <assertions>, <failures>, EXIT=<n>`.

**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/components test/helpers test/integration test/controllers test/mailers`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/components test/helpers test/integration test/controllers test/mailers -v`
**Run ci**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`
**Build**: `env RAILS_ENV=test bin/rails zeitwerk:check; flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

---

## Execution Plan

13 fatias em 7 fases, em sequência (sem paralelismo): Devops S1; Desenvolvedor S2-S5, S9, S10, S13; Designer S6-S8, S11, S12.

```
S1 → S2 → S3 → S4 → S5 → S6 → S7 → S8 → S9 → S13 → S10 → S11 → S12
```

---

## Test Coverage Matrix

| Requisito | Tipo de teste | Onde | Fatia |
| --------- | ------------- | ---- | ----- |
| BSD-16, BSD-17, BSD-23 | integration (build, importmap, tema, paridade Sass x tokens, compilado) | `test/integration/bootstrap_integration_test.rb`, `design_tokens_contrast_test.rb` | S1 |
| BSD-01, BSD-02 | integration + component | `test/integration/shared_paths_test.rb`, `test/components/previews_test.rb` | S2 |
| BSD-03, BSD-05 | component | `test/components/{button,badge}_component_test.rb` | S2 |
| BSD-04, BSD-06, BSD-07, BSD-11 | component | `test/components/{card,form_field,nav_tabs,pagination}_component_test.rb` | S3 |
| BSD-08 | component + helper | `test/components/{toggle_chip,toggle_group,filter_group}_component_test.rb`, `test/helpers/cards_helper_test.rb` | S4 |
| BSD-09, BSD-10, BSD-12, BSD-13, BSD-19, BSD-20 | integration | `test/integration/design_system_markup_test.rb` | S5 |
| BSD-21, BSD-22 | navegador (Check `walk`) + markup (integration) | `## Checks` C2, C3; `design_system_markup_test.rb` | S5 |
| BSD-18, BSD-24 | integration, controller | `design_system_markup_test.rb`, `test/controllers/*` | S6, S7, S8 |
| BSD-23 | unit (contraste), integration, navegador (Check) | `design_tokens_contrast_test.rb`, C4 | S1, S8 |
| BSD-30..36 | mailer | `test/mailers/*_test.rb`, `test/helpers/email_helper_test.rb` | S9 |
| BSD-37..46 | integration (arquivos estáticos e resposta de exceção) | `test/integration/public_error_pages_test.rb`, `public/bootstrap-errors.css` | S13 |
| BSD-47 | mailer + contraste | `test/mailers/*_test.rb`, `test/integration/design_tokens_contrast_test.rb` | S9 |
| BSD-48 | integração (configuração de bundle e lock) | `test/integration/bootstrap_integration_test.rb` | S1 |
| BSD-14, BSD-15, BSD-28 | integration (guarda) | `test/integration/legacy_references_test.rb` | S10 |
| BSD-25..27 | integration (leitura dos documentos) | `test/integration/design_docs_test.rb` | S11, S12 |
| BSD-29 | `bin/ci` (Check C7, `run ci`) | N3 | S12 |

---

## Slices

### Fase 1: Fundação Bootstrap

**Role**: Devops

```
S1
```

#### S1: Instalar as gems e servir o Bootstrap compilado no tema escuro

**Closes**: BSD-16, BSD-17, BSD-23, BSD-48
**What**: Instalar `bootstrap ~> 5.3`, `dartsass-rails` e `view_component` na worktree; criar o build Sass (`application.scss` + `mailer.scss` vazio de regras por ora), os literais Sass dos tokens, o tema escuro em `<html>`, o `pin` do JS e o `bin/dev` sem foreman; renomear os CSS do kit para parciais sem `@layer`, sem mudar regras.
**Where**: `Gemfile`, `Gemfile.lock`, `config/initializers/dartsass.rb`, `app/assets/stylesheets/application.scss`
**Also**: `_bootstrap_variables.scss`, `_bootstrap_theme.scss`, `mailer.scss`, `base.css`→`_base.scss`, `controls.css`→`_controls.scss`, `components.css`→`_components.scss`, `icons.css`→`_icons.scss`, remove `application.css`; `app/assets/builds/.keep`, `.gitignore` (`/app/assets/builds/*`, `!/app/assets/builds/.keep`, `/vendor/bundle`), `app/views/layouts/application.html.erb` (`data-bs-theme="dark"`, `stylesheet_link_tag "application"`), `config/importmap.rb`, `app/javascript/application.js`, `bin/dev`, `config/ci.rb` (passo `Assets: Sass`), `lib/tasks/dartsass.rake` só se `test:prepare` não compilar; testes `test/integration/bootstrap_integration_test.rb` (novo), `test/integration/design_tokens_contrast_test.rb` (caminhos das parciais; teste de `@layer` → ordem de imports)
**Depends on**: None

**Install (apenas execução aprovada; worktree, com rede):**

```bash
cd /home/igo.rodrigues/Workspaces/workspace-vtes/vtes/.worktrees/feature/bootstrap-design-system
bundle config set --local path vendor/bundle   # .bundle/config local, ignorado; nada global
# Gemfile: gem "bootstrap", "~> 5.3"; gem "dartsass-rails"; gem "view_component"
bundle install # somente as 3 gems da demanda e dependências; compilar extensão nativa pg
bundle exec ruby -e 'puts Dir[File.join(Gem.loaded_specs["bootstrap"].full_gem_path, "assets/javascripts/**/*.js")]'
bin/rails dartsass:build
```

Nunca `gem install`, nunca `bin/rails dartsass:install` (reescreve `bin/dev` para foreman). `PGHOST/PGUSER/PGPASSWORD` só nos comandos de teste.

**Done when**:
- [x] `Gemfile.lock` só ganha as três gems e transitivas (`popper_js`, `sass-embedded` e dependências), com `sass-embedded` resolvido para as PLATFORMS do lock
- [x] `(BSD-48)`: bundle usa `.bundle/config` com `vendor/bundle`, `pg` compila ali (instalado pré-compilado em `vendor/bundle`; ver `## Handoff`), e `Gemfile.lock` não inclui gem direta fora das três aprovadas; nenhum gem global é alterado
- [x] "Pontos a confirmar no S1" do design resolvidos e anotados em `## Handoff` (arquivo JS, load path, Railtie, chave de previews, `test:prepare`, `url()`)
- [x] `bin/rails dartsass:build` gera `app/assets/builds/application.css` e `mailer.css`; `assets:precompile` (em `tmp`, `SECRET_KEY_BASE_DUMMY=1`) resolve fontes e marca-d'água
- [x] Teste `(BSD-16)` (Must never N5): os nomes em `DEPENDENCIES` do `Gemfile.lock` são os da `main` (`c1166e2`, lista congelada no teste) mais exatamente `bootstrap`, `dartsass-rails` e `view_component`
- [x] Teste `(BSD-24)` (Must never N7): antes de qualquer outra mudança, gravar `test/fixtures/files/routes_snapshot.txt` (verbo, caminho, `controller#action` de cada rota de `Rails.application.routes`) e comparar as rotas a ele; nenhuma fatia edita `config/routes.rb`, `app/controllers/*` ou `app/models/*`
- [x] Testes `(BSD-16)`: o layout liga só `application.css` e serve o importmap com `bootstrap`; `application.scss` importa variáveis → bootstrap → tema → tokens → parciais
- [x] Testes `(BSD-17)`: `<html data-bs-theme="dark">` em páginas anônimas e autenticadas; paridade literal Sass x `tokens.css`; o compilado tem `--bs-body-bg:#0a0708`, `--bs-body-color:#f3e8d4`, `--bs-link-color:#ff5e6f` sob o tema escuro
- [x] Testes `(BSD-23)` (R2, R3, R4): o compilado tem `prefers-reduced-motion`; `outline:2px solid var(--border-focus)` em `:focus-visible` de `.btn`, `.form-control`, `.form-select`, `.form-check-input`, `.nav-link`, `.page-link` e `.btn-check:focus-visible+.btn`, e o halo de 6px em `main`; `.btn-outline-secondary` com `--bs-btn-color: var(--text-secondary)` e `#8a6a71` só como borda; `main` redefine `--bs-link-color`/`.btn-link` para as tintas on-wash e a barra/sidebar `--bs-nav-link-color` para `--text-secondary`; pares novos (texto do outline/chip nas superfícies, on-wash no ponto mais claro do gradiente, `text-bg-library/crypt`) ≥ 4,5:1
- [x] Auditoria da cascata sem `@layer` (R7): lista em `## Handoff` de **toda** regra antiga com especificidade ≥ (0,1,0) ou seletor de atributo que concorra com `.btn`, `.btn-check`, `.form-control`, `.form-select`, `.form-check-input`, `.nav-link`, `.page-link`, `.card`, `.alert`, `.table` (no mínimo `controls.css:23-36`, `:96-101`, `:150` e `form.button_to:has(...) button`), cada uma com a fatia (S5-S8) que a remove ou reescreve; Check C1 feito (S1: ver `**Walked:**`)
- [x] `design_tokens_contrast_test.rb:278` ancora em `^  main \{` (recuo de dentro do `@layer base {`): ao tirar o invólucro, manter o recuo ou mover a âncora, sem afrouxar o que o teste afirma
- [x] Gate N2 (UI) + N2 (estrutura) + N3 verdes

**Tests**: integration, unit (contraste)
**Gate**: N2 (UI) + N2 (estrutura); N3 (fim de fase)
**Commit**: `build(bootstrap): instalar Bootstrap 5.3 com dartsass e ViewComponent`

---

### Fase 2: app/shared e componentes

**Role**: Desenvolvedor

```
S2 → S3 → S4 → S5
```

#### S2: Criar app/shared com Button e Badge

**Closes**: BSD-01, BSD-02, BSD-03, BSD-05
**What**: `app/shared/components/application_component.rb`, `ButtonComponent`, `BadgeComponent` (sidecar ERB) e suas previews; `config/application.rb` com `paths["app/views"] << "app/shared"` e `Rails.autoloaders.main.ignore(root.join("app/shared/partials"))`; mover `app/views/shared/_legal` e `_table` para `app/shared/partials/` e atualizar as 7 chamadas `render "shared/…"`.
**Where**: `app/shared/components/button_component.rb`
**Also**: `app/shared/components/{application,badge}_component.rb`, sidecars `.html.erb`, `app/shared/partials/{_legal,_table}.html.erb`, `config/application.rb`, 7 views com `render "shared/…"`, `test/components/{button,badge}_component_test.rb`, `test/components/previews/components/*_preview.rb`, `test/components/previews_test.rb`, `test/integration/shared_paths_test.rb`
**Depends on**: S1

**Done when**:
- [x] `(BSD-01)`: componentes renderizam de `app/shared/components` e `partials/legal`/`partials/table` resolvem de `app/shared/partials`; `app/views/shared` deixa de existir
- [x] `(BSD-02)`: `Components::ButtonComponent` carrega pelo Zeitwerk, `Partials` não é constante, `bin/rails zeitwerk:check` verde, cada componente tem preview que renderiza
- [x] `(BSD-03)`: `<button type=button class="btn btn-primary">` por padrão; link com `href`; `type=submit` preservado; `disabled`; cada variante (`primary`, `secondary`, `outline`, `ghost`, `destructive`) e tamanho (`sm`, `default`, `lg`) na classe Bootstrap do design; variante/tamanho desconhecido (inclusive `variant: :default` do kit antigo) levanta `ArgumentError`
- [x] `(BSD-05)`: `span.badge` com cada variante e tom `library`/`crypt`
- [x] Gate N2 (UI) + N2 (estrutura) verdes

**Tests**: component, integration
**Gate**: N2 (UI) + N2 (estrutura)
**Commit**: `feat(shared): criar app/shared com os componentes Button e Badge`

---

#### S3: Card, FormField, NavTabs e Pagination

**Closes**: BSD-04, BSD-06, BSD-07, BSD-11
**What**: Os quatro ViewComponents do design (slots do Card com tom; FormField com IDs e ARIA; NavTabs sem `role=tab`; Pagination só com links existentes) e suas previews. Ainda sem uso nas telas.
**Where**: `app/shared/components/card_component.rb`
**Also**: `app/shared/components/{form_field,nav_tabs,pagination}_component.rb` + sidecars, `test/components/{card,form_field,nav_tabs,pagination}_component_test.rb`, previews
**Depends on**: S2

**Done when**:
- [x] `(BSD-04)`: `div.card` com `card-header` > `card-title` (nível de título configurável) + `card-subtitle`, `card-body`, `card-footer`; tom `library`/`crypt` → `border-library`/`border-crypt`
- [x] `(BSD-06)`: `label.form-label[for=id]` + `input.form-control#id` com `type`, `value`, `name`; descrição `div.form-text#id-description` e erro `div.invalid-feedback#id-error` ligados por `aria-describedby`; erro põe `is-invalid` e `aria-invalid="true"`; sem descrição/erro não há `aria-describedby` nem `aria-invalid`
- [x] `(BSD-07)`: `nav[aria-label] > .nav.nav-tabs|.nav-pills > a.nav-link`; só o atual tem `active` e `aria-current="page"`; nenhum `role=tab`
- [x] `(BSD-11)`: `nav[aria-label] > ul.pagination > li.page-item > a.page-link` com as URLs e rótulos dados; anterior/próximo omitidos quando nil
- [x] Gate N2 (UI) verde

**Tests**: component
**Gate**: N2 (UI)
**Commit**: `feat(shared): adicionar Card, FormField, NavTabs e Pagination`

---

#### S4: Chips de filtro sobre inputs nativos

**Closes**: BSD-08
**What**: `ToggleChipComponent`, `ToggleGroupComponent` e `FilterGroupComponent` (`.btn-check` + `label.btn[for]`, IDs por índice); `CardsHelper#filter_checkboxes/#filter_radios` passam a renderizar `ToggleChip` (o catálogo ainda usa `filter_group` até a S6).
**Where**: `app/shared/components/toggle_chip_component.rb`
**Also**: `app/shared/components/{toggle_group,filter_group}_component.rb` + sidecars, `app/helpers/cards_helper.rb` (`filter_checkboxes`, `filter_radios`), `test/components/{toggle_chip,toggle_group,filter_group}_component_test.rb`, `test/helpers/cards_helper_test.rb` (novo), asserções de chips em `test/integration/design_system_markup_test.rb` (`catalog filters are labelled chip groups…`, `the catalog uses the kit…`)
**Depends on**: S3

**Done when**:
- [x] `(BSD-08)`: múltiplo = um `input.btn-check[type=checkbox][name="x[]"]` por opção, marcado conforme `selected`; único = `radio` com nome puro e o primeiro marcado quando nada casa (regra de `filter_radios`); cada input precede `label.btn[for=id]`; IDs únicos na página do catálogo; ícones `aria-hidden`; `fieldset.card.filter-group > legend`; `div.btn-group[role=group][aria-label]` no ToggleGroup
- [x] O payload submetido pelo formulário do catálogo é o mesmo (teste de controller existente verde sem mudança)
- [x] Gate N2 (UI) verde

**Tests**: component, helper, integration
**Gate**: N2 (UI)
**Commit**: `feat(shared): trocar os chips de filtro por btn-check nativo`

---

#### S5: Sidebar offcanvas, barra superior e layout

**Closes**: BSD-09, BSD-10, BSD-12, BSD-13, BSD-19, BSD-20, BSD-21, BSD-22
**What**: `app/shared/partials/_sidebar.html.erb` com `.offcanvas-start` e `<hr>` (o `offcanvas-md` é posto pelo `connect()` do controller, R6); barra `body > nav.navbar.sticky-top` sem `.fixed-top` nem `.navbar-expand`, com `flex-wrap: wrap` (R5); scrim `box-shadow: 0 0 0 100vmax` mantido em `_components.scss` para `body[data-sidebar-open] #sidebar`; layout com `nav-link`, gatilho por `ButtonComponent`, `icon_list` movido para `ApplicationHelper`, flash como `.alert`, skip link `visually-hidden-focusable`; `sidebar_controller.js` põe/tira `offcanvas-md` e alterna `show`; `_components.scss` troca as regras `.sidebar*` pelas do novo markup e zera a parte S5 da lista de auditoria. A partir desta fatia o layout não usa nada do kit.
**Where**: `app/shared/partials/_sidebar.html.erb`
**Also**: `app/views/layouts/application.html.erb`, `app/helpers/application_helper.rb` (`icon_list`, `class:` em `main_nav_link`/`catalog_nav_link`), `app/javascript/controllers/sidebar_controller.js`, `app/assets/stylesheets/{_components,_base,_bootstrap_theme}.scss`, `test/integration/design_system_markup_test.rb` (sidebar, gatilho, flash, skip link, nav atual), `test/helpers/ui_helper_test.rb` (só o teste de `icon_list`, se houver, passa para `application_helper`)
**Depends on**: S4

**Done when**:
- [x] `(BSD-09)`: separador da sidebar é `<hr>` sem `data-slot`
- [x] `(BSD-10)`: `body > aside#sidebar.offcanvas-start` com `offcanvas-header` (botão fechar com `data-action="sidebar#close"`) e `offcanvas-body > nav[aria-label=Seções]`; gatilho com `aria-controls=sidebar`, `aria-expanded`, `data-sidebar-target=trigger`; nenhum `data-bs-toggle` na sidebar; `body > nav` com `sticky-top`, sem `fixed-top`/`navbar-expand`, e o compilado sem `position:fixed` para ela
- [x] `(BSD-12)`: `svg.icon-list[aria-hidden=true]` dentro do gatilho
- [x] `(BSD-13)`: grupos Início; Cartas (Biblioteca, Cripta); Decks (Vencedores e, logado, Meus decks); Minha coleção logado - mesmos links e ordem dos testes atuais
- [x] `(BSD-19)`: só o destino atual tem `aria-current` na barra e na sidebar; `.nav-link[aria-current]` tem indicador não cromático no CSS compilado
- [x] `(BSD-20)`: skip link é o primeiro focável com `href="#conteudo"`
- [x] `(BSD-21)`/`(BSD-22)`: markup e alvos do controller presentes; o HTML servido não tem `offcanvas-md` (só o controller põe, então sem JS a sidebar fica no fluxo); o compilado tem a regra do scrim; comportamento conferido no navegador com e sem JS (Checks C2, C3) **[S5: parte de markup, controller e compilado; C2/C3 com JS feitos pelo Designer na S8, ver `**Walked:**` S8; sem JS só pela captura estática da S6-S8]**
- [x] Gate N2 (UI) + N2 (estrutura) + N3 (fim de fase) verdes

**Tests**: integration; navegador (Checks C2, C3)
**Gate**: N2 (UI) + N2 (estrutura); N3 (fim de fase)
**Commit**: `feat(layout): migrar sidebar e barra superior para Bootstrap`

---

### Fase 3: Migração das telas

**Role**: Designer

```
S6 → S7 → S8
```

Cada fatia desta fase troca, nas telas que toca, `ui_*`, `filter_group`, `render "components/…"`, `ui_button_attributes`, `.ui-pagination`, `.page-actions`, `data-slot`/`data-state` e `.button--primary` pelos substitutos do design (classes literais `btn`/`form-*`/`table` nos helpers nativos do Rails), remove as regras de CSS do app que só serviam a essas telas e reescreve, na mesma fatia, as asserções de markup delas. O teste do tour (26 páginas, um `.btn-primary` por formulário principal ou nenhum) continua valendo em todas as fatias. Cada fatia também zera a sua parte da lista de auditoria da cascata gravada pela S1 (R7): remove ou reescreve, nas parciais Sass, as regras antigas atribuídas a ela, e anota em `## Handoff`.

#### S6: Landing e catálogo

**Closes**: BSD-18, BSD-24, BSD-03, BSD-04, BSD-06, BSD-08
**What**: `home/show` com `CardComponent` (tons), `FormFieldComponent`, `ToggleGroupComponent` e botão primário; catálogo (`cards/index`, `_search_form` com `FilterGroupComponent`, `_results` com `PaginationComponent` e `partials/table`, `show`, `_printings`, `_deck_form`, `not_found`).
**Where**: `app/views/home/show.html.erb`
**Also**: `app/views/cards/*.html.erb`, `app/assets/stylesheets/{_components,_base}.scss` (landing, filtros, `.split`), `test/controllers/home_controller_test.rb`, `test/controllers/cards_controller_test.rb`, `test/integration/design_system_markup_test.rb`, `test/integration/design_tokens_contrast_test.rb` (seletores de caixa de filtro)
**Depends on**: S5

**Done when**:
- [x] `(BSD-18)`: landing com busca (`input[name=q]` e submit primário), escolha cripta/biblioteca por radio nativo e os dois atalhos em `.card` com `border-library`/`border-crypt`, biblioteca primeiro; a busca chega ao catálogo com termo e lado (`home_controller_test.rb:31,40,53`)
- [x] `(BSD-24)`: catálogo e página de carta sem classe `ui-*`/`data-slot`; filtros, campos, botões e paginação com o markup Bootstrap do design; `data-kind` no `body` preservado (`design_system_markup_test.rb:527,543,608`)
- [x] Tintas e vidro (R8): `main :is(.ui-card, .landing-search, .flash)` vira `main :is(.card, .landing-search, .alert)` e `.ui-card:is(.filter-group, .filter-box)` vira `.card:is(.filter-group, .filter-box)` com `--bs-card-bg: transparent` + `var(--panel-tint), var(--panel-floor)`; `design_tokens_contrast_test.rb:275-288` troca só os seletores das regex, mantendo as declarações exigidas, e os valores de contraste das caixas sobre o gradiente seguem os atuais (`_base.scss:253-254`, `_components.scss:243-244`, `design_tokens_contrast_test.rb:283,286`)
- [x] Gate N2 (UI) verde

**Tests**: integration, controller
**Gate**: N2 (UI)
**Commit**: `feat(design-system): migrar a landing e o catálogo para Bootstrap`

---

#### S7: TWDA, decks, importação, comparação, sugestões e perfil de estilo

**Closes**: BSD-24, BSD-11
**What**: `twda_decks/{index,show,not_found}`, `twda_deck_copies/new`, `decks/{index,show,new,edit,_form,_section,_legality,_statistics}`, `deck_imports/{new,preview}`, `deck_comparisons/show`, `deck_suggestions/show` (paginação via `PaginationComponent`), `style_profiles/{show,_buckets}`; `.page-actions` → `d-flex flex-wrap gap-2`.
**Where**: `app/views/decks/show.html.erb`
**Also**: as views listadas, `_components.scss`/`_base.scss` (regras dessas telas), `test/controllers/{twda_decks,twda_deck_copies,decks,deck_imports,deck_comparisons,deck_suggestions,style_profiles}_controller_test.rb` onde assertam markup, `test/integration/design_system_markup_test.rb`
**Depends on**: S6

**Done when**:
- [x] `(BSD-24)`: essas telas sem `ui-*`/`data-slot`; ações destrutivas `btn-danger` dentro de `form.button_to` com `turbo_confirm` preservado; primário da importação é o "confirmar" (`design_system_markup_test.rb:457,559-573,585,625-642`)
- [x] `(BSD-11)`: TWDA e sugestões com `ul.pagination` e rótulo da navegação (`design_system_markup_test.rb:644`)
- [x] Rotas, parâmetros e ordem dos dados inalterados (testes de controller verdes, nenhuma asserção de controller editada; snapshot de rotas `(BSD-24)` verde)
- [x] Gate N2 (UI) verde

**Tests**: integration, controller
**Gate**: N2 (UI)
**Commit**: `feat(design-system): migrar TWDA, decks e sugestões para Bootstrap`

---

#### S8: Coleção, contas e auditoria de acessibilidade

**Closes**: BSD-24, BSD-07, BSD-20, BSD-23
**What**: `collections/show`, `collection_imports/{new,show,_rows}` (`NavTabsComponent` no filtro de status), `collection_items/edit`, `accounts/show`, `sessions/new`, `passwords/{new,edit}`, `registrations/new`, `confirmations/new`; depois `impeccable audit` nas 26 páginas do tour (contraste, foco visível, teclado, `prefers-reduced-motion`, larguras 360/768/1280).
**Where**: `app/views/collection_imports/show.html.erb`
**Also**: as views listadas, `_components.scss`/`_base.scss`, `test/controllers/{collections,collection_imports,collection_items,accounts,sessions,passwords,registrations,confirmations}_controller_test.rb` onde assertam markup, `test/integration/design_system_markup_test.rb`
**Depends on**: S7

**Done when**:
- [x] `(BSD-24)`: nenhuma página do tour contém `ui-`, `data-slot` ou `render "components/"` no HTML servido (teste do tour) (`design_system_markup_test.rb:664`)
- [x] `(BSD-07)`: filtro de status da importação é `nav.nav-tabs` com um `aria-current="page"` (`design_system_markup_test.rb:558`, bloco `collection_imports#show`)
- [x] `(BSD-20)`: cada campo de senha (sessão, registro, redefinição, conta) tem `label[for]` visível ligado ao `id` (`design_system_markup_test.rb:677`; `accounts#show` não tem campo de senha, só `dl`)
- [x] `(BSD-23)`: achados AA do audit corrigidos ou registrados; Check C4 feito (ver `**Walked:**` S8)
- [x] Gate N2 (UI) + N3 (fim de fase) verdes

**Tests**: integration, controller; navegador (Check C4)
**Gate**: N2 (UI); N3 (fim de fase)
**Commit**: `feat(design-system): migrar coleção e contas para Bootstrap`

---

### Fase 4: Mailers HTML

**Role**: Desenvolvedor

```
S9
```

#### S9: E-mails com estilos inline do Sass compilado

**Closes**: BSD-30, BSD-31, BSD-32, BSD-33, BSD-34, BSD-35, BSD-36, BSD-47
**What**: `mailer.scss` com regras planas `.email-*` a partir de `_bootstrap_variables.scss` e das funções do Bootstrap; `EmailHelper#email_style`; `helper :email` no `ApplicationMailer`; `layouts/mailer.html.erb` em tabelas de largura 600; `user_mailer/confirmation.html.erb` e `passwords_mailer/reset.html.erb` com link/botão inline. Os `.text.erb` não mudam.
**Where**: `app/helpers/email_helper.rb`
**Also**: `app/assets/stylesheets/mailer.scss`, `app/mailers/application_mailer.rb`, `app/views/layouts/mailer.html.erb`, `app/views/user_mailer/confirmation.html.erb`, `app/views/passwords_mailer/reset.html.erb`, `test/helpers/email_helper_test.rb`, `test/mailers/{user_mailer,passwords_mailer}_test.rb`, `test/integration/design_tokens_contrast_test.rb` (pares do e-mail)
**Depends on**: S8

**Done when**:
- [x] `(BSD-30)`: layout e os dois templates HTML usam a estrutura e os estilos do design; conteúdo e links preservados; as duas partes apontam para a mesma rota e host, sem exigir o mesmo token (R9: `reset.html.erb` e `reset.text.erb` geram cada um o seu)
- [x] `(BSD-31)`: cada elemento estilizado tem `style=` com as declarações da classe correspondente de `builds/mailer.css`; classe desconhecida ou arquivo ausente levanta erro
- [x] `(BSD-32)`: `mail.html_part` sem `var(`, `data-bs-theme`, `<script` e `<link rel="stylesheet"`; `mailer.css` compilado sem `var(`
- [x] `(BSD-33)`: `table[role=presentation]` externa e contêiner com `width="600"` e `max-width:600px`
- [x] `(BSD-34)` (R10): `text_part` presente e igual ao atual; o layout HTML não tem cabeçalho nem rodapé com texto (só a célula com `yield`); o texto visível do HTML (sem tags) contém as mesmas frases da parte texto e nada além delas e do rótulo do link
- [x] `(BSD-35)`: texto e link ≥ 4,5:1 sobre o fundo do e-mail (teste de contraste lendo os literais); link sublinhado
- [x] `(BSD-36)`: assunto, destinatário e as duas partes, para confirmação e redefinição; o token de cada parte resolve o usuário separadamente, como hoje
- [x] `(BSD-47)`: os dois mailers HTML têm fundo branco e acentos vinho/carmesim, sem depender de `data-bs-theme`; teste confirma cores/superfície e contraste AA
- [x] Gate N2 (UI) + N2 (estrutura) + N3 (fim de fase) verdes; Check C6 feito

**Tests**: mailer, helper, unit (contraste); Check C6
**Gate**: N2 (UI) + N2 (estrutura); N3 (fim de fase)
**Commit**: `feat(mailers): aplicar estilos inline do Bootstrap aos e-mails`

---

### Fase 5: Páginas públicas estáticas de erro

**Role**: Desenvolvedor

```
S13
```

#### S13: Migrar páginas de erro para Bootstrap com CSS público estático

**Closes**: BSD-37, BSD-38, BSD-39, BSD-40, BSD-41, BSD-42, BSD-43, BSD-44, BSD-45, BSD-46
**What**: Migrar `public/400.html`, `404.html`, `406-unsupported-browser.html`, `422.html`, `500.html` (e outra página HTML de erro que exista em `public/`) para markup Bootstrap com `<html lang="pt-BR" data-bs-theme="dark">`, texto traduzido para pt-BR com o mesmo sentido e `<link rel="stylesheet" href="/bootstrap-errors.css">` como única folha; `errors.scss` (subconjunto do Bootstrap + literais de `_bootstrap_variables.scss`) entra em `config/initializers/dartsass.rb`; `lib/tasks/error_pages.rake` (`error_pages:css`) copia o build para `public/bootstrap-errors.css`, versionado; remover a cópia de tokens em `<style>` (AD-021) e os testes DSY-05/DSY-30 que liam esse `<style>`, substituídos pelos testes desta fatia.
**Where**: `public/404.html`
**Also**: `public/{400,404,406-unsupported-browser,422,500}.html`, `app/assets/stylesheets/errors.scss`, `config/initializers/dartsass.rb`, `lib/tasks/error_pages.rake`, `public/bootstrap-errors.css`, `test/integration/public_error_pages_test.rb` (novo), `test/integration/design_tokens_contrast_test.rb` (sai o bloco das páginas públicas), `test/integration/design_system_markup_test.rb` (teste do 404 real)
**Depends on**: S9

**Done when**:
- [x] `(BSD-37)`: cada página de erro referencia `/bootstrap-errors.css` por URL estática, sem `app/assets`/Propshaft em runtime
- [x] `(BSD-38)`: Sass compila Bootstrap e estilos de erro para o arquivo versionado `public/bootstrap-errors.css`, servido independentemente de `app/assets/builds`; teste de deriva: o arquivo versionado é igual ao build
- [x] `(BSD-39)` (Must never N10): teste falha se qualquer página contiver atributo `style` ou bloco `<style>`
- [x] `(BSD-40)` (Must never N10): teste falha se qualquer página contiver `<script` ou atributo `on*=`
- [x] `(BSD-41)`: as páginas definem o tema escuro Bootstrap
- [x] `(BSD-42)`: texto, links e botão atingem 4,5:1 a partir dos literais de `_bootstrap_variables.scss` usados por `errors.scss` (substitui DSY-05/DSY-30 das páginas)
- [x] `(BSD-43)`: todas as páginas declaram `lang="pt-BR"` e o texto está em pt-BR
- [x] `(BSD-44)`: cada página preserva seu conteúdo útil, links funcionais e a resposta/status de erro correspondente, inclusive 400, 404, 406, 422 e 500
- [x] `(BSD-45)`: teste verifica markup Bootstrap, referência ao CSS estático e existência do arquivo compilado
- [x] `(BSD-46)` (Must never N9): com `with_production_error_pages` e `Rails.application.assets.load_path.find` devolvendo `nil` (simula `app/assets/builds` sem CSS), teste solicita a página de exceção e `/bootstrap-errors.css`, e confirma documento/status e CSS acessível via public file server ou servidor frontal
- [x] Risco documentado: se `public_file_server` e servidor frontal não servirem `public/`, a página fica sem estilo; publicação deve incluir o CSS estático. Não há fallback inline.
- [x] Gate N2 (UI) + N2 (estrutura) + N3 verdes; Check C8 feito

**Tests**: integration (`test/integration/public_error_pages_test.rb`), contraste; cada nome termina com o ID, `test "… (BSD-37)"` a `(BSD-46)`; Check C8
**Gate**: N2 (UI) + N2 (estrutura); N3 (fim de fase)
**Commit**: `feat(errors): migrar páginas estáticas para Bootstrap`

---

### Fase 6: Remoção do kit antigo

**Role**: Desenvolvedor

```
S10
```

#### S10: Remover o kit ERB, as classes ui-* e as referências shadcn/Tailwind do código

**Closes**: BSD-14, BSD-15, BSD-28
**What**: Pré-condição: o `grep` da "Estratégia de remoção" do design não acha uso fora do kit. Apagar `app/views/components/_{badge,button,card,input,separator,sidebar,tabs,toggle_group}.html.erb`, `app/helpers/ui_helper.rb`, `CardsHelper#filter_group/#filter_chip`, regras `.ui-*`/`[data-slot]` e órfãs de `_controls.scss`/`_components.scss` (e `_controls.scss` inteiro se ficar vazio); apagar `test/helpers/ui_helper_test.rb` só depois de listar no corpo do commit cada asserção e o teste de componente equivalente; comentários de código que citam shadcn/Tailwind passam a Bootstrap.
**Where**: `app/helpers/ui_helper.rb`
**Also**: `app/views/components/`, `app/helpers/cards_helper.rb`, `app/assets/stylesheets/{_controls,_components,application}.scss`, `test/helpers/ui_helper_test.rb`, `test/integration/legacy_references_test.rb` (novo)
**Depends on**: S13

**Done when**:
- [x] `(BSD-15)`: os oito partials, `UiHelper`, `filter_group`/`filter_chip` e as regras `.ui-*` não existem; teste-guarda falha se voltarem
- [x] `(BSD-14)`: cada asserção de `ui_helper_test.rb` tem equivalente nomeado em `test/components/*` (tabela no commit); nenhuma cobertura de comportamento, segurança ou acessibilidade some; teste-guarda `(BSD-14)` falha se `test/helpers/ui_helper_test.rb` voltar ou se algum componente do mapa de substituição não tiver `test/components/<nome>_component_test.rb`; a linha de `ui_helper_test.rb:48-49` (variante desconhecida é erro) tem como equivalente `ButtonComponent` com `variant: :default` e `size: :huge` levantando `ArgumentError` (R11; conjunto novo `primary secondary outline ghost destructive`)
- [x] `(BSD-28)`: teste-guarda sem `shadcn`, `Tailwind`, `ui-` (classe), `data-slot` e `render "components/` em `app/` e `test/` (exceto o próprio teste-guarda)
- [x] Gate N2 (UI) + N2 (estrutura) + N3 (fim de fase) verdes; Checks C1, C2 e C3 repetidos (tour e sidebar sem regressão, Must never N8)

**Tests**: integration (guarda), suíte existente
**Gate**: N2 (UI) + N2 (estrutura); N3 (fim de fase)
**Commit**: `refactor(design-system): remover o kit ERB antigo e as classes ui-*`

---

### Fase 7: Documentação e rastreabilidade

**Role**: Designer

```
S11 → S12
```

#### S11: DESIGN.md, design.json e brief de superfície

**Closes**: BSD-25
**What**: `impeccable document` em modo refinamento: `DESIGN.md` (frontmatter de tokens e seções Components/Do's and Don'ts) passa a descrever Bootstrap 5.3, Sass, `data-bs-theme="dark"`, o mapeamento de tokens, `app/shared` e os componentes; `.impeccable/design.json` e `.impeccable/surfaces/app-views-layouts-application-html-erb.md` idem; direção visual e comportamentos aprovados mantidos.
**Where**: `DESIGN.md`
**Also**: `.impeccable/design.json`, `.impeccable/surfaces/app-views-layouts-application-html-erb.md`, `test/integration/design_docs_test.rb` (novo)
**Depends on**: S10

**Done when**:
- [x] `(BSD-25)`: teste lê os três arquivos e afirma que citam Bootstrap, Sass, `data-bs-theme="dark"` e os valores atuais dos tokens (comparados a `tokens.css`) e que nenhum contém afirmação normativa de shadcn/Tailwind/CSS puro sem framework
- [x] Gate Docs + N2 restrito: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin/rails test test/integration/design_docs_test.rb -v`

**Tests**: integration (leitura de documentos)
**Gate**: Docs + N2 restrito a `design_docs_test.rb`
**Commit**: `docs(design-system): documentar o Bootstrap no DESIGN.md e design.json`

---

#### S12: Specs antigas, STATE.md, rastreabilidade e gate final

**Closes**: BSD-26, BSD-27, BSD-28, BSD-29
**What**: Specs/tasks/design de `design-system` e `design-system-v2` ganham nota de vigência apontando para esta feature, trocando as afirmações normativas de shadcn/Tailwind/CSS puro/sem Sass por Bootstrap, sem apagar requisitos históricos; `.specs/STATE.md` registra AD-028 a AD-032 do design, marca AD-017 e AD-024 como `superseded by AD-028` e atualiza o Handoff; a tabela de rastreabilidade da spec passa a `Tasks`/`Implemented` com as fatias; `bin/ci` final.
**Where**: `.specs/STATE.md`
**Also**: `.specs/features/design-system/{spec,design,tasks,coverage-matrix}.md`, `.specs/features/design-system-v2/{spec,design,tasks}.md`, `.specs/features/bootstrap-design-system/spec.md` (só a tabela `## Requirement Traceability` e Status), `tasks.md` (`## Handoff`), `test/integration/design_docs_test.rb`
**Depends on**: S11

**Done when**:
- [x] `(BSD-26)`: teste afirma que cada documento citado tem a nota de vigência apontando para `bootstrap-design-system`
- [x] `(BSD-27)`: teste afirma AD-017 e AD-024 com `superseded by AD-028`, AD-028 a AD-032 presentes e AD-018 a AD-023 e AD-025 a AD-027 sem `superseded`
- [x] `(BSD-28)`: teste afirma que `shadcn`/`Tailwind` nos documentos ativos só aparece em nota histórica/changelog
- [x] `(BSD-29)`: Check C7 (`run ci`) verde
- [x] Gate Docs + N2 restrito a `design_docs_test.rb` + N3 verdes

**Tests**: integration (leitura de documentos); N3 (`bin/ci`, Check C7)
**Gate**: Docs + N2 restrito + N3
**Commit**: `docs(specs): registrar a migração para Bootstrap e superar AD-017/AD-024`

---

## Checks

**C1** - O tour de 26 páginas mantém a identidade v2 depois da troca de cascata e da remoção do kit (BSD-17, BSD-18, BSD-24)
Proof: walk - `impeccable shot` (ou navegador do Orca) das 26 páginas a 360, 768 e 1280px, antes do S1 e depois de S1 e S10, comparadas lado a lado; diferenças anotadas em `**Walked:**`

**C2** - Sidebar larga: o gatilho recolhe e expande, `aria-expanded` acompanha, a escolha sobrevive a recarga e a visita Turbo sem piscar (BSD-21)
Proof: walk - roteiro a 1280px: recolher, recarregar, navegar, expandir; ler `aria-expanded` e `localStorage.sidebar` no console

**C3** - Sidebar estreita: abre como offcanvas, foca o link atual, Tab fica preso, o resto fica `inert`, fecha por Esc, clique fora e botão, e devolve o foco ao gatilho; mudar a largura com ela aberta a fecha (BSD-22)
Proof: walk - roteiro a 360px com teclado e mouse; conferir `inert` nos irmãos do `aside` e `document.activeElement` após cada fechamento

**C4** - Foco visível com halo sobre o gradiente, navegação completa por teclado e animações desligadas com `prefers-reduced-motion` (BSD-23)
Proof: walk - `impeccable audit` nas páginas do tour com emulação de `prefers-reduced-motion: reduce`

**C6** - E-mails legíveis em cliente real (BSD-33, BSD-35)
Proof: walk - `letter_opener` em desenvolvimento para confirmação e redefinição, a 360px e 600px, com e sem modo escuro do sistema

**C8** - Páginas de erro com estilo sem o pipeline de assets (BSD-37, BSD-46)
Proof: walk - `RAILS_ENV=production` local com `bin/rails assets:clobber` (sem `app/assets/builds` nem `public/assets`): `/404`, `/422`, `/500` abrem com o tema escuro e `/bootstrap-errors.css` responde 200; a 360 e 1280px

**C7** - `bin/ci` termina com sucesso (BSD-29)
Proof: run ci | Continuous Integration passed in

Os Checks `walk` (C1-C4, C6, C8) só passam no `check_proofs.py` com o roteiro registrado em `**Walked:**` do `## Handoff`: o que a tela mostrou e como se chega a cada estado. A linha de sucesso de C7 vem de `ActiveSupport::ContinuousIntegration#report` (Rails 8.1.4: `✅ Continuous Integration passed in <tempo>`).

## Handoff

The feature's live state, written as it happens - a compaction gives no warning.

**Settled mid-build:** Q3 = A (2026-12-15, user: "Q3 = A: e-mail HTML em superficie CLARA (fundo branco, acentos vinho/carmesim) como excecao a premissa dark-only") -> BSD-47, S9; Q1 = B (2026-12-15, user: "Q1 = B: MIGRAR TAMBEM as paginas estaticas public/*.html (404, 422, 500) para Bootstrap, contra a sua recomendacao A") -> BSD-37..46, AD-033, S13; gems em `vendor/bundle` da worktree (user: "Gems = vendor/bundle dentro da worktree (aprovado: rede, reinstala todas, compila pg)") -> BSD-48, S1
**Dispatched:** none - nenhum sub-agente nesta rodada (Designer sem subagentes, por instrução do coordenador); `check_proofs.py bootstrap-design-system` e o Verifier independente ficam com o Orquestrador, sobre o `HEAD` da S12.
**Walked:** C2, C3 e C4 na S8 (2026-12-15, bsd-Designer): `bin/rails server -p 3112` em desenvolvimento, só GETs anônimos sobre `vtes_development` (sem login, sem gravação; servidor encerrado ao fim), Chrome headless via playwright-core (`executablePath` /usr/bin/google-chrome). C2 a 1280px em `/cards`: gatilho com `aria-expanded=true`; clique -> `false`, `html[data-sidebar=collapsed]`, `localStorage.sidebar=collapsed`, `aside` oculto; recarga e visita Turbo para `/twda` mantêm o recolhimento; novo clique -> `true`, `expanded`, `aside` visível. C3 a 360px em `/cards?kind=library`: `offcanvas-md` posto pelo controller; abrir -> `body[data-sidebar-open]`, `.show`, `aria-expanded=true`, irmãos `a, nav, main, footer` todos `inert`, foco no link atual "Biblioteca"; 15 Tabs não saem do `aside`; Esc, clique fora (350,600) e botão "Fechar menu" fecham, tiram o `inert` e devolvem o foco ao gatilho; abrir e alargar para 1024px fecha. C4 com `prefers-reduced-motion: reduce` a 360, 768 e 1280px em `/`, `/cards`, `/cards?kind=library`, `/twda`, `/session/new`, `/registration/new`, `/passwords/new`, `/confirmations/new`: todo foco alcançado por Tab tem contorno ≥ 2px (no próprio elemento, no rótulo do `.btn-check` ou no cartão do atalho), até 400 paradas por página; nenhum elemento com transição ou animação > 10ms; nenhuma rolagem horizontal do documento. Contraste dos pares novos (razão WCAG calculada): coral `#ff9a7a` sobre `--bg-surface` 9,39 e sobre o hover 8,38; `--text-secondary` sobre `--bg-surface-elevated` (chips) 9,96; carmesim sobre `--selected-bg` 5,73; texto primário sobre `--selected-bg` 13,99. Não coberto: páginas autenticadas com JS (vistas só nas capturas estáticas, sem JS, do HTML do banco de teste), leitor de tela, `forced-colors`, hover real com mouse, zoom de 200%. Nenhum achado AA aberto.
C1 no S1 (2026-12-15, bsd-Devops), antes/depois da troca de cascata. (1) Capturas: `bin/rails server -p 3111` em desenvolvimento, só leitura de `vtes_development` (sem login, sem gravação), `impeccable shot --full` a 360x800, 768x1024 e 1280x900 das 10 páginas anônimas `/`, `/cards`, `/cards?kind=library`, `/cards/200001-aabbt-kindred`, `/twda`, `/twda/13317`, `/session/new`, `/registration/new`, `/passwords/new`, `/confirmations/new`, antes de renomear o CSS (`tmp/c1/before/`) e depois (`tmp/c1/after/`): 27 de 30 idênticas pixel a pixel; o resto era o cursor de texto piscando e o peso do "VTES" na home, corrigido depois em `_kit_compat.scss:63`. (2) Diff de estilo computado (Chrome headless, 40 propriedades por elemento, 1280 e 360px) das 26 páginas do tour (`DesignSystemMarkupTest#anonymous_pages`/`#authenticated_pages`, HTML gerado por um teste descartável no banco de teste, em transação revertida), com o CSS compilado e com o CSS de `567abe4` injetados no mesmo HTML: depois de `_kit_compat.scss`, nenhuma diferença de layout (alturas de `html`/`body` iguais); só restos sem efeito visível (`appearance` de botões e buscas, `font` de checkbox/hidden, `border-style: solid` de largura 0 em células). Não coberto: estados de hover/foco/aberto e JS (sidebar), que ficam para C2-C4.

**S1 (bsd-Devops, 2026-12-15) - instalação e pontos confirmados:**
- Instalação: `bundle config set --local path vendor/bundle` (`.bundle/config` local, `BUNDLE_PATH: "vendor/bundle"`) e `bundle install` com rede: 131 gems em `vendor/bundle` da worktree; `Gemfile.lock` só ganhou `bootstrap 5.3.8`, `popper_js 2.11.8`, `dartsass-rails 0.5.1`, `sass-embedded 1.109.0` (gnu/musl x86_64, aarch64, arm) + `google-protobuf 4.37.0`, `view_component 4.25.0`; nenhuma linha removida ou atualizada. Gem home global intocado (`~/.asdf/.../gems/4.0.0/gems`: 411 entradas antes e depois). Desvio BSD-48: `pg 1.7.0` veio como gem pré-compilada `x86_64-linux` do lock (que já listava as plataformas), instalada em `vendor/bundle`; não houve compilação da extensão nativa. O teste `(BSD-48)` lê `.bundle/config`: depois do merge, o checkout da raiz precisa do mesmo `bundle config set --local path vendor/bundle` + `bundle install`, senão o teste falha (e N5 proíbe instalar global).
- JS: a gem não traz `bootstrap.bundle*.js`; só `bootstrap.min.js` (UMD) e `popper.js` (UMD, gem `popper_js`). `config/importmap.rb:9-10` fixa `@popperjs/core` -> `popper.js` e `bootstrap` -> `bootstrap.min.js`; `app/javascript/application.js:5-6` importa Popper antes (o UMD do Bootstrap lê `globalThis.Popper`). Conferido no Chrome headless em `/cards`: `window.bootstrap` 5.3.8, `window.Popper` e `bootstrap.Offcanvas` presentes, sem erro de JS. Desvio do texto "bootstrap.bundle" de BSD-16 previsto no design.
- Load path Sass: sem `--load-path` extra. `bootstrap/engine.rb:26` põe `assets/stylesheets` e `assets/javascripts` em `config.assets.paths`, e `dartsass/runner.rb:20` passa todo `config.assets.paths` como `--load-path`. Os caminhos da gem são `bootstrap/functions`, `bootstrap/variables`, `bootstrap/utilities/api` (não `bootstrap/scss/...` do npm): S9 (`mailer.scss`) e S13 (`errors.scss`) devem usar esses nomes.
- Railtie: `bootstrap/engine.rb:3-19` só exige um motor Sass e aceita `dartsass-rails`; sem Sprockets/SassC, sem `require: false`.
- ViewComponent 4.25.0: chave `config.view_component.previews.paths` (VC 4); padrão `test/components/previews` mantido, nada configurado no S1. O VC acrescenta a rota `/_system_test_entrypoint` em teste: o snapshot de rotas e o teste `(BSD-24)` excluem rotas `/rails/*` e do controller `view_components*`.
- `test:prepare`: `dartsass-rails/lib/tasks/build.rake:19` estende `test:prepare` e `:16` `assets:precompile` com `dartsass:build` (`bin/rails -P` confirma); `lib/tasks/dartsass.rake` não foi criado. Atenção: `bin/rails test <caminhos>` não roda `test:prepare` (`railties 8.1.4.1 test_command.rb:32`, só sem argumento de caminho). Com `app/assets/builds` vazio o N2 por caminho deu 271 erros `The asset 'application.css' was not found`; os gates por caminho das próximas fatias precisam de `bin/rails dartsass:build &&` antes (o `bin/ci` tem o passo `Assets: Sass`, `config/ci.rb:11`).
- `url()`: `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile` (saída `public/assets`, removida depois) reescreveu `url("ankha2.otf")`, `url("vtes-clans.otf")` e `url("watermark.svg")` para `/assets/ankha2-8ed69dfd.otf`, `/assets/vtes-clans-573dc893.otf`, `/assets/watermark-976db47b.svg`; `mailer.css` também gerado. O Propshaft publica também os `.scss` (fonte) e os JS soltos da gem em `public/assets`.
- Saída `--style=compressed` mantém espaço depois de `:` nas custom properties (`--bs-body-bg: #0a0708`); os testes normalizam o espaço antes de comparar.
- Desvios do mapeamento do design para não regredir telas: `$headings-color-dark: inherit` (literal `#f3e8d4` deixava os títulos de `main` em `--text-primary` sobre o gradiente, 4,2:1, contra AD-025) e `$enable-smooth-scroll: false` (o `base` antigo não rolava suave). Novo parcial transitório `_kit_compat.scss` (importado depois de `bootstrap_theme`, antes de `tokens`; `SPEC_DEVIATION` no topo), não previsto no design: o Reboot define propriedades que o kit nunca definiu (a premissa da AD-029 "as regras antigas vencem o Reboot pela ordem" só vale para as propriedades que elas declaram), e sem `@layer` duas regras pesadas do `base` passaram a vencer regras do `components`.

**Auditoria R7 (S1) - (a) regras antigas que vencem classes Bootstrap nas telas migradas** (arquivo:linha atual; entre parênteses o `.css` antigo):
| Regra | Especificidade | Concorre com | Propriedades | Fatia |
| --- | --- | --- | --- | --- |
| `_controls.scss:2-15` (`controls.css:3-16`) `input:is([type=text],[type=search],[type=email],[type=password],[type=number],[type=file],:not([type]))` | (0,1,1) | `.form-control` | box-sizing, max-width, min-height, padding, background, border, border-radius, color, font, transition | S6 reescreve excluindo `.form-control`/`.form-check-input`/`.btn-check`; S7/S8 herdam |
| `_controls.scss:22-24` (`:23-25`) `input:is([type=email],[type=password])` | (0,1,1) | `.form-control` (width) | inline-size | S8 |
| `_controls.scss:33-35` (`:34-36`) `td input[type=number]` | (0,1,2) | `.form-control` | inline-size | S7 (quantidades do deck), S8 (coleção) |
| `_controls.scss:39-48` `td > form:has(.ui-button)` e `… input[type=number]` | (0,2,2)/(0,2,3) | `.btn`, `.form-control` | display, align-items, gap, min-height (somem com `.ui-button`) | S7, S8 |
| `_controls.scss:70-73` `form > br + :is(label, input[type=submit])` | (0,1,2) | `.btn`, `.form-label` | display, margin-block-start | S7, S8 |
| `_controls.scss:75-87` hover e `:focus-visible` de `input:is(...)`, `select`, `textarea` | até (0,2,1) | `.form-control:focus`, `.form-select:focus` | border-color, box-shadow | S6 |
| `_controls.scss:95-101` (`:96-102`) `input[type=checkbox]` | (0,1,1) | `.form-check-input`, `.btn-check` | inline-size, block-size, margin, vertical-align, accent-color | S6 (chips; componente do S4) |
| `_controls.scss:119-123` `input[type=file]::file-selector-button` | (0,1,2) | `.form-control::file-selector-button` | min-height, margin, padding | S7 (importação de deck), S8 (coleção) |
| `_controls.scss:149-151` (`:150-152`) `form.button_to:has(input[name=_method][value=delete]) button` | (0,4,2) | `.btn-*` | color | S7, S8 |
| `_base.scss:94-96` `a:hover` | (0,1,1) | `.alert-link` | color | S5 (flash -> alert) |
| `_base.scss:281-289` `body > nav a:hover`, `body > nav a:has(> .brand-mark)` | (0,1,3)/(0,2,3) | `.navbar-brand`, `.nav-link` | color, font-weight, letter-spacing | S5 |
| `_base.scss:379-391` e `_components.scss:437-439` `table:has(> tbody > tr > td:last-child form) …` | até (0,3,6) | `.table` (células) | position, right, background, box-shadow | S6 (parcial `_table`), S7, S8 |
| `_base.scss:401-409` `:focus-visible` | (0,1,0) | foco do Bootstrap `outline: 0` (0,2,0) | outline | resolvido no S1: `_bootstrap_theme.scss:61-71`, teste `(BSD-23)` |
| `_components.scss:38-49` `body > nav [aria-current]` | (0,1,2) | `.nav-link[aria-current]` | color, font-weight, border-bottom | S5 |
| `_components.scss:108-148` `.sidebar-menu a`, `:hover`, `[aria-current]` | (0,1,1)-(0,2,1) | `.nav-link` | display, padding, border, color, background, text-decoration | S5 |
| `_components.scss:1005-1008` `main :focus-visible:not(.landing-shortcut__link)` | (0,2,1) | halo de `_bootstrap_theme.scss:68-71` | box-shadow (mesmo valor) | S10 |
| `_components.scss:1033-1041` `[data-kind] main th`, `[data-kind] main tbody tr:hover > td` | (0,1,2)/(0,2,4) | `.table`, `.table-hover` | background, border-bottom-color, color | S6 |
| `_components.scss:1048-1050` `[data-kind] main :is(input:not(...), select, textarea):focus-visible` | (0,3,2) | `.form-control:focus`, `.form-select:focus` | border-color | S6 |
| `_components.scss:1052-1060` `[data-kind] .sidebar-menu a[aria-current]` | (0,3,1) | `.nav-link` | background, text-decoration-color | S5 |
| `_components.scss:713-721`, `:214-219`, `:279-288` `.ui-toggle-group-item > input`, `.filters > legend`, `.filter-group > legend` | (0,1,1)-(0,2,2) | `.btn-check`, `legend` do Reboot | position, size, margin, padding, font | S6 (saem com o markup do kit) |
Sem colisão de nome de classe: a única classe do Bootstrap já usada no markup é `visually-hidden` (`twda_decks/index.html.erb:2`, `cards/index.html.erb:3`), com o mesmo efeito; nenhum `data-bs-*` nem `classList` de estado.

**Auditoria R7 (S1) - (b) Reboot e ordem das camadas sobre as telas não migradas**, neutralizados em `_kit_compat.scss` (cada fatia apaga a linha que deixar de valer; S10 apaga o arquivo): `box-sizing` das caixas do kit e de `button`/`input[type=submit]` sem `.btn` (`:12-17`; S5-S8 conforme o componente sai); margens de `p`/`ul`/`ol`/`dl` sem classe (`:21-23`; S6-S8); `h4`-`h6` sem classe (`:25-30`; S7, `decks#show` e `style_profiles#show`); cor de `code` sem classe (`:32-34`; S8, `collection_imports#new`); cor e opacidade de `hr.ui-separator` (`:36-39`; S5, sidebar); `label` sem classe inline (`:41-43`; S8); margem de `fieldset.filters/.filter-group` e `float`/`width`/`margin-bottom` da `legend` dos filtros (`:45-53`; S6); `vertical-align` de `img` sem classe, `.landing-hero__logo`, `.icon-list`, `.landing-shortcut__arrow` (`:55-58`; S5 e S6); custo (a) da AD-029: peso 600 do link da marca atual, que `_base.scss:285` (0,1,3) passou a tirar de `_components.scss:38` (`:63-65`; S5), e fundo `--kind-dark` do cabeçalho e da linha em hover na coluna fixa das tabelas com formulário a 40rem ou menos, que `_base.scss:386` (0,2,6) passou a tirar de `_components.scss:1033-1041` (`:68-73`; S6-S8). Restos medidos e aceitos por não terem efeito visível: `appearance` de botões e campos de busca, `font` herdada em checkbox/hidden e `border-style: solid` de largura 0 em células de tabela.

**S2 (bsd-Desenvolvedor, 2026-12-15):**
- SPEC_DEVIATION (`config/application.rb`): `paths["app/views"] << "app/shared"` tira `app/shared` do glob `app/*` do Rails (categoria não autoload), então o design ("nenhum eager_load_paths") não vale: há `config.eager_load_paths << Rails.root.join("app/shared")` explícito. `Rails.autoloaders.main.ignore(Rails.root.join("app/shared/partials"))` como previsto. `zeitwerk:check` avisa só que `test/components/previews` e `test/mailers/previews` não são eager (esperado).
- Locale: o partial movido muda a chave de tradução preguiçosa; `shared.legal.*` virou `partials.legal.*` em `config/locales/pt-BR.yml` (e nos 4 `t("partials.legal...")` de `design_system_markup_test.rb`). Todo partial novo em `app/shared/partials` usa `t(".x")` sob `partials.<nome>.*` (a `_sidebar` da S5 deve usar `partials.sidebar.*` ou chaves absolutas).
- Componentes: base `Components::ApplicationComponent` (`option!(valor, permitidos)` levanta `ArgumentError`, `class_names`); Button e Badge guardam `@attributes` e juntam `class`; `ButtonComponent.new(label = nil, href:, variant:, size:, type:, **attrs)`, conteúdo por bloco substitui o rótulo; Badge com `tone` troca a cor da variante por `text-bg-library|crypt`. Previews: `layout false` em cada uma (o layout da app exige `authenticated?`); `test/components/previews_test.rb` exige uma preview por `*_component.rb` e renderiza todos os exemplos (S3/S4 devem criar a preview de cada componente novo).
- Testes de componente usam `ViewComponent::TestCase` + Capybara (`assert_selector`), classe `Components::XComponentTest`. `bin/rails test <caminho>` não compila Sass: rodar `RAILS_ENV=test bin/rails dartsass:build` antes.

**S3 (bsd-Desenvolvedor):**
- Card: `with_header(title:, as: :h3, description: nil)` (slot lambda; `as` validado h1-h6), `with_body`, `with_footer`; conteúdo livre vira `.card-body` quando não há `with_body`. FormField: atributos extras vão para o `input` (como o `ui_input`); `aria` do chamador é mesclado. NavTabs: `new(items, label:, style: :tabs|:pills)`. Pagination: `new(label:, previous_label:, next_label:, previous_url: nil, next_url: nil)` (nil omite o link; sem `rel`). Nenhum desvio do design; previews criadas (`layout false`).

**S4 (bsd-Desenvolvedor):**
- ToggleChip `new(name:, value:, id:, checked: false, multiple: true)`; ToggleGroup `new(name, options, selected, label: nil, type: :multiple|:single)` (ids `<name>-<i>`); FilterGroup `new(label:, scroll: false)`. `CardsHelper#filter_checkboxes/#filter_radios` renderizam ToggleChip com id `"<key>-<índice>"`; `filter_group` (ainda `fieldset.filter-group.ui-card > div.chips.ui-toggle-group`) e `filter_chip` (agora sem uso) ficam para a S6/S10. S6 troca `filter_group(...)` por `FilterGroupComponent` e cuida do CSS dos chips (`.ui-toggle-group-item*` em `_components.scss:696-739,819-828,1022-1031` não casa mais com o markup).
- SPEC_DEVIATION (teste): `test/controllers/cards_controller_test.rb:124-127` (`options_of`) achava as opções por `label:has(input[name=..])`; com input + `label[for]` irmãos isso devolve `[]`. Só o helper de seleção mudou (agora liga cada input ao `label[for=id]`); as asserções de rótulo, valor, ordem e `selected_values` ficam iguais. Os testes do catálogo em `design_system_markup_test.rb` (`catalog filters are labelled chip groups…`, `the catalog uses the kit…`) trocaram só os seletores de chip, mesmas contagens.
- CSS mínimo: `_controls.scss` (regra de `input[type=checkbox]`, linha ~95) agora exclui `.btn-check`, senão o checkbox ficaria visível; a S6 faz o resto da auditoria (R7) dos chips.

**S5 (bsd-Desenvolvedor) - o que a S6 precisa saber:**
- Layout: `application.html.erb` sem kit (skip link `a.visually-hidden-focusable`, `nav.navbar.sticky-top.bg-body-secondary`, gatilho `Components::ButtonComponent` outline/sm, `render "partials/sidebar"`, flash `div.alert.alert-danger|alert-success`). `main_nav_link`/`catalog_nav_link` sempre põem `class: "nav-link"` (sem opção `class:`; não foi preciso). `icon_list` agora em `ApplicationHelper` (saiu do `UiHelper`; não havia teste dele).
- SPEC_DEVIATION (barra): `base` antigo mandava `flex-wrap: nowrap` + rolagem lateral a 40rem ou menos; mantido (as regras `body > nav` viraram `body > nav.navbar`, `_base.scss`, para vencer `.navbar`/`.sticky-top` e conservar o visual medido no C1), em vez do `flex-wrap: wrap` do R5. Se o Validador quiser wrap a 320/390px, é troca de uma linha em `_base.scss` (`@media (max-width: 40rem)`).
- SPEC_DEVIATION (sem flash flutuante): `.flash`/`.flash--*` saíram do CSS e do markup; `.alert-danger/.alert-success` em `_components.scss` reusam o fundo `--bg-surface` e a cor de estado. A regra de tintas ganhou uma irmã `main .alert { --surface-text-* }` em `_base.scss` e **o seletor antigo `main :is(.ui-card, .landing-search, .flash)` foi mantido** porque `design_tokens_contrast_test.rb:283` o exige até a S6; a S6 troca por `main :is(.card, .landing-search, .alert)` e apaga a irmã.
- SPEC_DEVIATION (anti-flash): `_components.scss` tem `html[data-js] .sidebar:not(.offcanvas-md) { display: none }` abaixo de 48rem: antes de o controller conectar (que acrescenta `offcanvas-md`), a coluna não pisca no fluxo. Sem JS (`html:not([data-js])`) fica no fluxo e o cabeçalho de fechar e o gatilho somem.
- Tema: `.nav` redefine `--bs-nav-link-color` em si mesmo, então `_bootstrap_theme.scss` tem `#sidebar .nav` repetindo as duas variáveis (o teste `:is(body>nav,#sidebar)` ficou intacto). Larguras/fundo do painel: variáveis `--bs-offcanvas-*` em `.sidebar` (`_components.scss`); fundo opaco no `nav` interno; `min-block-size` do `nav` preenche a coluna a partir de 48rem.
- Auditoria R7, parte S5 zerada: `_base.scss:94-96 a:hover` (sem `.alert-link` em uso, nada a fazer), `:281-289` (`body > nav a*` apagadas, regras novas `body > nav.navbar .nav-link*` em `_components.scss:34-58`), `_components.scss:38-49` (virou `.nav-link[aria-current]`), `:108-148` e `:1052-1060` (reescritas para `.sidebar .nav-link*` e `[data-kind] .sidebar .nav-link[aria-current]`). `_kit_compat.scss`: saíram `.sidebar`, `.sidebar-menu a`, `.flash`, `body > nav a` da lista de `box-sizing`, `hr.ui-separator`, `.icon-list` do `vertical-align` e o peso 600 da marca. Restam em `_components.scss` as regras mortas `.ui-separator*` (~linha 809; saem na S10 com o helper).
- Testes: em `design_system_markup_test.rb` os testes de sidebar, gatilho, flash, skip link e nav atual foram reescritos com `(BSD-09/10/12/13/19/20/21/22)` mantendo cada asserção (contagens, ordem dos links, `first_focusable`, atributos do gatilho). BSD-21/22 só provam markup, o controller (`classList.add("offcanvas-md"|"show")`) e o scrim compilado; comportamento no navegador (C2, C3) não foi feito pelo Desenvolvedor. Conferido só: Chrome headless a 360px mostra o `aside` com `offcanvas-md` depois do `connect()`, e capturas a 1280 e 360px de `/` e `/cards?kind=library` sem regressão visível.

**S6 (bsd-Designer, 2026-12-15) - landing e catálogo:**
- Gate: S6 | base 920aff8 | exigido N2 (UI) (+ N2 estrutura, pedido do coordenador) | executado 449 runs, 4248 assertions, 0 failures, 0 errors, 0 skips; `zeitwerk:check` e `rubocop` (254 arquivos, 0 ofensas); EXIT=0.
- Telas: `home/show` (FormField, ToggleGroup, CardComponent com `with_header(as: :h2)`, `submit_tag class: "btn btn-primary"`); catálogo (`_search_form` com FormField, `form-label`/`form-select`, `form-check-input`, 16 `FilterGroupComponent`, `btn-primary` e ButtonComponent `ghost`; `_results` com `PaginationComponent`; `_printings` e `_deck_form` com `form-control`/`form-select` + utilitários `d-inline-block`/`w-auto`, `btn btn-outline-secondary btn-sm` e `btn btn-primary`); `partials/_table` agora `table.table.table-hover` (vale para as 6 listas).
- Métrica v2 nos controles via Sass (`_bootstrap_variables.scss`): `$input-bg` = `--bg-surface-elevated`, `$input-focus-border-color` = `--accent-primary`, `$input-border-radius` 8px, padding de campo/botão 8px (40px de altura; `sm` 32px), `$btn-padding-x` 1rem, `$btn-font-weight` 500, células 8px x 12px. Tema (`_bootstrap_theme.scss`): peso 600 do `.btn-primary` e do chip marcado, `.form-label` na tinta secundária pequena, checkbox de 20px (alvo de 24px), placeholder `--text-muted`, `.table` transparente com a tinta do contexto, largura automática e `th` na tinta muda; hover dos chips como na v2.
- SPEC_DEVIATION (`partials/_table`): `table.table.table-hover` sem o `.table-sm` do design; o `.table-sm` reduz o padding a 4px e a densidade v2 (8px x 12px) vem de `$table-cell-padding-*`. Marcado no partial.
- Landing: o `ToggleGroupComponent` é um `btn-group` (segmentado, pílula nas pontas) em vez das duas pílulas separadas da v2 - é o markup aprovado do design; alinhado ao início (`.landing-search > .btn-group`). Os chips da landing e do catálogo têm a pílula, o fundo elevado e o texto do corpo da v2 (`:is(.filter-group, .landing-search) .btn-check + .btn`). `.landing-shortcut` com `.border-library/crypt`: tinta do verso e cor do título por `--bs-card-bg`/`--shortcut-ink`; o hover precisa de `!important` (o utilitário `.border-*` é `!important`).
- Transitórios até a S7 (TWDA ainda no kit): `main .ui-card` irmão de `main :is(.card, .landing-search, .alert)` (`_base.scss:253`), `.ui-card.filter-box` antes de `.card:is(.filter-group, .filter-box)` nas 4 cópias (`_components.scss:243,264,271,280`), `.filter-bar > :is(.ui-field, div)`, `td > form:has(:is(.ui-button, .btn))`; o teste do tour (DSY-16) conta `.btn-primary, .button--primary` até a S8. A irmã `main .alert` da S5 foi fundida na regra nova.
- Auditoria R7, parte S6 zerada: `_controls.scss:2-15` e `:75-87` excluem `.form-control`/`.form-select`/`.form-check-input`/`.btn-check` por `:where(:not(...))` (sem subir a especificidade: com `:not` puro a regra de foco antiga passava o halo de `main`, visto no C1); `:95-101` exclui também `.form-check-input`; `_components.scss` `[data-kind] main th` fica (vence `.table` por (0,1,2), intencional), `[data-kind] main tbody tr:hover > td` virou `[data-kind] main .table-hover { --bs-table-hover-bg }`, o foco por lado virou `[data-kind] main :is(.form-control, .form-select):focus-visible`, chips marcados por lado em `[data-kind] .btn-check:checked + .btn`; `.filters > legend`/`.filter-group > legend` reescritas (sem `float`, largura automática, sem borda do `.card-header`); `table:has(...) :is(th, td):last-child` (coluna fixa a 40rem) vence `.table` de propósito, sem mudança; regras `.ui-toggle-group-item*` sem markup (mortas, saem na S10). `_kit_compat.scss`: saíram `.chips`, `.landing-shortcuts` (agora `box-sizing: content-box` na regra própria), `.filters`/legendas, `fieldset`/`legend` dos filtros (para `_components.scss`), `vertical-align` do logo e da seta (itens de grid/flex, sem efeito) e o fundo `--kind-dark` da coluna fixa (para `_components.scss`, junto das regras `[data-kind]`).
- C1 (S6): HTML das 26 páginas do tour despejado por um teste descartável (fora de `test/`, banco de teste, transação revertida), CSS compilado servido localmente sem JS, Chrome headless a 1280x2400 e 360x2400, antes (920aff8) e depois. Só mudaram as páginas da fatia (landing, catálogo, carta) e os botões `sm` da barra/sidebar (gatilho e "Fechar menu" passaram de 28 a 32px, a altura `sm` da v2); comparadas lado a lado: landing igual salvo o grupo segmentado; catálogo volta às pílulas da v2 (a S4 deixara chips `sm` quadrados); tabela de impressões com selects `sm`. Não coberto: hover/foco/JS (C2-C4 na S8).

**S7 (bsd-Designer, 2026-12-15) - TWDA, decks, importação, comparação, sugestões e perfil de estilo:**
- Gate: S7 | base 5f944be | exigido N2 (UI) (+ N2 estrutura) | executado 451 runs, 4290 assertions, 0 failures, 0 errors, 0 skips; `zeitwerk:check` e `rubocop` (254 arquivos, 0 ofensas); EXIT=0.
- Telas: `twda_decks/index` (caixas `div.card.filter-bar.filter-box`, FormField, `form-label`/`form-select`, `btn-primary`, ButtonComponent `ghost`, PaginationComponent), `twda_decks/show` (ButtonComponent `outline`), `twda_deck_copies/new` (`button_to class: "btn btn-primary"`, `data-turbo=false` no botão como antes), `decks/index` e `decks/show` (`.page-actions` -> `d-flex flex-wrap align-items-center gap-2 my-3`, ButtonComponent `outline`/`sm`, `button_to ... class: "btn btn-danger btn-sm"` com `turbo_confirm` no form), `decks/_form` (empilhado: `mb-3 > form-label + form-control w-auto`, `form-check` para Público, `btn-primary`), `decks/_section` (`table.table.table-hover`, quantidade `form-control form-control-sm`, `btn-outline-secondary btn-sm`, `btn-danger btn-sm`), `deck_imports/new` (`form-label`, `textarea.form-control.w-auto.mw-100`, `btn-primary`), `deck_imports/preview` (tabelas `.table` com os ids, `form-select-sm`, atualizar `btn-outline-secondary`, confirmar `btn-primary` com `formaction`), `deck_comparisons/show` (`.table`), `deck_suggestions/show` (`form-select`, `p.form-check.my-3` com `form-check-input`/`form-check-label`, `btn-outline-secondary`, `.table`, PaginationComponent dentro do turbo frame). `decks/{new,edit,_legality,_statistics}`, `twda_decks/not_found` e `style_profiles/*` não tinham kit.
- Tema: `.btn-danger` com a cara destrutiva da v2 (tinta e borda coral sobre `--bg-surface`, sem preenchimento coral); `.pagination` com a tinta secundária, borda de controle e fundo transparente, `margin-block` 16px; `.page-item + .page-item` zera o `li + li` da base. `$form-check-input-width: 1.4286em` (20px no corpo de 14px; em porque o Bootstrap soma `.5em`).
- O ghost (`btn-link`) fica sublinhado (padrão do Bootstrap, link sobre o gradiente); a v2 não sublinhava. A paginação é o grupo unido do Bootstrap (a v2 tinha dois botões separados).
- Transitórios removidos: `main .ui-card`, `.ui-card.filter-box` (4 cópias + `@media (width >= 48rem)` e `flex-direction`), `.filter-bar > :is(.ui-field, div)`. Restam para a S8: `td > form:has(:is(.ui-button, .btn))` e `td > form:has(.ui-button) input[type=number]`, `.page-actions`, `.btn-primary, .button--primary` no teste do tour.
- Auditoria R7, parte S7: `_controls.scss` `form.button_to:has(...) button` agora `button:where(:not(.btn))` (só alcança as linhas da coleção, S8 apaga); `td input[type=number]` fica de propósito (dá os 5rem da v2 ao `.form-control` nas linhas; `.form-control` é (0,1,0)); `td > form:has(.ui-button)` e `form > br + ...` e `::file-selector-button` ficam para a S8 (coleção, contas e importação de coleção). `_kit_compat.scss`: `h4`-`h6` sem classe saíram do arquivo para `_base.scss:69` (tipografia de elemento da v2, mesma regra).
- C1 (S7): mesmo método da S6, com dois estados a mais (catálogo e TWDA na página 2, anterior e próxima). Comparadas lado a lado com a S6: TWDA igual salvo o "Limpar critérios" sublinhado; `decks#show` com a mesma tabela (largura e fios iguais, medidos no Chrome) e os botões `sm` de 32px; formulário de deck e importação com o rótulo acima do campo (antes na mesma linha); sugestões iguais. Restos de 700px nas telas de conta são o cursor de texto piscando no campo com `autofocus`.

**S8 (bsd-Designer, 2026-12-15) - coleção, contas e auditoria de acessibilidade:**
- Gate: S8 | base 4985c20 | exigido N2 (UI) + N3 (fim de fase) | executado N2: 453 runs, 4513 assertions, 0 failures, 0 errors, 0 skips; `zeitwerk:check` e `rubocop` (254 arquivos, 0 ofensas); EXIT=0. N3 (`bin/ci`, mesma árvore, antes do commit, só `tasks.md` mudou depois): Setup, Style, Gem audit, Importmap audit, Brakeman, Assets: Sass, 1059 runs, 7518 assertions, 0 failures, 0 errors, 0 skips, Seeds; "Continuous Integration passed in 1m4.98s"; EXIT=0.
- Telas: `collections/show` (ações em `d-flex`, ButtonComponent `outline/sm`, `button_to class: "btn btn-danger btn-sm"` com `turbo_confirm`, PaginationComponent), `collection_imports/show` (ButtonComponent, `btn-primary` confirmar e `btn-danger` cancelar, `NavTabsComponent` no filtro de status, PaginationComponent), `collection_imports/new` (`form-label`, `input[type=file].form-control.w-auto.mw-100`, `btn-primary`, ButtonComponent `ghost`), `collection_items/edit` (campos empilhados `mb-3 > form-label + form-control/form-select w-auto`), `sessions/new`, `passwords/{new,edit}`, `registrations/new`, `confirmations/new` (o padrão `label<br>campo<br>` virou `div.mb-3 > label.form-label + input.form-control`, `btn-primary`; `username` com `w-auto`, como a largura padrão de antes). `collection_imports/_rows` e `accounts/show` não tinham kit.
- Tema: `.nav-tabs` na tinta secundária, aba atual em `--selected-bg` com a borda `--selected-border` e peso 600 (além do sublinhado de `.nav-link[aria-current=page]`), sem preenchimento carmesim.
- Auditoria R7, parte S8 zerada: `_controls.scss` `input:is([type=email],[type=password])` mantém os 20rem da v2 também no `.form-control` (vence por (0,1,1), de propósito) e ganhou `max-inline-size: 100%`; `td > form:has(:is(.ui-button, .btn))` virou `td > form:has(.btn)` e a regra do `input[type=number]` de 2rem saiu (o `.form-control-sm` já tem 32px); `form > br + ...` saiu (nenhum formulário com `<br>`); `input[type=file]::file-selector-button` saiu (o único campo de arquivo é `.form-control`); `form.button_to:has(...) button` saiu. Achado novo: `:where(button, input[type=submit])` (especificidade 0) dava `min-height: 40px` a todo `.btn` de `<button>`/`<input>` (o `button_to` `.btn-sm` ficava com 40px e os links `.btn-sm` com 32px); agora `:where(:not(.btn))`. `_components.scss`: `.page-actions` saiu (sem uso). `.button--primary` fica: é gerado pelo `UiHelper` (kit) e sai na S10. `_kit_compat.scss` agora só tem o `box-sizing` das caixas do kit (S10): margens de `p/ul/ol/dl`, cor de `code`, `display` de `label` e `vertical-align` de `img` sem classe passaram para `_base.scss:69-94` (tipografia de elemento da v2, mesma regra e especificidade).
- C1 (S8): mesmo método; comparadas com a S7: contas e coleção com o mesmo desenho (rótulos pequenos acima dos campos, como o kit), abas do filtro de importação passam de pílulas em caixa para `.nav-tabs`; em todas as páginas a barra/sidebar ficou 8px mais baixa no cabeçalho "Fechar menu" e no gatilho (o `min-height` acima deixou de valer para `.btn-sm`).

**S9 (bsd-Desenvolvedor-2, 2026-12-15) - e-mails:**
- Gate: S9 | base c8904be | exigido N2 (UI) + N2 (estrutura) + N3 (fim de fase) | executado N2: 472 runs, 4612 assertions, 0 failures, 0 errors, 0 skips; `zeitwerk:check` e `rubocop` (256 arquivos, 0 ofensas); N3 `bin/ci`: 1078 runs, 7617 assertions, 0 failures, 0 errors, 0 skips, "Continuous Integration passed in 1m8.40s"; EXIT=0.
- `mailer.scss`: classes planas `body`, `wrapper` (tabela externa 100%), `container` (tabela 600, `max-width:600px`), `content` (célula com o `yield`, `border-top:4px solid #d60f35` como faixa de marca sem texto), `text`, `link` (carmesim `#d60f35`, sublinhado, peso 600); fundo `#fff`, texto `#0a0708` (literais de `_bootstrap_variables.scss`). Sem `.email-button` nem cabeçalho/rodapé (R10); os dois templates usam link inline, não botão (a frase da parte texto continua inteira). Sem `var(` no compilado (saída `#fff`: o teste de contraste expande o hex curto).
- `EmailHelper.styles(path)` memoiza por caminho (permite testar arquivo ausente sem stub) e levanta `EmailHelper::MissingStyle` para arquivo ausente ou classe desconhecida. Layout `lang="pt-BR"`, `<style>` vazio removido.
- Os `.text.erb` não mudaram; a parte texto termina em `\n\n` (layout texto + `yield`), como antes, e o teste `(BSD-34)` a compara por igualdade.
- C6 (parcial): HTML de cada mailer gerado no banco de teste (fixtures em transação revertida) e capturado no Chrome headless a 360 e 600px: fundo branco, faixa carmesim, link sublinhado carmesim, texto quebra sem rolagem. Não coberto: `letter_opener` em cliente real, modo escuro do sistema/cliente (Gmail/Outlook invertem cores por conta própria; a superfície clara e o fundo explícito em `body`, tabela externa e célula são a mitigação), Outlook (Word) sem `max-width`.

**S13 (bsd-Desenvolvedor-2, 2026-12-15) - páginas públicas de erro:**
- Gate: S13 | base 8e0dafb | exigido N2 (UI) + N2 (estrutura) + N3 (fim de fase) | executado N2: 481 runs, 4181 assertions, 0 failures, 0 errors, 0 skips; `zeitwerk:check` e `rubocop` (258 arquivos, 0 ofensas); N3 `bin/ci`: 1087 runs, 7186 assertions, 0 failures, 0 errors, 0 skips, "Continuous Integration passed in 38.16s"; EXIT=0. (Uma primeira rodada falhou 1 teste `(BSD-16)` que esperava só 2 builds em `dartsass.builds`; o teste passou a esperar também `errors.scss`, sem afrouxar nada.)
- Páginas: `main.container > .card > .card-body` com `img` do `/icon.svg`, "Erro NNN", `h1.card-title`, texto e `a.btn.btn-primary[href=/]` "Voltar ao início"; `lang="pt-BR" data-bs-theme="dark"`; a ilustração SVG do Rails saiu (era só o título em desenho). Traduzidas do inglês com o mesmo sentido; as de 400/404/422/500 ganharam o link para `/` (antes sem links).
- SPEC_DEVIATION (406): a página `406-unsupported-browser.html` não tem o botão para `/`: para o navegador sem suporte `/` responderia 406 de novo, então o link seria um laço; só traz a orientação de atualizar o navegador.
- SPEC_DEVIATION (`errors.scss`): fundo em vinho (radial + diagonal de `$border-color-dark`, `$body-secondary-bg-dark`, `$body-bg-dark`) em vez do gradiente teal/marrom da página, cujos valores só existem em `tokens.css`; copiá-los duplicaria literais. Utilidades limitadas a `mb-3` e `text-body-secondary` (chaves `margin-bottom` e `color`) por `$utilities: map-get-multiple(...)`: o arquivo tem 34 KB (alvo < 80 KB; sem o corte eram 100 KB).
- `config/initializers/dartsass.rb` ganhou `errors.scss`; `bin/rails error_pages:css` (depende de `dartsass:build`) copia o build para `public/bootstrap-errors.css` (versionado). Depois de mudar `errors.scss` ou `_bootstrap_variables.scss`, rodar `bin/rails error_pages:css` e commitar o arquivo, senão o teste `(BSD-38)` falha.
- AD-021 e os testes DSY-05/DSY-30 das páginas saíram (`design_tokens_contrast_test.rb`); o teste do 404 real em `design_system_markup_test.rb` virou `(BSD-44)` em pt-BR. O contraste é `(BSD-42)` a partir dos literais. A asserção negativa de `cards_controller_test.rb:514` (sem o texto em inglês do 404) segue valendo, só que o texto inglês deixou de existir em `public/`.
- Os testes de 400/406/422/500 de `(BSD-44)` provocam cada status de verdade com `with_production_error_pages`: `GET /cards?q=%FF` (400, `ParamEncodingError`), User-Agent do IE11 (406, `allow_browser`), POST de sessão com proteção CSRF ligada (422) e `User.authenticate_by` levantando erro (500). O mecanismo `with_singleton` troca um método por um bloco sem `minitest/mock` (o minitest 6 do lock não o traz). `(BSD-46)` troca `Rails.application.assets.load_path.find` por `nil`.
- RISCO (documentado, sem fallback inline): se `public_file_server` estiver desligado e nenhum servidor frontal servir `public/`, as páginas abrem sem estilo, ainda legíveis (HTML semântico). A publicação deve incluir `public/bootstrap-errors.css`. Segundo risco: `production.rb:19` dá `cache-control: public, max-age=1 ano` a todo arquivo de `public/`, e o nome do CSS não tem hash: depois de alterar o arquivo, navegadores que já visitaram uma página de erro podem manter o CSS antigo por até um ano (as páginas de erro são raras e o HTML não depende de classes novas; mitigação possível: `?v=` no `href`, que o design não prevê).
- C8 (S13): `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:clobber` (sem `app/assets/builds` e sem `public/assets`), `bin/rails server -p 3113` local (só GETs; sem banco de produção): `/nao-existe` 404 (HTML), `/404.html`, `/400.html`, `/422.html`, `/500.html`, `/406-unsupported-browser.html` 200 `text/html` e `/bootstrap-errors.css` 200 `text/css`; Chrome headless a 360 e 1280px em `/404.html`: tema escuro, cartão centrado, botão carmesim com texto branco, sem rolagem horizontal. Servidor encerrado. Não coberto: 422 e 500 gerados por exceção no ambiente de produção (exigiriam banco de produção; o caminho é provado em teste), Thruster/proxy, impressões de 400/406/422/500 no navegador (só a 404), foco por teclado no botão.

**S10 (bsd-Desenvolvedor-2, 2026-12-15) - remoção do kit:**
- Gate: S10 | base 54bf311 | exigido N2 (UI) + N2 (estrutura) + N3 (fim de fase) | executado N2: 471 runs, 4149 assertions, 0 failures, 0 errors, 0 skips; `zeitwerk:check` e `rubocop` (0 ofensas); N3 `bin/ci`: 1077 runs, 7154 assertions, 0 failures, 0 errors, 0 skips, "Continuous Integration passed in 35.85s"; EXIT=0. (-15 testes de `ui_helper_test.rb`, +4 do guarda, +1 `(BSD-14)` do botão.)
- Pré-condição: `grep -rnE 'ui_(button|card|badge|input|toggle_group|tabs|separator)|filter_(group|chip)\b|render "components/|ui-[a-z]|data-slot' app` só achava o próprio kit (partials, `UiHelper`, `CardsHelper#filter_group/#filter_chip`) e as regras CSS `.ui-*`; nenhuma view usava.
- Removido: `app/views/components/` (7 partials; `_sidebar` já saíra na S5), `UiHelper`, `filter_group`/`filter_chip`, o bloco "Component kit" de `_components.scss` (`.ui-*`, 353 linhas), `.button--primary` de `_controls.scss`, `_kit_compat.scss` (e o `@import`), `test/helpers/ui_helper_test.rb` (tabela de equivalência no corpo do commit). `_controls.scss` fica (campos e botões nativos ainda usam). A regra `box-sizing: revert` do compat para `.twda-origin-badge`, `.rd-legal__panel`, `.rd-legal__details > summary` e `button/input[type=submit]:not(.btn)` não era do kit e saiu do arquivo para `_base.scss` (mesma especificidade zero e mesma ordem relativa ao Reboot), para não mudar essas caixas.
- Portado: o `@media (forced-colors: active)` dos chips e das abas (`.ui-toggle-group-item:has(> input:checked)`, `.ui-tabs-trigger[aria-current=page]`) virou `.btn-check:checked + .btn`, `.nav-tabs .nav-link[aria-current=page]` e `.btn-check:focus-visible + .btn` em `_components.scss`; sem isso o chip marcado perderia a borda de `Highlight`.
- SPEC_DEVIATION (BSD-28): `test/test_helpers/legacy_kit_markup.rb` também é isento do guarda, além do próprio guarda: os testes do tour (`design_system_markup_test.rb`) afirmam que nenhuma página serve markup do kit e precisam nomeá-lo (seletor e padrões do corpo); os nomes ficam só nesse arquivo, e o guarda confere que as duas isenções são as únicas. O guarda usa `ui-` seguido de letra, menos `ui-monospace` (pilha de fontes de `tokens.css`).
- `design_tokens_contrast_test.rb`: a ordem dos imports já não tem `kit_compat` e ele afirma que `_kit_compat.scss` não existe (nada afrouxado). `button_component_test.rb` ganhou `(BSD-14)` com `variant: :default` + `size: :huge` levantando `ArgumentError` (R11).
- C1 (S10): `sass` compilou as folhas de `HEAD` (antes da S10) e o CSS novo foi comparado regra a regra: 53 regras saíram e 2 entraram; as 53 são todas `.ui-*`/`.button--primary` (incluindo a regra do compat, que tinha seletores `.ui-*`), e as 2 que entraram são o `box-sizing: revert` movido e o forced-colors portado. Como nenhuma das 26 páginas do tour serve markup do kit (`(BSD-24)`, guarda `(BSD-15)`), o desenho não muda. Não coberto: capturas lado a lado das 26 páginas (só a diferença de regras e os checks abaixo).
- C2 e C3 (S10, 2026-12-15): `bin/rails server -p 3114` em desenvolvimento, só GETs anônimos sobre `vtes_development` (sem login, sem gravação; servidor encerrado), Chrome headless (playwright-core, `executablePath` /usr/bin/google-chrome). C2 a 1280px em `/cards`: `aria-expanded=true` e `aside` visível; clique -> `false`, `html[data-sidebar=collapsed]`, `localStorage.sidebar=collapsed`, `aside` oculto; recarga e visita Turbo a `/twda` mantêm; novo clique -> `true`, `expanded`, `aside` visível. C3 a 360px em `/cards?kind=library`: `aside.offcanvas-start.sidebar.offcanvas-md`; abrir -> `body[data-sidebar-open]`, `.show`, `aria-expanded=true`, `a`, `nav`, `main`, `footer` `inert`, foco em "Biblioteca"; 20 Tabs sem sair do `aside`; Esc, clique fora (350,600) e "Fechar menu" fecham, tiram o `inert` e devolvem o foco ao gatilho; abrir e alargar para 1024px fecha. Sem erro de JS. Não coberto: autenticado, leitor de tela, hover real.

**S11 (bsd-Designer-2, 2026-12-15) - DESIGN.md, design.json e brief do layout:**
- Gate: S11 | base 9227283 | exigido Docs + N2 restrito (`design_docs_test.rb`, mais `legacy_references_test.rb`, que varre o teste novo) | executado `dartsass:build` + 9 runs, 224 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; `validate_spec.py --strict` e `validate_tasks.py --strict` com 0 erros; `rubocop` sem ofensas nos 2 arquivos de teste.
- `impeccable document` em modo refinamento (merge; a pergunta "refresh, overwrite ou merge" e a rodada de linguagem qualitativa foram respondidas pelo próprio brief: refinamento que mantém a linguagem aprovada no UAT P3 da v2). Mantidos o nome-guia, os nomes das cores e as quatro Named Rules; corrigido o que já não era verdade no código: botão primário em `#d60f35` com texto branco (era o acento claro com tinta escura), raios `md` 10px, `xl` 16px e `pill` (chips em pílula), cores novas no frontmatter (`action-crimson*`, `selected-*`, `white-on-action`, `wash-ink*`, `library-green`, `crypt-brown`), barra `sticky-top`, sidebar offcanvas, `.alert-*` no lugar do flash antigo, `.btn-danger` no lugar do seletor de `button_to`, links na cor do texto (o hover carmesim só fora de `main`), tabela de mapeamento token -> Sass -> `--bs-*`, `app/shared` e os nove componentes, e-mail claro e páginas de erro estáticas. `design.json` gerado do DESIGN.md (narrativa copiada, `colorMeta` com `token` por cor, rampas tonais OKLCH recalculadas para a paleta vinho/carmesim, snippets dos componentes Bootstrap). O brief do layout trocou a direção v1 (grafite/mandarina) pela atual.
- Teste `design_docs_test.rb` `(BSD-25)`: os três arquivos citam Bootstrap, Sass e `data-bs-theme="dark"` e não citam os frameworks antigos nem "CSS puro/sem framework/sem Sass"; cada cor do frontmatter e de `colorMeta` é igual ao valor atual do token em `tokens.css`; o brief só usa hex de `tokens.css`; DESIGN.md cita cada componente de `app/shared/components`, cada partial de `app/shared/partials`, `mailer.scss` e `public/bootstrap-errors.css`; a narrativa do sidecar é a do DESIGN.md. Os nomes dos frameworks antigos ficam em `LegacyKitMarkup::FRAMEWORK_NAMES` (`test/test_helpers/legacy_kit_markup.rb`, já isento do guarda `(BSD-28)`), para o teste novo não cair no guarda.

**S12 (bsd-Designer-2, 2026-12-15) - specs antigas, STATE.md, rastreabilidade e gate final:**
- Gate: S12 | base 801b63a | exigido Docs + N2 restrito + N3 | executado Docs: `validate_spec.py --strict` e `validate_tasks.py --strict` 0 erros; N2 restrito (`dartsass:build` + `design_docs_test.rb` + `legacy_references_test.rb`): 12 runs, 378 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; N3 (`zeitwerk:check` + `bin/ci`): Setup, Style, Gem audit, Importmap audit, Brakeman, Assets: Sass, 1085 runs, 7479 assertions, 0 failures, 0 errors, 0 skips, Seeds, "Continuous Integration passed in 33.26s", EXIT=0 (C7). Depois do N3 só mudaram `STATE.md` (`## Handoff`) e este `## Handoff`; o N2 restrito foi repetido sobre a árvore final.
- Nota de vigência (blockquote "Nota de vigência (2026-12-15)" logo abaixo do H1) em `design-system/{spec,design,tasks,coverage-matrix}.md` e `design-system-v2/{spec,design,tasks}.md`, apontando para `.specs/features/bootstrap-design-system/` e a AD-028. Os requisitos e o texto histórico ficam intactos (o teste `(BSD-26)` confere o número de IDs DSY/DSV de cada arquivo).
- `STATE.md`: AD-028 a AD-032 com o texto da tabela "AD propostas" do design, depois da AD-027; AD-033 já estava (S13) e ficou onde estava; cabeçalhos de AD-017 e AD-024 com `(superseded by AD-028)` e o de AD-021 com `(superseded by AD-033)`; bullet novo no topo do `## Handoff`.
- `spec.md`: tabela `## Requirement Traceability` com a fase `Tasks (<fatias>)` e `Implemented` para os 48 BSD (fatias tiradas das linhas **Closes**), a linha `**Coverage:**` da mesma seção e o `**Status:**`.
- SPEC_DEVIATION (BSD-27, Done when): o texto pedia AD-028 a AD-032 e AD-018 a AD-023 sem `superseded`; o estado real tem a AD-033 (S13, decisão Q1 = B do usuário) superando a AD-021. O teste afirma AD-028 a AD-033 presentes, AD-021 `superseded by AD-033` e AD-018-020, 022, 023, 025-027 sem marca. O cabeçalho da AD-021 passou de "superada por" para "superseded by", para uma marca só.
- SPEC_DEVIATION (BSD-26, "trocando as afirmações normativas"): as afirmações antigas não foram reescritas linha a linha; a nota de vigência declara superadas as de CSS puro, sem Sass/gem, `@layer` e o kit anterior, para não apagar requisitos históricos.
- SPEC_DEVIATION (BSD-28, escopo do teste): "documentos ativos" = `DESIGN.md`, `.impeccable/design.json`, `.impeccable/surfaces/*.md`, `PRODUCT.md`, `README.md` (sem nenhuma menção aos frameworks antigos) e `STATE.md` (só dentro de AD com `superseded by`); em `.specs/**` todo arquivo que os cite precisa da nota de vigência; os documentos desta feature são o changelog da migração e ficam fora.

