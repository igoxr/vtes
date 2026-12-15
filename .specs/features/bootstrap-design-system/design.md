# Bootstrap Design System Design

**Spec**: `.specs/features/bootstrap-design-system/spec.md`
**Context**: `.specs/features/bootstrap-design-system/context.md`
**Status**: Draft (aguarda revisão a frio e aprovação)
**Reviewed**: review.md

---

## Architecture Overview

O kit ERB atual (partials `app/views/components/_*`, `UiHelper`, `CardsHelper#filter_group/#filter_chip`, classes `ui-*` e `data-slot`) dá lugar a Bootstrap 5.3 compilado por `dartsass-rails` e servido por Propshaft, mais ViewComponents e partials em `app/shared`. As telas web usam tema escuro (`data-bs-theme="dark"` em `<html>`), com as variáveis Sass do Bootstrap preenchidas pelos mesmos valores de `tokens.css`. Os mailers usam superfície clara (fundo branco, acentos vinho/carmesim) e recebem estilos inline lidos de CSS de e-mail compilado. Páginas públicas de erro usam CSS Bootstrap compilado e servido estaticamente em `public/`, sem depender do pipeline de assets em runtime.

```mermaid
flowchart TD
    G[Gemfile: bootstrap ~> 5.3, dartsass-rails, view_component] --> S
    subgraph Build Sass - dartsass-rails
      S[application.scss] --> V[_bootstrap_variables.scss<br/>literais = tokens.css]
      S --> B[bootstrap da gem]
      S --> T[tokens.css: custom properties do app]
      S --> P[parciais do app: _base, _layout, _components, _icons]
    M[mailer.scss] --> V
    E[errors.scss] --> V
    end
    S --> AB[app/assets/builds/application.css]
    M --> MB[app/assets/builds/mailer.css<br/>regras planas .email-*]
    E --> EB[public/bootstrap-errors.css<br/>CSS estático de erro]
    AB --> PS[Propshaft] --> L[layouts/application: stylesheet_link_tag application]
    IM[importmap: pin bootstrap] --> L
    L --> VC[Components::* em app/shared/components]
    L --> PA[partials/* em app/shared/partials]
    L --> SC[sidebar_controller.js: único dono do comportamento]
    MB --> EH[EmailHelper#email_style] --> ML[layouts/mailer + *_mailer/*.html.erb: style= inline]
    EB --> EP[public/*.html: link rel stylesheet]
```

Ordem das operações que importa:

1. Instalar as três gems antes de qualquer outro arquivo (S1); confirmar no código instalado os nomes que dependem de versão (ver "Pontos a confirmar no S1").
2. O build Sass precisa existir antes de qualquer teste que renderize o layout ou um mailer: `bin/rails test` dispara `test:prepare`, que o `dartsass-rails` estende com `dartsass:build`; o S1 prova isso e, se não for verdade na versão instalada, acrescenta o `enhance` em `lib/tasks/dartsass.rake`.
3. Cada substituto entra e é usado nas telas antes de o item antigo sair; a remoção do kit é fase própria, depois de todas as telas (BSD-15).

---

## Code Reuse Analysis

### Existing Components to Leverage

| Componente | Local | Uso |
| ---------- | ----- | --- |
| Tokens de cor, espaço, raio, tipo | `app/assets/stylesheets/tokens.css` | Continua a fonte das custom properties do app e dos testes de contraste/paridade; os literais Sass espelham seus valores. |
| Teste de contraste e paridade | `test/integration/design_tokens_contrast_test.rb` | Mantido; troca só os caminhos de `base.css`/`components.css` para as parciais Sass e o teste de `@layer` (linha 355) pela ordem de imports. |
| Tour de 26 páginas e asserções de acessibilidade | `test/integration/design_system_markup_test.rb` | Mantido; asserções `ui-*`/`data-slot`/`.button--primary` passam a Bootstrap/ViewComponent na fatia que migra cada tela. |
| Links de navegação com `aria-current` | `app/helpers/application_helper.rb` (`main_nav_link`, `catalog_nav_link`) | Reaproveitados; ganham `class:` opcional para `nav-link`. |
| Comportamento da sidebar | `app/javascript/controllers/sidebar_controller.js` | Mantido como único dono de foco, inert, Esc, clique externo, persistência e viewport; passa a alternar também a classe `show` do Bootstrap. |
| Ícone do menu | `UiHelper#icon_list` | Movido sem mudança para `ApplicationHelper` (não é componente do kit). |
| Partials reutilizados | `app/views/shared/_legal.html.erb`, `_table.html.erb` | Movidos para `app/shared/partials/`; callers atualizados (7 chamadas). |
| Montagem de filtros do catálogo | `CardsHelper#filter_checkboxes`, `#filter_radios` | Mantidos; passam a renderizar `Components::ToggleChipComponent` em vez de `filter_chip`. |
| Testes de mailer | `test/mailers/*_test.rb` | Mantidos; ganham asserções de inline e ausência de `var(`/JS. |

### Integration Points

| Sistema | Integração |
| ------- | ---------- |
| Propshaft | Serve `app/assets/builds/application.css` (logical path `application.css`); resolve `url("ankha2.otf")`, `url("vtes-clans.otf")` e `url("watermark.svg")` do CSS compilado pelos logical paths de `app/assets/fonts` e `app/assets/images`. |
| Importmap | `pin` do JS do Bootstrap a partir dos assets da gem; `import "bootstrap"` em `app/javascript/application.js`. |
| Zeitwerk | `app/shared` é raiz automática (glob `app/*`); `app/shared/components/x_component.rb` define `Components::XComponent`. |
| ActionView/ActionMailer | `app/shared` entra em `paths["app/views"]` depois de `app/views`; partials em `app/shared/partials`. |
| CI | `config/ci.rb` ganha o passo `Assets: Sass` (`bin/rails dartsass:build`) antes dos testes, para uma falha de compilação aparecer com nome próprio. |
| Docker | `assets:precompile` (já no `Dockerfile:55`) é estendido pelo `dartsass:build`; `app/assets/builds` vai para a imagem final pelo `COPY --from=build`. |

---

## Integração Bootstrap 5.3 + dartsass-rails (BSD-16)

### Gems e instalação

- `Gemfile`, grupo default: `gem "bootstrap", "~> 5.3"`, `gem "dartsass-rails"`, `gem "view_component"`; dependências transitivas esperadas: `popper_js` (bootstrap) e `sass-embedded` (dartsass-rails, binário por plataforma). Nenhuma outra gem.
- Instalação aprovada somente na worktree: `bundle config set --local path vendor/bundle` (grava em `.bundle/config`, já ignorado) e instalar apenas as três gems da feature e dependências; compilar a extensão nativa `pg`. Nada global.
- **Não** rodar `bin/rails dartsass:install`: o instalador reescreve `bin/dev` para foreman (gem não autorizada, instalada globalmente). Os arquivos que ele criaria são escritos à mão.

### Arquivos de build

