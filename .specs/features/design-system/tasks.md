# Design System Tasks

> **Nota de vigência (2026-12-15):** documento histórico. O design system vigente é Bootstrap 5.3 (gem `bootstrap`, Sass compilado pelo `dartsass-rails`, tema escuro por `data-bs-theme="dark"`, componentes ViewComponent em `app/shared`), definido em `.specs/features/bootstrap-design-system/` e na AD-028 de `.specs/STATE.md`. As afirmações normativas abaixo sobre CSS puro sem framework, sem Sass ou gem nova, cascata por `@layer` e o kit de componentes ERB anterior (AD-017, AD-024) foram superadas pela AD-028; os requisitos ficam como registro histórico e para a rastreabilidade das demandas.

## Execution Protocol (MANDATORY -- do not skip)

Implemente estas tarefas com a skill `tlc-spec-driven`: **ative-a pelo nome e siga o fluxo Execute e as Critical Rules.** Não procure os arquivos da skill pelo caminho no sistema de arquivos. A skill é a fonte da verdade do fluxo completo: ciclo por tarefa, delegação a subagentes, revisão de adequação, Verifier e sensor de discriminação.

**Se a skill não puder ser ativada, PARE e avise o usuário - não prossiga sem ela.**

As tarefas de UI e CSS também seguem a skill `impeccable`. Antes de qualquer edição de UI, leia `reference/craft-floor.md`. O `impeccable context` já rodou na sessão de planejamento: rode-o uma vez por sessão de execução, sem repetir.

---

**Spec**: `.specs/features/design-system/spec.md`
**Context**: `.specs/features/design-system/context.md`
**Design**: `.specs/features/design-system/design.md`
**Coverage**: `.specs/features/design-system/coverage-matrix.md`
**Status**: Draft (aguarda aprovação do usuário)

**Convenções:**
- AD-007: chaves I18n em inglês; texto novo só em `config/locales/pt-BR.yml`.
- AD-014: sem teste de sistema em navegador.
- Escopo A: classes novas só `.button--primary`, `.flash`, `.flash--alert`, `.flash--notice` e `.error`.
- Test Contract da spec (linhas 231–240) intocado: nenhuma asserção removida, pulada ou afrouxada. Um teste alterado leva o motivo no commit.
- Nada de npm, Sass, Tailwind, gem, fonte web, ícone, push, MR, merge ou deploy.

**Ambiente (nunca versionado):**
- `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` em todo comando. TCP em `localhost:5432` trava no sandbox.
- Ruby 4.0.10 via asdf (AD-008). Conferir `ruby -v` no pré-voo.
- Toda bateria roda sob `flock /tmp/vtes-test-db.lock`, com `RAILS_ENV=test` e `PARALLEL_WORKERS=2` explícitos.
- Registrar o sha e o `git status --short` antes e depois. Ninguém edita a árvore durante a bateria.
- **`bin/ci` SEMPRE com `RAILS_ENV=test`.** Sem a variável, `bin/setup` roda `db:prepare` e migra `vtes_development`. Nunca tocar `vtes_development`.

**Dimensionamento (skill `dimensionar-gate-de-testes`):**
- **N2** em toda tarefa antes do commit:
  - Quick só para tarefa que mexe apenas em CSS de `app/assets/stylesheets/` e no teste de tokens.
  - Layout, view, helper, locale ou `public/` exigem a suíte inteira (Full).
