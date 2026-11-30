# Usability Adjustments Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implemente estas tarefas com a skill `tlc-spec-driven`: **ative-a pelo nome e siga o fluxo Execute e as Critical Rules.** Não procure os arquivos da skill pelo caminho no sistema de arquivos. A skill é a fonte da verdade do fluxo completo: ciclo por tarefa, delegação a subagentes, revisão de adequação, Verifier e sensor de discriminação.

**Se a skill não puder ser ativada, PARE e avise o usuário - não prossiga sem ela.**

---

**Spec**: `.specs/features/usability-adjustments/spec.md`
**Context**: `.specs/features/usability-adjustments/context.md`
**Design**: `.specs/features/usability-adjustments/design.md`
**Coverage**: `.specs/features/usability-adjustments/coverage-matrix.md`
**Status**: Implementada (T1–T12), aguardando validação independente. Sem push.

**Convenções (AD-007):**
- Código, rotas, tabelas, colunas e chaves I18n em inglês.
- Todo texto exibido vem de `config/locales/pt-BR.yml`, com `raise_on_missing_translations` ativo em teste.
- Duas migrações: T1 e T7.
- Sem teste de sistema em navegador (AD-014).
- Escopo só da demanda A.

**Ambiente (nunca versionado):**
- `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` exportados no shell.
- Ruby 4.0.10 via asdf (AD-008). Conferir `ruby -v` no pré-voo.
- Toda bateria roda sob `flock /tmp/vtes-test-db.lock`, com `RAILS_ENV=test` e `PARALLEL_WORKERS=2`.
- Registrar o sha e o `git status --short` antes e depois. Ninguém edita a árvore enquanto a bateria roda.

**Dimensionamento (skill `dimensionar-gate-de-testes`):**
- **N2** em toda tarefa antes do commit. Rota, view, locale ou migração sobem o N2 até a suíte inteira.
- **N3** (`bin/ci`) na última tarefa de cada fase de código (T3, T6, T9, T11) e antes do merge.
- Gate verde abaixo do nível exigido é PARTIAL.

**Testes existentes:** os testes a atualizar estão em `coverage-matrix.md`, "Testes existentes a atualizar sem enfraquecer". Eles passam a usar a preferência salva ou um `legal_groups=0` explícito, com asserções tão fortes quanto hoje. Nenhum é apagado ou pulado, e a contagem de testes não cai. Ficam protegidos STY-04, STY-08, STY-09, STY-12, SUG-04, SUG-07, SUG-08, SUG-14, G-03 e TWDA-22..24.

**Dados de teste:** cartas com `Card.create!`, decks TWDA com `Twda::Deck.create!` e linhas com `card_id: nil` no próprio teste, no padrão de `test/models/twda/deck_copy_test.rb:14`. Sem fixture nova.

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `config/ci.rb` (rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds), `test/test_helper.rb` (Minitest 6.0.6, `parallelize`, `fixtures :all`), `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md`, `.specs/features/usability-adjustments/coverage-matrix.md` (insumo do Validador, refletido aqui). Amostras: `test/models/deck/suggestions_test.rb`, `test/models/twda/deck_copy_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`, `test/controllers/decks_controller_test.rb`, `test/helpers/deck_suggestions_helper_test.rb`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Migration (`users.prioritize_style`, `deck_twda_origins`) | unit + integration | Linha existente e linha nova nascem com `true` (USA-02); FK `on_delete: :nullify` para `twda_decks` (provada pelo `Twda::Importer` real) e `:cascade` para `decks`; CHECK de contagens; `schema.rb` coerente; seeds ok | `test/models/user_test.rb`, `test/models/deck/twda_origin_test.rb`, `test/models/twda/importer_test.rb` | Gate Migration |
| Modelos/POROs (`Deck::Suggestions`, `Twda::DeckCopy`, `Deck::TextImport`, `Deck::TwdaOrigin`) | unit | Todos os ramos; 1:1 com os USA-NN da tarefa; consultas limitadas por `assert_queries_count` | `test/models/deck/*_test.rb`, `test/models/twda/*_test.rb` | `bin/rails test test/models` |
| Controllers + rotas + views + helpers | integration | Feliz + borda + erro; dono × terceiro (404) × visitante; textos pt-BR exatos; nenhuma escrita em GET | `test/controllers/*_controller_test.rb`, `test/helpers/*_test.rb` | `bin/rails test` |
| Locale pt-BR | coberto pela asserção de texto exato da tarefa que usa a chave | Chave ausente quebra o teste (`raise_on_missing_translations`) | - | gate da tarefa |
| JS Stimulus (`auto-submit`) | integration (só a marcação) | Comportamento não coberto (AD-014). A integração verifica `data-controller`/`data-action` e o botão de reserva em `<noscript>` | `test/controllers/deck_suggestions_controller_test.rb` | `bin/rails test` |
| Documentação e medição (`.specs/**`, `STATE.md`) | doc-checks | `validate_spec.py`/`validate_tasks.py --strict` sem erros | `.specs/features/usability-adjustments/` | Gate Docs |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Variáveis de ambiente exportadas no shell, nunca no repositório.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Tarefa só de PORO/modelo, sem migration, rota ou view | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models test/integration/deck_text_round_trip_test.rb` |
| Full (N2) | Tarefa com controller, rota, view, helper, JS ou locale | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Migration (N2) | Tarefa com migration/`schema.rb` | `flock /tmp/vtes-test-db.lock sh -c 'env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test && env RAILS_ENV=test bin/rails db:seed:replant'` |
| Build (N3) | Última tarefa de cada fase de código; antes do merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Só documentação (sem bateria) | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/usability-adjustments/spec.md --strict && python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_tasks.py .specs/features/usability-adjustments/tasks.md --strict` |

Relato: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, mais `runs/failures/errors/skips` e `EXIT=`. Na última tarefa de cada fase de código, rodar o N2 da tarefa e depois o N3.

---

## Execution Plan