| Arquivo | Conteúdo |
| ------- | -------- |
| `config/initializers/dartsass.rb` | `builds = { "application.scss" => "application.css", "mailer.scss" => "mailer.css" }`; `build_options` acrescenta `--quiet-deps` e `--silence-deprecation=import` (o Bootstrap 5.3 usa `@import`). |
| `app/assets/stylesheets/application.scss` | Imports separados, porque `$theme-colors` só pode receber `library`/`crypt` depois de `bootstrap/scss/variables` e antes de `maps` (um `@import "bootstrap"` único não deixa): `bootstrap/scss/functions` → `bootstrap_variables` → `bootstrap/scss/variables` → `bootstrap/scss/variables-dark` → `bootstrap_theme_colors` (`map-merge` de `library`/`crypt`) → `bootstrap/scss/maps` → `mixins` → `utilities` → componentes do Bootstrap (lista de `bootstrap/scss/bootstrap.scss`, copiada da versão instalada) → `utilities/api` → `bootstrap_theme` → `tokens` → `base` → `controls` → `components` → `icons` (ordem = cascata, ver abaixo). |
| `app/assets/stylesheets/_bootstrap_theme_colors.scss` | `$theme-colors: map-merge($theme-colors, ("library": $library-mid, "crypt": $crypt-mid));` |
| `app/assets/stylesheets/_bootstrap_variables.scss` | Literais Sass (`$primary: #d60f35;` etc.) iguais aos valores de `tokens.css` (tabela de mapeamento). Literais porque as funções de cor do Bootstrap (`color-contrast`, `shade-color`, `tint-color`) não aceitam `var()`. |
| `app/assets/stylesheets/_bootstrap_theme.scss` | Ajustes por custom property do Bootstrap que não têm variável Sass direta (hover do primário, outline com texto primário, `.btn-check:checked`, `aria-current` em `.nav-link`). |
| `app/assets/stylesheets/tokens.css` | Continua CSS puro (importado pelo Sass como CSS); fonte única das custom properties do app e dos testes. |
| `app/assets/stylesheets/_base.scss`, `_controls.scss`, `_components.scss`, `_icons.scss` | Os arquivos `.css` atuais renomeados, sem os invólucros `@layer`; esvaziados aos poucos pelas fatias de migração e reduzidos ao específico do app na remoção do kit. |
| `app/assets/stylesheets/mailer.scss` | Ver "CSS de e-mail". |
| `app/assets/stylesheets/application.css` | Removido (o manifesto `@layer` colide com o build `application.css` no Propshaft). |
| `app/assets/builds/.keep` + `.gitignore` | `/app/assets/builds/*` e `!/app/assets/builds/.keep`. |
| `app/views/layouts/application.html.erb` | `<html lang="pt-BR" data-bs-theme="dark">`; `stylesheet_link_tag "application", "data-turbo-track": "reload"` (o `:app` atual também ligaria `mailer.css` e as parciais). |
| `config/importmap.rb` + `app/javascript/application.js` | `pin "bootstrap", to: <arquivo da gem>` (+ `pin "@popperjs/core", to: "popper.js"` se a gem não trouxer o bundle); `import "bootstrap"`. |
| `bin/dev` | Script Ruby sem foreman: roda `bin/rails dartsass:build`, inicia `bin/rails dartsass:watch` como processo filho e faz `system("bin/rails", "server", *ARGV)`, encerrando o filho na saída. Sem `Procfile.dev`. |
| `config/ci.rb` | Passo `Assets: Sass` = `bin/rails dartsass:build`, antes de `Tests: Rails`. |
| `Dockerfile` | Sem mudança esperada; o S1 confirma que `assets:precompile` compila os dois builds com `SECRET_KEY_BASE_DUMMY=1`. |

### Pontos a confirmar no S1 (dependem da versão instalada; ler da gem, não supor)

| Ponto | Como confirmar | Ação |
| ----- | -------------- | ---- |
| Nome do JS do Bootstrap | `bundle exec ruby -e 'puts Dir[File.join(Gem.loaded_specs["bootstrap"].full_gem_path, "assets/javascripts/**/*.js")]'` | Se houver `bootstrap.bundle.min.js`, um só `pin`; senão `bootstrap.min.js` + `popper.js` (gem `popper_js`) e registrar o desvio de "bundle" no tasks.md. |
| Load path Sass | `bin/rails dartsass:build` com `@import "bootstrap"` | Se a gem não expuser `assets/stylesheets` ao dartsass, acrescentar `--load-path=<gem>/assets/stylesheets` em `build_options`. |
| Railtie da gem exige Sprockets/SassC | boot de `bin/rails runner 'p Bootstrap'` | Se exigir, `require: false` no Gemfile e load path pelo caminho da gem. |
| Chave de previews do ViewComponent | `ViewComponent::VERSION` e `Rails.application.config.view_component` | VC 4: `previews.paths`; VC 3: `preview_paths`. O padrão `test/components/previews` basta; só configurar se o padrão divergir. |
| `test:prepare` roda `dartsass:build` | `bin/rails -P` ou `bin/rails test` num checkout sem `app/assets/builds/*.css` | Se não rodar, `lib/tasks/dartsass.rake` com `Rake::Task["test:prepare"].enhance(["dartsass:build"])`. |
| `url()` do CSS compilado | `bin/rails assets:precompile` em `tmp` e conferência dos digests de fontes e marca-d'água | Se o Propshaft não resolver, ajustar o caminho no `url()`. |

### Cascata CSS (AD-029)

Bootstrap entra sem `@layer` e primeiro; depois `tokens.css` e as parciais do app, também sem `@layer`. Razão: com o kit em camadas e o Bootstrap fora delas, o Bootstrap (não estratificado) venceria todo o kit em qualquer especificidade e as telas ainda não migradas quebrariam; com o Bootstrap dentro de uma camada anterior, as regras de elemento do `base` (ex.: `button {}`) venceriam `.btn` nas telas já migradas. Sem camadas, vale a regra padrão de personalização do Bootstrap: as regras de elemento antigas (0,0,1) vencem o Reboot (0,0,1) pela ordem e perdem para as classes Bootstrap (0,1,0) nas telas migradas; as classes `.ui-*` continuam vencendo o Reboot até saírem. As regras antigas com atributo ou compostas são a exceção e vão para a lista de auditoria abaixo.

Custo: (a) entre os arquivos antigos, a precedência passa de "camada" para "especificidade e ordem"; (b) regras antigas com atributo ou compostas (≥ 0,1,1) vencem classes simples do Bootstrap nas telas migradas: `controls.css:23-36` (`input:is([type=email],[type=password],…)` contra `.form-control`), `controls.css:96-101` (`td input[type=number]`), `controls.css:150` (`input[type=checkbox]` contra `.btn-check`), `form.button_to:has(...) button` contra `.btn-*`, e as regras de `base.css`/`components.css` com seletor de atributo ou de contexto (`main a`, `nav a`, `table …`). A auditoria do S1 lista **toda** regra antiga com especificidade ≥ (0,1,0) ou com seletor de atributo que toque propriedades também definidas por `.btn`, `.btn-check`, `.form-control`, `.form-select`, `.form-check-input`, `.nav-link`, `.page-link`, `.card`, `.alert`, `.table` e grava a lista em `## Handoff` com a fatia (S5-S8) que remove ou reescreve cada uma; cada fatia de tela só fecha quando a sua parte da lista está zerada. Check C1 confere as 26 páginas antes/depois.

Foco (R4, AD-027): sem `@layer`, `.btn:focus-visible`, `.form-control:focus`, `.form-select:focus`, `.nav-link:focus-visible`, `.page-link:focus` e `.btn-check:focus-visible + .btn` (0,2,0, com `outline: 0`) venceriam o `:focus-visible` global (0,1,0). `_bootstrap_theme.scss` declara, depois do Bootstrap: `:is(.btn, .form-control, .form-select, .form-check-input, .nav-link, .page-link, .btn-close):focus-visible, .btn-check:focus-visible + .btn { outline: 2px solid var(--border-focus); outline-offset: 2px; box-shadow: none; }` e, dentro de `main`, mantém o halo `box-shadow: 0 0 0 6px var(--bg-canvas)` dos `components` atuais; `$focus-ring-width: 0` desliga o anel translúcido. Teste `(BSD-23)` lê `app/assets/builds/application.css` e afirma, para cada um desses seletores, `outline:2px solid var(--border-focus)` e o halo em `main`.

### Mapeamento de tokens -> Sass -> `--bs-*` (BSD-17)