- **N3** (`bin/ci`) na última tarefa de cada fase de código (T5, T9, T10, T11) e antes do merge.
- Gate verde abaixo do nível exigido é PARTIAL.
- Tarefas só de documentação não rodam bateria (Docs).

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `config/ci.rb`, `bin/ci`, `bin/setup`, `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), `test/test_helpers/*.rb`, `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md`, `.specs/features/design-system/coverage-matrix.md` (insumo do Validador, refletido aqui). Sem `AGENTS.md`, sem `bin/testes-afetados`: seleção manual e defaults fortes.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Tokens CSS e `<style>` de `public/*.html` | unit (sem requisição) | Todos os pares obrigatórios da spec, com tolerância de 0,01; discriminação na suíte (`#71717a`, `#ffffff`); composição de alfa; escalas de DSY-02; piso de 0,6875rem; paridade das 5 cópias com `tokens.css`; declaração `@layer` no manifesto | `test/integration/design_tokens_contrast_test.rb` | Quick (N2) |
| Base, controles e componentes CSS | script (grep) + unit (DSY-05 segue verde) | Presença de cada regra de comportamento (foco, `forced-colors`, movimento, reflow, alvo 24×24); laranja só nos seletores permitidos; zero `outline: none`/`0` sem substituto | `app/assets/stylesheets/*.css` | Quick (N2) + Scripts |
| Layout, views, helpers e locale | integration (controller) | Markup de acessibilidade em toda página GET da lista mínima da `coverage-matrix.md`; Test Contract intacto; textos pt-BR exatos | `test/integration/design_system_markup_test.rb`, `test/controllers/*_controller_test.rb`, `test/helpers/decks_helper_test.rb` | Full (N2) |
| Aparência | manual (DSY-60) | Capturas por tela × largura × estado sobre `vtes_design_review` | anexos do `validation.md` | - |
| Documentação (`.specs/**`, `STATE.md`, `DESIGN.md`, surface brief) | doc-checks | `validate_spec.py`/`validate_tasks.py --strict` sem erros; seções exigidas presentes | `.specs/features/design-system/`, raiz | Docs |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Copiados da `coverage-matrix.md`.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Tarefa só de CSS de `app/assets/stylesheets/` e do teste de tokens | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/design_tokens_contrast_test.rb test/controllers/cards_controller_test.rb` |
| Full (N2) | Tarefa com layout, view, helper, locale ou `public/*.html` | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Scripts (N2, junto com o teste) | Toda tarefa que mexe em CSS ou views | `grep -rnE 'style[=:]' app/views app/helpers` → 0 linhas (a partir da T8); `grep -rnE 'outline:\s*[n0]' app/assets public/*.html` → 0; `grep -rnE 'font-size:[^;]*px' app/assets public/*.html` → 0; `git diff main --stat -- Gemfile Gemfile.lock package.json` → vazio |
| Build (N3) | Última tarefa de cada fase de código; antes do merge | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Só documentação (sem bateria) | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/design-system/spec.md --strict && python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_tasks.py .specs/features/design-system/tasks.md --strict` |

Relato: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, mais `runs/failures/errors/skips` e `EXIT=`. Na última tarefa de cada fase de código, rodar o N2 da tarefa e depois o N3. Falha de `bundler-audit` ou `importmap audit` por falta de rede é ambiente: entra no relato, não como PASS.

---

## Execution Plan

São 15 tarefas em 7 fases, executadas em sequência. Lotes de fases inteiras, com cerca de 7 tarefas por lote:

| Lote | Fases | Tarefas | Papel |
| ---- | ----- | ------- | ----- |
| B1 | Phase 1 | T1–T5 (5) | Designer |
| B2 | Phase 2 + Phase 3 + Phase 4 | T6–T11 (6) | Designer |
| B3 | Phase 5 | T12 (1) | Validador |
| B4 | Phase 6 | T13–T14 (2) | Designer |
| B5 | Phase 7 | T15 (1) | Orquestrador |

Cada tarefa de código marca, no próprio commit, os seus itens em `tasks.md` e o Status dos seus DSY na rastreabilidade de `spec.md`, de `Pending` para `Implemented`. A única edição permitida na `spec.md` durante a execução é essa coluna.

---

## Task Breakdown

### Phase 1: Direção e camada CSS

**Role**: Designer

```
T1 → T2 → T3 → T4 → T5
```

#### T1: Gravar o direction contract no surface brief

**What**: Gravar os seis blocos do "Direction contract" de `design.md`, com `seed: none (pinned)`, as palavras citadas e a linha FINISH literal, por `impeccable surface-brief write`, e reler o brief para conferir os seis blocos.
**Where**: `app/views/layouts/application.html.erb`
**Also**: nenhum arquivo do app muda. O alvo primário do brief é o layout; o arquivo que o comando gravar (em `.impeccable/`) é o artefato.
**Depends on**: None
**Reuses**: seção "Direction contract" de `design.md`
**Requirement**: impeccable new-work §5 (pré-condição de código; sem DSY próprio)

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`

**Done when**:
- [x] `impeccable surface-brief read app/views/layouts/application.html.erb` mostra THESIS, OWN-WORLD, STORY, FIRST VIEWPORT, FORM (`seed: none (pinned)` mais as citações) e FINISH literal
  - Evidence: `.impeccable/surfaces/app-views-layouts-application-html-erb.md:17-25`; a releitura pelo `surface-brief read` traz os seis blocos, e a linha FINISH bate com o texto literal (`grep -x`)
- [x] Nenhum trecho do contrato aparece em `app/` nem em `public/` (`grep -rn 'THESIS\|seed: none' app public` → 0)
  - Evidence: `grep -rn 'THESIS\|seed: none' app public | wc -l` → 0
- [x] Gate Docs verde
  - Evidence: `Gate: T1 | base 9d37d49 | required Docs | executed Docs`: `validate_spec.py --strict` e `validate_tasks.py --strict` com 0 erros e 0 avisos, EXIT=0
- [x] Se o comando exigir download, instalação ou hook: parar e registrar a pergunta, sem executar
  - Evidence: não exigiu. O launcher usou o motor 0.1.22 já em cache (`~/.impeccable/bin/0.1.22`, verificado por checksum); nenhum hook instalado. P5 decidida pelo usuário: o brief é versionado; capturas PNG ficam fora do git (`.gitignore`)

**Tests**: doc-checks
**Gate**: Docs

**Commit**: `docs(design-system): registrar o contrato de direção visual`. Se o diretório `.impeccable/` não for versionado (pergunta P5), não há commit: o resultado vai para o Evidence.

---

#### T2: Tokens e teste de contraste

**What**: Criar `tokens.css` com o `:root` da tabela "Tokens" de `design.md` e o teste de contraste, com função pura, todos os pares obrigatórios, a discriminação e a composição de alfa. O teste lê só `tokens.css`; as páginas `public/` entram na T10.
**Where**: `app/assets/stylesheets/tokens.css`
**Also**: `test/integration/design_tokens_contrast_test.rb` (novo)
**Depends on**: T1
**Reuses**: método da Contrast Matrix (spec, linhas 86–128)
**Requirement**: DSY-01, DSY-02, DSY-03, DSY-04, DSY-05

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Tests: cada nome do documento §2, com o valor da Contrast Matrix, mais `--border-control`, `--danger`, `--success` e `--warning`; um nome ausente falha (DSY-01)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:76` (`assert_equal value, @tokens[name]` para os 18 nomes de `COLORS`, `:9-28`)
- [x] Tests: espaço 4/8/12/16/24/32px, raio 6/8/10/12/16/9999px, `150ms` e as duas pilhas de Q4 (DSY-02)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:82`
- [x] Tests: tamanhos em `rem`, corpo `0.875rem`, nenhum abaixo de `0.6875rem` (DSY-04)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:95` (`rem`, piso `>= 0.6875`, `:102` corpo `0.875rem`)
- [x] Tests: todos os pares de "Pares obrigatórios" acima do mínimo; os valores batem com a Contrast Matrix com tolerância de 0,01 (DSY-05)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:106` (8 frentes × 4 fundos de `REQUIRED_PAIRS`, mais `--text-on-accent` sobre o acento e o hover)
- [x] Tests (discriminação): `#71717a` reprova nos 4 fundos (4,02/3,81/3,52/3,20); `#ffffff` sobre `#ff5a1f` reprova (3,12); `--accent-subtle` sobre elevated dá 1,20 (composição de alfa)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:122` (`:131` 3,12) e `:134` (composto `#3c251f`, 1,20)
- [x] Scripts verdes; nenhuma dependência nova (DSY-03)
  - Evidence: `outline:\s*[n0]` → 0; `font-size:[^;]*px` → 0 em `app/assets` e 5 linhas preexistentes em `public/*.html:24` (`font-size: 16px`, CSS original, substituído na T10); diff de `Gemfile`, `Gemfile.lock` e `package.json` contra `main` vazio
- [x] Gate Quick (N2) verde; contagem de testes ≥ a da base (registrar a base)
  - Evidence: `Gate: T2 | base 56359d0 | required N2 | executed N2` (Quick): 48 runs, 498 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 42 runs (só `cards_controller_test.rb`). `bin/rubocop` no teste novo sem ofensas

**Tests**: unit
**Gate**: Quick (N2)

**Commit**: `feat(design-system): declarar os tokens e testar o contraste AA`

---

#### T3: Base por elemento e ordem de camadas

**What**: Criar `base.css` (`@layer base`) com as regras da tabela "Base por elemento" de `design.md` e acrescentar ao manifesto a linha `@layer base, controls, components;`. O teste de tokens passa a afirmar essa declaração.
**Where**: `app/assets/stylesheets/base.css`
**Also**: `app/assets/stylesheets/application.css` (uma linha mais o comentário), `test/integration/design_tokens_contrast_test.rb`
**Depends on**: T2
**Reuses**: tokens da T2
**Requirement**: DSY-04, DSY-11, DSY-12, DSY-13, DSY-17, DSY-18, DSY-19, DSY-21, DSY-25, DSY-26, DSY-27

**Tools**:
- MCP: NONE
- Skill: `impeccable` (craft-floor), `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] `:root` com `color-scheme: dark`; `body` com `--bg-canvas`, `--text-primary` e `--font-sans` (DSY-11)
  - Evidence: `app/assets/stylesheets/base.css:4` e `:9-14`
- [x] Seletores `h1`–`h3`, `p`, `a`, `code` (mono), `dl/dt/dd`, `ul/li`, `fieldset/legend` e `details/summary` presentes (DSY-12)
  - Evidence: `app/assets/stylesheets/base.css:22` (`h1`–`h3`), `:36` (`p`), `:55` (`a`), `:66` (`code` com `--font-mono`), `:75-86` (`dt`/`dd`), `:88-94` (`ul`/`li`), `:97-105` (`fieldset`/`legend`), `:107-116` (`summary`/`details[open]`)
- [x] `th` com `--text-muted`, `td` com `--border-subtle`, `font-variant-numeric: tabular-nums`; `table` sem `display` alterado (DSY-13)
  - Evidence: `app/assets/stylesheets/base.css:118-143`; nenhuma regra de `display` em `table`
- [x] `:focus-visible` com `outline: 2px solid var(--accent-primary)` e `outline-offset: 2px`; bloco `@media (forced-colors: active)` (DSY-17); `grep` de `outline:\s*[n0]` = 0 (DSY-18)
  - Evidence: `app/assets/stylesheets/base.css:204` e `:209-213` (depois da regra principal); grep → 0. O `Highlight` de `[aria-current]` sob `forced-colors` vai para `components.css` (T5), porque a camada `components` venceria a de `base`
- [x] `body > nav` com `min-height: 56px`, `flex-wrap`, sem `position: fixed/sticky` (DSY-19); atalho `body > a[href="#conteudo"]` visível em `:focus-visible` (DSY-21)
  - Evidence: `app/assets/stylesheets/base.css:161-170`; `:145-158`; `position:\s*(fixed|sticky)` → 0
- [x] Links da nav e `summary` com área ≥ 24px (DSY-25); bloco `prefers-reduced-motion` zera `transition` (DSY-26)
  - Evidence: `app/assets/stylesheets/base.css:175` (2,5rem) e `:109` (1,5rem); `:215-222`
- [x] `main` com `overflow-x: auto` e padding horizontal ≥ 16px; nenhuma largura fixa > 320px (DSY-27); nenhum `font-size` em px (DSY-04)
  - Evidence: `app/assets/stylesheets/base.css:191-201` (32px, 16px abaixo de 40rem); grep de largura > 320px → 0; `font-size:[^;]*px` em `app/assets` → 0
- [x] `::selection`, `caret-color`, `scrollbar-color` e `text-underline-offset` tematizados (craft floor)
  - Evidence: `app/assets/stylesheets/base.css:16`, `:5`, `:6`, `:58`
- [x] Tests: o teste de tokens afirma `@layer base, controls, components;` em `application.css`
  - Evidence: `test/integration/design_tokens_contrast_test.rb:142` (lê o manifesto sem comentários); `app/assets/stylesheets/application.css:14`
- [x] Scripts e Gate Quick (N2) verdes; contagem ≥ base
  - Evidence: `Gate: T3 | base 47d89a8 | required N2 | executed N2` (Quick): 49 runs, 500 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 48. Scripts: `outline` 0, `font-size` px em `app/assets` 0 (5 preexistentes em `public/*.html:24`, T10), dependências 0; `bin/rubocop` sem ofensas

**Tests**: unit + script (grep)
**Gate**: Quick (N2)

**Commit**: `feat(design-system): estilizar a base por elemento no tema escuro`

---

#### T4: Controles de formulário e botões

**What**: Criar `controls.css` (`@layer controls`) com campos, `select`, `textarea`, checkbox nativo, botão secundário, `.button--primary` e o botão destrutivo por `:has()`, conforme a tabela "Controles" de `design.md`.
**Where**: `app/assets/stylesheets/controls.css`
**Depends on**: T3
**Reuses**: tokens da T2; foco da T3
**Requirement**: DSY-14, DSY-15, DSY-16, DSY-25

**Tools**:
- MCP: NONE
- Skill: `impeccable` (craft-floor), `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Os 6 tipos de `input`, `select` e `textarea` com `--bg-surface-elevated`, `min-height: var(--control-height)` (2,5rem) e borda `1px` `--border-control`; hover e foco definidos (DSY-14)
  - Evidence: `app/assets/stylesheets/controls.css:3-16` (inclui `input:not([type])`), hover `:22-26`, foco `:28-34`, `file-selector-button` `:51-70`
- [x] `input[type=checkbox]` com `accent-color: var(--accent-primary)` e alvo de 20px + margem (DSY-15, DSY-25)
  - Evidence: `app/assets/stylesheets/controls.css:42-48` (1,25rem + 0,125rem de cada lado = 24px)
- [x] `button, input[type=submit]` secundários; `.button--primary` com `--accent-primary`, `--text-on-accent` e borda transparente de 1px; destrutivo com `--danger` (DSY-16)
  - Evidence: `app/assets/stylesheets/controls.css:50-80` (secundário em `:where`, para `.button--primary` vencer `input[type=submit]`), `:83-92` (primário), `:95-97` (destrutivo por `:has()`)
- [x] `grep -n 'accent-primary' app/assets/stylesheets/controls.css` só aponta `.button--primary`, foco dos campos e `accent-color` (prova S de DSY-16)
  - Evidence: 4 linhas: `:32` (foco dos campos), `:47` (`accent-color`), `:84` e `:91` (`.button--primary` e seu hover)
- [x] Scripts e Gate Quick (N2) verdes; contagem ≥ base
  - Evidence: `Gate: T4 | base f714d1a | required N2 | executed N2` (Quick): 49 runs, 500 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 49. Scripts: `outline` 0, `font-size` px em `app/assets` 0, dependências 0

**Tests**: unit + script (grep)
**Gate**: Quick (N2)

**Commit**: `feat(design-system): estilizar campos, checkbox e botões`

---

#### T5: Componentes com classe

**What**: Criar `components.css` (`@layer components`) com `.flash`, `.flash--alert`, `.flash--notice`, `.error`, `.twda-origin-badge` e o destaque de `[aria-current="page"]` (signature move), conforme a tabela "Componentes" de `design.md`.
**Where**: `app/assets/stylesheets/components.css`
**Depends on**: T4
**Reuses**: `.twda-origin-badge` de `app/helpers/decks_helper.rb:11`
**Requirement**: DSY-20, DSY-22, DSY-23, DSY-24

**Tools**:
- MCP: NONE
- Skill: `impeccable` (craft-floor), `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] `.flash--alert` com `--danger`, `.flash--notice` com `--success`, borda de 1px (sem `border-left` mais grossa) (DSY-22)
  - Evidence: `app/assets/stylesheets/components.css:4-21` (`border: 1px solid` em volta toda); `grep border-left` nos CSS → 0
- [x] `.error` com `--danger` (DSY-23); `.twda-origin-badge` com `--warning` e área ≥ 24px (DSY-24)
  - Evidence: `app/assets/stylesheets/components.css:24-26` (`ul.error` herda o recuo de lista da base); `:28-36` (1,5rem × 1,5rem)
- [x] `[aria-current="page"]` com `border-bottom: 2px solid var(--accent-primary)` e peso 600, ou seja, destaque que não depende só de cor (DSY-20)
  - Evidence: `app/assets/stylesheets/components.css:39-44`; o `Highlight` de `forced-colors` fica em `:46-51`, na mesma camada, para não ser vencido pela regra principal
- [x] Scripts e Gate Quick (N2) verdes
  - Evidence: `Gate: T5 | base 8277462 | required N2 | executed N2` (Quick): 49 runs, 500 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 49. Scripts: `outline` 0, `font-size` px em `app/assets` 0, dependências 0
- [x] **Build (N3) verde** (fim da fase)
  - Evidence (2026-12-13, T13): a falha abaixo foi resolvida por `44fabd3` (`chore(deps)`, atualiza `image_processing` e `websocket-driver`). `bin/ci` passa desde então: `Gate: T10 | base f15f9ae + T10 | required N3 | executed N3` EXIT=0 (956 runs) e `Gate: T13 | base 8c009b6 + lote T13 | required N3 | executed N3` EXIT=0 (956 runs, 6387 assertions, 0 failures, 0 errors, 0 skips; `bin/bundler-audit` verde). O código da Phase 1 está contido nessas árvores
  - Evidence original: `Gate: T5 | base 8277462 + components.css | required N3 | executed N3`: `bin/ci` EXIT=1 (PARTIAL). Setup, rubocop, importmap audit, brakeman (0 warnings), `bin/rails test` (933 runs, 5508 assertions, 0 failures, 0 errors, 0 skips) e seeds passaram. Falhou só `bin/bundler-audit`: avisos novos da base de vulnerabilidades sobre `image_processing 1.14.0` (GHSA-jm85-wxjw-3vv5, GHSA-v99p-m5vm-fqqc) e `websocket-driver 0.8.2` (CVE-2026-140015, GHSA-pf93-24xc-xgxc). O `Gemfile.lock` é idêntico ao de `main`: a falha é preexistente e atualizar gem está fora do escopo. Decisão do usuário pendente

**Tests**: unit + script (grep)
**Gate**: Quick (N2) + Build (N3)

**Commit**: `feat(design-system): estilizar flash, erro, selo e item atual`

---

### Phase 2: Markup de acessibilidade

**Role**: Designer

```
T6 → T7 → T8 → T9
```

#### T6: Layout com idioma, atalho, `main`, navegação e flash

**What**: Aplicar ao layout o markup da seção "Layout" de `design.md`: `lang="pt-BR"`, atalho, `nav` rotulado com "VTES" primeiro, `main_nav_link` com `aria-current`, `main#conteudo` e flash com classes. Inclui as chaves `skip_link`/`nav_label` e o teste de markup novo.
**Where**: `app/views/layouts/application.html.erb`
**Also**: `app/helpers/application_helper.rb` (`main_nav_link`), `config/locales/pt-BR.yml`, `test/integration/design_system_markup_test.rb` (novo)
**Depends on**: T5
**Reuses**: `sign_in_as`, `t("app.name")`, `current_page?`
**Requirement**: DSY-03, DSY-10, DSY-19, DSY-20, DSY-21, DSY-22, DSY-28, DSY-29

**Tools**:
- MCP: NONE
- Skill: `impeccable` (craft-floor), `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Tests: `html[lang=pt-BR]` num GET anônimo e num autenticado (DSY-10)
  - Evidence: `test/integration/design_system_markup_test.rb:27` (anônimo, `/`) e `:31` (autenticado, `/decks`); `app/views/layouts/application.html.erb:2`
- [x] Tests: `body > nav` existe; o primeiro `body > nav a` tem o texto "VTES" e `href=root_path`; os links atuais vêm na mesma ordem (DSY-19)
  - Evidence: `test/integration/design_system_markup_test.rb:37` (`body > nav`, 1) e `:39`/`:44` (lista exata `[texto, href]` anônima e autenticada, com `t("app.name")`→`root_path` primeiro); `app/views/layouts/application.html.erb:28-34`
- [x] Tests: para cada link da nav principal (VTES, Catálogo, Decks vencedores, Minha coleção, Meus decks), o GET na rota dá exatamente 1 `body > nav a[aria-current=page]` com o `href` certo; em `/decks/:id`, nenhum (DSY-20)
  - Evidence: `test/integration/design_system_markup_test.rb:53-54` (1 `a[aria-current]` e ele é o do `href`/texto da rota, nos 5 links) e `:64` (`/decks/:id` → 0); helper `app/helpers/application_helper.rb:3-5` (`current_page?`)
- [x] Tests: `main#conteudo` aparece uma vez; o primeiro `a`/`button`/campo do `body` é `a[href="#conteudo"]` com o texto do locale (DSY-21)
  - Evidence: `test/integration/design_system_markup_test.rb:71-75` (primeiro focável de `body *` é `a`, `#conteudo`, texto `layouts.application.skip_link`; `main#conteudo` 1×, com o `h1` da página dentro)
- [x] Tests: `div.flash.flash--alert` e `div.flash.flash--notice` com o texto exato e sem `[style]`; as 12 asserções `assert_select "div", …` passam sem mudança (DSY-22)
  - Evidence: `test/integration/design_system_markup_test.rb:82-84` (alerta de login inválido, texto exato, `[style]` 0) e `:91-93` (aviso de `passwords#create`); flash dentro de `main` em `app/views/layouts/application.html.erb:36-37`. As 12 asserções seguem verdes na suíte Full
- [x] Tests: `body > nav[aria-label]` igual ao locale (DSY-29); `link[rel=stylesheet]` presente (DSY-03)
  - Evidence: `test/integration/design_system_markup_test.rb:38` (`layouts.application.nav_label`) e `:99` (`head link[rel=stylesheet]`); chaves em `config/locales/pt-BR.yml:13-14`
- [x] Test Contract intacto: `git diff main -- test/controllers test/helpers` vazio (DSY-28)
  - Evidence: `git diff main --stat -- test/controllers test/helpers | wc -l` → 0
- [x] Scripts e Gate Full (N2) verdes; contagem ≥ base
  - Evidence: `Gate: T6 | base 44fabd3 | required N2 | executed N2` (Full): 941 runs, 5549 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 933 runs (N3 da T5). Scripts: `style[=:]` 13 (os 13 das views, alvo da T8; os 2 do layout saíram), `outline` 0, `font-size` px 5 preexistentes em `public/*.html:24` (T10), dependências: diff contra `44fabd3` vazio (o diff contra `main` é só o `chore(deps)` 44fabd3, autorizado pelo usuário, sem gem nova); `bin/rubocop` sem ofensas

**Tests**: integration
**Gate**: Full (N2)

**Commit**: `feat(design-system): marcar idioma, atalho, main e navegação atual no layout`

---

#### T7: Rótulos dos `nav` das views e aba atual

**What**: Dar `aria-label` vindo do locale aos 7 `nav` das views (tabela "Navegações com `aria-label`" de `design.md`; `collection_imports/show` tem dois) e `aria-current="page"` ao `<strong>` da aba Cripta/Biblioteca atual.
**Where**: `app/views/cards/index.html.erb`
**Also**: `app/views/cards/_results.html.erb`, `app/views/collections/show.html.erb`, `app/views/collection_imports/show.html.erb`, `app/views/deck_suggestions/show.html.erb`, `app/views/twda_decks/index.html.erb`, `config/locales/pt-BR.yml`, `test/integration/design_system_markup_test.rb`
**Depends on**: T6
**Reuses**: lista mínima de páginas da `coverage-matrix.md`
**Requirement**: DSY-20, DSY-28, DSY-29

**Tools**:
- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Tests: nas 7 views com `nav` (com paginação visível onde ela existe), todo `nav` tem `aria-label` não vazio, igual ao locale, e os rótulos da mesma página são distintos (DSY-29)
  - Evidence: são **8 `nav` no total** (o do layout, da T6, mais 7 em 6 views: `collection_imports/show` tem dois), divergência da spec ("7") corrigida a pedido do Orquestrador. `test/integration/design_system_markup_test.rb:116-120` (`assert_nav_labels`: a lista de `aria-label` de todos os `nav` da página, em ordem, é igual à do locale, sem vazio nem repetido), usada em `:145` (catálogo: principal, abas, paginação), `:153` (coleção), `:163` (prévia: filtro e paginação), `:173` (sugestões), `:186` (TWDA); paginação forçada por `stub_const(…, :PER_PAGE, 1)`. Views: `cards/index.html.erb:4`, `cards/_results.html.erb:28`, `collections/show.html.erb:48`, `collection_imports/show.html.erb:30,40`, `deck_suggestions/show.html.erb:122`, `twda_decks/index.html.erb:85`
- [x] Tests: as chaves de rótulo em `pt-BR.yml` têm valores distintos (DSY-29)
  - Evidence: `test/integration/design_system_markup_test.rb:138-142` (as 8 chaves de `NAV_LABEL_KEYS`, presentes e distintas); `config/locales/pt-BR.yml:14,255,293,342,411,485-486,601`
- [x] Tests: em `cards#index`, `nav strong[aria-current=page]` só na aba do parâmetro atual (Cripta e Biblioteca), e nenhum `a[aria-current]` nas abas (DSY-20)
  - Evidence: `test/integration/design_system_markup_test.rb:202-204` (sem parâmetro → Cripta; `kind=library` → Biblioteca; 1 `strong[aria-current=page]` com o texto da aba, 0 `a[aria-current]`); `app/views/cards/index.html.erb:7` (`tag.strong(…, aria: { current: "page" })`)
- [x] `cards_controller_test.rb:109-110`, `deck_suggestions_controller_test.rb:221-228` e `twda_decks_controller_test.rb:146` passam sem mudança (DSY-28)
  - Evidence: `git diff main --stat -- test/controllers test/helpers | wc -l` → 0; verdes na suíte Full abaixo
- [x] Scripts e Gate Full (N2) verdes; contagem ≥ base
  - Evidence: `Gate: T7 | base f5513ad | required N2 | executed N2` (Full): 948 runs, 5574 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 941. Scripts: `style[=:]` 13 (T8), `outline` 0, dependências (contra `44fabd3`) 0; `bin/rubocop` sem ofensas

**Tests**: integration
**Gate**: Full (N2)

**Commit**: `feat(design-system): nomear as navegações e marcar a aba atual`

---

#### T8: Estilos inline de erro viram `.error`

**What**: Trocar os 13 `style="color:red"` / `style: "color:red"` das views por `class="error"` / `class: "error"`, sem mudar elemento, papel nem texto (lista em `design.md`, "Classe de erro").
**Where**: `app/views/cards/_search_form.html.erb`
**Also**: `registrations/new`, `twda_deck_copies/new`, `twda_decks/index`, `decks/_form`, `decks/show`, `cards/_deck_form`, `cards/_printings`, `collection_items/edit`, `collection_imports/new`, `collection_imports/show`, `deck_imports/new`, `deck_imports/preview` (todos em `app/views/`), `test/integration/design_system_markup_test.rb`
**Depends on**: T7
**Reuses**: `.error` da T5
**Requirement**: DSY-23, DSY-28

**Tools**:
- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] `grep -rnE 'style[=:]' app/views app/helpers` → 0 linhas (DSY-23)
  - Evidence: `grep -rnE 'style[=:]' app/views app/helpers | wc -l` → 0; os 13 viraram `class="error"`/`class: "error"` sem mudar elemento, papel nem texto (`git diff b6664e1 --stat -- app/views` → 13 arquivos, 13+/13−)
- [x] Tests: `assert_select "[style]", 0` em cada GET da lista mínima; pelo menos um erro renderizado (busca inválida de `cards#index`) traz `p.error[role=alert]` (DSY-23)
  - Evidence: `test/integration/design_system_markup_test.rb:273` (`[style]` 0 em cada página do `tour`, `:260`) e `:277` (26 páginas: a lista mínima da `coverage-matrix.md`, mais `confirmations#new`, `passwords#edit`, `decks#edit`, `twda_deck_copies#new`, `home` e `accounts`, cada uma com `assert_response :success`); `:283` (regex inválida → 1 `p.error[role=alert]`)
- [x] Asserções `[role=alert]` de `cards`, `twda_decks` e `twda_deck_copies` passam sem mudança (DSY-28)
  - Evidence: `git diff main --stat -- test/controllers test/helpers | wc -l` → 0; verdes na suíte Full abaixo
- [x] Scripts e Gate Full (N2) verdes; contagem ≥ base
  - Evidence: `Gate: T8 | base b6664e1 | required N2 | executed N2` (Full): 950 runs, 5628 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 948. Scripts: `style[=:]` 0, `outline` 0, dependências (contra `44fabd3`) 0; `bin/rubocop` sem ofensas

**Tests**: integration + script (grep)
**Gate**: Full (N2)

**Commit**: `refactor(design-system): trocar o vermelho inline pela classe de erro`

---

#### T9: Botão primário no envio principal

**What**: Aplicar `class: "button--primary"` aos envios marcados como "primário" na tabela "Botão primário" de `design.md`, e a nenhum outro.
**Where**: `app/views/sessions/new.html.erb`
**Also**: `registrations/new`, `passwords/new`, `passwords/edit`, `confirmations/new`, `cards/_search_form`, `cards/_deck_form`, `collection_items/edit`, `collection_imports/new`, `collection_imports/show`, `decks/_form`, `deck_imports/new`, `deck_imports/preview`, `twda_decks/index`, `twda_deck_copies/new` (todos em `app/views/`), `test/integration/design_system_markup_test.rb`
**Depends on**: T8
**Reuses**: `.button--primary` da T4
**Requirement**: DSY-16, DSY-28

**Tools**:
- MCP: NONE
- Skill: `impeccable` (craft-floor), `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Tests: `assert_select ".button--primary", maximum: 1` em cada GET da lista mínima; `count: 1` nas páginas marcadas "primário" (DSY-16). Em `cards#show`, o formulário de `_deck_form` só aparece com usuário autenticado **e com pelo menos um deck** (`cards/_deck_form.html.erb:4-6`). O teste cria esse deck para afirmar `count: 1`, e afirma `count: 0` para o visitante e para quem não tem deck
  - Evidence: `test/integration/design_system_markup_test.rb:298` (`minimum: 0, maximum: 1` em cada uma das 26 páginas do `tour`) e `:299` (`count: 1` nas páginas com formulário principal, `count: 0` nas de `WITHOUT_PRIMARY`, `:289`); `cards#show` com deck dentro do `tour` (1), e `:317-330` (visitante 0, usuário sem deck 0, com deck 1 no `form[action=/deck_cards]`). Markup: 15 envios em `app/views` (tabela "Botão primário" de `design.md`)
- [x] Tests: `count: 0` em `decks#show`, `collections#show` e `deck_suggestions#show` (painel do frame); em `deck_imports#preview`, o primário é o de confirmar (DSY-16, edge case)
  - Evidence: `test/integration/design_system_markup_test.rb:289-291` (as três em `WITHOUT_PRIMARY`, afirmadas `count: 0` em `:299`; `:304` garante que todas foram visitadas) e `:314` (`input.button--primary[type=submit][formaction=confirm_deck_import_path]`); `app/views/deck_imports/preview.html.erb:66`
- [x] Test Contract intacto (DSY-28)
  - Evidence: `git diff main --stat -- test/controllers test/helpers | wc -l` → 0
- [x] Scripts e Gate Full (N2) verdes; **Build (N3) verde** (fim da fase)
  - Evidence: `Gate: T9 | base 2177e5c | required N2 | executed N2` (Full): 953 runs, 5793 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 950. `Gate: T9 | base 2177e5c + T9 | required N3 | executed N3`: `bin/ci` EXIT=0 (setup, rubocop, bundler-audit, importmap audit, brakeman, 953 runs/5793 assertions sem falha, seeds), árvore igual antes e depois. Scripts: `style[=:]` 0, `outline` 0, dependências (contra `44fabd3`) 0; `bin/rubocop` sem ofensas

**Tests**: integration
**Gate**: Full (N2) + Build (N3)

**Commit**: `feat(design-system): destacar o envio principal de cada página`

---

### Phase 3: Páginas estáticas

**Role**: Designer

```
T10
```

#### T10: Tokens e base nas páginas `public/*.html`

**What**: Substituir o conteúdo do `<style>` das 5 páginas pela cópia dos tokens e da base escura, conforme "Páginas estáticas" de `design.md`. Estender o teste de contraste às 5 cópias, com a guarda de paridade, e o teste de markup a um 404 real.
**Where**: `public/404.html`
**Also**: `public/400.html`, `public/406-unsupported-browser.html`, `public/422.html`, `public/500.html`, `test/integration/design_tokens_contrast_test.rb`, `test/integration/design_system_markup_test.rb`
**Depends on**: T3
**Reuses**: `with_production_error_pages`; `tokens.css` e `base.css`
**Requirement**: DSY-05, DSY-30

**Tools**:
- MCP: NONE
- Skill: `impeccable` (craft-floor), `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Tests: os pares obrigatórios passam no `<style>` de cada uma das 5 páginas (DSY-05)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:149-160` (os 8 × 4 pares de `REQUIRED_PAIRS`, com mínimo e tolerância de 0,01, mais `--text-on-accent` sobre o acento, lidos do `<style>` de cada página de `PUBLIC_PAGES`, `:143`). Discriminação conferida: `--text-muted: #71717a` numa cópia de `500.html` derruba este teste e o de paridade (2 falhas), arquivo restaurado byte a byte
- [x] Tests: o `:root` de cada página tem os mesmos pares nome→valor de cor que `tokens.css` (guarda de deriva, AD-021)
  - Evidence: `test/integration/design_tokens_contrast_test.rb:166` (cada cor de `COLORS`) e `:167` (o mapa inteiro de tokens igual ao de `tokens.css`)
- [x] Tests: com `with_production_error_pages`, um GET 404 traz o `<style>` com `--bg-canvas` (DSY-30)
  - Evidence: `test/integration/design_system_markup_test.rb:337-346` (`/decks/0` → 404 estático: `html[lang=en]`, `svg #error-id`, `--bg-canvas: #0d0d0e;` no `head style`, texto em inglês intacto)
- [x] `git diff main -- public/` sem nenhuma linha alterada fora de `<style>…</style>`; texto e `lang="en"` intactos (DSY-30)
  - Evidence: para cada `public/*.html`, `diff` entre `git show main:<f>` e o arquivo, ambos com o miolo de `<style>…</style>` removido por `sed`, sai vazio (5/5 "identical"); `grep -c 'lang="en"'` → 1 em cada. O conteúdo do `<style>` foi substituído por inteiro: tokens (cópia do `:root` de `tokens.css`), `color-scheme: dark`, `body` com `--bg-canvas`/`--text-primary`/`--font-sans`, layout com tokens, `#error-id` em `--accent-primary`, `#error-description` em `--text-primary`, foco, `forced-colors` e `prefers-reduced-motion` (`public/404.html:13-191`)
- [x] Scripts e Gate Full (N2) verdes; **Build (N3) verde** (fim da fase)
  - Evidence: `Gate: T10 | base f15f9ae | required N2 | executed N2` (Full): 956 runs, 6387 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; base 953. `Gate: T10 | base f15f9ae + T10 | required N3 | executed N3`: `bin/ci` EXIT=0 (todas as etapas verdes, 956 runs), árvore igual antes e depois. Scripts: `outline` 0, `font-size` px 0 (os 5 de `public/*.html:24` saíram), `style[=:]` 0, dependências (contra `44fabd3`) 0

**Tests**: unit + integration
**Gate**: Full (N2) + Build (N3)

**Commit**: `feat(design-system): aplicar o tema escuro às páginas de erro estáticas`

---

### Phase 4: Detector

**Role**: Designer

```
T11
```

#### T11: Rodar `impeccable detect` e corrigir o mecânico

**What**: Rodar `impeccable detect --json` uma vez sobre a UI alterada, corrigir os achados mecânicos e registrar os restantes para a revisão de acabamento (T13).
**Where**: `app/assets/stylesheets/base.css`
**Also**: alvos do detector: `app/assets/stylesheets/`, `app/views/layouts/application.html.erb`, as views das T7–T9 e `public/*.html`. Arquivos corrigidos conforme os achados.
**Depends on**: T10
**Reuses**: craft-floor
**Requirement**: DSY-12, DSY-17, DSY-18

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] Saída JSON do detector salva fora do repositório (scratchpad), com o comando e o sha no Evidence
  - Evidence: sha `a96634d`; comando `impeccable detect --json app/assets/stylesheets app/views/layouts/application.html.erb app/views public/400.html public/404.html public/406-unsupported-browser.html public/422.html public/500.html` (launcher da skill v4.13.14, configuração do projeto aplicada, sem ignores), EXIT=0, stderr vazio; saída `detect-a96634d.json` no scratchpad da sessão = `[]` (0 achados). Calibração à parte, com `--no-config` em arquivos descartáveis do scratchpad: um `border-left` de 4px em caixa arredondada é apontado (`side-tab`) em `.css`, `.html.erb` e `.html`, então a varredura lê os três formatos. A calibração de diretório mostrou que o modo diretório pula `.erb` (só `.css` e `.html`), por isso a varredura foi repetida com a lista explícita: `impeccable detect --json $(git ls-files 'app/views/*.erb') app/assets/stylesheets/*.css public/{400,404,406-unsupported-browser,422,500}.html` (45 ERB, 5 CSS, 5 HTML; sha `f0adabb`, mesmo código de `a96634d`), EXIT=0, saída `detect-files-f0adabb.json` = `[]` (0 achados)
- [x] Cada achado classificado: corrigido (arquivo:linha), aceito com motivo (por exemplo, "⚠" fixado pelo Test Contract) ou passado à T13
  - Evidence: nenhum achado a classificar. Passam à T13, como pontos de olhar (não achados): o glifo "⚠" do selo (fixado pelo Test Contract) e a barra inferior de `aria-current` (`components.css:39-44`), que fica num link da nav, não numa caixa arredondada
- [x] Se o detector pedir download, instalação ou hook: parar e registrar a pergunta, sem executar
  - Evidence: não pediu. Rodou com o motor já instalado; nenhum hook habilitado (`impeccable hooks trust` não foi executado)
- [x] Com correção: Scripts, Gate Full (N2) e **Build (N3)** verdes. Sem correção: só o registro, sem commit
  - Evidence: sem correção, nenhum arquivo de código mudou. O N3 da fase vale o da T10 sobre o mesmo código (`bin/ci` EXIT=0, 956 runs). O registro entrou num commit `docs` só com `tasks.md` e o Status de DSY-17/DSY-18 na `spec.md`, para não deixar a árvore suja (desvio do "sem commit"). `Gate: T11 | base a96634d | required Docs | executed Docs`: `validate_spec.py --strict` e `validate_tasks.py --strict` com 0 erros e 0 avisos, EXIT=0

**Tests**: script (detector) + integration
**Gate**: Full (N2) + Build (N3)

**Commit**: `fix(design-system): corrigir os achados do detector de design`. Só existe se houver correção.

---

### Phase 5: Verificação visual

**Role**: Validador

```
T12
```

#### T12: Capturas de DSY-60 sobre `vtes_design_review`

**What**: Criar o banco descartável `vtes_design_review`, populá-lo, subir o servidor apontado para ele, fazer as capturas da tabela abaixo, anexá-las ao `validation.md` e apagar o banco.
**Where**: `.specs/features/design-system/validation.md`
**Also**: capturas em `.impeccable/review/` (versionamento: pergunta P4); `desktop.png` e `mobile.png` são cópias de `catalogo-1440-normal` e `catalogo-390-normal`, para a T13
**Depends on**: T11
**Reuses**: padrão de banco descartável da medição T12 de `usability-adjustments` (STATE.md); `bin/rails catalog:import`, `bin/rails twda:import FILE=…`
**Requirement**: DSY-27, DSY-28, DSY-60, DSY-61, DSY-62

**Pré-requisito (DSY-62):** os caminhos do ZIP da VEKN e do `twda.json` (pergunta P1). Sem eles, registrar o pedido no `validation.md`, marcar DSY-60 como pendente e encerrar a tarefa sem bloquear as outras.

**Roteiro (DSY-61):**
1. `createdb vtes_design_review` e conferir `psql -d vtes_design_review -c 'select current_database()'`.
2. **Todo** comando Rails leva as variáveis na própria linha, sem depender de `export` anterior: `env DATABASE_URL=postgres:///vtes_design_review PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root bin/rails …`.
3. **Guarda antes de qualquer escrita.** O primeiro comando Rails é `… bin/rails runner 'db = ActiveRecord::Base.connection.current_database; abort("wrong db: #{db}") unless db == "vtes_design_review"; puts db'`. Ele precisa imprimir `vtes_design_review`, e a saída vai para o Evidence. Sem essa saída, nada de `db:schema:load`: um `schema:load` sem `DATABASE_URL` apagaria `vtes_development`.
4. Schema e dados, um comando por vez, todos na forma do passo 2: `db:schema:load`, `catalog:import`, `twda:import FILE=…`, mais um usuário confirmado, uma coleção com itens e um deck com cartas criados por `runner`.
5. Servidor com o mesmo `env DATABASE_URL=…` inline, numa porta livre. Antes da primeira captura, repetir a guarda do passo 3.
6. Ao final, parar o servidor e rodar `dropdb vtes_design_review`; registrar a remoção.

**Lista de capturas.** É a única parte que uma decisão futura muda: cada linha é uma captura, e mudar a decisão só acrescenta ou tira linhas.

| Tela (rota) | Largura | Estado | Origem |
| ----------- | ------- | ------ | ------ |
| catálogo (`/cards`, com resultados) | 1440, 390 | normal, foco | DSY-60 |
| carta (`/cards/:id`) | 1440, 390 | normal, foco | DSY-60 |
| coleção (`/collection`, com itens) | 1440, 390 | normal, foco | DSY-60 |
| deck (`/decks/:id`, frame de sugestões carregado) | 1440, 390 | normal, foco | DSY-60 |
| sugestões (`/decks/:id/suggestions`) | 1440, 390 | normal, foco | DSY-60 |
| TWDA (`/twda`) | 1440, 390 | normal, foco | DSY-60 |
| login (`/session/new`) | 1440, 390 | normal, foco | DSY-60 |
| erro (`/404.html`) | 1440, 390 | normal, foco | DSY-60 |
| as 8 telas acima | 320 | normal | Q4 da verificação = A |
| login: botão primário | 1440 | hover | Q4 da verificação = A |
| deck: botão secundário "Alterar" | 1440 | hover | Q4 da verificação = A |
| catálogo: link de carta na tabela | 1440 | hover | Q4 da verificação = A |
| login: campo de e-mail | 1440 | hover | Q4 da verificação = A |
| login, catálogo | 1440 | `forced-colors: active` normal e com foco num campo | Q4 da verificação = A |

O total é 48 capturas: 32 de base, 8 em 320px, 4 de hover e 4 de forced-colors. Nome de arquivo: `<tela>-<largura>-<estado>.png`. O estado "foco" é obtido por teclado (Tab), nunca por clique. Toda captura é aberta e conferida antes de ser listada (new-work §7: sem região preta, sem estado meio carregado).

**Tools**:
- MCP: NONE
- Skill: `orca-cli` (navegador do Orca) ou navegador local, `tlc-spec-driven`

**Done when**:
- [x] `validation.md` lista cada captura por tela × largura × estado, com o banco usado (DSY-60)
  - Evidence: `validation.md`, seção "T12", tabelas de capturas: 48 da lista, mais 2 extras do frame de sugestões do deck, sobre `vtes_design_review`, HEAD `76d9f8f`
- [x] Evidência de `psql … current_database()` e da guarda `runner` (passo 3, antes do `schema:load` e antes das capturas) imprimindo `vtes_design_review`, do `DATABASE_URL` inline do servidor e de `dropdb`; nenhuma conexão a `vtes_development` (DSY-61)
  - Evidence: `validation.md`, bloco "Evidence (DSY-61)". Pela decisão P1 do usuário, o banco veio de clone (`createdb -T vtes_development`), então não houve `schema:load`. A guarda rodou antes do seed e antes das capturas, e `pg_stat_activity` não mostrou nenhuma conexão em `vtes_development`
- [x] Sem os caminhos: pedido registrado e DSY-60 marcado pendente (DSY-62)
  - Evidence: não se aplica. Com o clone (P1), o ZIP e o `twda.json` deixam de ser necessários, e DSY-60 foi executado
- [x] Nas capturas de 320px, só tabela rola na horizontal, e só dentro de `main` (DSY-27); nome longo quebra na célula (DSY-28, edge case)
  - Evidence: `validation.md`, "DSY-27 e DSY-28 em 320px": `scrollWidth` = 320 nas 8 telas, o único contêiner que rola é `main`, e não há transbordo fora de `table`. O nome de 44 caracteres quebra na célula em `colecao-320-normal.png`
- [x] Gate Docs verde
  - Evidence: `Gate: T12 | base 76d9f8f | required Docs | executed Docs`: `validate_spec.py --strict` e `validate_tasks.py --strict` com 0 erros e 0 avisos, EXIT=0. Achados para o Designer: A1, M1–M5 e B1–B5 em `validation.md`

**Tests**: manual (DSY-60)
**Gate**: Docs

**Commit**: `docs(design-system): registrar as capturas da verificação visual`

---

### Phase 6: Acabamento e documentação do sistema

**Role**: Designer

```
T13 → T14
```

#### T13: Revisão de acabamento impeccable

**What**: Acionar o finish reviewer (`impeccable-finish-reviewer`, contexto novo, sem histórico) com o pedido original, as respostas Q0–Q9 e Q4 da verificação, o direction contract, os achados restantes da T11, `desktop.png`/`mobile.png` e as capturas da T12, e o caminho do craft-floor. Agir pela disposição: `ship`, `fix`, `rebuild` ou `recapture`.
**Where**: `.specs/features/design-system/validation.md`
**Also**: com `fix`: um lote de correções nos arquivos CSS e views apontados, mais a recaptura das linhas afetadas da tabela da T12 pelo Validador
**Depends on**: T12 (fase anterior)
**Reuses**: new-work §7
**Requirement**: DSY-60

**Tools**:
- MCP: NONE
- Skill: `impeccable`, `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:
- [x] A disposição do revisor e os achados ficam registrados no `validation.md`, sem suavização
  - Evidence: `.specs/features/design-system/validation.md:181-189` (fix → fix → ship) e `:191-210` (veredito por achado, incluindo os não resolvidos B4, B5 e N1)
- [x] Com `fix`: lote único, Gate Full (N2) e Build (N3) verdes, recaptura das linhas afetadas e veredito do mesmo revisor por achado (resolvido, parcial ou não resolvido). O orçamento é de duas rodadas; depois disso, a decisão é do usuário
  - Evidence: lote único no commit `0f02290`. As duas rodadas de correção ficaram dentro do orçamento e terminaram com ship do mesmo revisor (`validation.md:181-189`). As 8 telas foram recapturadas em `.impeccable/review/t13/` (`validation.md:229-235`), com a prova do A1 em 390 e 320 em `validation.md:212-227`
- [x] Revisor substituído por passe local (sem subagente): declarado numa linha
  - Evidence: não se aplica. O revisor rodou como subagente novo, sem histórico (`validation.md:177`)
- [x] Gate Docs verde (sem correção) ou Full + Build (com correção)
  - Evidence: `Gate: T13 | base 8c009b6 | required N2+N3 | executed N2+N3`. Full: 956 runs, 0 failures, EXIT=0. `bin/ci`: EXIT=0 (`validation.md:276-282`). Docs: `validate_spec`/`validate_tasks --strict` com 0 erros

**Tests**: manual (DSY-60) + integration (só com `fix`)
**Gate**: Docs; Full (N2) + Build (N3) se houver `fix`

**Commit**: `docs(design-system): registrar a revisão de acabamento`. Com `fix`, antes vem `fix(design-system): aplicar as correções da revisão de acabamento`.

**Adendo T13b (autorizado pelo usuário, fora do plano original, sem requisito novo):** duas correções extras depois da T13, atribuídas ao Designer.
- N1: subpáginas marcam a seção na navegação principal. `main_nav_link` mantém `aria-current="page"` na página exata e passa a dar `aria-current="true"` ao link cujo caminho é prefixo de `request.path` seguido de `/`. A raiz fica de fora (`app/helpers/application_helper.rb:4-9`). O destaque de 2px vale para os dois valores (`components.css:39,47`). Por isso `/cards/:id` marca Catálogo, e `/decks/:id` e `/decks/:id/suggestions` marcam Decks. O mesmo prefixo agora marca de propósito `/twda/:id`, `/decks/new` e `/collection/import`. Isso supera a nota de "falso positivo de prefixo" do `design.md:204,348`. O teste "subpágina não marca nada" foi substituído, com autorização do usuário, porque afirmava o comportamento contrário. Ver `test/integration/design_system_markup_test.rb:60-84`. Commit `7e6953d`.
- Rótulos visíveis em `passwords/new` e `passwords/edit` no padrão do login (M1). Usam as strings pt-BR existentes e mantêm for/id e placeholders (`app/views/passwords/new.html.erb:4`, `edit.html.erb:4,6`). Teste em `design_system_markup_test.rb:366-379`. Commit `17f9c41`.
- Gates: ver `validation.md`, seção "Adendo T13b".

---

#### T14: Escrever `DESIGN.md` a partir do sistema construído

**What**: Gerar `DESIGN.md` na raiz, no modo scan de `reference/document.md`: frontmatter com tokens reais, as oito seções na ordem canônica e o sidecar `.impeccable/design.json` (foco, movimento e `forced-colors`, que não cabem nas 8 props). Usar as respostas qualitativas do usuário (pergunta P3).
**Where**: `DESIGN.md`
**Also**: `.impeccable/design.json`
**Depends on**: T13
**Reuses**: `tokens.css`, `base.css`, `controls.css`, `components.css`; `PRODUCT.md` (Brand Commitments)
**Requirement**: impeccable new-work §5/§7 (fora dos DSY; a spec adia o `DESIGN.md` para o fim)

**Tools**:
- MCP: NONE
- Skill: `impeccable` (`document`), `tlc-spec-driven`

**Done when**:
- [x] Frontmatter só com tokens usados: cores com hex de `tokens.css`, tipografia por papel, raio, espaço e `button-primary`/`button-primary-hover`/`button-secondary`
  - Evidence: `DESIGN.md:1-106`. As 16 cores conferidas por script contra `tokens.css`, com 0 divergências. Os raios saíram sem `md`, `xl` e `pill`, e `--border-focus` ficou de fora, porque nenhum CSS os usa. Além dos três pedidos, os componentes incluem `button-secondary-hover`, `input`, `flash` e `nav-bar`, todos em uso
- [x] Corpo com Overview, Colors, Typography, Layout, Elevation & Depth ("plano, camadas por borda"), Shapes, Components e Do's and Don'ts, em pt-BR
  - Evidence: `DESIGN.md:111,128,159,177,186,193,197,225`, nas 8 seções e na ordem canônica. Elevation abre com "Plano, camadas por borda" (`DESIGN.md:188`)
- [x] `.impeccable/design.json` presente; nenhum valor diverge de `tokens.css`
  - Evidence: `.impeccable/design.json` com `colorMeta` das 16 cores (canônico + token + rampa de 8 passos), foco, movimento, `forced-colors`, breakpoint e 8 componentes `ds-`. Script: todo hex fora das rampas pertence a `tokens.css`, e o único `rgba` é `--accent-subtle`. A narrativa foi extraída de `DESIGN.md` por script, sem reescrita
- [x] P3 respondida pelo usuário no UAT (2026-12-14): linguagem proposta aceita como está
  - Evidence: o Orquestrador da demanda trocou a parada por uma proposta. O Designer propôs a linguagem qualitativa: nome-guia "A Bancada de Montagem", nomes das cores (Grafite Noturno… Âmbar de Aviso) e a filosofia "plano, camadas por borda". O usuário revisa no UAT. A pendência está marcada no próprio `DESIGN.md:109` e continua aberta até essa revisão. Os tokens não dependem dela
- [x] Gate Docs verde
  - Evidence: `validate_spec.py`/`validate_tasks.py --strict` com 0 erros; YAML do frontmatter carregado sem erro

**Tests**: doc-checks
**Gate**: Docs

**Commit**: `docs(design-system): documentar o design system em DESIGN.md`

---

### Phase 7: Decisões de arquitetura

**Role**: Orquestrador (a spec atribui o registro das AD em `STATE.md` ao Orquestrador)

```
T15
```

#### T15: Registrar AD-017..AD-021 e o Handoff em `STATE.md`

**What**: Acrescentar a `## Decisions` as cinco AD de "Candidatas a AD" de `design.md`, com decisão, motivo e custo de reverter, e atualizar `## Handoff` com fase, commits, gates e riscos residuais (24×24 e movimento sem captura, aceitos pelo usuário).
**Where**: `.specs/STATE.md`
**Depends on**: T14
**Reuses**: formato das AD-001..AD-016
**Requirement**: AD-cand-1..4 da spec e AD-021 do design (sem DSY)

**Tools**:
- MCP: NONE
- Skill: `tlc-spec-driven`

**Done when**:
- [x] AD-017..AD-021 em `STATE.md`, numeradas em sequência, sem alterar AD anteriores (`.specs/STATE.md:73-91`)
- [x] Handoff atualizado; nenhum push, MR ou merge registrado como feito (`.specs/STATE.md`, bloco Design system)
- [x] `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_state.py design-system` sem erros (EXIT=0, Verifier) (se aplicável) e Gate Docs verde

**Tests**: doc-checks
**Gate**: Docs

**Commit**: `docs(state): registrar as decisões do design system`

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5 → Phase 6 → Phase 7

Phase 1:  T1 → T2 → T3 → T4 → T5
Phase 2:  T6 → T7 → T8 → T9
Phase 3:  T10
Phase 4:  T11
Phase 5:  T12
Phase 6:  T13 → T14
Phase 7:  T15
```

Dependências entre fases (sem seta): T6 ← T5, T10 ← T3, T11 ← T10, T12 ← T11, T13 ← T12, T15 ← T14.

## Task Granularity Check

| Task | Scope | Status |
| ---- | ----- | ------ |
| T1 | 1 brief | ✅ |
| T2 | 1 arquivo de tokens + seu teste | ✅ |
| T3 | 1 arquivo de base (+1 linha no manifesto) | ✅ coeso |
| T4 | 1 arquivo de controles | ✅ |
| T5 | 1 arquivo de componentes | ✅ |
| T6 | layout + helper de 1 método + 2 chaves | ⚠️ coeso: o helper só existe para o layout |
| T7 | 1 atributo repetido em 7 `nav` | ⚠️ mudança mecânica única em vários arquivos |
| T8 | 1 troca mecânica em 13 views | ⚠️ mudança mecânica única |
| T9 | 1 classe em 15 envios | ⚠️ mudança mecânica única |
| T10 | 1 bloco `<style>` repetido em 5 páginas | ⚠️ mesma cópia, guardada por um teste |
| T11 | 1 rodada do detector | ✅ |
| T12 | 1 rodada de capturas | ✅ |
| T13 | 1 revisão | ✅ |
| T14 | 1 documento (+ sidecar) | ✅ |
| T15 | 1 arquivo | ✅ |

## Diagram-Definition Cross-Check

| Task | Depends On (task body) | Diagram Shows | Status |
| ---- | ---------------------- | ------------- | ------ |
| T1 | None | início da Phase 1 | ✅ |
| T2 | T1 | T1 → T2 | ✅ |
| T3 | T2 | T2 → T3 | ✅ |
| T4 | T3 | T3 → T4 | ✅ |
| T5 | T4 | T4 → T5 | ✅ |
| T6 | T5 (fase anterior) | início da Phase 2 | ✅ |
| T7 | T6 | T6 → T7 | ✅ |
| T8 | T7 | T7 → T8 | ✅ |
| T9 | T8 | T8 → T9 | ✅ |
| T10 | T3 (fase anterior) | Phase 3 | ✅ |
| T11 | T10 (fase anterior) | Phase 4 | ✅ |
| T12 | T11 (fase anterior) | Phase 5 | ✅ |
| T13 | T12 (fase anterior) | início da Phase 6 | ✅ |
| T14 | T13 | T13 → T14 | ✅ |
| T15 | T14 (fase anterior) | Phase 7 | ✅ |

## Test Co-location Validation

| Task | Code Layer Created/Modified | Matrix Requires | Task Says | Status |
| ---- | --------------------------- | --------------- | --------- | ------ |
| T1 | surface brief (doc) | doc-checks | doc-checks | ✅ OK |
| T2 | tokens CSS | unit | unit | ✅ OK |
| T3 | base CSS + manifesto | script + unit | unit + script | ✅ OK |
| T4 | controles CSS | script + unit | unit + script | ✅ OK |
| T5 | componentes CSS | script + unit | unit + script | ✅ OK |
| T6 | layout, helper, locale | integration | integration | ✅ OK |
| T7 | views, locale | integration | integration | ✅ OK |
| T8 | views | integration | integration + script | ✅ OK |
| T9 | views | integration | integration | ✅ OK |
| T10 | `public/*.html` + teste de tokens | unit + integration | unit + integration | ✅ OK |
| T11 | CSS/views (se corrigir) | integration + script | script + integration | ✅ OK |
| T12 | aparência | manual | manual | ✅ OK |
| T13 | aparência (+ CSS/views em `fix`) | manual (+ integration) | manual + integration em `fix` | ✅ OK |
| T14 | doc | doc-checks | doc-checks | ✅ OK |
| T15 | doc | doc-checks | doc-checks | ✅ OK |

## Requirement Coverage

São 29 de 29 DSY mapeados: DSY-01 (T2), 02 (T2), 03 (T2, T6), 04 (T2, T3), 05 (T2, T10), 10 (T6), 11 (T3), 12 (T3, T11), 13 (T3), 14 (T4), 15 (T4), 16 (T4, T9), 17 (T3, T11), 18 (T3, T11), 19 (T3, T6), 20 (T5, T6, T7), 21 (T3, T6), 22 (T5, T6), 23 (T5, T8), 24 (T5), 25 (T3, T4), 26 (T3), 27 (T3, T12), 28 (T6, T7, T8, T9, T12), 29 (T6, T7), 30 (T10), 60 (T12, T13), 61 (T12), 62 (T12).

## Perguntas ao usuário (nenhuma bloqueia Design, Tasks nem T1–T11)

- **P1 (bloqueia só T12):** caminhos do ZIP da VEKN e do `twda.json`. Alternativa: clonar `vtes_development` com `createdb -T`, como na medição T12 de `usability-adjustments`. Isso dispensa os arquivos e também o `db:schema:load`, a etapa mais arriscada do roteiro, porque o clone já vem com schema, catálogo e TWDA. Em troca, muda o texto de DSY-61 ("populado com o ZIP e o `twda.json`") e exige a decisão do usuário.
- **P2:** ratificar `seed: none (pinned)`, isto é, a direção fixada pelo documento sem rodada de `concept-seed`. O `context.md` já registra e a spec aprovada a aceita.
- **P3 (bloqueia só T14):** linguagem qualitativa do `DESIGN.md` (document.md, passo 3): nome-guia do sistema, nomes descritivos das cores, filosofia de elevação e de componentes.
- **P4:** versionar ou não as capturas (`.impeccable/review/*.png`) e o `.impeccable/design.json`.
- **P5:** versionar ou não o surface brief que `impeccable surface-brief write` grava em `.impeccable/`.
- **P6 (execução):** autorizar o subagente `impeccable-finish-reviewer` (T13) e o documenter (T14). Se `impeccable detect` exigir download, autorizar ou dispensar a T11.