Fases em sequência; tarefas de uma fase em ordem. São 12 tarefas em 5 fases. Lotes de fases inteiras:

| Lote | Fases | Tarefas | Papel |
| ---- | ----- | ------- | ----- |
| B1 | Phase 1 + Phase 2 | T1–T6 (6) | Desenvolvedor |
| B2 | Phase 3 + Phase 4 | T7–T11 (5) | Desenvolvedor |
| B3 | Phase 5 | T12 (1) | Arquiteto |

Cada tarefa atualiza, no próprio commit, a marcação em `tasks.md` e o Status dos seus USA-NN na rastreabilidade de `spec.md` (de `Pending` para `Implemented`).

---

## Task Breakdown

### Phase 1: Preferência de estilo

**Role**: Desenvolvedor

```
T1 → T2 → T3
```

#### T1: Coluna `users.prioritize_style`

**What**: Migração reversível `add_column :users, :prioritize_style, :boolean, null: false, default: true` e `db/schema.rb` regenerado.
**Where**: `db/migrate/20261130120000_add_prioritize_style_to_users.rb`
**Also**: `db/schema.rb`, `test/models/user_test.rb`, `test/controllers/registrations_controller_test.rb`
**Depends on**: None
**Reuses**: `raw_insert` em `test/models/user_test.rb:8`
**Requirement**: USA-01, USA-02

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: usuário criado pelo modelo nasce com `prioritize_style == true`; usuário inserido por `raw_insert`, sem a coluna, lido do banco também tem `true` (USA-02)
  - Evidence: `test/models/user_test.rb:15` (modelo) e `:21` (`raw_insert`)
- [x] Tests: o valor `false` gravado num usuário não muda o de outro (USA-01, valor por usuário)
  - Evidence: `test/models/user_test.rb:26`
- [x] Tests (integração): depois de `POST /registration` válido, o usuário criado tem `prioritize_style == true` (USA-02, "quando uma conta é criada"; no teste de `registrations_controller_test.rb:15`)
  - Evidence: `test/controllers/registrations_controller_test.rb:26`
- [x] `schema.rb` tem `t.boolean "prioritize_style", default: true, null: false` em `users` e a versão nova; `bin/rails db:rollback` e `db:migrate` em `RAILS_ENV=test` não deixam diff em `schema.rb`
  - Evidence: `db/schema.rb:343` e versão em `db/schema.rb:13`; rollback + migrate em `RAILS_ENV=test` reproduzem o mesmo dump byte a byte (`cmp`). O dump do PostgreSQL local reescreve 4 CHECKs pré-existentes (`::character varying::text`); esse ruído ficou fora do `schema.rb` versionado
- [x] Gate check passes (Migration N2); contagem de testes ≥ a da base
  - Evidence: `Gate: T1 | base 558ee1a | required N2 | executed N2` (Migration): 872 runs, 0 failures, 0 errors, 0 skips, EXIT=0; base 869 testes

**Tests**: unit + integration
**Gate**: Migration (N2)

**Commit**: `feat(suggestions): guardar por usuário a preferência de estilo`

---

#### T2: Estilo lido da preferência salva, não da URL

**What**: `Deck::Suggestions` tira `style` de `FLAGS`/`DEFAULTS`, deriva `criteria["style"]` de `@user.prioritize_style` e expõe `#filters` (`criteria.except("style")`). A view usa `filters` nos links de paginação e tira o checkbox `style` do form GET. Os testes existentes que passam `style` pela URL migram para a preferência.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `app/views/deck_suggestions/show.html.erb`, `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`
**Depends on**: T1
**Reuses**: `normalize`, `weighted?`, `results`
**Requirement**: USA-03, USA-48, USA-50, USA-52

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (modelo): preferência `true` pondera e `criteria["style"] == "1"`; preferência `false` devolve a ordem e a evidência da F5 e `"0"` (USA-03)
  - Evidence: `test/models/deck/suggestions_test.rb:539`
- [x] Tests (modelo): `"style" => "0"` com preferência `true` continua ponderado, e `"style" => "1"` com preferência `false` continua na ordem da F5. Substituem as asserções de `suggestions_test.rb:517-518` (USA-50)
  - Evidence: `test/models/deck/suggestions_test.rb:556` e `:681` (substitui as antigas asserções do parâmetro inválido)
- [x] Tests (modelo): perfil vazio com preferência `true` fica neutro, com fator 1 e ordem da F5 (USA-48, STY-04)
  - Evidence: `test/models/deck/suggestions_test.rb:577`
- [x] O helper `suggestions(params, deck)` de `suggestions_test.rb:42-43` deixa de mesclar `"style" => "0"` e passa a gravar `prioritize_style: false` no `@user`; os testes de estilo (`STYLE` em `:391`, `:471`, `:482`, `:497`, `:510`, `:521-527`) usam a preferência. Mesmas asserções, mesmo número de testes
  - Evidence: `test/models/deck/suggestions_test.rb:43` (helper sem `style`); a preferência `false` é gravada uma vez no `setup` (`:8`), e não no helper, para não pôr UPDATE dentro dos blocos que contam consultas; os testes de estilo usam `prioritize!` (`:47`)
