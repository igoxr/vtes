# Suggestions Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implemente estas tarefas com a skill `tlc-spec-driven`: **ative-a pelo nome e siga o fluxo Execute e as Critical Rules.** Não procure os arquivos da skill pelo caminho no sistema de arquivos. A skill é a fonte da verdade do fluxo completo (ciclo por tarefa, delegação a subagentes, revisão de adequação, Verifier, sensor de discriminação).

**Se a skill não puder ser ativada, PARE e avise o usuário - não prossiga sem ela.**

---

**Spec**: `.specs/features/suggestions/spec.md`
**Context**: `.specs/features/suggestions/context.md`
**Design**: `.specs/features/suggestions/design.md`
**Status**: Implementada (T1–T8); aguarda o Verifier. D1–D6 = A (modo autônomo, 2026-11-25). Nenhuma AD nova; padrões de filtro e ponto de entrada em "Tech Decisions" do design.

Convenções (AD-007): código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem de `config/locales/pt-BR.yml` (`raise_on_missing_translations` ativo em teste). Nenhuma migração nesta feature (SUG-16).

Ambiente (nunca versionado): `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` exportados no shell; Ruby 4.0.10 via asdf (AD-008). Toda bateria roda sob `flock /tmp/vtes-test-db.lock`, com `RAILS_ENV=test` e `PARALLEL_WORKERS` explícito. Ninguém edita a árvore enquanto uma bateria roda.

Dimensionamento (skill `dimensionar-gate-de-testes`): **N2** em toda tarefa antes do commit (testes da tarefa + fronteira nomeada em `Gate`); **N3** (`bin/ci`) na última tarefa de cada fase e antes do merge. Rota, locale ou layout sobem o N2 até a fronteira indicada. Gate verde abaixo do nível exigido é PARTIAL.

Dados de teste: cartas criadas com `Card.create!` (padrão de `test/models/deck/collection_comparison_test.rb`), decks TWDA com `Twda::Event`/`Twda::Deck`/`Twda::DeckCard` criados no próprio teste (helper local no arquivo de teste, sem fixture nova). Carga real só em `/tmp/claude-1831212669/twda/twda.json`, nunca versionada.

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `config/ci.rb` (rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds), `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md` (N1/N2/N3); sem limiar de cobertura configurado. Amostras: `test/models/deck/legality_test.rb`, `test/models/deck/collection_comparison_test.rb` (`assert_queries_count`), `test/controllers/deck_comparisons_controller_test.rb`, `test/controllers/decks_controller_test.rb`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| POROs de domínio (`Deck::Legality`, `Deck::Suggestions`) | unit | Todos os ramos; 1:1 com os SUG-NN da tarefa; todo edge case da spec que toca a classe; consultas limitadas por `assert_queries_count` | `test/models/deck/*_test.rb` | `bin/rails test test/models/deck` |
| Controllers + rotas + views | integration | Feliz + borda + erro; proprietário × terceiro × visitante; 404; textos pt-BR; nenhuma escrita | `test/controllers/deck_suggestions_controller_test.rb`, `test/controllers/decks_controller_test.rb` | `bin/rails test test/controllers` |
| Locale / config | none na própria camada | Coberto pelo teste da tarefa que usa; gate N3 | - | `bin/ci` |
| Documentação (`STATE.md`, rastreabilidade, medição) | doc-checks | `validate_spec.py --strict` sem erros | `.specs/**` | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/suggestions/spec.md --strict` |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Variáveis de ambiente exportadas no shell, nunca no repositório.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Tarefa só com testes unitários de PORO | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models` |
| Full (N2) | Tarefa com controller, rota, view ou locale | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Build (N3) | Última tarefa de cada fase; antes do merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Tarefa só de documentação | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/suggestions/spec.md --strict` (sem bateria de testes: mudança só de documentação) |

Relato: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, mais `runs/failures/errors/skips` e `EXIT=`.

---

## Execution Plan

Fases em sequência; tarefas de uma fase em ordem. 8 tarefas cabem num lote de tamanho, mas os papéis mudam por fase, então cada fase é despachada ao seu papel: B1 = [Phase 1] Arquiteto (5 tarefas), B2 = [Phase 2] Desenvolvedor (2 tarefas), B3 = [Phase 3] Arquiteto (1 tarefa).

### Phase 1: Domínio das sugestões

**Role**: Arquiteto

```
T1 → T2 → T3 → T4 → T5
```

### Phase 2: Painel no deck

**Role**: Desenvolvedor

```
T6 → T7
```

### Phase 3: Medição, handoff e rastreabilidade

**Role**: Arquiteto

```
T8
```

---

## Task Breakdown

### T1: Predicado público da regra de grupos da cripta

**What**: Extrair a regra privada `groups_legal?` de `Deck::Legality` para `Deck::Legality.groups_legal?(groups)` (lista de grupos concretos inteiros; verdadeiro para 0 ou 1 grupo distinto ou 2 consecutivos); o método de instância delega a ele. `violations`/`messages`/`crypt_groups` inalterados.
**Where**: `app/models/deck/legality.rb`
**Also**: `test/models/deck/legality_test.rb`
**Depends on**: None
**Reuses**: corpo atual de `Deck::Legality#groups_legal?`
**Requirement**: SUG-07

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (predicado): `[]`, `[3]`, `[3, 3]`, `[3, 4]`, `[4, 3]` legais; `[1, 3]`, `[1, 2, 3]`, `[1, 10]` ilegais (SUG-07, regra DECK-09)
- [x] Testes existentes de `test/models/deck/legality_test.rb` verdes sem alteração
- [x] Gate check passes (Quick N2 `test/models`)

