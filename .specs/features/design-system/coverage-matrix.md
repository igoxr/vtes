# Design System - Test Coverage Matrix

> **Nota de vigência (2026-12-15):** documento histórico. O design system vigente é Bootstrap 5.3 (gem `bootstrap`, Sass compilado pelo `dartsass-rails`, tema escuro por `data-bs-theme="dark"`, componentes ViewComponent em `app/shared`), definido em `.specs/features/bootstrap-design-system/` e na AD-028 de `.specs/STATE.md`. As afirmações normativas abaixo sobre CSS puro sem framework, sem Sass ou gem nova, cascata por `@layer` e o kit de componentes ERB anterior (AD-017, AD-024) foram superadas pela AD-028; os requisitos ficam como registro histórico e para a rastreabilidade das demandas.

> Insumo do Validador para o Arquiteto (2026-11-30). Rastreia a `spec.md` aprovada **na versão da árvore de trabalho** (há 1 linha modificada e ainda não commitada sobre `807c0b5`). Fontes: `config/ci.rb`, `bin/ci`, `bin/setup`, `test/test_helper.rb` (Minitest, `parallelize(workers: :number_of_processors)`, `fixtures :all`), `test/test_helpers/production_error_pages_helper.rb`, `.specs/STATE.md` (ambiente e AD-014), a matriz de `usability-adjustments` e a skill `dimensionar-gate-de-testes`. Diretrizes de teste do projeto: nenhuma skill de teste, nenhum `bin/testes-afetados`, sem `AGENTS.md`/`CLAUDE.md` no repositório. A seleção é manual (seção 6 da skill) e valem os defaults fortes. Sem teste de sistema em navegador (AD-014). Arquivos novos marcados *(prov.)* ficam a cargo do Arquiteto.

## Por camada

| Camada | Tipo exigido | Expectativa | Local | Comando |
| ------ | ------------ | ----------- | ----- | ------- |
| Tokens CSS (`app/assets/stylesheets/*.css`) e `<style>` de `public/*.html` | unit (Minitest, sem banco) | Cálculo de contraste como função pura. Todos os pares obrigatórios da spec, nos 5 `public/*.html` e no arquivo de tokens. Prova de discriminação dentro da suíte | `test/integration/design_tokens_contrast_test.rb` *(prov.)*. Não existe `test/lib` | N2 da tarefa |
| Layout + views + helpers + locale | integration (controller) | Markup de acessibilidade em todas as páginas GET visitadas; Test Contract intacto | `test/controllers/*_controller_test.rb`, `test/helpers/decks_helper_test.rb`, `test/integration/design_system_markup_test.rb` *(prov.)* | N2 = `bin/rails test` completo |
| Regras CSS de comportamento (foco, movimento, forced-colors, reflow, alvo 24×24) | script (grep) + manual | Presença da regra por script; comportamento só por captura | arquivo CSS da base *(prov.)* | Comandos de script abaixo |
| Aparência | manual (DSY-60) | Capturas por tela × largura × estado sobre `vtes_design_review` | anexos do `validation.md` | - |
| Documentação (`.specs/**`) | doc-checks | `validate_spec.py`/`validate_tasks.py --strict` sem erros | `.specs/features/design-system/` | Docs |

## Por requisito

Tipos: **U** = Minitest unit; **I** = Minitest de integração (controller); **S** = script/grep; **M** = captura manual de DSY-60 sobre `vtes_design_review`; **P** = evidência de processo no `validation.md`.