- [x] Tests (controller): nenhum `input` com `name=style` no painel; links de paginação iguais a `deck_suggestions_path(deck, filters.merge("page" => n))` e sem `style` (USA-52); `GET` com `style=0` não altera `users.prioritize_style` (nenhuma escrita em GET). Os testes de `deck_suggestions_controller_test.rb:78-321` que passam `style:` usam `@one.update!(prioritize_style: …)`, com as mesmas asserções
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:254` (sem `input[name=style]`, paginação sem `style`) e `:271` (GET sem escrita). As asserções de marcado/desmarcado do antigo teste STY-09 voltam na T3 com `prioritize_style`
- [x] Gate check passes (Full N2)
  - Evidence: `Gate: T2 | base 121a336 | required N2 | executed N2` (Full): 877 runs, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: unit + integration
**Gate**: Full (N2)

**Commit**: `feat(suggestions): ponderar pelo estilo salvo e ignorar o style da URL`

---

#### T3: Gravar o estilo pelo painel

**What**: Rota `resource :suggestions, only: %i[show update]`, `DeckSuggestionsController#update` (404 do dono antes da escrita, `update!` da preferência, `redirect_to … status: :see_other` com `filters` e `page`), form PATCH com campos ocultos, checkbox `prioritize_style`, botão `.save_style` em `<noscript>` e controller Stimulus `auto-submit`. Chaves `.style` e `.save_style` no locale.
**Where**: `app/controllers/deck_suggestions_controller.rb`
**Also**: `config/routes.rb`, `app/views/deck_suggestions/show.html.erb`, `app/javascript/controllers/auto_submit_controller.js`, `config/locales/pt-BR.yml`, `test/controllers/deck_suggestions_controller_test.rb`
**Depends on**: T2
**Reuses**: `Current.user.decks.find`, `Deck::Suggestions#filters`
**Requirement**: USA-04, USA-51 (também USA-01 pelo fluxo completo)

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: o checkbox `prioritize_style` aparece marcado com a preferência `true` e desmarcado com `false`, com o rótulo "Priorizar meu estilo"; o form tem `data-controller="auto-submit"`, o checkbox tem `data-action="change->auto-submit#submit"` e o botão "Salvar estilo" fica dentro de `<noscript>`
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:281`
- [x] Tests: `PATCH` com `prioritize_style=0`, `section=library`, `legal_groups=0`, `owned=1` e `page=2` grava `false`, responde `303` e manda para `deck_suggestions_path(deck, section: "library", exclude_present: "1", legal_groups: "0", owned: "1", page: 2)`, sem `style`. Seguindo o redirect, o checkbox vem desmarcado e os filtros e a página continuam aplicados (USA-04, USA-51)
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:301` (página inválida em `:328`)
- [x] Tests: depois de gravar `false` no deck A, abrir o painel do deck B mostra o estilo desmarcado e a ordem da F5 (USA-01)
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:339`
- [x] Tests (CSRF, USA-04): com `ActionController::Base.allow_forgery_protection = true`, restaurado em `ensure`, um `PATCH` sem token responde 422 e `prioritize_style` fica igual. Com a proteção ainda ligada, o `GET` do painel renderiza o form com `authenticity_token`, e o `PATCH` com esse token responde 303 e grava
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:358`
- [x] Tests: `PATCH` no deck de outro usuário e num id inexistente responde 404 sem gravar; visitante vai para o login sem gravar
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:380`
- [x] Gate check passes (Full N2) e depois Build (N3, fim da Phase 1)
  - Evidence: `Gate: T3 | base eff7900 | required N2+N3 | executed N2+N3`: N2 e `bin/ci` com 883 runs, 0 failures, 0 errors, 0 skips; rubocop, bundler-audit, importmap audit, brakeman e seeds ok; EXIT=0

**Tests**: integration
**Gate**: Build (N3)

**Commit**: `feat(suggestions): gravar a preferência de estilo pelo painel`

---

### Phase 2: Filtros e pares do painel

**Role**: Desenvolvedor

```
T4 → T5 → T6
```

#### T4: Grupos legais ligados por padrão e aviso de cripta ilegal

**What**: `DEFAULTS["legal_groups"] = "1"`, memoização dos grupos atuais da cripta (`current_crypt_groups`) reaproveitada por `allowed_groups` e predicado público `#illegal_crypt_notice?`. A view exibe o aviso, que vem da chave `.illegal_crypt_notice`.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `app/views/deck_suggestions/show.html.erb`, `config/locales/pt-BR.yml`, `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`
**Depends on**: T3
**Reuses**: `allowed_groups`, `Deck::Legality.groups_legal?`
**Requirement**: USA-05, USA-06, USA-07, USA-49

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (modelo): sem o parâmetro, `criteria["legal_groups"] == "1"` e uma cripta de grupo incompatível fica fora; `ANY` continua passando (USA-05, SUG-07); `legal_groups=0` lista as duas (USA-06)
  - Evidence: `test/models/deck/suggestions_test.rb:389` (padrão `"1"`, grupo incompatível fora, `ANY` passa) e `:399` (`legal_groups=0`)
- [x] Tests (modelo): `legal_groups` inválido (`"sim"`) volta a `"1"` e devolve o conjunto filtrado. `suggestions_test.rb:338-339` é reescrito para esse resultado, e um teste separado com `"0"` cobre a lista completa. `section`, `exclude_present` e `owned` inválidos continuam voltando ao padrão (USA-49)
  - Evidence: `test/models/deck/suggestions_test.rb:389` (`"sim"`) e `:399`; demais inválidos em `:108`, `:116` e no teste de destaque desligado ou inválido (SUG-08)
- [x] Tests (modelo): `illegal_crypt_notice?` é verdadeiro com filtro ligado, cripta já ilegal e seção `all` ou `crypt`; falso em `library`, com `legal_groups=0` e com cripta legal (USA-07)
  - Evidence: `test/models/deck/suggestions_test.rb:407`