| `tokens.css` | Valor | Variável Sass (literal) | Saída no tema escuro |
| ------------ | ----- | ----------------------- | -------------------- |
| `--bg-canvas` | `#0a0708` | `$body-bg-dark` | `--bs-body-bg` |
| `--bg-surface` | `#150a0d` | `$body-secondary-bg-dark` | `--bs-secondary-bg` (cards, barra, sidebar, rodapé) |
| `--bg-surface-elevated` | `#1e1012` | `$body-tertiary-bg-dark` | `--bs-tertiary-bg` |
| `--bg-surface-hover` | `#2a1418` | `$table-hover-bg` / tema | `--bs-table-hover-bg`, hover de `.nav-link` |
| `--border-subtle` | `#38080f` | `$border-color-dark` | `--bs-border-color` |
| `--border-strong` | `#5b0714` | tema | `--bs-card-border-color` nos cards de destaque |
| `--border-control` | `#8a6a71` | `$input-border-color`; **não** vai para `$secondary` (token não textual, 3:1, AD-018) | só borda: `.form-control`/`.form-select`/`.btn-outline-secondary` (`--bs-btn-border-color`) |
| `--text-secondary` (outline/chip) | `#cdbca5` | `$secondary: #cdbca5` não é usado; em `_bootstrap_theme.scss`, `.btn-outline-secondary { --bs-btn-color: var(--text-secondary); --bs-btn-border-color: var(--border-control); --bs-btn-hover-color: var(--text-primary); --bs-btn-hover-bg: var(--bg-surface-hover); }` e `$secondary` = `--bg-surface-hover` `#2a1418` (fundo de `.btn-secondary`/`.text-bg-secondary`, texto calculado claro) | texto do outline, do gatilho e dos chips ≥ 9,35:1 sobre as superfícies (pares já medidos de `--text-secondary`) |
| `--accent-primary`/`--border-focus` | `#ff5e6f` | `$link-color-dark`, `$focus-ring-color`, `$primary-text-emphasis-dark` | `--bs-link-color` só dentro de caixas (`.card`, `.alert`, `.landing-search`, tabelas) e para hover/foco; fora delas (R3), `_bootstrap_theme.scss` redefine: `main { --bs-link-color: var(--text-on-wash); --bs-link-hover-color: var(--text-on-wash); }` (sublinhado obrigatório), `main .btn-link { --bs-btn-color: var(--text-on-wash); --bs-btn-hover-color: var(--text-on-wash); }`, `body > nav, #sidebar { --bs-nav-link-color: var(--text-secondary); --bs-nav-link-hover-color: var(--text-primary); --bs-navbar-color: var(--text-secondary); }`; o carmesim nunca é cor de texto sobre o gradiente (AD-025) |
| `--accent-primary-hover` | `#ff7a88` | `$link-hover-color-dark` | `--bs-link-hover-color` |
| `--action-primary` | `#d60f35` | `$primary` | `.btn-primary` (texto `#fff`, 5,3:1) |
| `--action-primary-hover` | `#c40025` | tema | `--bs-btn-hover-bg`/`--bs-btn-active-bg` de `.btn-primary` |
| `--text-primary` | `#f3e8d4` | `$body-color-dark`, `$headings-color-dark` | `--bs-body-color`, `--bs-emphasis-color` |
| `--text-secondary` | `#cdbca5` | `$body-secondary-color-dark` | `--bs-secondary-color` |
| `--text-muted` | `#9a8a79` | `$body-tertiary-color-dark` | `--bs-tertiary-color` (só dentro de caixas, AD-025) |
| `--text-on-action` | `#ffffff` | `$color-contrast-light` | texto calculado sobre `$primary` |
| `--text-on-accent` | `#0a0708` | `$color-contrast-dark` | texto calculado sobre cores claras |
| `--danger` / `--success` / `--warning` | `#ff9a7a` / `#4ade80` / `#fbbf24` | `$danger` / `$success` / `$warning` (+ `*-text-emphasis-dark`) | `.btn-danger`, `.alert-*`, `.text-*` |
| `--selected-bg` / `--selected-border` | `#3a0b12` / `#8d051a` | tema | `.btn-check:checked + .btn` (`--bs-btn-active-bg`, `--bs-btn-active-border-color`, texto `--accent-primary`) |
| `--library-mid` / `--crypt-mid` | `#4f9f7c` / `#89612e` | `$library-mid`/`$crypt-mid` em `_bootstrap_variables.scss`; `map-merge` em `$theme-colors` em `_bootstrap_theme_colors.scss` (após `variables`, antes de `maps`) | `--bs-library`, `--bs-crypt`, `.border-library`, `.text-bg-library` etc. |
| `--library-*`, `--crypt-*`, `--kind-*`, `--page-*`, `--panel-*`, `--text-on-wash*`, `--watermark-alpha`, `--gradient-brand` | - | nenhum | ficam como custom properties do app (sem equivalente Bootstrap), usadas pelas parciais |
| `--radius-sm/md/lg/xl/pill` | 8/10/12/16px/9999px | `$border-radius-sm`, `$border-radius`, `$border-radius-lg`, `$border-radius-xl`, `$border-radius-pill` | `--bs-border-radius*` |
| `--font-sans` / `--font-mono` | pilha do sistema | `$font-family-sans-serif` / `$font-family-monospace` | `--bs-font-sans-serif` / `--bs-font-monospace` |
| `--text-base` / `--text-sm` | `0.875rem` / `0.75rem` | `$font-size-base` / `$font-size-sm` | `--bs-body-font-size` |
| `--space-1/2/4/6` | 4/8/16/24px | `$spacer: 1rem` (escala padrão 1-4) | utilitários `.p-*`, `.gap-*`; `--space-3`/`--space-8` seguem custom properties |
| `--duration-fast` | `150ms` | `$transition-base` usa `.15s` | transições do Bootstrap |

Regras: `$enable-dark-mode: true`, `$color-mode-type: data`, `$enable-reduced-motion: true`, `$min-contrast-ratio: 4.5`. Teste de paridade (S1): cada literal de `_bootstrap_variables.scss` com par em `tokens.css` é igual ao valor do token; teste do compilado: `app/assets/builds/application.css` contém, sob `[data-bs-theme=dark]`, `--bs-body-bg:#0a0708`, `--bs-body-color:#f3e8d4`, `--bs-link-color:#ff5e6f` e um bloco `prefers-reduced-motion`.

---

## `app/shared` (BSD-01, BSD-02; AD-032)

```text
app/shared/
  components/
    application_component.rb        # Components::ApplicationComponent < ViewComponent::Base (option/2 que valida variantes)
    button_component.rb + .html.erb
    badge_component.rb + .html.erb
    card_component.rb + .html.erb   # slots
    form_field_component.rb + .html.erb
    nav_tabs_component.rb + .html.erb
    pagination_component.rb + .html.erb
    toggle_chip_component.rb + .html.erb
    toggle_group_component.rb + .html.erb
    filter_group_component.rb + .html.erb
  partials/
    _sidebar.html.erb
    _legal.html.erb                 # de app/views/shared
    _table.html.erb                 # de app/views/shared
test/components/
  *_component_test.rb               # Components::XComponentTest < ViewComponent::TestCase
  previews/components/*_component_preview.rb
```

- **Zeitwerk:** nenhum `autoload_paths`/`eager_load_paths` novo. `app/shared` já é raiz pelo glob `app/*` do Rails, então `app/shared/components/` é o namespace `Components`. Não há constante `Components` hoje (`app/views/components` não é autoload). Uma linha em `config/application.rb`: `Rails.autoloaders.main.ignore(root.join("app/shared/partials"))`, para o diretório só de ERB nunca virar namespace. Prova: `bin/rails zeitwerk:check` no gate.
- **View path:** `paths["app/views"] << "app/shared"` em `config/application.rb` (anexado depois de `app/views`, vale para controllers e mailers; um template de `app/views` sempre vence). Render por `render "partials/sidebar"`, `"partials/legal"`, `"partials/table"`.
- **Sidecar:** o ViewComponent acha `x_component.html.erb` ao lado do `.rb` pelo local do arquivo, sem configuração.
- **Previews:** padrão do ViewComponent em `test/components/previews` (fora de `app`, fora do eager load de produção); uma preview por componente. Só configurar a chave se o padrão da versão instalada divergir (ver S1).
- **Por que `Components::` e não constantes de topo:** tornar `app/shared/components` raiz própria criaria raiz aninhada dentro de `app/shared`; o namespace sai de graça e evita colisão com nomes de modelos.