| ID | Tipo | Arquivo esperado | Prova exigida | Fraco sem navegador |
| -- | ---- | ---------------- | ------------- | ------------------- |
| DSY-01 | U | teste de contraste *(prov.)* | O parser lê `:root` do arquivo de tokens e encontra cada nome do documento §2 com o valor da Contrast Matrix, mais `--border-control`, `--danger`, `--success` e `--warning`. Nome ausente falha | Nada: é texto |
| DSY-02 | U ou S | teste de contraste *(prov.)* | Tokens de espaço (4/8/12/16/24/32px), raio (6/8/10/12/16/9999px), `150ms` e as duas pilhas de Q4 declarados | Uso real dos tokens nas regras |
| DSY-03 | S + I | `git diff main --stat`; layout | Sem `package.json`, sem Sass, Tailwind ou gem nova no diff de `Gemfile`/`Gemfile.lock`; `stylesheet_link_tag :app` mantido no layout. Opcional: um GET afirma `link[rel=stylesheet]` | Arquivo servido de fato pelo Propshaft (só M) |
| DSY-04 | S | CSS da base | Nenhum `font-size` em `px` (grep `font-size:[^;]*px` = 0); corpo `0.875rem`; nenhum valor abaixo de `0.6875rem` | Tamanho percebido |
| DSY-05 | U | `test/integration/design_tokens_contrast_test.rb` *(prov.)* | Função pura `(L1+0,05)/(L2+0,05)` com linearização sRGB (0,04045; 2,4) e composição de alfa. Cobre todos os pares de "Pares obrigatórios" no arquivo de tokens **e** no `<style>` de cada um dos 5 `public/*.html`. Casos de discriminação na própria suíte: `#71717a` sobre os 4 fundos reprova (4,02/3,81/3,52/3,20) e `#ffffff` sobre `#ff5a1f` reprova (3,12). Valores de referência da Contrast Matrix com tolerância de 0,01 | Nenhum: é a prova automática principal |
| DSY-10 | I | `design_system_markup_test.rb` *(prov.)* | `assert_select "html[lang=pt-BR]"` num GET autenticado e num anônimo | - |
| DSY-11 | S + M | CSS da base | `color-scheme: dark` em `:root`; `body` com `--bg-canvas`, `--text-primary` e a pilha sans | Fundo e cor renderizados |
| DSY-12 | S + M | CSS da base | Seletores `h1`–`h3`, `p`, `a`, `code` (mono), `dl/dt/dd`, `ul/li`, `fieldset/legend`, `details/summary` presentes | Hierarquia visual |
| DSY-13 | I + S + M | testes de controller existentes | Test Contract: `table:nth-of-type`, `td:nth-child` intactos (sem wrapper, ordem igual). Script: `th` com `--text-muted`, `--border-subtle`, `font-variant-numeric: tabular-nums` | Leitura das tabelas e quebra de nome longo (edge case) |
| DSY-14 | S + M | CSS da base | Seletores dos 6 tipos de `input`, `select`, `textarea` com `--bg-surface-elevated`, `min-height: 40px` (ou `2.5rem`) e borda `1px` `--border-control` | Altura e borda renderizadas |
| DSY-15 | I + S | `deck_suggestions`, `cards` (existentes) | `input[type=checkbox][name=…][checked]` continuam passando; script: `accent-color: var(--accent-primary)`. Contraste 3:1 vem de DSY-05 | Aparência do checkbox nativo varia por navegador |
| DSY-16 | I + S | `design_system_markup_test.rb` *(prov.)* | Em cada GET da lista de páginas (abaixo): `assert_select ".button--primary", maximum: 1`. Numa página sem formulário principal (ex.: `decks#show` ou `home#index`): `count: 0`. Script: o laranja só aparece no seletor `.button--primary` | Qual envio é "o principal" (julgamento) |
| DSY-17 | S + M | CSS da base | `:focus-visible` com `outline: 2px solid var(--accent-primary)` e `outline-offset: 2px`; regra `@media (forced-colors: active)` existe (edge case) | **Foco visível de fato e ordem de tabulação: só M.** forced-colors entra na lista de capturas (Q4 da verificação = A): login e catálogo em 1440px |
| DSY-18 | S | CSS + views | `grep -rnE 'outline:\s*[n0]' app/assets public/*.html` = 0, ou cada ocorrência no mesmo bloco de um `:focus-visible` que cumpre DSY-17 | Substituto efetivo |
| DSY-19 | I | `cards_controller_test.rb:526,530` (existente) + novo | `body > nav` mantido; primeiro `body > nav a` com texto "VTES" e `href=root_path`; links atuais na mesma ordem | Altura de 56px (M) |
| DSY-20 | I | `design_system_markup_test.rb` *(prov.)*, `cards_controller_test.rb` | Para cada link da nav principal: GET na rota → exatamente 1 `nav a[aria-current=page]` com o `href` certo. Abas Cripta/Biblioteca: `aria-current` na aba do parâmetro atual e em mais nenhuma | Destaque além da cor (M) |
| DSY-21 | I + M | `design_system_markup_test.rb` *(prov.)* | `main#conteudo` existe uma vez; o primeiro `a`/`button`/campo do `body` é `a[href="#conteudo"]` com o texto do locale | Visível ao receber foco (M) |
| DSY-22 | I + S | `sessions`, `confirmations`, `registrations`, `passwords` (existentes, 12 asserções) + novo | `assert_select "div.flash.flash--alert", "<mensagem>"` e `div.flash.flash--notice` exatos; as 12 asserções `assert_select "div", …` intactas; nenhum `[style]` no `div` | Cor `--danger`/`--success` (M) |
| DSY-23 | S + I | grep + `design_system_markup_test.rb` *(prov.)* | `grep -rnE 'style[=:]' app/views app/helpers` = 0 (pega a forma Ruby `style: "color:red"` do layout e das views). I: `assert_select "[style]", 0` em cada GET da lista. A classe de erro existe no CSS com `--danger` | A grep não vê estilo gerado em JS |
| DSY-24 | I | `test/helpers/decks_helper_test.rb:19-20,40`, `decks_controller_test.rb:109-110` (existentes) | Glifo "⚠", `title`, `aria-label`, `tabindex="0"` e classe inalterados; script: `.twda-origin-badge` com `--warning` | Foco do selo (M) |
| DSY-25 | S + M | CSS da base | Regras com `min-height`/`min-width` ≥ 24px (ou padding equivalente) em `a`, `button`, `summary`, checkbox | **Sem cobertura real:** links em linha de tabela e checkbox não estão em captura dedicada |
| DSY-26 | S | CSS da base | Bloco `@media (prefers-reduced-motion: reduce)` que zera `transition`; `transition` só com o token de 150ms | Comportamento não é capturado |
| DSY-27 | S + M | CSS da base | `main` com `overflow-x: auto`; nenhuma largura fixa em `px` > 320 fora de `table` | 320px coberto por M (Q4 da verificação = A: 8 telas em 320px). Zoom de 400% segue sem captura própria (equivale a 320px numa janela de 1280px) |
| DSY-28 | P + I | `git diff main -- test/` | Suíte inteira verde (N3). Diff de `test/` sem asserção removida ou afrouxada; cada teste alterado com motivo no commit. Proteger o Test Contract (spec, linhas 231–240). Textos novos só via `t(...)` com chave em `pt-BR.yml` (grep de texto literal novo nas views = 0) | Quebra de nome longo na célula (M) |
| DSY-29 | I + U | `design_system_markup_test.rb` *(prov.)* | GET nas 7 views com `nav` (layout, `cards/index`, `cards/_results`, `collections/show`, `collection_imports/show`, `deck_suggestions/show`, `twda_decks/index`): todo `nav` tem `aria-label` não vazio, igual ao texto do locale, e os rótulos da mesma página são distintos. Checar também que as 7 chaves em `pt-BR.yml` têm valores distintos | - |
| DSY-30 | U + I | teste de contraste *(prov.)* + `with_production_error_pages` | Os 5 `public/*.html` têm `<style>` com os tokens (lidos por DSY-05). I: com `with_production_error_pages`, um 404 (e um 500, se possível) traz o `<style>`. Texto inalterado: `git diff main -- public/` só substitui o conteúdo do `<style>` (nenhuma linha alterada fora de `<style>…</style>`; texto e `lang="en"` intactos). Nota de 2026-12-13 (T13): a versão anterior desta linha dizia "só acrescenta o `<style>`", mas a T10 substituiu o bloco inteiro | Aparência (M: "uma página de erro") |
| DSY-60 | M + P | `validation.md` | Capturas de catálogo, carta, coleção, deck, sugestões, TWDA, login e erro, em 1440 e 390px, estados normal e foco; mais (Q4 da verificação = A) as 8 telas em 320px normal, hover em 1440px (botão primário, botão secundário, link de tabela, campo) e `forced-colors: active` em 1440px (login e catálogo, normal e foco). Listadas por tela × largura × estado | É a própria verificação manual |
| DSY-61 | P | `validation.md` | Comando e saída de `psql -d vtes_design_review -c 'select current_database()'` antes das capturas; servidor com `DATABASE_URL` (ou config) apontando para `vtes_design_review`; registro de criação e remoção do banco; nenhuma conexão a `vtes_development` | - |
| DSY-62 | P | `validation.md` | Se os caminhos do ZIP da VEKN e do `twda.json` faltarem: pedido registrado e DSY-60 marcado pendente, sem bloquear tarefas. Atenção: o `twda.json` anterior ficou num scratchpad e pode não existir mais (STATE.md) | - |