- [x] Tests (controller): o aviso "A cripta do deck já combina grupos ilegais; nenhuma carta de cripta com grupo passa neste filtro. Desmarque-o para ver todas." aparece exatamente nesses casos; ao abrir sem parâmetros, o checkbox `legal_groups` vem marcado
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:111`
- [x] Os testes que dependem da lista completa passam `legal_groups=0` explícito; os hrefs de paginação esperados trocam `legal_groups: "0"` por `"1"` quando o teste usa o padrão. Mesmas asserções, mesmo número de testes
  - Evidence: `legal_groups=0` explícito em `test/models/deck/suggestions_test.rb` no teste de homônimas de cripta (SUG-14) e nos dois testes que contam as consultas da F5/estilo (STY-09 e SUG-12 com estilo: o `assert_queries_count` ignora acertos de query cache e a contagem manual não); hrefs em `test/controllers/deck_suggestions_controller_test.rb:221` e `:258`
- [x] Gate check passes (Full N2)
  - Evidence: `Gate: T4 | base 37e4095 | required N2 | executed N2` (Full): 886 runs, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: unit + integration
**Gate**: Full (N2)

**Commit**: `feat(suggestions): ligar grupos legais por padrão e avisar cripta ilegal`

---

#### T5: Filtro "Somente cartas que tenho"

**What**: O flag `only_owned` entra em `FLAGS`/`DEFAULTS` (padrão `"0"`). `relation` restringe às cartas com item de coleção do usuário, em qualquer impressão. Entra `#show_owned?` para a coluna "Coleção" e para `owned_by_card`. O checkbox `.only_owned` vai para o laço de flags.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `app/views/deck_suggestions/show.html.erb`, `config/locales/pt-BR.yml`, `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`
**Depends on**: T4
**Reuses**: `owned_by_card`, CHECK `collection_items_quantity`
**Requirement**: USA-08, USA-09, USA-10, USA-11, USA-53, USA-49

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (modelo): sem o parâmetro, `criteria["only_owned"] == "0"` e a lista é a mesma de `only_owned=0`; um valor inválido volta a `"0"` (USA-08, USA-49)
  - Evidence: `test/models/deck/suggestions_test.rb:467`
- [x] Tests (modelo): com `only_owned=1`, só ficam as candidatas com ≥ 1 cópia do dono. Valem impressões diferentes da mesma carta e condição ou idioma não padrão; a coleção de outro usuário não conta (USA-09)
  - Evidence: `test/models/deck/suggestions_test.rb:477`
- [x] Tests (modelo): com `only_owned=1`, `base_total` e o `support`/`frequency` de uma carta possuída são iguais aos de sem o filtro; só `total_count` e as páginas mudam (USA-10)
  - Evidence: `test/models/deck/suggestions_test.rb:488`
- [x] Tests (controller): com `only_owned=1` e `owned=0`, a coluna "Coleção" aparece com "Possui N cópias" (USA-11); o checkbox "Somente cartas que tenho" vem desmarcado por padrão e é independente de "Destacar cartas da minha coleção", que continua sem alterar resultados (USA-53, SUG-08)
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:160` (e o teste SUG-08 do destaque, `test/controllers/deck_suggestions_controller_test.rb:146`)
- [x] Os hrefs de paginação esperados incluem `only_owned`. Mesmas asserções, mesmo número de testes
  - Evidence: hrefs com `only_owned` em `test/controllers/deck_suggestions_controller_test.rb:213`, `test/controllers/deck_suggestions_controller_test.rb:254` e `test/controllers/deck_suggestions_controller_test.rb:301`
- [x] Gate check passes (Full N2)
  - Evidence: `Gate: T5 | base 321438f | required N2 | executed N2` (Full): 890 runs, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: unit + integration
**Gate**: Full (N2)

**Commit**: `feat(suggestions): filtrar sugestões pelas cartas da coleção do dono`

---

#### T6: Semente principal como link e demais pares expansíveis

**What**: `pairs_for` passa a devolver todos os pares por candidata (sem `DISTINCT ON`, mesma ordem SUG-14). `Row` ganha `other_pairs`. Na view, a semente principal fica em `<strong>` com link `_top`, pela chave `.pair_html`, e os demais pares vão num `<details>` "Ver outros pares (N)" (chave `.other_pairs`), que só aparece com mais de um par.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `app/views/deck_suggestions/show.html.erb`, `config/locales/pt-BR.yml`, `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`
**Depends on**: T5
**Reuses**: consulta de `pairs_for`, `seed_totals`
**Requirement**: USA-38, USA-39, USA-40, USA-41, USA-42, USA-54

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (modelo): `pair` continua o de maior suporte, com o desempate SUG-14 (USA-38). Para uma candidata com 3 sementes, `other_pairs` tem as outras 2 por decks em comum decrescente, depois o nome normalizado e depois o id, com `together` e `seed_total` corretos (USA-41)
  - Evidence: `test/models/deck/suggestions_test.rb:153` e desempate em `test/models/deck/suggestions_test.rb:164`; USA-41 em `test/models/deck/suggestions_test.rb:237` e `test/models/deck/suggestions_test.rb:252`
- [x] Tests (modelo): `assert_queries_count` é igual para uma página com 1 candidata e para uma com ≥ 3 candidatas de vários pares cada (USA-42)
  - Evidence: `test/models/deck/suggestions_test.rb:272` (com `legal_groups=0`, para o query cache não mascarar a contagem); no caminho padrão, com o query cache desligado, `test/models/deck/suggestions_test.rb:727` (também STY-09 e SUG-12)
- [x] Tests (controller): a semente principal está em `<strong>` com `a[href=card_path(seed)][data-turbo-frame=_top]` (USA-39); há `<details>` sem `open` com `<summary>` "Ver outros pares (2)" e as duas `<li>` na ordem da USA-41 (USA-40); candidata com um só par não tem `<details>` (USA-54)
  - Evidence: `test/controllers/deck_suggestions_controller_test.rb:424`; um só par também em `test/models/deck/suggestions_test.rb:268`
- [x] O teste de escape (`deck_suggestions_controller_test.rb:180`) e o de "1 de 1 deck" (`:229`) continuam passando sem mudar a asserção
  - Evidence: sem mudança de asserção: `test/controllers/deck_suggestions_controller_test.rb:231` e `test/controllers/deck_suggestions_controller_test.rb:411`
- [x] Gate check passes (Full N2) e depois Build (N3, fim da Phase 2)
  - Evidence: `Gate: T6 | base 12dee5b | required N2+N3 | executed N2+N3`: N2 e `bin/ci` com 895 runs, 0 failures, 0 errors, 0 skips; rubocop, bundler-audit, importmap audit, brakeman e seeds ok; EXIT=0

**Tests**: unit + integration
**Gate**: Build (N3)

**Commit**: `feat(suggestions): destacar a semente principal e listar os demais pares`

---

### Phase 3: Origem da cópia TWDA e selo

**Role**: Desenvolvedor

```
T7 → T8 → T9
```

#### T7: Tabela `deck_twda_origins` e modelo da origem

**What**: Migração da tabela com FK `decks` `ON DELETE CASCADE` (índice único em `deck_id`), FK `twda_decks` `ON DELETE SET NULL`, colunas de retrato e CHECK `deck_twda_origins_counts`. `Deck::TwdaOrigin` com `attr_readonly` e `badge?`; `Deck has_one :twda_origin, dependent: :delete`.
**Where**: `db/migrate/20261130121000_create_deck_twda_origins.rb`
**Also**: `db/schema.rb`, `app/models/deck/twda_origin.rb`, `app/models/deck.rb`, `test/models/deck/twda_origin_test.rb`, `test/models/twda/importer_test.rb`, `test/controllers/decks_controller_test.rb`
**Depends on**: T6
**Reuses**: `test/models/twda/importer_test.rb:8-23` (`sample`, `import`), `DecksController#destroy`
**Requirement**: USA-15, USA-19, USA-47

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (modelo): `update!` de `unrecognized_cards`, `unrecognized_copies`, `twda_name` ou `twda_external_id` numa origem persistida levanta `ActiveRecord::ReadonlyAttributeError`, e o valor no banco não muda (USA-15)
  - Evidence: `test/models/deck/twda_origin_test.rb:26` (um teste por campo, valor no banco conferido). A USA-15 passa a `Implemented` na T8, com a contagem apurada na cópia