**Tests**: unit
**Gate**: quick

**Commit**: `refactor(deck-builder): expor a regra de grupos da cripta como predicado`

**Evidence**: predicado em `app/models/deck/legality.rb:13`, instância delega em `app/models/deck/legality.rb:70`; testes em `test/models/deck/legality_test.rb:63` (legais `:65`, ilegais `:68`). Gate N2 (base `44d8755`): `test/models` + controllers consumidores de `Deck::Legality` (`decks`, `deck_imports`, `deck_cards`): 586 runs, 3307 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0.

---

### T2: Coocorrência, frequência, filtros básicos e estado vazio

**What**: `Deck::Suggestions` conforme design "Components": normalização de `params` (`section` `all|crypt|library`; `exclude_present` padrão `"1"`; `legal_groups`/`owned` padrão `"0"`; inválido → padrão), `#seeds?`, `#base_total`, `#results(page:)` com `Catalog::ResultPage` (`PER_PAGE = 50`; página < 1 → 1; além da última sem consulta de registros) e `Row` (`card`, `support`, `frequency` Rational; `pair`/`owned` `nil` nesta tarefa). Consulta única de candidatas com CTEs `seeds`/`support_decks`/`candidates`, `COUNT(DISTINCT twda_deck_id)`, `card_id IS NOT NULL`, filtros `section` e `exclude_present`, ordem suporte desc, `lower(cards.name_search)`, `cards.id`.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `test/models/deck/suggestions_test.rb`
**Depends on**: T1
**Reuses**: `Catalog::ResultPage`, normalização e paginação de `Twda::DeckSearch`
**Requirement**: SUG-01, SUG-02, SUG-03, SUG-05, SUG-06, SUG-09, SUG-12, SUG-13, SUG-14, SUG-15, SUG-16

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (SUG-01): só decks TWDA com ao menos uma semente contam; deck TWDA sem semente não contribui para suporte nem para `base_total`
- [x] Tests (SUG-02): candidata com `count` 4 num deck e deck TWDA com duas sementes coincidentes contam suporte 1 cada deck
- [x] Tests (SUG-03): suporte e `frequency == Rational(support, base_total)` com valores esperados de corpus controlado (ex.: 3 decks de suporte, candidata em 2 → `2/3`); ordem suporte desc, depois nome normalizado (nome com acento ordena como sem acento), depois id para homônimos de cripta
- [x] Tests (SUG-05): `section=crypt` só cripta; `library` só biblioteca; `all` e valor inválido → ambas
- [x] Tests (SUG-06): padrão exclui todas as cartas do deck; `exclude_present=0` as inclui; valor inválido → padrão
- [x] Tests (SUG-09): deck sem linhas → `seeds?` falso e `results` vazio sem consultar `twda_deck_cards`; corpus sem semente → `base_total` 0 e página vazia sem erro
- [x] Tests (SUG-12): `assert_queries_count` igual para corpus com N e 2N candidatas
- [x] Tests (SUG-13): deck privado de outro usuário contendo a semente e a candidata não altera suporte nem `base_total`
- [x] Tests (SUG-14): duas chamadas com o mesmo corpus/filtros retornam a mesma sequência; paginação com 51 candidatas: página 2 tem 1 registro, página 3 vazia
- [x] Tests (SUG-15): linha TWDA com `card_id` nulo não vira candidata nem semente, e as linhas resolvidas do mesmo deck continuam contando
- [x] Tests (SUG-16): resultado reflete linhas TWDA inseridas no próprio teste sem nenhuma etapa de atualização; `git diff --stat db/` vazio
- [x] Gate check passes (Quick N2 `test/models`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(suggestions): calcular coocorrência na TWDA condicionada ao deck`

**Evidence**: `app/models/deck/suggestions.rb` (candidatas `:106`, `COUNT(DISTINCT ...)` `:110`, ordem `F5_ORDER` `:12`, aplicada em `:69` (no HEAD `ed50ef4`: com a preferência de estilo ligada e perfil, `F5_ORDER` só desempata suporte × fator, `:67`), filtros `:147`, normalização `:274` (no HEAD `ed50ef4`: os padrões estão em `DEFAULTS` `:11`, com `legal_groups` `"1"` e o novo `only_owned` `"0"`; `style` vem da preferência salva, `:34`)); testes em `test/models/deck/suggestions_test.rb`: SUG-01 `:67`, SUG-02 `:73`, SUG-03 `:83`/`:88`/`:92`, SUG-05 `:108`, SUG-06 `:116`, SUG-09 `:123`/`:135`, SUG-12 `:145`, SUG-13 `:288`, SUG-14 `:100` (no HEAD `ed50ef4`: o teste passa `legal_groups=0` por causa do novo padrão)/`:297` (53 candidatas: 50 + 3 + vazia), SUG-15 `:309`, SUG-16 `:325`; `git diff --stat db/` vazio. Desvio do design: o nome normalizado da ordem é `lower(unaccent(cards.name))` (padrão de `Twda::DeckSearch`), não `name_search`, que só o importador preenche. Mutantes no recorte: sem `unaccent` e `COUNT(*)` morrem; `where.not(card_id: nil)` é equivalente (o `JOIN cards` já descarta linha nula). Gate N2 Quick (base `cffdf7f`) `test/models`: 536 runs, 2754 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0; rubocop sem ofensas.

---

### T3: Par semente-candidata de maior suporte

**What**: Consulta do par para as candidatas da página (design "Par de maior suporte"): `DISTINCT ON (candidata)`, `s.card_id <> c.card_id`, ordem `together` desc, `lower(seed.name_search)`, `seed.id`; `Pair` (`seed`, `together`, `seed_total`) em `Row#pair`, com `seed_total` e cartas-semente carregados em número fixo de consultas.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `test/models/deck/suggestions_test.rb`
**Depends on**: T2
**Reuses**: CTE `seeds` da T2
**Requirement**: SUG-04, SUG-12, SUG-14

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (SUG-04): com sementes A (em 3 decks com a candidata) e B (em 1), o par é A com `together` 3 e `seed_total` = decks TWDA com A
- [x] Tests (SUG-14): empate de `together` resolve pelo nome normalizado da semente e depois pelo id
- [x] Tests (SUG-04): candidata que também é a única semente (com `exclude_present=0`) fica com `pair` nil; com segunda semente coocorrente, o par é a outra semente
- [x] Tests (SUG-12): `assert_queries_count` igual para páginas com 2 e 50 candidatas
- [x] Gate check passes (Quick N2 `test/models`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(suggestions): mostrar o par semente-candidata de maior suporte`

**Evidence**: `Deck::Suggestions#pairs_for` em `app/models/deck/suggestions.rb:116` (`s.card_id <> c.card_id` `:120`) (no HEAD `ed50ef4`: o `DISTINCT ON` não existe mais; `pairs_for` devolve todos os pares, agrupados em `:124` e ordenados em `:126`, e o primeiro vira `pair` e os demais `other_pairs`, `:79`); testes em `test/models/deck/suggestions_test.rb`: SUG-04 `:153` (A, 3, `seed_total` 5) e `:213` (semente única sem par; segunda semente vira par), SUG-14 `:164` (nome "Álfa" vence id menor de "Zeta"; homônimos por id), SUG-12 `:225` (2 × 50 candidatas, mesmas consultas). Mutantes mortos: sem `<>`, `together` ascendente, sem desempate por nome; sobrevive `unaccent` no nome da semente, que **não** é equivalente (`en_US.UTF-8` não iguala `Álfa` e `Alfa`; ver G-01 em `validation.md`) (no HEAD `ed50ef4`: há um teste dedicado ao G-01 em `suggestions_test.rb:188`; o mutante não foi reexecutado aqui). Nome normalizado como na T2 (`lower(unaccent(name))`). Gate N2 Quick (base `373b1f2`) `test/models`: 540 runs, 2767 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0; rubocop sem ofensas.

---

### T4: Filtro de grupos legais da cripta

**What**: Filtro `legal_groups=1`: grupos concretos permitidos calculados em Ruby com `Deck::Legality.groups_legal?(Deck::Legality.new(deck.lines).crypt_groups + [g])` para cada `cards.crypt_group` concreto distinto do catálogo (a regra recebe `g.to_i`; o `IN` recebe os valores originais em string, pois a coluna é `varchar`); `WHERE kind = 'library' OR crypt_group = 'ANY' OR crypt_group IN (:allowed)` antes da ordenação e da paginação; lista vazia → nenhuma cripta concreta.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `test/models/deck/suggestions_test.rb`
**Depends on**: T3
**Reuses**: `Deck::Legality.groups_legal?` (T1), `Deck::Legality#crypt_groups`, `Deck#lines`
**Requirement**: SUG-07

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (SUG-07): deck com grupo 4 → candidatas G3, G4, G5 e `ANY` ficam, G2 e G6 saem; biblioteca intacta
- [x] Tests (SUG-07): deck com grupos 4 e 5 → só G4, G5 e `ANY`; deck sem cripta concreta (só `ANY` ou sem cripta) → todos os grupos ficam
- [x] Tests (SUG-07): deck com grupo 9 → candidata G10 fica e G8 também; deck com grupo 1 → G10 sai (comparação numérica, não lexical)
- [x] Tests (edge): deck já ilegal (grupos 1 e 3) → nenhuma cripta concreta, `ANY` e biblioteca ficam, sem erro
- [x] Tests: filtro desligado (padrão) e valor inválido não omitem nada; `total_count` da página reflete o filtro
- [x] Gate check passes (Quick N2 `test/models`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(suggestions): filtrar cripta por grupos compatíveis com o deck`

**Evidence**: filtro em `app/models/deck/suggestions.rb:152`, `allowed_groups` em `:167` (regra via `Deck::Legality.groups_legal?`, `IN` com as strings originais); testes em `test/models/deck/suggestions_test.rb`: grupo 4 `:352` (inclui `total_count` 5), grupos 4+5 `:360`, sem grupo concreto (`ANY` e sem cripta) `:366`, comparação numérica 9/8/10 e 1/10 `:374`, deck já ilegal `:383`, padrão e valor inválido `:389` (no HEAD `ed50ef4`: o padrão se inverteu: `legal_groups` é `"1"`, e o teste renomeado afirma o filtro ligado por padrão e com valor inválido (USA-05, USA-49), então o `Done when` "filtro desligado (padrão) e valor inválido não omitem nada" não vale mais; o desligado é `legal_groups=0`, `:399`). Gate N2 Quick (base `e01dc31`) `test/models`: 546 runs, 2781 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0; rubocop sem ofensas.

---

### T5: Destaque de posse na coleção

**What**: Com `owned=1`, soma de `collection_items.quantity` do usuário por `printings.card_id` para as candidatas da página (todas as impressões, condições e idiomas) em `Row#owned`; desligado, nenhuma consulta e `owned` nil. Ordem, filtros e contagens inalterados.
**Where**: `app/models/deck/suggestions.rb`
**Also**: `test/models/deck/suggestions_test.rb`
**Depends on**: T4
**Reuses**: agregação de `Deck::CollectionComparison#owned_by_card`
**Requirement**: SUG-08, SUG-12

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (SUG-08): duas impressões da candidata (2 + 3) → `owned` 5; candidata sem itens → `owned` 0 e continua na lista; itens de outro usuário não contam
- [x] Tests (SUG-08): sequência de cartas, suportes e `total_count` idênticos com `owned=1` e `owned=0`
- [x] Tests (SUG-12): `owned=1` adiciona exatamente uma consulta, igual para 2 e 50 candidatas; `owned=0` não consulta `collection_items`
- [x] Gate check passes (Build N3 `bin/ci`, última tarefa da fase)

**Tests**: unit
**Gate**: build

**Commit**: `feat(suggestions): destacar cartas sugeridas que o usuário possui`

**Evidence**: `owned_by_card` em `app/models/deck/suggestions.rb:140`, `Row#owned` em `:14` (no HEAD `ed50ef4`: `owned` é campo do `Data.define` de `Row`, preenchido em `:81`); testes em `test/models/deck/suggestions_test.rb`: soma 2 + 3 = 5 por impressões, 0 sem itens, outro usuário não conta `:426`; desligado/inválido → nil `:436` (no HEAD `ed50ef4`: isso vale com `only_owned` também desligado; `only_owned=1` também preenche `owned`, `show_owned?` em `suggestions.rb:95-96`, teste `:485`, USA-11); ordem, suportes e `total_count` idênticos `:443`; custo de uma consulta com 2 e 50 candidatas e nenhuma em `collection_items` quando desligado `:453`. O contador de consultas do teste passou a incluir acertos do query cache (o cache de teste mascarava a consulta repetida); os testes SUG-12 da T2/T3 continuam verdes com o contador mais estrito. Gate N3 Build (base `cc2a558`, fim da Phase 1) `bin/ci`: rubocop 203 arquivos sem ofensas, bundler-audit/importmap/brakeman sem alertas, 809 runs, 4735 assertions, 0 falhas, 0 erros, 0 skips, seeds OK, EXIT=0.

---

### T6: Recurso de sugestões do proprietário

**What**: Rota `resource :suggestions, only: :show, controller: "deck_suggestions"` em `resources :decks`; `DeckSuggestionsController#show` com `Current.user.decks.find(params[:deck_id])`, `@suggestions = Deck::Suggestions.new(deck, Current.user, params)` e `@page`; view `deck_suggestions/show.html.erb` dentro de `turbo_frame_tag "deck_suggestions"`: formulário GET (seção, excluir presentes, grupos compatíveis, destacar coleção), contexto "N decks da TWDA", tabela (carta com link `card_path` `_top`, seção, suporte, frequência em %, par "<semente>: X de Y decks", posse), paginação no markup de `twda_decks/index`, estados vazios sem sementes e sem sugestões; chaves `deck_suggestions.show.*` em pt-BR.
**Where**: `app/controllers/deck_suggestions_controller.rb`
**Also**: `config/routes.rb`, `app/views/deck_suggestions/show.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/deck_suggestions_controller_test.rb`
**Depends on**: None (Phase 1 complete)
**Reuses**: `owned_deck` de `DecksController`, paginação de `app/views/twda_decks/index.html.erb`
**Requirement**: SUG-03, SUG-04, SUG-05, SUG-06, SUG-07, SUG-08, SUG-09, SUG-10, SUG-11

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (SUG-11): proprietário recebe 200; deck de outro usuário (privado e público) e id inexistente → 404; visitante é redirecionado ao login
- [x] Tests (SUG-03/04): página mostra nome da candidata, suporte, frequência em % e par com nome da semente e contagens, na ordem do PORO
- [x] Tests (SUG-05..08): parâmetros do formulário chegam ao PORO e os controles refletem o estado (seção selecionada, caixas marcadas); posse aparece só com `owned=1`, e candidata com 0 cópias não mostra indicador de posse (edge case da spec); valor inválido mostra o padrão
- [x] Tests (SUG-09): deck sem cartas mostra o estado vazio pt-BR pedindo para adicionar cartas
- [x] Tests (SUG-10): `assert_no_changes` em `deck.deck_cards.count` e `deck.reload.updated_at` após o GET; link da candidata aponta para `card_path` com `data-turbo-frame="_top"`; textos vêm de `pt-BR.yml` (`raise_on_missing_translations`)
- [x] Gate check passes (Full N2; rota e locale)

**Tests**: integration
**Gate**: full

**Commit**: `feat(suggestions): exibir sugestões do deck para o proprietário`

**Evidence**: rota em `config/routes.rb:16` (no HEAD `ed50ef4`: a rota é `only: %i[ show update ]`; o `update` grava a preferência de estilo, USA-04); `DeckSuggestionsController#show` com `Current.user.decks.find` em `app/controllers/deck_suggestions_controller.rb:4`; view em `app/views/deck_suggestions/show.html.erb` (frame `:8`, formulário GET `:14`, tabela `:57`, paginação `:122` (no HEAD `ed50ef4`: há também um formulário PATCH da preferência de estilo, `:29`)); chaves `deck_suggestions.show.*` em `config/locales/pt-BR.yml`. Testes em `test/controllers/deck_suggestions_controller_test.rb`: 200 do proprietário `:46`; 404 de deck alheio privado/público e id inexistente, visitante ao login `:55`; suporte, frequência e par na ordem do PORO `:75` e `:88` (no HEAD `ed50ef4`: os dois testes desligam a preferência de estilo; `:88` cobre a semente única, sem par); parâmetros e controles `:98`, valor inválido `:135`; posse só com `owned=1` e 0 cópias sem indicador `:146` (no HEAD `ed50ef4`: "só com `owned=1`" não vale mais: a coluna Coleção também aparece com `only_owned=1`, `:160`); estado vazio sem cartas `:182` e sem sugestões `:194`; link `_top` `:205`; paginação `:213`; somente leitura (`deck_cards.count` e `updated_at`) `:536`. Gate N2 (base `1ecddc2`; rota e locale: `test/controllers`, `test/integration`, `test/helpers`, `test/models/deck`, rubocop dos arquivos novos): 351 runs, 2326 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0.

---

### T7: Painel de sugestões na página do deck

**What**: Em `decks/show.html.erb`, `turbo_frame_tag "deck_suggestions", src: deck_suggestions_path(@deck), loading: :lazy` com título e texto de carregamento pt-BR, só quando `@owner`; chaves `decks.show.suggestions*`.
**Where**: `app/views/decks/show.html.erb`
**Also**: `config/locales/pt-BR.yml`, `test/controllers/decks_controller_test.rb`
**Depends on**: T6
**Reuses**: `@owner` de `DeckPage`
**Requirement**: SUG-10, SUG-11

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (SUG-11): proprietário vê o frame `deck_suggestions` com `src` = `deck_suggestions_path` e `loading="lazy"`; visitante e outro usuário num deck público não veem o frame
- [x] Tests (SUG-10): título e texto de carregamento em pt-BR; nenhum cálculo de sugestão na renderização de `show` (consulta a `twda_deck_cards` ausente)
- [x] Gate check passes (Build N3 `bin/ci`, última tarefa da fase)

**Tests**: integration
**Gate**: build

**Commit**: `feat(suggestions): carregar o painel de sugestões na página do deck`

**Evidence**: frame lazy só para `@owner` em `app/views/decks/show.html.erb:32-41` (`turbo_frame_tag` `:37`) (no HEAD `ed50ef4`: o mesmo bloco `@owner` traz antes o frame `style_profile`, `:33-36`); chaves `decks.show.suggestions` e `suggestions_loading` em `config/locales/pt-BR.yml`. Testes em `test/controllers/decks_controller_test.rb`: proprietário vê o frame com `src` e `loading=lazy`, título e texto pt-BR, nenhuma consulta a `twda_deck_cards` na renderização `:328`; visitante e outro usuário em deck público sem o frame `:378`. Gate N3 Build (base `ba1c093`, fim da Phase 2) `bin/ci`: rubocop 205 arquivos sem ofensas, bundler-audit/importmap/brakeman sem alertas, 823 runs, 4803 assertions, 0 falhas, 0 erros, 0 skips, seeds OK, EXIT=0.

---

### T8: Medição da consulta, handoff e rastreabilidade da F5

**What**: Medir com `EXPLAIN ANALYZE` (banco de desenvolvimento com catálogo VEKN e `bin/rails twda:import FILE=/tmp/claude-1831212669/twda/twda.json`) a consulta de candidatas, a contagem e a do par para um deck 12 + 60 com sementes comuns, registrando tempos e planos em "Evidence" desta tarefa. Acima de 1 s: registrar proposta de índice ou tabela derivada como pendência (needs_input), sem implementar. Atualizar `.specs/STATE.md` (Handoff da F5: branch, commits T1–T7, último `bin/ci`, medição, riscos residuais R1/R2/R7), a tabela de rastreabilidade da spec (SUG-NN → tarefa, status) e a seção "Requirement Traceability" deste arquivo; marcar `Done when` com evidência `arquivo:linha`.
**Where**: `.specs/STATE.md`
**Also**: `.specs/features/suggestions/spec.md`, `.specs/features/suggestions/tasks.md`
**Depends on**: None (Phase 2 complete)
**Reuses**: formato do Handoff da F4 em `.specs/STATE.md`
**Requirement**: SUG-12, SUG-16 (medição D6); SUG-01..SUG-16 (somente rastreabilidade)

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`

**Done when**:

- [x] Tempos de `EXPLAIN ANALYZE` das três consultas registrados com o tamanho do corpus e do deck; decisão "sem índice novo" ou pendência needs_input justificada pelo número (D6-A)
- [x] Handoff cita branch, commits T1–T7, resultado do último `bin/ci`, medição e riscos residuais
- [x] Tabela de rastreabilidade da spec com 16/16 requisitos e suas tarefas
- [x] `validate_spec.py .specs/features/suggestions/spec.md --strict` sem erros (`validate_state.py` fica para depois do `validation.md` do Verifier)

**Tests**: doc-checks (validate_spec.py --strict)
**Gate**: docs

**Commit**: `docs(suggestions): registrar medição, handoff e rastreabilidade da F5`

**Evidence**: medição num banco descartável (`vtes_suggestions_bench`, clonado de `vtes_development` e removido depois; nada gravado no desenvolvimento nem no teste) com a TWDA real (4.709 decks, 174.112 linhas, 0 não resolvidas). Deck do proprietário copiado do deck TWDA `2k6munduko`, o 12 + 60..90 de cartas mais comuns: 12 cripta + 89 biblioteca, 78 sementes, `base_total` 4.660. Tempos em `EXPLAIN ANALYZE`:

| Cenário | Candidatas | Wall `results` | `base_total` | Contagem | Página | Par | Consultas |
| ------- | ---------- | -------------- | ------------ | -------- | ------ | --- | --------- |
| Padrão | 3.660 | 480 ms | 18,7 ms | 56,1 ms | 99,8 ms | 367,7 ms | 7 |
| `exclude_present=0` | 3.738 | 544 ms | 26,9 ms | 54,6 ms | 100,3 ms | 427,6 ms | 7 |
| cripta + `legal_groups` + `owned` | 494 | 390 ms | 17,8 ms | 57,0 ms | 94,0 ms | 251,4 ms | 11 |

Todas abaixo de 1 s, então fica sem índice novo e sem tabela derivada (D6-A). Handoff da F5 em `.specs/STATE.md` (seção `## Handoff`). Rastreabilidade da spec: 16/16 `Implemented`, com as tarefas, em `.specs/features/suggestions/spec.md:110-125`. Gate N3 `bin/ci` (HEAD de código `09b7f27`): rubocop 205 arquivos sem ofensas, 823 runs, 4803 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0. `validate_spec.py --strict` e `validate_tasks.py --strict`: 0 erros, 0 avisos.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1:  T1 → T2 → T3 → T4 → T5
Phase 2:  T6 → T7
Phase 3:  T8
```

Lotes: B1 = Phase 1 (5, Arquiteto), B2 = Phase 2 (2, Desenvolvedor), B3 = Phase 3 (1, Arquiteto). Lotes em sequência, um papel por lote; o despacho segue a skill de orquestração do ambiente (`orca-orchestrator`).

---

## Task Granularity Check

| Task | Scope | Status |
| ---- | ----- | ------ |
| T1 | 1 método extraído | ✅ Granular |
| T2 | 1 PORO (consulta principal + normalização) | ⚠️ Coeso: núcleo da consulta; par, legalidade e posse separados |
| T3 | 1 consulta | ✅ Granular |
| T4 | 1 filtro | ✅ Granular |
| T5 | 1 consulta | ✅ Granular |
| T6 | 1 ação + rota + view | ⚠️ Coeso: uma página |
| T7 | 1 frame | ✅ Granular |
| T8 | medição + documentação | ✅ Granular |

## Diagram-Definition Cross-Check

| Task | Depends On (task body) | Diagram Shows | Status |
| ---- | ---------------------- | ------------- | ------ |
| T1 | None | start | ✅ Match |
| T2 | T1 | T1 → T2 | ✅ Match |
| T3 | T2 | T2 → T3 | ✅ Match |
| T4 | T3 | T3 → T4 | ✅ Match |
| T5 | T4 | T4 → T5 | ✅ Match |
| T6 | None (Phase 1 complete) | phase start | ✅ Match |
| T7 | T6 | T6 → T7 | ✅ Match |
| T8 | None (Phase 2 complete) | phase start | ✅ Match |

## Test Co-location Validation

| Task | Code Layer Created/Modified | Matrix Requires | Task Says | Status |
| ---- | --------------------------- | --------------- | --------- | ------ |
| T1: Predicado de grupos | PORO de domínio | unit | unit | ✅ OK |
| T2: Coocorrência | PORO de domínio | unit | unit | ✅ OK |
| T3: Par | PORO de domínio | unit | unit | ✅ OK |
| T4: Grupos legais | PORO de domínio | unit | unit | ✅ OK |
| T5: Posse | PORO de domínio | unit | unit | ✅ OK |
| T6: Recurso | Controller + rota + view | integration | integration | ✅ OK |
| T7: Painel | View + controller existente | integration | integration | ✅ OK |
| T8: Medição e handoff | Documentação | doc-checks | doc-checks | ✅ OK |

## Requirement Traceability

| Requirement | Tasks | Tests | Status |
| ----------- | ----- | ----- | ------ |
| SUG-01 | T2 | `test/models/deck/suggestions_test.rb` | Implemented |
| SUG-02 | T2 | `test/models/deck/suggestions_test.rb` | Implemented |
| SUG-03 | T2, T6 | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Implemented |
| SUG-04 | T3, T6 | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Implemented |
| SUG-05 | T2, T6 | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Implemented |
| SUG-06 | T2, T6 | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Implemented |
| SUG-07 | T1, T4, T6 | `test/models/deck/legality_test.rb`, `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Implemented |
| SUG-08 | T5, T6 | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Implemented |
| SUG-09 | T2, T6 | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Implemented |
| SUG-10 | T6, T7 | `test/controllers/deck_suggestions_controller_test.rb`, `test/controllers/decks_controller_test.rb` | Implemented |
| SUG-11 | T6, T7 | `test/controllers/deck_suggestions_controller_test.rb`, `test/controllers/decks_controller_test.rb` | Implemented |
| SUG-12 | T2, T3, T5, T8 | `test/models/deck/suggestions_test.rb` (`assert_queries_count`); medição na T8 | Implemented |
| SUG-13 | T2 | `test/models/deck/suggestions_test.rb` | Implemented |
| SUG-14 | T2, T3 | `test/models/deck/suggestions_test.rb` | Implemented |
| SUG-15 | T2 | `test/models/deck/suggestions_test.rb` | Implemented |
| SUG-16 | T2, T8 | `test/models/deck/suggestions_test.rb`; diff de `db/` vazio; medição na T8 | Implemented |

Coverage: 16 de 16 requisitos mapeados a tarefa e teste. A tabela da spec foi consolidada na T8 (16 de 16 `Implemented`, com as tarefas).