### Lista mínima de páginas GET para DSY-16, DSY-20, DSY-21, DSY-23 e DSY-29

Login (`sessions#new`), cadastro, recuperação de senha, `cards#index` (abas Cripta e Biblioteca, com resultados), `cards#show`, `collections#show`, `collection_imports#new` e `#show` (prévia), `decks#index`, `decks#show` (página sem formulário principal), `decks#new`, `deck_imports#new` e `#preview`, `deck_suggestions#show` (com paginação), `deck_comparisons`, `twda_decks#index` e `#show`, `collection_items#edit`, `style_profiles`. A cobertura de "nenhum `[style]`" e de "no máximo um primário" vale só para as páginas visitadas. A grep de DSY-23 cobre o resto.

### Testes existentes protegidos (Test Contract)

`cards_controller_test.rb:107,509,526,530`; as 12 asserções de flash em `sessions`, `confirmations`, `registrations` e `passwords_controller_test.rb`; `decks_controller_test.rb:109-110,244-249,277,426`; `deck_cards_controller_test.rb:43-44`; `deck_comparisons_controller_test.rb:130`; `deck_suggestions_controller_test.rb:221-228,521`; `test/helpers/decks_helper_test.rb:19-20,40`; asserções `[role=alert]` em `cards`, `twda_decks` e `twda_deck_copies`. Nenhum é apagado, pulado ou afrouxado.