- [x] Tests (modelo): a CHECK rejeita `unrecognized_cards = -1` e `unrecognized_copies < unrecognized_cards` com `ActiveRecord::StatementInvalid`; um segundo registro para o mesmo deck viola o índice único; `badge?` é falso com 0 e verdadeiro com ≥ 1
  - Evidence: CHECK em `test/models/deck/twda_origin_test.rb:34`, índice único em `:42`, `badge?` em `:49`
- [x] Tests (USA-19, importador real): origem ligada a um deck TWDA da amostra; um novo `import` sem esse deck (o padrão de poda de `importer_test.rb:122`) termina com sucesso, a origem continua com `twda_external_id`, `twda_name` e contagens iguais e com `twda_deck_id` `nil`. A origem de um deck que continua na fonte mantém o `twda_deck_id`
  - Evidence: `test/models/twda/importer_test.rb:142`
- [x] Tests (USA-47): `DELETE /decks/:id` do dono apaga a origem (`Deck::TwdaOrigin.count` cai 1); a origem de outro deck fica
  - Evidence: `test/controllers/decks_controller_test.rb:576`
- [x] `schema.rb` com as duas FKs (`on_delete: :cascade`, `on_delete: :nullify`), o índice único e a CHECK
  - Evidence: `db/schema.rb:202` (CHECK), `:200` (índice único), `:366` e `:367` (FKs). Em `RAILS_ENV=test`, rollback + migrate reproduzem o mesmo dump (`cmp`), e `db:schema:load` do arquivo versionado seguido de dump é igual ao dump da migração. O ruído dos 4 CHECKs antigos ficou fora, como na T1
- [x] Gate check passes (Migration N2)
  - Evidence: `Gate: T7 | base d6bb41d | required N2 | executed N2` (Migration, com `db:seed:replant`): 905 runs, 0 failures, 0 errors, 0 skips, EXIT=0; base 895 testes

**Tests**: unit + integration
**Gate**: Migration (N2)

**Commit**: `feat(twda-ingest): criar o registro de origem das cópias de deck TWDA`

---

#### T8: Gravar a origem na cópia TWDA

**What**: `Twda::DeckCopy#create!` grava `deck.create_twda_origin!(origin_attributes)` na transação existente. `origin_attributes` é privado e leva deck TWDA, `external_id`, `display_name`, `omitted_lines.size` e `omitted_lines.sum(&:count)`.
**Where**: `app/models/twda/deck_copy.rb`
**Also**: `test/models/twda/deck_copy_test.rb`, `test/controllers/twda_deck_copies_controller_test.rb`
**Depends on**: T7
**Reuses**: `omitted_lines`, seam de `deck_copy_test.rb:94-102`
**Requirement**: USA-12, USA-13, USA-14, USA-15, USA-20, USA-46

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (modelo): deck TWDA com 1 linha resolvida e 2 linhas `card_id: nil` (counts 1 e 2) cria o deck privado só com a linha resolvida (USA-12) e uma origem com `twda_deck`, `twda_external_id`, `twda_name == display_name`, `unrecognized_cards == 2` e `unrecognized_copies == 3` (USA-13, USA-14); deck TWDA sem nome guarda o nome exibido em pt-BR
  - Evidence: `test/models/twda/deck_copy_test.rb:78` (linhas, retrato e contagens 2/3); nome pt-BR em `:92`
- [x] Tests (modelo): sem faltantes, a origem tem 0/0
  - Evidence: `test/models/twda/deck_copy_test.rb:99`
- [x] Tests (USA-15): depois da cópia, resolver uma das linhas no catálogo (criar a carta e ligar o `card_id`) e apagar uma linha TWDA não muda as contagens da origem
  - Evidence: `test/models/twda/deck_copy_test.rb:105`
- [x] Tests (USA-20): `define_singleton_method(:origin_attributes) { super().merge(unrecognized_copies: -1) }` faz `create!` levantar `ActiveRecord::StatementInvalid` sem mudar `::Deck.count`, `DeckCard.count` e `::Deck::TwdaOrigin.count` (no namespace `Twda`, `Deck` resolve para `Twda::Deck`). O teste de falha nas linhas (`:94`) também afirma que nenhuma origem foi gravada
  - Evidence: `test/models/twda/deck_copy_test.rb:153`; asserção sobre a origem no teste de falha nas linhas em `:143`