---

## Components

Todos herdam de `Components::ApplicationComponent`. Variante ou tamanho desconhecido levanta `ArgumentError` (preserva o contrato de `ui_helper_test.rb:48`). Atributos extras (`**attributes`) passam para o elemento raiz, com `class` concatenada.

### ButtonComponent (BSD-03)

- **Interface**: `Components::ButtonComponent.new(label = nil, href: nil, variant: :primary, size: :default, type: "button", **attributes)`; conteúdo por bloco opcional.
- **Saída**: `<a class="btn btn-…">` com `href`, senão `<button type=… class="btn btn-…">`; `disabled` preservado.
- **Variantes** (R11): o conjunto novo é `primary secondary outline ghost destructive` (o `default` do kit vira `primary`); `primary` -> `btn-primary` (a ação principal da página; substitui `.button--primary`, DSY-16), `secondary` -> `btn-secondary`, `outline` -> `btn-outline-secondary`, `ghost` -> `btn-link`, `destructive` -> `btn-danger`. **Tamanhos**: `sm` -> `btn-sm`, `default` -> nada, `lg` -> `btn-lg`. Equivalente de `ui_helper_test.rb:48-49` na tabela do S10: `variant: :default` e `size: :huge` levantam `ArgumentError` (o mesmo contrato: nome fora do conjunto é erro, não padrão silencioso).
- **Controles Rails nativos** (`submit_tag`, `f.submit`, `button_to`): recebem as classes literais (`class: "btn btn-outline-secondary btn-sm"`), sem helper; o markup nativo que os testes congelam continua nativo.

### BadgeComponent (BSD-05)

- **Interface**: `new(text, variant: :default, tone: nil, **attributes)`.
- **Saída**: `<span class="badge …">`; `default` -> `text-bg-primary`, `secondary` -> `text-bg-secondary`, `outline` -> `border border-secondary text-body`; `tone: :library|:crypt` -> `text-bg-library|text-bg-crypt`.

### CardComponent (BSD-04)

- **Interface**: `new(tone: nil, **attributes)`; slots `renders_one :header` (com `title(text, as: :h3)` e `description(text)`), `renders_one :body`, `renders_one :footer`; conteúdo livre sem slot vai para `.card-body`.
- **Saída**: `div.card` (+ `border-library|border-crypt` pelo tom), `div.card-header` > `h* .card-title` + `p.card-subtitle.text-body-secondary`, `div.card-body`, `div.card-footer`. A landing mantém `.landing-shortcut` e o arco de gradiente em `_components.scss`.

### FormFieldComponent (BSD-06)

- **Interface**: `new(name, value = nil, label:, type: :text, id: nil, description: nil, error: nil, **attributes)`.
- **Saída**: `div` > `label.form-label[for=id]` + `input.form-control#id` (+ `is-invalid` e `aria-invalid="true"` com erro) + `div.form-text#id-description` + `div.invalid-feedback#id-error`; `aria-describedby` com os IDs presentes, nenhum sem descrição/erro. ID padrão `sanitize_to_id(name)`, como hoje.
- `select` e demais campos dos formulários Rails recebem classes literais (`form-select`, `form-control`, `form-check-input`, `form-label`).

### NavTabsComponent (BSD-07, BSD-19)

- **Interface**: `new(items, label:, style: :tabs)`; `items = [[text, href, current], …]`; `style: :tabs|:pills`.
- **Saída**: `nav[aria-label]` > `div.nav.nav-tabs|nav-pills` > `a.nav-link` (+ `active` e `aria-current="page"` no atual). Sem `role=tab` (edge case da spec).

### PaginationComponent (BSD-11)

- **Interface**: `new(label:, previous_url: nil, next_url: nil, previous_label:, next_label:)`.
- **Saída**: `nav[aria-label]` > `ul.pagination.pagination-sm` > `li.page-item` > `a.page-link`; só os links existentes; URLs e rótulos vêm da view como hoje. Usada em cards, collections, collection_imports, twda_decks e deck_suggestions.

### ToggleChipComponent, ToggleGroupComponent, FilterGroupComponent (BSD-08)

- **ToggleChip**: `new(name:, value:, checked:, multiple:, id:)`, conteúdo = rótulo (ícone decorativo + texto). Saída: `input.btn-check[type=checkbox|radio][name][value][id][autocomplete=off]` (+ `checked`) seguido de `label.btn.btn-outline-secondary.btn-sm[for=id]`. Nome `"#{name}[]"` para múltiplo, nome puro para único. O input nativo continua focável e é ele que submete; o foco aparece no rótulo por `.btn-check:focus-visible + .btn`.
- **IDs**: `"#{sanitize_to_id(name)}-#{index}"` dentro do grupo (valores como `ani`/`ANI` colidiriam se derivados do valor).
- **ToggleGroup** (landing): `new(name, options, selected, type: :multiple|:single, label:)` -> `div.btn-group[role=group][aria-label]` com um ToggleChip por opção.
- **FilterGroup** (catálogo): `new(label:, scroll: false)` com conteúdo -> `fieldset.card.filter-group` > `legend.card-header` + `div.card-body.d-flex.flex-wrap.gap-2` (+ `chips--scroll`). `CardsHelper#filter_checkboxes/#filter_radios` passam a renderizar ToggleChip; `filter_group`/`filter_chip` ficam sem uso até a remoção.

### Separador (BSD-09)

Sem componente: `<hr class="border-secondary opacity-100 my-2">` (horizontal, `role` implícito de separator); vertical: `<div class="vr" role="separator" aria-orientation="vertical">`. Único uso atual é a sidebar.

### Sidebar e layout (BSD-10, BSD-12, BSD-13, BSD-19..22; AD-030)