## Gate Check Commands

Ambiente (nunca versionado):

- `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` em todo comando (TCP em `localhost:5432` trava no sandbox).
- Ruby 4.0.10 via asdf (`.tool-versions`); conferir `ruby -v` no pré-voo.
- `RAILS_ENV=test` e `PARALLEL_WORKERS=2` explícitos sempre: `test_helper.rb` usa `:number_of_processors`.
- Toda bateria roda sob `flock /tmp/vtes-test-db.lock`. Registrar sha e `git status --short` antes e depois; ninguém edita a árvore durante a bateria.
- Nunca `vtes_development`. `bin/ci` roda `bin/setup --skip-server`, que chama `bin/rails db:prepare` e `log:clear tmp:clear`. Com `RAILS_ENV=test` exportado, o `db:prepare` atua só no banco de teste. **Sem a variável, ele prepara (migra) `vtes_development`.** Por isso o N3 nunca roda `bin/ci` puro.
- Seleção manual (skill §6): layout, views, helpers e locale alcançam todos os testes de controller. Então o N2 de qualquer tarefa que toque esses arquivos é a suíte `bin/rails test` inteira. Só uma tarefa que mexe apenas no CSS de tokens pode usar o recorte Quick.

| Nível | Quando | Comando |
| ----- | ------ | ------- |
| Quick (N2) | Tarefa só de CSS de tokens/base, sem view, layout, helper, locale nem `public/` | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/design_tokens_contrast_test.rb test/controllers/cards_controller_test.rb` |
| Full (N2) | Tarefa com layout, view, helper, locale ou `public/*.html` | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Scripts (N2, junto com o teste) | Toda tarefa que mexe em CSS ou views | `grep -rnE 'style[=:]' app/views app/helpers` → 0 linhas; `grep -rnE 'outline:\s*[n0]' app/assets public/*.html` → 0 ou justificado; `git diff main --stat -- Gemfile Gemfile.lock package.json` → vazio |
| Build (N3) | Última tarefa de cada fase; antes do merge | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Só documentação (sem bateria) | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/design-system/spec.md --strict` (e `validate_tasks.py` no `tasks.md`) |

Relato: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, mais `runs/failures/errors/skips` e `EXIT=`. Um gate verde abaixo do nível exigido é PARTIAL.

Observações sobre o `bin/ci`: o rubocop não analisa CSS nem ERB, então o estilo do CSS novo não tem lint. `bundler-audit` e `importmap audit` podem precisar de rede; falha por rede é ambiente e entra no relato, não como PASS.

## Não coberto sem navegador (residual, AD-014)

- **Decisão do usuário (Q4 da verificação = A, 2026-11-30):** DSY-60 passa a capturar 320px, hover e `forced-colors`. Ficam **sem verificação, com risco aceito pelo usuário:** DSY-25 (alvo 24×24) e `prefers-reduced-motion` em ação (DSY-26); ambos têm só a prova S (presença da regra). Zoom de 400% fica coberto só pela equivalência com 320px.
- Ordem de tabulação e foco sempre visível (Success Criteria) dependem só de DSY-60.
- A presença de uma regra CSS (S) não prova que a cascata a aplica. Especificidade e herança só aparecem em M.
- Os testes de integração não aplicam CSS: nenhuma asserção prova cor, tamanho ou layout renderizados.
- O banco `vtes_design_review` e os arquivos de dados dependem do usuário (DSY-62).