- [x] Tests (USA-46): sem linha resolvida, nenhum deck e nenhuma origem (`deck_copy_test.rb:59` e `twda_deck_copies_controller_test.rb:111` ganham a asserção sobre `::Deck::TwdaOrigin.count`)
  - Evidence: `test/models/twda/deck_copy_test.rb:59` e `test/controllers/twda_deck_copies_controller_test.rb:120`
- [x] Tests (controller): `POST` de cópia cria exatamente uma origem para o deck novo do usuário atual; duas cópias criam duas origens (`:94`)
  - Evidence: `test/controllers/twda_deck_copies_controller_test.rb:76` (uma origem, com os campos) e `:100` (duas cópias, duas origens)
- [x] Gate check passes (Full N2)
  - Evidence: `Gate: T8 | base d453ef5 | required N2 | executed N2` (Full): 910 runs, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: unit + integration
**Gate**: Full (N2)

**Commit**: `feat(twda-ingest): registrar a origem ao copiar deck TWDA`

---

#### T9: Selo de cartas não reconhecidas em "Meus decks"

**What**: `DecksHelper#twda_origin_badge(origin)`: link "⚠" para `twda_deck_path(origin.twda_external_id)` enquanto `twda_deck_id` existir, ou `span role="img"`; nos dois casos com `title` = `aria-label` = texto e `tabindex="0"`. `decks#index` com `includes(:twda_origin)` e o selo na célula do nome. Chaves `decks.twda_origin_badge.{text,copies,cards}` com plural.
**Where**: `app/helpers/decks_helper.rb`
**Also**: `app/views/decks/index.html.erb`, `app/controllers/decks_controller.rb`, `config/locales/pt-BR.yml`, `test/helpers/decks_helper_test.rb`, `test/controllers/decks_controller_test.rb`
**Depends on**: T8
**Reuses**: `twda_deck_path`, `query_count` em `decks_controller_test.rb:140`
**Requirement**: USA-16, USA-17, USA-18, USA-21, USA-56

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (helper): texto exato nos três casos possíveis: (1,1) "1 cópia de 1 carta não reconhecida no catálogo", (3,1) "3 cópias de 1 carta não reconhecida no catálogo" e (3,2) "3 cópias de 2 cartas não reconhecidas no catálogo"; `title` igual a `aria-label`; `tabindex="0"`; o texto visível é só "⚠" (USA-16, USA-18)
  - Evidence: `test/helpers/decks_helper_test.rb:16` (um teste por caso)
- [x] Tests (helper): `nil` sem origem e com 0 cartas (USA-17); com `twda_deck_id` é `<a href="/twda/<external_id>">`; com `twda_deck_id` nulo é `<span role="img">` sem `href`, ainda com `tabindex`, `title` e `aria-label` (USA-56)
  - Evidence: `test/helpers/decks_helper_test.rb:24`, `:29` (link) e `:36` (span sem `href`)
- [x] Tests (controller): depois de copiar pelo fluxo real um deck TWDA com 2 linhas não resolvidas e 3 cópias, `GET /decks` mostra o ícone com `title` e `aria-label` "3 cópias de 2 cartas não reconhecidas no catálogo" e `tabindex="0"`; a cópia sem faltantes e o deck comum não têm selo (USA-16, USA-17)
  - Evidence: `test/controllers/decks_controller_test.rb:101`; origem removida na listagem em `:115`
- [x] Tests (controller): outro usuário não vê o deck nem o selo em `GET /decks` (USA-21); `GET /decks/:id` da cópia não tem "Copiado de" nem o selo (USA-56); `query_count { get decks_path }` é igual com 1 e com 3 decks com origem
  - Evidence: `test/controllers/decks_controller_test.rb:127` (USA-21), `:140` (página do deck) e `:152` (consultas)
- [x] Gate check passes (Full N2) e depois Build (N3, fim da Phase 3)
  - Evidence: `Gate: T9 | base 7926943 | required N2+N3 | executed N2+N3`: N2 e `bin/ci` com 921 runs, 0 failures, 0 errors, 0 skips; rubocop, bundler-audit, importmap audit, brakeman e seeds ok; EXIT=0

**Tests**: integration
**Gate**: Build (N3)

**Commit**: `feat(decks): exibir selo de cartas não reconhecidas nas cópias TWDA`

---

### Phase 4: Comentário inline na importação de texto

**Role**: Desenvolvedor

```
T10 → T11
```

#### T10: Cortar comentário `\s+--` na linha da carta

**What**: `INLINE_COMMENT = /\s+--.*\z/` aplicado em `Deck::TextImport#draft` ao resto da linha, antes do corte de colunas da cripta e do nome da biblioteca. `draft[:text]` fica inalterado.
**Where**: `app/models/deck/text_import.rb`
**Also**: `test/models/deck/text_import_test.rb`
**Depends on**: T9
**Reuses**: `CARD_LINE`, `CRYPT_COLUMNS`, `Catalog::CardReference.parse`
**Requirement**: USA-43, USA-44

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: as três linhas da reprodução de `context.md` (`1x Alamut          -- never played all day`, `1x Govern the Unaligned  -- great`, `1x Govern the Unaligned -- single space`) resolvem a carta na biblioteca; uma linha de cripta com ` -- comentário`, com espaço simples e com espaços duplos, resolve o vampiro (USA-43)
  - Evidence: biblioteca em `test/models/deck/text_import_test.rb:103` e cripta em `:116`
- [x] Tests: `Khazar's Diary (Endless Night)` e `Theo Bell (G2 ADV)`, com e sem comentário ` --` depois, resolvem (USA-44); `1x Govern the Unaligned // great` continua `card_not_found`; `1x -- x` continua erro, sem nome vazio
  - Evidence: parênteses e `(G2 ADV)` em `test/models/deck/text_import_test.rb:126`; `//` e `-- x` em `:138`