- **Partial** `app/shared/partials/_sidebar.html.erb`: `aside#sidebar.offcanvas-start.sidebar[tabindex=-1][data-sidebar-target=panel]` (o `offcanvas-md` é posto pelo controller, ver R6 abaixo) > `div.offcanvas-header` (botão "Fechar menu" via ButtonComponent `ghost`/`sm`, `data-action="sidebar#close"`) > `div.offcanvas-body` > `nav[aria-label=Seções].bg-body-secondary` com os grupos atuais: `p#sidebar-cards.sidebar-heading` + `div.nav.flex-column[role=group][aria-labelledby]` de `a.nav-link`; mesmos links condicionais (`authenticated?`); `<hr>` antes de Minha coleção.
- **Breakpoint e sem JS** (R6): `md` do Bootstrap = 768px = os `48rem` do controller. A classe `offcanvas-md` não vai no ERB: o `connect()` do controller a acrescenta ao `aside` (e o `disconnect()` a retira), então sem JS a sidebar estreita fica no fluxo como hoje (`components.css:139-143`). Com JS, abaixo de `md`, o painel é o `.offcanvas-md` e o scrim continua o `box-shadow: 0 0 0 100vmax` de `_components.scss` aplicado a `body[data-sidebar-open] #sidebar` (o backdrop do Bootstrap só existe com o JS Offcanvas, que não é usado). A partir de `md` é conteúdo normal; o fundo opaco vai no `nav` interno, porque `.offcanvas-md` força `background-color: transparent !important` nesse intervalo. Teste `(BSD-22)`: o HTML servido não tem `offcanvas-md` (só o controller põe) e o compilado tem a regra do scrim; Check C3 confere com e sem JS.
- **Comportamento**: só o `sidebar_controller.js`. O JS `Offcanvas` do Bootstrap não é instanciado e nenhum `data-bs-toggle` é usado na sidebar (dois donos de foco/Esc brigariam; o Offcanvas não aplica `inert`, não foca o link atual e não persiste o recolhimento). Mudanças no controller: `connect()`/`disconnect()` põem/tiram `offcanvas-md` no painel; `open()`/`close()` alternam também `this.panelTarget.classList.toggle("show")`; o recolhimento largo continua `html[data-sidebar=collapsed]` + `localStorage`, escondido por regra em `_components.scss` a partir de `md` (o "layout recolhível" do BSD-10). Esc, Tab preso, clique externo, `inert`, foco no link atual e retorno ao gatilho ficam como estão.
- **Barra superior** (R5): `body > nav.navbar.sticky-top.bg-body-secondary` (continua o único `body > nav`, sticky e no grid do `body` como hoje, `base.css:204-208`); sem `.fixed-top` e sem `.navbar-expand`, e `_bootstrap_theme.scss` mantém `body > nav { flex-wrap: wrap; }` para 320/390px; links com `nav-link` via `class:` nos helpers; o gatilho é ButtonComponent `outline`/`sm` com `aria-controls="sidebar"`, `aria-expanded`, `aria-label`, `data-sidebar-target="trigger"` e `icon_list`. Teste `(BSD-10)` afirma que o compilado não tem `position:fixed` para `body>nav` e que o nav não carrega `fixed-top`.
- **Lugar atual** (BSD-19): `.nav-link[aria-current]` ganha sublinhado/traço (o "traço do lugar atual" do DESIGN.md) em `_bootstrap_theme.scss`, além da cor.
- **Flash**: `div.alert.alert-danger` / `div.alert.alert-success` (sem estilo inline), substituindo `.flash--alert`/`.flash--notice`.
- **Tintas e vidro nas caixas** (R8): a restauração das tintas de superfície passa de `main :is(.ui-card, .landing-search, .flash)` (`base.css:253-257`) para `main :is(.card, .landing-search, .alert)`; o vidro/piso dos filtros passa de `.ui-card:is(.filter-group, .filter-box)` para `.card:is(.filter-group, .filter-box) { --bs-card-bg: transparent; background: var(--panel-tint), var(--panel-floor); }` (o `.card` não pinta `--bs-card-bg` por cima do vidro, AD-025). `design_tokens_contrast_test.rb:275-288` troca as duas regex para os seletores novos (S6, que migra landing e filtros), mantendo as mesmas declarações exigidas.
- **Rodapé**: `render "partials/legal"`, `<details>` nativo mantido.
- **Skip link** (BSD-20): continua o primeiro focável, `a.visually-hidden-focusable[href="#conteudo"]`.

---

## CSS de e-mail (BSD-30..36; AD-031)

**Escolha**: estilos inline por helper, lidos de um CSS compilado pelo dartsass.

- `app/assets/stylesheets/mailer.scss` importa só `bootstrap/scss/functions` (primeiro, para `shade-color`/`color-contrast`) e depois `_bootstrap_variables.scss`, nunca parciais de componente (gerariam `var(--bs-*)`). Escreve só regras planas de uma classe: `.email-body{…}`, `.email-container{…}`, `.email-header{…}`, `.email-text{…}`, `.email-link{…}`, `.email-button{…}`, `.email-footer{…}`, com valores literais. Sai em `app/assets/builds/mailer.css`.
- `app/helpers/email_helper.rb`, `EmailHelper#email_style(name)`: lê `Rails.root.join("app/assets/builds/mailer.css")` uma vez (memoizado no processo), extrai `\.email-([a-z-]+)\{([^}]*)\}` para um Hash e devolve a declaração para `style=`. Arquivo ausente ou classe desconhecida levanta erro (falha cedo, nunca e-mail sem estilo). `ApplicationMailer` declara `helper :email`.
- `layouts/mailer.html.erb` (R10): `<table role="presentation" width="100%">` externa e contêiner `<table role="presentation" width="600" style="max-width:600px">` com **uma** célula que faz `yield`; sem cabeçalho nem rodapé com texto (o layout atual só tem `yield` e a parte texto não muda, BSD-34). A faixa de marca, se houver, é só cor de fundo da célula, sem texto. Os templates usam `link_to …, style: email_style(:link)` (link sublinhado) ou `:button` (célula de tabela com fundo); o texto do link é o mesmo da parte texto. Teste `(BSD-34)`: o texto visível do HTML (sem tags) contém as mesmas frases da parte texto e nada além delas e do rótulo do link.
- **Paleta de e-mail**: superfície clara (o modo escuro de vários clientes inverte cores e não há `data-bs-theme` em e-mail): fundo `#ffffff`, texto `#0a0708`, link e botão `$primary` `#d60f35` (5,3:1 sobre branco; texto branco sobre o botão, 5,3:1), cabeçalho vinho `#150a0d` com texto `#f3e8d4`. O Designer pode ajustar dentro de AA; o teste mede.
- **Por que não `<style>` embutido**: clientes que descartam `<head>`/`<style>` (webmail e apps sem suporte) perderiam o estilo, e BSD-31/success criteria pedem inline. **Por que não premailer**: gem nova, fora do limite. **Por que não Ruby puro com constantes**: duplicaria os valores fora do Sass; aqui o Sass continua a única fonte e o teste de paridade cobre os literais.
- Os `*.text.erb` não mudam (BSD-34).

---

## Páginas estáticas `public/*.html` (BSD-37..46; AD-033)

**Escopo**: `public/400.html`, `404.html`, `406-unsupported-browser.html`, `422.html`, `500.html` (e qualquer outra página HTML de erro em `public/` no início da S13).

**Markup**: `<html lang="pt-BR" data-bs-theme="dark">`, `<link rel="stylesheet" href="/bootstrap-errors.css">` como única folha, `main.container` com `.card` (título, mensagem, link para `/` como `a.btn.btn-primary`), `icon.svg` por caminho absoluto de `public/`. Nenhum `<style>`, `style=`, `<script>` ou atributo `on*=`. Hoje as páginas estão em inglês com `lang="en"`; como BSD-43 exige `lang="pt-BR"`, o texto passa para pt-BR com o mesmo sentido (manter inglês sob `lang="pt-BR"` seria erro de acessibilidade, WCAG 3.1.1). Status HTTP, links e a página servida para cada código não mudam (BSD-44).

**CSS estático independente do pipeline (BSD-37, BSD-38; Must never N9)**:

1. `app/assets/stylesheets/errors.scss` importa `bootstrap/scss/functions`, `_bootstrap_variables.scss` (os mesmos literais do app, então a paridade com `tokens.css` também vale aqui), `variables`, `variables-dark`, `maps`, `mixins`, `root`, `reboot`, `type`, `containers`, `buttons`, `card`, `utilities` + `utilities/api`, e regras próprias mínimas (gradiente da página, foco de AD-027). Sem `url()` para arquivos de `app/assets` (fontes do KRCG e marca-d'água ficam de fora); só caminhos absolutos de `public/`.
2. `config/initializers/dartsass.rb` ganha o build `"errors.scss" => "bootstrap-errors.css"` (sai em `app/assets/builds/`).
3. `lib/tasks/error_pages.rake`, tarefa `error_pages:css`: roda o build e copia `app/assets/builds/bootstrap-errors.css` para `public/bootstrap-errors.css`. O arquivo em `public/` é **versionado no git**: existe no checkout e na imagem Docker mesmo que o build Sass, o Propshaft ou `app/assets` falhem em runtime; o servidor estático (`public_file_server`, padrão ativo no Rails 8, ou Thruster/proxy) entrega `/bootstrap-errors.css` sem passar pelo pipeline.
4. Teste de deriva `(BSD-38)`: depois do `test:prepare`, `public/bootstrap-errors.css` é byte a byte igual a `app/assets/builds/bootstrap-errors.css`; falha pede `bin/rails error_pages:css`. Assim o arquivo versionado nunca fica velho sem o CI acusar.

**Por que versionar em vez de gerar no deploy**: gerado só no `assets:precompile`, o CSS dependeria do mesmo pipeline cuja falha a página precisa sobreviver (N9). O custo é um arquivo gerado no git (subconjunto do Bootstrap, alvo < 80 KB), guardado pelo teste de deriva.

**Testes (`test/integration/public_error_pages_test.rb`)**:

- `(BSD-37)`/`(BSD-45)`: cada página tem exatamente um `link[rel=stylesheet][href="/bootstrap-errors.css"]`, nenhum `href`/`src` com `/assets/`, classes Bootstrap (`container`, `card`, `btn`) e `public/bootstrap-errors.css` existe e não contém `url(/assets` nem `var(--bs-` sem definição em `:root`/`[data-bs-theme=dark]`.
- `(BSD-39)`/`(BSD-40)` (Must never N10): nenhuma página contém `<style`, ` style=`, `<script` ou atributo `on[a-z]+=`.
- `(BSD-41)`/`(BSD-43)`: `<html lang="pt-BR" data-bs-theme="dark">`.
- `(BSD-42)`: contraste AA do texto, link e botão das páginas a partir dos literais de `_bootstrap_variables.scss` (mesmo método de `design_tokens_contrast_test.rb`); substitui os testes de `<style>` das páginas (DSY-05/DSY-30, AD-021), que deixam de existir junto com a cópia de tokens.
- `(BSD-44)`: com `with_production_error_pages`, uma rota inexistente devolve 404 com o documento de `public/404.html`, um registro inexistente idem, e 422/500 servem seus arquivos; cada link da página responde (para `/`, 200).
- `(BSD-46)`: com `with_production_error_pages` e o Propshaft sem `bootstrap-errors.css`/`application.css` na resolução (stub de `Rails.application.assets.load_path.find` devolvendo `nil`), a resposta de erro tem o status e o documento esperados e `GET /bootstrap-errors.css` responde 200 com `text/css` pelo servidor de arquivos públicos.

**Risco (documentado, sem fallback inline)**: se `public_file_server` estiver desligado e nenhum servidor frontal servir `public/`, a página abre sem estilo, mas legível (HTML semântico, texto e link). Mitigação: o teste `(BSD-46)` prova o caminho em teste; Check C8 prova em produção local (`RAILS_ENV=production`, `assets:clobber`); a configuração de produção atual não desliga o servidor de arquivos públicos (`config/environments/production.rb:19` só ajusta cabeçalhos).

---

## Component Replacement Map (kit antigo -> substituto)

| Antigo | Onde é usado | Substituto | Fatia |
| ------ | ------------ | ---------- | ----- |
| `ui_button`, `_button`, `.ui-button[data-variant]` | layout, sidebar, 9 views | `Components::ButtonComponent` | S2, S6-S8 |
| `ui_button_attributes` (+ `.button--primary`) | 14 views com `submit_tag`/`f.submit`/`button_to` | classes literais `btn btn-*`; primário = `.btn-primary` | S6-S8 |
| `ui_card` + slots, `_card`, `.ui-card*` | landing | `Components::CardComponent` | S3, S6 |
| `ui_badge`, `_badge`, `.ui-badge` | só testes | `Components::BadgeComponent` | S2 |
| `ui_input`, `_input`, `.ui-field*`, `.ui-label`, `.ui-input` | home, catálogo, TWDA | `Components::FormFieldComponent`; demais campos com `form-*` literais | S3, S6-S8 |
| `ui_tabs`, `_tabs`, `.ui-tabs*` | collection_imports/show | `Components::NavTabsComponent` | S3, S8 |
| `ui_toggle_group`, `_toggle_group`, `.ui-toggle-group*` | landing | `Components::ToggleGroupComponent` + ToggleChip | S4, S6 |
| `CardsHelper#filter_group`, `#filter_chip`, `.filter-group.ui-card`, `.chips.ui-toggle-group` | catálogo (16 grupos) | `Components::FilterGroupComponent` + ToggleChip | S4, S6 |
| `ui_separator`, `_separator`, `.ui-separator` | sidebar | `<hr>` / `.vr` | S5 |
| `_sidebar`, `.sidebar*`, `data-slot=sidebar*` | layout | `partials/_sidebar` com `.offcanvas-md` + controller | S5 |
| `.ui-pagination` / nav sem classe | 5 listas | `Components::PaginationComponent` | S3, S6-S8 |
| `.page-actions` | decks/show e afins | `div.d-flex.flex-wrap.gap-2` | S7 |
| `icon_list` | gatilho | movido para `ApplicationHelper` | S5 |
| `.flash--alert/--notice` | layout | `.alert.alert-danger/-success` | S5 |
| `shared/_legal`, `shared/_table` | layout, 6 listas | `partials/_legal`, `partials/_table` (`table.table.table-sm.table-hover`) | S5, S6 |
| `data-slot`, `data-state` | todo o kit | removidos; estado vem de `:checked`/`aria-current`/`active` | S6-S10 |

## Estratégia de remoção (BSD-15)

1. S2-S5 criam substitutos e testes; S6-S8 trocam cada tela e, na mesma fatia, reescrevem as asserções `ui-*`/`data-slot`/`.button--primary` dela.
2. S10 só começa quando `grep -rnE 'ui_(button|card|badge|input|toggle_group|tabs|separator)|filter_(group|chip)\b|render "components/|ui-[a-z]|data-slot' app` não acha uso fora do próprio kit. Então apaga os 8 partials, `app/helpers/ui_helper.rb` (o `icon_list` já saiu), `filter_group`/`filter_chip`, as regras `.ui-*`/`data-slot` de `_controls.scss`/`_components.scss`, e `test/helpers/ui_helper_test.rb` depois de conferir, asserção por asserção, o equivalente em `test/components/*` (tabela de equivalência no commit).
3. Um teste-guarda (S10) varre `app/` e `test/` por `shadcn`, `Tailwind`, `ui-`, `data-slot` e `render "components/` (BSD-28).

---

## Plano de testes

Convenção: o nome de cada teste novo ou reescrito termina com o ID entre parênteses, `test "… (BSD-03)"`; o Minitest gera `test_…_(BSD-03)` e o `check_proofs.py` reconhece o ID depois de `(`. Sem testes de sistema em navegador (AD-014).

| Camada | Tipo | Local | Prova |
| ------ | ---- | ----- | ----- |
| ViewComponents | component (`ViewComponent::TestCase`, `render_inline` + `assert_selector`) | `test/components/*_component_test.rb` | BSD-01, 03..08, 11 |
| Previews | component (renderiza cada preview) | `test/components/previews_test.rb` | BSD-02 |
| Zeitwerk/view path | integration + `bin/rails zeitwerk:check` no gate | `test/integration/shared_paths_test.rb` | BSD-02 |
| Build Sass, importmap, tema, paridade | integration (lê `app/assets/builds/*.css`, `_bootstrap_variables.scss`, `tokens.css`, layout) | `test/integration/bootstrap_integration_test.rb` | BSD-16, 17, 23 |
| Contraste | unit (método atual de razão) | `test/integration/design_tokens_contrast_test.rb` | BSD-17, 23, 35 |
| Telas | integration (tour de 26 páginas + asserções por tela) | `test/integration/design_system_markup_test.rb`, `test/controllers/*` | BSD-09, 10, 12, 13, 18..20, 24 |
| Sidebar em navegador | Check manual (AD-014) | `## Checks` do tasks.md | BSD-21, 22 |
| Mailers | mailer (`ActionMailer::TestCase`) | `test/mailers/*_test.rb` | BSD-30..36 |
| Guarda de referências | integration (varredura de arquivos) | `test/integration/legacy_references_test.rb` | BSD-14, 15, 28 |
| Documentos de design e specs | integration (leitura de `DESIGN.md`, `.impeccable/*`, specs, `STATE.md`) | `test/integration/design_docs_test.rb` | BSD-25..28 |
| CI | `bin/ci` (Check `run ci`) | tasks.md C7 | BSD-29 |

---

## Must never

| # | Mecanismo que previne |
| --- | --- |
| N1 | Testes de markup no tour de 26 páginas e no layout: um só `aria-current` por destino com indicador não cromático no CSS compilado (falha `(BSD-19)`), `label[for]` em todo campo de senha e skip link como primeiro focável para `#conteudo` (falha `(BSD-20)`); foco: o teste lê o compilado e afirma `outline:2px solid var(--border-focus)` em `:focus-visible` de `.btn`, `.form-control`, `.form-select`, `.form-check-input`, `.nav-link`, `.page-link` e `.btn-check:focus-visible+.btn`, e o halo de 6px em `main` (falha `(BSD-23)`); cada fatia de tela reescreve as asserções na mesma fatia, nunca as remove; Check C4 confere o foco no navegador. |
| N2 | Testes de mailer extraem o token da parte texto e da parte HTML e cada um resolve o usuário (falha `(BSD-36)`); as duas partes apontam para a mesma rota e host (`http://example.com/passwords/<token>/edit`, `/confirmations/<token>`), sem exigir o mesmo token, porque `reset.html.erb` e `reset.text.erb` geram cada um o seu (R9) (falha `(BSD-30)`); `text_part` presente e igual ao atual (falha `(BSD-34)`); os `*.text.erb` não estão em nenhuma fatia. |
| N3 | Ordem das fases: a remoção (S10) depende de S9 e só começa quando o `grep` da "Estratégia de remoção" não acha uso fora do kit; teste-guarda falha se `ui_helper_test.rb` sumir sem `test/components/<nome>_component_test.rb` para cada substituto (falha `(BSD-14)`) e se partials/`UiHelper`/`.ui-*` voltarem (falha `(BSD-15)`). |
| N4 | Decisão AD-031: `mailer.scss` só importa funções e literais, nunca componentes do Bootstrap; testes afirmam `builds/mailer.css` sem `var(` e `mail.html_part` sem `var(`, `data-bs-theme`, `<script` e `<link rel="stylesheet"` (falha `(BSD-32)`); `EmailHelper#email_style` levanta erro com CSS ausente ou classe desconhecida, então nenhum e-mail sai sem o inline (falha `(BSD-31)`). |
| N5 | Instalação por `bundle install` dentro da worktree com `bundle config set --local path vendor/bundle` (nunca `gem install`, nunca `dartsass:install`, sem foreman); teste em S1 compara os nomes em `DEPENDENCIES` do `Gemfile.lock` com a lista da `main` mais exatamente `bootstrap`, `dartsass-rails` e `view_component` (falha `(BSD-16)`). |
| N6 | Teste de paridade literal Sass x `tokens.css` e os pares atuais de `design_tokens_contrast_test.rb` mantidos com os mesmos valores esperados; `#8a6a71` nunca é cor de texto (teste afirma que `.btn-outline-secondary` usa `--text-secondary` como `--bs-btn-color`, R2); pares novos: texto do outline/chip (`--text-secondary` nas superfícies), `.btn-link`/`.nav-link`/link de `main` com as tintas on-wash sobre o ponto mais claro do gradiente e `--text-secondary` na barra/sidebar (R3), `text-bg-library/crypt`, todos ≥ 4,5:1 (falha `(BSD-23)`); pares do e-mail lidos dos literais ≥ 4,5:1 (falha `(BSD-35)`); Check C4. |
| N7 | Nenhuma fatia lista `config/routes.rb`, `app/controllers/*` ou `app/models/*`; S1 grava `test/fixtures/files/routes_snapshot.txt` (verbo, caminho, `controller#action` de cada rota) e um teste compara as rotas a ele (falha `(BSD-24)`); testes de controller e os de parâmetros dos filtros do catálogo continuam verdes sem edição de asserção de dados. |
| N8 | Decisão AD-030: o `sidebar_controller.js` segue único dono do comportamento, só ganha `offcanvas-md` no `connect()` e o `classList.toggle("show")`; sem JS a sidebar fica no fluxo (R6); nenhum `data-bs-toggle` na sidebar; teste de markup afirma alvos, ações e `aria-*` do controller (falha `(BSD-21)`/`(BSD-22)`); Checks C2 e C3 (roteiros `walk`) conferem recolher, abrir, foco, `inert` e fechamento a cada fatia que toca layout (S5, S10). |
| N9 | AD-033: `public/bootstrap-errors.css` é arquivo estático versionado, copiado do build por `error_pages:css` e servido pelo servidor de arquivos públicos, nunca pelo Propshaft; teste com o Propshaft sem o asset devolve a página de erro e o CSS 200 (falha `(BSD-46)`); páginas referenciam só `/bootstrap-errors.css`, sem `/assets/` (falha `(BSD-37)`); teste de deriva compara o arquivo versionado ao build (falha `(BSD-38)`). |
| N10 | Teste varre cada `public/*.html` e falha com `<style`, ` style=` (falha `(BSD-39)`), `<script` ou atributo `on*=` (falha `(BSD-40)`); a cópia de tokens em `<style>` da AD-021 e o teste de paridade dela saem na mesma fatia (S13), substituídos pelo contraste a partir dos literais Sass `(BSD-42)`. |

---

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
| ------- | -------- | ------ | ---------- |
| Cascata muda de `@layer` para especificidade | `app/assets/stylesheets/application.css:14`, `base.css:2`, `components.css:2` | Telas não migradas podem mudar de aparência no S1 | Auditoria de regras concorrentes no S1 e Check C1 (tour no navegador antes/depois). |
| Testes de contraste leem arquivos CSS por caminho e regex | `test/integration/design_tokens_contrast_test.rb:6,276-298,356` | Renomear quebra testes sem mudar comportamento | S1 troca caminhos/regex no mesmo commit; o teste de `@layer` vira teste de ordem de imports (BSD-16), sem afrouxar as asserções de valor. |
| Build ausente em teste | layout (`stylesheet_link_tag`) e `EmailHelper` | `Propshaft::MissingAssetError` ou e-mail sem estilo | `test:prepare` + passo `Assets: Sass` no `config/ci.rb`; S1 prova num checkout limpo. |
| Nomes dependentes de versão (JS bundle, previews, load path, Railtie) | gems ainda não instaladas | Configuração errada se suposta agora | Tabela "Pontos a confirmar no S1"; desvio registrado no tasks.md. |
| `.offcanvas-md` força fundo transparente a partir de `md` | CSS do Bootstrap | Sidebar translúcida contra AD-025 | Fundo no `nav` interno (`bg-body-secondary`). |
| Dois donos do comportamento da sidebar | `sidebar_controller.js` | Foco/Esc duplicados | Offcanvas JS não instanciado; sem `data-bs-*` na sidebar (AD-030). |
| Chips `btn-check` exigem `id` + `for` | `CardsHelper#filter_checkboxes:146`, `#filter_radios:155` | Colisão de IDs quebra o clique no rótulo | IDs por índice dentro do grupo; teste de unicidade de IDs na página do catálogo (S6). |
| Comportamento em navegador sem teste | AD-014 | Regressão de sidebar/foco invisível à suíte | Checks C2-C3 com roteiro e captura; risco aceito na AD-014. |
| Paridade Sass x `tokens.css` | `_bootstrap_variables.scss` | Divergência silenciosa de cor | Teste de paridade (S1). |
| Fontes e marca-d'água via `url()` no CSS compilado | `icons.css:4,10`, `base.css:35` | Ícones e marca-d'água somem | S1 confere `assets:precompile` e o digest no CSS servido. |
| `sass-embedded` por plataforma | `Gemfile.lock` PLATFORMS | Build Docker sem binário | S1 confere o lock nas plataformas listadas (`x86_64-linux`, `aarch64-linux`). |
| Instalação em `vendor/bundle` só na worktree | `.bundle/config` local | A raiz do repositório precisará de `bundle install` após o merge | Registrado no handoff; merge exige autorização separada. |
| Páginas de erro hoje em inglês com `lang="en"` | `public/*.html` | BSD-43 exige `lang="pt-BR"`; manter inglês sob esse `lang` viola WCAG 3.1.1 | S13 traduz o texto para pt-BR com o mesmo sentido; status, links e página por código intactos (BSD-44). |
| CSS gerado versionado no git | `public/bootstrap-errors.css` | Arquivo velho em relação ao Sass | Teste de deriva `(BSD-38)` no CI; regenerar com `bin/rails error_pages:css`. |

---

## AD propostas (não registradas no STATE.md; a última fase as registra)

| ID | Decisão | Substitui |
| -- | ------- | --------- |
| AD-028 | Design system em Bootstrap 5.3 (gem `bootstrap`), Sass por `dartsass-rails`, CSS em `app/assets/builds` servido por Propshaft, JS por importmap; componentes reutilizáveis em ViewComponent (`Components::*`) e partials em `app/shared`; telas web escuras por `data-bs-theme="dark"`, com exceção clara dos mailers; ação principal da página marcada por `.btn-primary`. | AD-017, AD-024 |
| AD-029 | Cascata sem `@layer`: Bootstrap primeiro, depois `tokens.css` e parciais do app. `tokens.css` continua CSS puro e fonte das custom properties; `_bootstrap_variables.scss` repete os valores como literais Sass, guardados por teste de paridade. | parte da AD-017 |
| AD-030 | Sidebar com classes Bootstrap (`.offcanvas-md`, `.nav`) e comportamento só no `sidebar_controller.js`; o JS Offcanvas do Bootstrap não é usado nela. | complementa AD-026 |
| AD-031 | E-mail: `mailer.scss` compilado pelo dartsass em regras planas `.email-*`, aplicadas inline por `EmailHelper#email_style`; sem `<style>` como única fonte, sem `var()`, sem JS, sem gem nova; superfície clara no e-mail. | - |
| AD-032 | `app/shared`: `components/` = namespace Zeitwerk `Components`; `partials/` no view path (após `app/views`) e ignorado pelo Zeitwerk; `app/views/shared` migra para lá. | - |
| AD-033 | Páginas HTML estáticas de erro em `public/` usam Bootstrap compilado para `public/bootstrap-errors.css`, servido independentemente do pipeline `app/assets` em runtime; sem inline/JS, tema escuro e `lang="pt-BR"`. Requer CSS publicado junto e `public_file_server` ou servidor frontal habilitado. | AD-021 |

AD-018 a AD-023, AD-025 a AD-027 seguem válidas; AD-021 foi superada por AD-033, conforme decisão Q1=B do usuário.

---

## Tech Decisions

| Decisão | Escolha | Razão |
| ------- | ------- | ----- |
| VC x partial | VC para tudo que tem variantes/slots; partial para composições que dependem de helpers de request (sidebar, legal, table) | Variantes testáveis isoladamente; a sidebar depende de `authenticated?` e `current_page?`. |
| Botões nativos Rails | Classes literais, sem helper | Markup nativo preservado; um helper só para concatenar classes recriaria `ui_button_attributes`. |
| `bin/dev` | Script Ruby com `dartsass:watch` filho | Instalador do dartsass traria foreman (gem não autorizada e global). |
| Primário único | `.btn-primary` | Equivalente Bootstrap da regra DSY-16, mantida pelo teste do tour. |
| E-mail | Inline por helper a partir de CSS compilado | Ver seção "CSS de e-mail". |

---

## Rastreabilidade BSD -> componente/arquivo

| ID | Componente / arquivo | Fatia |
| -- | -------------------- | ----- |
| BSD-01 | `app/shared/components/*`, `app/shared/partials/*` | S2 |
| BSD-02 | `config/application.rb` (ignore + view path), previews padrão, `zeitwerk:check` | S2 |
| BSD-03 | `ButtonComponent`, classes literais | S2, S6-S8 |
| BSD-04 | `CardComponent` | S3, S6 |
| BSD-05 | `BadgeComponent` | S2 |
| BSD-06 | `FormFieldComponent` | S3, S6-S8 |
| BSD-07 | `NavTabsComponent` | S3, S8 |
| BSD-08 | `ToggleChip/ToggleGroup/FilterGroupComponent`, `CardsHelper` | S4, S6 |
| BSD-09 | `<hr>`/`.vr` na sidebar | S5 |
| BSD-10 | `partials/_sidebar`, `sidebar_controller.js` | S5 |
| BSD-11 | `PaginationComponent`, `.page-actions` -> utilitários | S3, S6-S8 |
| BSD-12 | `ApplicationHelper#icon_list` | S5 |
| BSD-13 | `partials/_sidebar` (grupos) | S5 |
| BSD-14 | testes reescritos por fatia; equivalência do `ui_helper_test` | S6-S8, S10 |
| BSD-15 | remoção do kit | S10 |
| BSD-16 | Gemfile, `config/initializers/dartsass.rb`, `application.scss`, importmap, `bin/dev`, `config/ci.rb` | S1 |
| BSD-17 | `data-bs-theme`, `_bootstrap_variables.scss`, paridade | S1 |
| BSD-18 | `home/show` com Card/FormField/ToggleGroup | S6 |
| BSD-19 | `.nav-link[aria-current]`, NavTabs | S5, S8 |
| BSD-20 | skip link, labels de senha | S5, S8 |
| BSD-21 | controller (recolher largo) | S5 |
| BSD-22 | controller (offcanvas estreito) | S5 |
| BSD-23 | contraste, foco, `prefers-reduced-motion` | S1, S8 |
| BSD-24 | todas as views listadas | S6, S7, S8 |
| BSD-25 | `DESIGN.md`, `.impeccable/design.json`, brief de superfície | S11 |
| BSD-26 | specs `design-system`, `design-system-v2` | S12 |
| BSD-27 | `.specs/STATE.md` (AD-028..033) | S12 |
| BSD-28 | guarda de referências + docs | S10, S12 |
| BSD-29 | `bin/ci` | S12 |
| BSD-30..36 | `mailer.scss`, `EmailHelper`, `layouts/mailer`, `*_mailer/*.html.erb`, `test/mailers` | S9 |
| BSD-37..46 | `public/*.html`, `errors.scss`, `public/bootstrap-errors.css`, teste de resposta de exceção | S13 |
| BSD-47 | `mailer.scss`, layout e templates HTML de mailer com paleta clara | S9 |
| BSD-48 | `.bundle/config`, instalação isolada e build nativo `pg` | S1 |

---

## Decisões confirmadas

- **Q1=B** - Migrar todas as páginas públicas HTML de erro para Bootstrap com CSS compilado em `public/`; supera AD-021. Risco de publicação/servidor estático e verificação estão descritos acima.
- **Q2** - Gemas instaladas em `vendor/bundle` na worktree; apenas Bootstrap, dartsass-rails, ViewComponent e dependências, incluindo compilação nativa de `pg`; nada global.
- **Q3=A** - Mailers HTML usam superfície clara, fundo branco e acentos vinho/carmesim, como exceção ao tema escuro das telas web.