- [x] `test/integration/deck_text_round_trip_test.rb` continua passando sem mudança
  - Evidence: `git diff` sem mudança em `test/integration/deck_text_round_trip_test.rb`, que roda no gate da tarefa (`test/integration/deck_text_round_trip_test.rb:1`)
- [x] Gate check passes (Quick N2)
  - Evidence: `Gate: T10 | base ddd46b7 | required N2 | executed N2` (Quick): 606 runs, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: unit
**Gate**: Quick (N2)

**Commit**: `fix(deck-builder): ignorar comentário " --" na linha da carta`

---

#### T11: Ajuda da importação de texto sobre comentários

**What**: `format_extras` sem a frase final, as chaves novas `format_comments` (USA-45) e `format_errors` (USA-55) com o texto do design, e um `<li>` para cada uma na lista de formato de `deck_imports/new` (junto de `format_extras`, `:16`).
**Where**: `app/views/deck_imports/new.html.erb`
**Also**: `config/locales/pt-BR.yml`, `test/controllers/deck_imports_controller_test.rb`
**Depends on**: T10
**Reuses**: teste "the deck page links to the import form, which explains the format" (`deck_imports_controller_test.rb:28`)
**Requirement**: USA-45, USA-55

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: `GET` do form mostra exatamente "Na linha da carta, o texto a partir de \" --\" é um comentário e é ignorado, como em \"3x Govern the Unaligned -- ótima\"." (USA-45) e "Outros comentários na linha, como \"//\" ou texto entre parênteses, e qualquer outro texto dentro das seções continuam sendo apontados como erro." (USA-55)
  - Evidence: `test/controllers/deck_imports_controller_test.rb:40` (USA-45) e `:42` (USA-55), com texto exato do `<li>`
- [x] Tests: `format_extras` aparece exatamente como "Subtítulos de tipo da biblioteca, como \"Master (19)\", são ignorados." (hoje sem asserção, `app/views/deck_imports/new.html.erb:16`)
  - Evidence: `test/controllers/deck_imports_controller_test.rb:39`
- [x] Gate check passes (Full N2) e depois Build (N3, fim da Phase 4)
  - Evidence: `Gate: T11 | base 7a67c49 | required N2+N3 | executed N2+N3`: N2 e `bin/ci` com 925 runs, 0 failures, 0 errors, 0 skips; rubocop, bundler-audit, importmap audit, brakeman e seeds ok; EXIT=0

**Tests**: integration
**Gate**: Build (N3)

**Commit**: `feat(deck-builder): explicar comentários aceitos na importação de texto`

---

### Phase 5: Medição, decisões e handoff

**Role**: Arquiteto

```
T12
```

#### T12: Medir o painel com a TWDA real e registrar o handoff

**What**: O painel padrão e o painel com `only_owned=1` são medidos sobre um clone descartável de `vtes_development`, com tempo, número de consultas e tamanho do HTML com todos os pares. A rastreabilidade é conferida, a AD-016 vai para o `STATE.md` se aprovada e o Handoff é atualizado.
**Where**: `.specs/STATE.md`
**Also**: `.specs/features/usability-adjustments/spec.md`, `.specs/features/usability-adjustments/tasks.md`
**Depends on**: T3, T6, T9, T11
**Reuses**: procedimento de medição da F6 (`.specs/STATE.md`, Handoff, "Medição (T5, STY-05)")
**Requirement**: USA-42, USA-09 (medição de custo); fechamento da rastreabilidade USA-01..56

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`

**Done when**:

- [x] Pré-condição: T1 e T7 commitadas, e o working tree limpo
- [x] Clone criado com `createdb -T vtes_development vtes_usa_measure`. Todo comando de escrita roda com `DATABASE_URL=postgresql:///vtes_usa_measure` e aborta se `ActiveRecord::Base.connection.current_database != "vtes_usa_measure"`. `vtes_development` nunca é escrito
- [x] Antes de qualquer escrita, registrar em `vtes_development`, só com SELECT: `SELECT max(version) FROM schema_migrations`, `SELECT to_regclass('deck_twda_origins')`, a existência de `users.prioritize_style` (`information_schema.columns`) e as contagens de `users`, `decks` e `twda_deck_cards`
- [x] Logo antes do `db:migrate`, rodar o guard `bin/rails runner 'abort unless ActiveRecord::Base.connection.current_database == "vtes_usa_measure"'` com o mesmo `DATABASE_URL` exportado
- [x] `bin/rails db:migrate` só no clone; depois, `git diff --exit-code db/schema.rb` não mostra diferença. Se houver diferença, PARE sem commitar
- [x] Conferir no clone a quantidade de `twda_deck_cards`. Se for 0, importar a TWDA só no clone (`bin/rails twda:import FILE=/tmp/claude-1831212669/twda/twda.json`). Se o arquivo não existir, PARE e relate, sem baixar nada
- [x] No clone, criar usuário, deck e coleção no mesmo cenário da F6: cópia de `2k6munduko`, mais coleção com parte das candidatas. Medir 5 execuções de `Deck::Suggestions#results` e do `GET /decks/:id/suggestions`, pelas páginas 1 e 2 do padrão e de `only_owned=1`: tempo, consultas, bytes do HTML e número de pares exibidos. Script de medição só no scratchpad, nunca versionado
- [x] `dropdb vtes_usa_measure`; `vtes_development` conferido intacto: `max(version)`, `to_regclass('deck_twda_origins')`, coluna `users.prioritize_style` e contagens iguais às do início. Qualquer diferença é incidente: PARE e relate
- [x] Resultado no Handoff do `STATE.md`. Se o pior caso passar de 1 s ou o HTML passar de 1 MB, registrar como risco e levar a decisão ao usuário, sem implementar otimização
- [x] AD-016 (texto em `design.md`, "AD proposta") registrada em `STATE.md` `## Decisions` só se o usuário a aprovou; caso contrário, registrar no Handoff que segue pendente
- [x] Rastreabilidade do `spec.md` com os 40 IDs `Implemented` e `Coverage` 40/40; gate Docs sem erros


**Evidence** (2026-11-30, base `8930d30`; clone `vtes_usa_measure` de `vtes_development`, removido com `dropdb`):
- Antes e depois, em `vtes_development`, só SELECT: `max(version)` 20261124132000, `deck_twda_origins` ausente, sem `users.prioritize_style`, 0 usuários, 0 decks, 4.709 decks TWDA, 174.112 linhas (0 não resolvidas), 0 itens de coleção. Iguais nas duas leituras.
- Guard `current_database == "vtes_usa_measure"` passou antes do `db:migrate` (20261130120000 e 20261130121000 só no clone) e no início de cada script; `git status` limpo depois da migração (`db/schema.rb` sem diff).
- A TWDA já estava no clone; nada importado.
- Cenário: dono com a cópia de `2k6munduko` (78 linhas) e a de `0bbf344e-f63e-41bf-9b74-0fc82e91ae61`; 1.888 itens de coleção (metade das cartas da TWDA mais 25 candidatas). 2.473 candidatas no padrão (3.660 com `legal_groups=0`), 1.270 com `only_owned=1`.
- Modelo (`Deck::Suggestions#results`, 5 execuções, sem cache de consulta): com estilo ligado, p1 445–493 ms e 23 consultas, p2 372–376 ms e 24; `only_owned=1` p1 440–477 ms e 25, p2 375–398 ms e 25. Estilo desligado: p1 263–267 ms e 10, p2 186–202 ms e 10; `only_owned=1` 188–271 ms e 11.
- Pares por página: 3.065–3.514, com até 77 pares em `<details>` numa candidata.
- HTTP (`GET /decks/:id/suggestions`, dono logado, 5 execuções): estilo ligado 501–778 ms e 23–28 consultas; desligado 300–581 ms e 10–14 consultas. O maior HTML tem 519.425 B (`only_owned=1`, p1, estilo ligado). `GET /decks` 10–17 ms e 7 consultas.
- Pior caso 778 ms (< 1 s) e 0,52 MB (< 1 MB): dentro dos limites, sem otimização.
- AD-016 registrada (aprovada pelo usuário em 2026-11-30); demandas B e C registradas como adiadas; Handoff atualizado.

**Tests**: doc-checks
**Gate**: Docs

**Commit**: `docs(usability-adjustments): registrar medição e handoff`

---

## Diagram-Definition Cross-Check

| Task | Depends On (task body) | Diagram Shows | Status |
| ---- | ---------------------- | ------------- | ------ |
| T1 | None | início da Phase 1 | ✅ Match |
| T2 | T1 | T1 → T2 | ✅ Match |
| T3 | T2 | T2 → T3 | ✅ Match |
| T4 | T3 (fase anterior) | início da Phase 2 | ✅ Match |
| T5 | T4 | T4 → T5 | ✅ Match |
| T6 | T5 | T5 → T6 | ✅ Match |
| T7 | T6 (fase anterior) | início da Phase 3 | ✅ Match |
| T8 | T7 | T7 → T8 | ✅ Match |
| T9 | T8 | T8 → T9 | ✅ Match |
| T10 | T9 (fase anterior) | início da Phase 4 | ✅ Match |
| T11 | T10 | T10 → T11 | ✅ Match |
| T12 | T3, T6, T9, T11 (fases anteriores) | início da Phase 5 | ✅ Match |

## Test Co-location Validation

| Task | Code Layer Created/Modified | Matrix Requires | Task Says | Status |
| ---- | --------------------------- | --------------- | --------- | ------ |
| T1: coluna de preferência | Migration | unit + integration | unit + integration (modelo, banco e cadastro) | ✅ OK |
| T2: estilo salvo | PORO + view | unit + integration | unit + integration | ✅ OK |
| T3: gravar o estilo | Controller + rota + view + JS + locale | integration | integration | ✅ OK |
| T4: grupos legais | PORO + view + locale | unit + integration | unit + integration | ✅ OK |
| T5: só as que tenho | PORO + view + locale | unit + integration | unit + integration | ✅ OK |
| T6: pares | PORO + view + locale | unit + integration | unit + integration | ✅ OK |
| T7: origem | Migration + modelo | unit + integration | unit + integration | ✅ OK |
| T8: cópia com origem | PORO + controller existente | unit + integration | unit + integration | ✅ OK |
| T9: selo | Helper + view + controller + locale | integration | integration (helper + controller) | ✅ OK |
| T10: comentário inline | PORO | unit | unit | ✅ OK |
| T11: ajuda | View + locale | integration | integration | ✅ OK |
| T12: medição e handoff | Documentação | doc-checks | doc-checks | ✅ OK |

## Requirement Coverage

40 de 40 IDs mapeados (USA-01..21, 38..56; USA-22..37 vagos por desenho da spec):

| Task | Requirements |
| ---- | ------------ |
| T1 | USA-01, USA-02 |
| T2 | USA-03, USA-48, USA-50, USA-52 |
| T3 | USA-04, USA-51 (USA-01 de ponta a ponta) |
| T4 | USA-05, USA-06, USA-07, USA-49 |
| T5 | USA-08, USA-09, USA-10, USA-11, USA-53 (USA-49 para `only_owned`) |
| T6 | USA-38, USA-39, USA-40, USA-41, USA-42, USA-54 |
| T7 | USA-15, USA-19, USA-47 |
| T8 | USA-12, USA-13, USA-14, USA-20, USA-46 (USA-15 pela cópia) |
| T9 | USA-16, USA-17, USA-18, USA-21, USA-56 |
| T10 | USA-43, USA-44 |
| T11 | USA-45, USA-55 |

**Não coberto (residual, AD-014):**
- Envio automático do Stimulus ao mudar o estilo.
- Tooltip no toque (risco Q6 aceito).
- Foco visível e contraste do ícone, que pedem conferência manual em navegador sobre banco descartável.
