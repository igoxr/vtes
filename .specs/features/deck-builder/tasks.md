# Deck Builder Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, adequacy review, Verifier, discrimination sensor).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Spec**: `.specs/features/deck-builder/spec.md`
**Context**: `.specs/features/deck-builder/context.md`
**Design**: `.specs/features/deck-builder/design.md`
**Status**: Draft, no pending decisions. DKB-01..06 = A (autonomous mode, 2026-11-24); AD-010 (deck lines by logical card, FK RESTRICT, `card_in_deck`) and AD-011 (canonical deck text format) in `.specs/STATE.md`.

Conventions (AD-007): code, routes, tables, columns, text-format tokens and I18n keys in English; every displayed text comes from `config/locales/pt-BR.yml` (`raise_on_missing_translations` is on in test). Card names, clans, types and disciplines show as in the VEKN source.

Environment (never committed): `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` exported in the shell; Ruby 4.0.10 via asdf (AD-008). Every battery runs under `flock /tmp/vtes-test-db.lock`, with `RAILS_ENV=test` and an explicit `PARALLEL_WORKERS`. Nobody edits the tree while a battery is running.

Test sizing (skill `dimensionar-gate-de-testes`): **N2** on every task, before the commit (the task's tests plus the boundary named in `Gate`); **N3** (`bin/ci`) on the last task of each phase and before merge. A migration, route, locale or layout change pulls N2 up to the boundary named in the task. A green gate below the required level is PARTIAL.

Test data: crypt/library cards are built with direct `Card.create!` (plus `card_clans`, `card_card_types`, `card_discipline_requirements`, `printings`) as in `test/models/printing_test.rb`; homonym cases use invented ids with the real shapes found in the catalog (base/advanced same group; same name in groups 2 and 6; `Theo Bell`-like trio G2, G2 ADV, G6; `Lodin (Olaf Holte)`; `419 Operation`; accented `Corine Marcón`). `name_search` is set explicitly (`unaccent(name)`) since the importer normally fills it.

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `config/ci.rb` (local gate: rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds), `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md` (N1/N2/N3); no coverage threshold configured, so strong defaults apply. Samples: `test/models/collection_item_test.rb`, `test/models/collection/printing_reference_test.rb`, `test/models/catalog/importer_test.rb`, `test/controllers/collection_items_controller_test.rb`, `test/integration/collection_csv_round_trip_test.rb`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Deck models (AR) + migrations | unit | Every validation and DB constraint (check, unique, FK cascade/restrict) 1:1 to the DECK-* of the task; boundaries 0, 1, 999, 1000, `"1.5"`; name 0/1/100/101 chars and line break | `test/models/deck_test.rb`, `test/models/deck_card_test.rb` | `bin/rails test test/models` |
| Domain POROs (`Deck::*`, `Catalog::CardReference`) | unit | All branches; 1:1 to the ACs; every error/violation key of design.md has a case; every spec edge case touching the class; bounded queries where design says "one query" | `test/models/deck/*_test.rb`, `test/models/catalog/card_reference_test.rb` | `bin/rails test test/models` |
| F1 importer boundary | integration | Reimport pruning a card held in a deck fails with catalog, decks and collections intact; prune of an unused card still succeeds | `test/models/catalog/importer_test.rb` | `bin/rails test test/models/catalog` |
| Line replacement (transaction, DB) | integration | Replace keeps other decks and collection untouched; consolidation; failure leaves the deck unchanged | `test/models/deck_test.rb` | `bin/rails test test/models` |
| Controllers + routes + views | integration | Every route: happy + edge + error; owner vs other user vs visitor (DECK-05/06/20/23); private vs public; pt-BR texts | `test/controllers/deck*_controller_test.rb`, `test/integration/deck_*_test.rb` | `bin/rails test test/controllers test/integration` |
| Locale / layout / config | none at their own layer | Covered by the test of the task that uses them; N3 build gate | - | `bin/ci` |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Environment variables exported in the shell, never in the repository.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Task with unit tests only | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models` |
| Full (N2) | Task with integration tests (importer, controller, route, locale, layout) | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Build (N3) | Last task of a phase; before merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |

Report: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, plus `runs/failures/errors/skips` and `EXIT=`.

---

## Execution Plan

Phases run sequentially; tasks within a phase run in order. Planned batches (~7 tasks, whole phases): B1 = [Phase 1 + Phase 2] (6 tasks), B2 = [Phase 3] (5 tasks), B3 = [Phase 4 + Phase 5] (8 tasks).

### Phase 1: Deck data and catalog boundary

**Role**: Desenvolvedor

```
T1 → T2 → T3
```

### Phase 2: Deck domain (legality, statistics, collection comparison)

**Role**: Arquiteto

```
T4 → T5 → T6
```

### Phase 3: Deck maintenance screens

**Role**: Desenvolvedor

```
T7 → T8 → T9 → T10 → T11
```

### Phase 4: Text import and export

**Role**: Arquiteto

```
T12 → T13 → T14 → T15 → T16 → T17
```

### Phase 5: Public decks and collection comparison screens

**Role**: Desenvolvedor

```
T18 → T19
```

---

## Task Breakdown

### T1: Decks table and model

**What**: Migration creating `decks` (design "Data Models": FK user CASCADE, `name` NOT NULL with length check 1..100, `public` NOT NULL default false, index `(user_id, updated_at)`) and the `Deck` model with `NAME_LENGTH`, validations (presence, length, no `\r`/`\n`), `scope :visible_to`, `#to_param` (`"#{id}-#{name.parameterize}"`); `User has_many :decks, dependent: :destroy`.
**Where**: `app/models/deck.rb`
**Also**: `db/migrate/*_create_decks.rb`, `db/schema.rb`, `app/models/user.rb`, `config/locales/pt-BR.yml` (`activerecord.models.deck`, `activerecord.attributes.deck.*`), `test/models/deck_test.rb`
**Depends on**: None
**Reuses**: `app/models/application_record.rb`, check-constraint style of `collection_items` (`db/schema.rb`)
**Requirement**: DECK-01, DECK-04, DECK-18

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (validations): name of 1 and 100 chars accepted; blank, 101 chars, with `\n` and with `\r` rejected; new deck is private (`public == false`) (DECK-01)
- [x] Tests (DB): `update_column`/`insert_all` bypassing validation hits the name check; deleting the user deletes their decks only (another user's deck stays)
- [x] Tests (`visible_to`): `visible_to(nil)` returns only public decks; `visible_to(owner)` returns owner's private + all public; `visible_to(other)` excludes owner's private deck (DECK-18)
- [x] Gate check passes (Quick N2 + `test/models` boundary; migration → schema load)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(deck-builder): criar decks privados por usuário`

---

### T2: Deck lines table and model

**What**: Migration creating `deck_cards` (FK deck CASCADE, FK card **RESTRICT**, `quantity` check 1..999, unique `(deck_id, card_id)`, index `card_id`) and the `DeckCard` model with `QUANTITY_RANGE`, validations, `belongs_to :deck, touch: true`, `#section`, `#save` rescuing `RecordNotUnique`, and `DeckCard.add(deck:, card:, quantity:)` inside `deck.with_lock`; `Deck has_many :deck_cards, dependent: :delete_all` and `Deck#lines` (preloads of design "Components"); `Card has_many :deck_cards`.
**Where**: `app/models/deck_card.rb`
**Also**: `db/migrate/*_create_deck_cards.rb`, `db/schema.rb`, `app/models/deck.rb`, `app/models/card.rb`, `config/locales/pt-BR.yml` (`activerecord.attributes.deck_card.*`), `test/models/deck_card_test.rb`
**Depends on**: T1
**Reuses**: `CollectionItem.add` and `CollectionItem#save` patterns (`app/models/collection_item.rb`)
**Requirement**: DECK-02, DECK-04

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (validations): quantity 1 and 999 accepted; 0, 1000, -1, `"1.5"`, `"abc"`, nil rejected (DECK-02); card required; `section` is `"crypt"` for a crypt card and `"library"` for a library card
- [x] Tests (DB): bypassing validation hits the quantity check and the unique `(deck_id, card_id)` → `RecordNotUnique`; the same card may be in two decks; deleting a card referenced by a line raises `ActiveRecord::InvalidForeignKey`; destroying a deck deletes its lines and leaves other decks' lines and every `collection_items` row intact (DECK-04)
- [x] Tests (`DeckCard.add`): new card creates a line; existing card increments; a sum past 999 returns the record with errors and leaves the stored quantity unchanged; adding to deck A never changes deck B (DECK-02); `deck.updated_at` moves on add
- [x] Gate check passes (Quick N2 + `test/models` boundary; migration → schema load)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(deck-builder): registrar cartas do deck por carta lógica`

---

### T3: Catalog import fails instead of pruning a card held in a deck

**What**: `Catalog::Importer#apply` rescue (outside the transaction, as in AD-009) also handles `ActiveRecord::InvalidForeignKey` whose message mentions `deck_cards`, returning `ImportResult.failure([ImportError.new(key: :card_in_deck)], warnings)`; any other FK error still re-raises. pt-BR message under `catalog.import.problems.card_in_deck`. Implements AD-010.
**Where**: `app/models/catalog/importer.rb`
**Also**: `config/locales/pt-BR.yml`, `test/models/catalog/importer_test.rb`
**Depends on**: T2
**Reuses**: `CatalogImportHelper#import_catalog_fixture`, existing `printing_in_collection` rescue
**Requirement**: DECK-04

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: import the fixture, put one card in a deck, reimport with that card removed → failure with key `card_in_deck`; card, its printings, the deck line and catalog counts unchanged
- [x] Test (regression): reimport of the unchanged fixture while a card is held in a deck succeeds and the deck line keeps its `card_id` and quantity (cards are upserted by id, never deleted and reinserted)
- [x] Test: reimport pruning a card in nobody's deck or collection still succeeds (F1 behavior kept); the existing `printing_in_collection` cases still pass with no edits to their assertions
- [x] Gate check passes (Build N3, last task of Phase 1: `bin/ci`) -- PARTIAL (bundler-audit preexistente): all steps green except `bin/bundler-audit` (Rails 8.1.4 advisories, pre-existing, Gemfile.lock untouched); rubocop, brakeman, importmap audit, 475 tests (0 failures/errors/skips) and seeds pass

**Tests**: integration
**Gate**: build

**Commit**: `fix(catalog): recusar importação que removeria carta usada em deck`

---

### T4: Deck legality rules

**What**: `Deck::Legality` per design ("Components"): `CRYPT_MIN`, `LIBRARY_RANGE`, `#violations`, `#legal?`, `#crypt_groups`, with `ANY` neutral (DKB-05); pt-BR messages `decks.legality.*` with interpolated counts/groups.
**Where**: `app/models/deck/legality.rb`
**Also**: `config/locales/pt-BR.yml` (`decks.legality.*`), `test/models/deck/legality_test.rb`
**Depends on**: None (requires Phase 1 complete)
**Reuses**: `Deck#lines` (T2); plain `Data` lines for unit cases
**Requirement**: DECK-07, DECK-08, DECK-09, DECK-10

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (crypt, DECK-07): 11 copies → `crypt_too_small`; 12 → ok; 40 → ok (no maximum); copies of one card count by quantity
- [x] Tests (library, DECK-08): 59 → `library_too_small`; 60 and 90 → ok; 91 → `library_too_large`; empty deck → exactly `crypt_too_small` + `library_too_small`
- [x] Tests (groups, DECK-09): only G3 → ok; G2+G3 → ok; G2+G4 → `crypt_groups_invalid`; G2+G3+G4 → invalid; G6+G7 → ok; G3+ANY → ok; ANY only → ok; G2+G4+ANY → invalid; `crypt_groups` returns sorted concrete groups
- [x] Tests (DECK-10): every violation key has a pt-BR message (no missing translation); a legal deck has no violations
- [x] Gate check passes (Quick N2; executed Full N2 `bin/rails test` because of the locale change: 486 runs, 0 failures/errors/skips)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(deck-builder): validar legalidade estrutural do deck`

---

### T5: Deck statistics

**What**: `Deck::Statistics` with `Crypt` (total, capacity min/max/average weighted by copies, clans, groups) and `Library` (total, types, disciplines with `:none` bucket) per design "Components" and "Tech Decisions".
**Where**: `app/models/deck/statistics.rb`
**Also**: `test/models/deck/statistics_test.rb`
**Depends on**: T4
**Reuses**: `Card` associations `clans`, `card_types`, `card_discipline_requirements`
**Requirement**: DECK-11, DECK-12

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (crypt, DECK-11): 2× cap 4 + 1× cap 10 → total 3, min 4, max 10, average 6.0 (plan said 5.33, an arithmetic slip: 18/3 = 6; the 2-decimal rounding is asserted with 2× cap 3 + 1× cap 10 → 5.33); clan counts by copies; a two-clan card counts in both; groups `{"4"=>2, "5"=>1}`-style map; `ANY` appears as its own group key; empty crypt → total 0 and nil capacities
- [x] Tests (library, DECK-12): totals by copies; a `Action Modifier/Reaction` card counts in both types; a card requiring `dom` or `pre` counts in both disciplines; a card with no requirement goes to `:none`; empty library → total 0, empty maps
- [x] Ordering: buckets sorted by count desc, then name
- [x] Gate check passes (Quick N2: `bin/rails test test/models`, 354 runs, 0 failures/errors/skips)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(deck-builder): calcular estatísticas de cripta e biblioteca`

---

### T6: Deck versus collection comparison

**What**: `Deck::CollectionComparison.new(deck, user)` with `#rows` (`Row`, `PrintingCount`) and `#totals` per design: owned summed over every printing/condition/language of the card for that user only; `missing = max(required - owned, 0)`; one aggregate query.
**Where**: `app/models/deck/collection_comparison.rb`
**Also**: `test/models/deck/collection_comparison_test.rb`
**Depends on**: T5
**Reuses**: `CollectionItem`, `Printing`, `CardSet`
**Requirement**: DECK-21, DECK-22

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (DECK-21): required 3, owned 1 → missing 2; owned 5 → missing 0 (never negative); card not owned → owned 0, missing 3; another user's items never counted
- [x] Tests (DECK-22): items of one card in two printings (and two conditions of one printing) → owned is the sum and `printings` lists each printing once with its summed quantity, ordered by set release date
- [x] Totals per section sum required, owned capped at required, and missing
- [x] Query count is bounded regardless of the number of lines (`assert_queries_count(4)` with 1 and 21 lines: deck lines, cards, one aggregate over printings, card sets preload)
- [x] Gate check passes (Build N3, last task of Phase 2: `bin/ci`) -- PARTIAL (bundler-audit preexistente): all steps green except `bin/bundler-audit` (Rails 8.1.4 advisories, pre-existing, Gemfile.lock untouched); rubocop, brakeman, importmap audit, 503 tests (0 failures/errors/skips) and seeds pass

**Tests**: unit
**Gate**: build

**Commit**: `feat(deck-builder): comparar deck com a coleção por impressão`

---

### T7: Deck list, creation and navigation

**What**: `resources :decks` (only `index new create show`: `show` is declared now so `deck_path` exists for the create redirect; its action and view land in T8; the rest are added as their tasks land); `DecksController#index` (owner's decks: name, visibility, crypt/library totals, legal badge, ordered by `updated_at DESC`, empty state) and `new`/`create` (private deck, redirect to deck page); `decks/_form`; "Meus decks" link in the layout for authenticated users.
**Where**: `app/controllers/decks_controller.rb`
**Also**: `config/routes.rb`, `app/views/decks/index.html.erb`, `app/views/decks/new.html.erb`, `app/views/decks/_form.html.erb`, `app/views/layouts/application.html.erb`, `config/locales/pt-BR.yml` (`decks.*`, `layouts.application.decks`), `test/controllers/decks_controller_test.rb`
**Depends on**: None (requires Phase 2 complete)
**Reuses**: `CollectionsController` structure, `SessionTestHelper#sign_in_as`, `Deck::Legality`
**Requirement**: DECK-01, DECK-03, DECK-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: `GET /decks`, `GET /decks/new`, `POST /decks` without a session → redirect to sign-in and no deck created (DECK-05)
- [x] Tests: `POST /decks` creates a private deck owned by the signed-in user and redirects to `deck_path` (assert the record and the `Location` header; the page itself is tested in T8) (DECK-01); invalid name → 422 with pt-BR message
- [x] Tests: user one's list shows only their decks, none of user two's (DECK-03); empty state shows the pt-BR text and a link to `/decks/new`; legal/illegal badge rendered
- [x] Layout shows the decks link only with a session
- [x] Gate check passes (Full N2, boundary routes + `test/controllers`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(deck-builder): listar e criar decks do usuário`

---

### T8: Deck page with lines, legality and statistics

**What**: `DecksController#show` for the owner (`Current.user.decks.find`; public access comes in T18): Crypt and Library sections (`decks/_section`: canonical name text, quantity, card link; crypt capacity, clans, group), `decks/_legality` (each violation in pt-BR or "Deck legal") and `decks/_statistics`.
**Where**: `app/views/decks/show.html.erb`
**Also**: `app/controllers/decks_controller.rb`, `config/routes.rb`, `app/views/decks/_section.html.erb`, `app/views/decks/_legality.html.erb`, `app/views/decks/_statistics.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/decks_controller_test.rb`
**Depends on**: T7
**Reuses**: `Deck#lines`, `Deck::Legality`, `Deck::Statistics`
**Requirement**: DECK-03, DECK-07, DECK-08, DECK-09, DECK-10, DECK-11, DECK-12

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: owner sees crypt lines under "Cripta" and library lines under "Biblioteca" with quantities; another user and a visitor get 404 / sign-in (until T18 opens public read) (DECK-03)
- [x] Tests (DECK-10): an empty deck shows the crypt and library violations in pt-BR; a 12-crypt/60-library same-group deck shows "Deck legal"; a G2+G4 crypt shows the group violation
- [x] Tests (DECK-11/12): page shows crypt total, min/max/average capacity, clan and group counts, library total, type and discipline counts (values from a known setup)
- [x] Query count of `show` bounded (no N+1 over lines)
- [x] Gate check passes (Full N2)

**Tests**: integration
**Gate**: full

**Commit**: `feat(deck-builder): exibir deck com legalidade e estatísticas`

---

### T9: Edit, publish toggle and removal of a deck

**What**: `DecksController#edit/update/destroy` via `Current.user.decks.find`: edit name and `public` checkbox (pt-BR labels "Público"); destroy deletes the deck and its lines; owner controls (edit, delete) on the deck page.
**Where**: `app/controllers/decks_controller.rb`
**Also**: `config/routes.rb`, `app/views/decks/edit.html.erb`, `app/views/decks/_form.html.erb`, `app/views/decks/show.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/decks_controller_test.rb`
**Depends on**: T8
**Reuses**: `owned_item` pattern of `CollectionItemsController`
**Requirement**: DECK-03, DECK-04, DECK-05, DECK-06, DECK-18, DECK-19

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: owner renames and toggles `public` on/off; values persisted (DECK-18/19 flag); invalid name → 422
- [x] Tests: `DELETE` removes the deck and its lines; another deck of the same user and the user's collection items unchanged (DECK-04)
- [x] Tests: user two `GET edit`, `PATCH`, `DELETE` on user one's deck (private **and** public) → 404, deck unchanged, body without the deck's lines (DECK-06); without session → sign-in, nothing changed (DECK-05)
- [x] Gate check passes (Full N2)

**Tests**: integration
**Gate**: full

**Commit**: `feat(deck-builder): editar, publicar e remover deck`

---

### T10: Add a card to a deck from the card page

**What**: `resources :deck_cards, only: :create`; `DeckCardsController#create` loads the deck through `Current.user.decks.find(deck_id)` and the card by id, calls `DeckCard.add`, redirects to the deck page with a pt-BR notice (so the legality of the changed deck is shown, DECK-10), or re-renders `cards/show` with 422; `cards/_deck_form` on the card page (own decks select + quantity; link to create a deck when the user has none; link to sign in without a session).
**Where**: `app/controllers/deck_cards_controller.rb`
**Also**: `config/routes.rb`, `app/views/cards/_deck_form.html.erb`, `app/views/cards/show.html.erb`, `config/locales/pt-BR.yml` (`deck_cards.*`, `cards.deck_form.*`), `test/controllers/deck_cards_controller_test.rb`
**Depends on**: T9
**Reuses**: `CollectionItemsController#create`, `cards/_printings` form pattern
**Requirement**: DECK-02, DECK-05, DECK-06, DECK-10

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Test (DECK-10): after a successful add the response redirects to the deck page, which shows the legality panel with the rules still violated
- [x] Tests: add a crypt card and a library card → lines in the right sections; adding again increments (DECK-02); quantity 0 / 1000 / `"1.5"` → 422 with pt-BR message and no change
- [x] Tests: `deck_id` of user two's deck → 404, no line created (DECK-06); without session → sign-in, nothing created (DECK-05)
- [x] Tests (view): card page lists only the signed-in user's decks in the select; user without decks sees the create-deck link; visitor sees the sign-in link
- [x] Gate check passes (Full N2)

**Tests**: integration
**Gate**: full

**Commit**: `feat(deck-builder): adicionar carta ao deck pela página da carta`

---

### T11: Change quantity and remove a deck line

**What**: Nested `resources :cards, only: %i[update destroy], controller: "deck_cards"` under decks; `DeckCardsController#update/destroy` via `Current.user.decks.find(params[:deck_id]).deck_cards.find(params[:id])`; quantity field and remove button per line on the owner's deck page; redirect to the deck page (legality re-evaluated, DECK-10).
**Where**: `app/controllers/deck_cards_controller.rb`
**Also**: `config/routes.rb`, `app/views/decks/_section.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/deck_cards_controller_test.rb`
**Depends on**: T10
**Reuses**: `CollectionItemsController#update/destroy`
**Requirement**: DECK-02, DECK-05, DECK-06, DECK-10

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: update quantity persists; 0 / 1000 → 422 with pt-BR message and stored value unchanged (DECK-02); destroy removes only that line; other decks unchanged
- [x] Tests: after an update that brings the library to 60, the deck page no longer lists `library_too_small` (DECK-10)
- [x] Tests: user two updating/removing a line of user one's deck → 404, line unchanged; line id of another deck under the owner's deck id → 404; without session → sign-in (DECK-05, DECK-06)
- [x] Gate check passes (Build N3, last task of Phase 3: `bin/ci`) -- PARTIAL (bundler-audit preexistente): all steps green except `bin/bundler-audit` (Rails 8.1.4 advisories, pre-existing, Gemfile.lock untouched); rubocop, brakeman, importmap audit, 544 tests (0 failures/errors/skips) and seeds pass

**Tests**: integration
**Gate**: build

**Commit**: `feat(deck-builder): alterar e remover linhas do deck`

---

### T12: Card reference parsing, labels and resolution

**What**: `Catalog::CardReference` per design ("Components"): `Reference`, `.parse(kind, text)` (trailing `(G<n>)`, `(G<n> ADV)`, `(ADV)`, `(GANY)` qualifiers only), `.label(card)` (KRCG `full_name` style for crypt), `.resolve(references)` in one query by `lower(name_search) = lower(unaccent(name))` within kind, filtered by stated group/advanced; returns card, `:not_found` or candidates. Implements AD-011.
**Where**: `app/models/catalog/card_reference.rb`
**Also**: `test/models/catalog/card_reference_test.rb`
**Depends on**: None (requires Phase 3 complete)
**Reuses**: `cards.name_search` (`app/models/catalog/importer.rb:117`), PostgreSQL `unaccent`, `Collection::PrintingReference` shape
**Requirement**: DECK-13, DECK-14, DECK-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (`parse`): `Alan Sovereign (G3 ADV)` → group 3, advanced; `X (G2)` → group 2, not advanced; `X (ADV)` → advanced, no group; `Lodin (Olaf Holte)` and `Khazar's Diary (Endless Night)` keep the full name; `Lodin (Olaf Holte) (G4)` → name `Lodin (Olaf Holte)`, group 4
- [x] Tests (`label`): library → name; crypt base → `Name (G3)`; advanced → `Name (G3 ADV)`; group ANY → `Name` / `Name (ADV)`
- [x] Tests (`resolve`): unique library name resolves; case and accent differences resolve (`corine marcon` → `Corine Marcón`); unknown name → `:not_found`; library name looked up as crypt → `:not_found`; plain crypt name with base+advanced → candidates (both); `Theo Bell`-like trio: plain → 3 candidates, `(G6)` → G6 card, `(G2)` → G2 base, `(G2 ADV)` → advanced; `label` of every card of every homonym setup resolves back to that same card (DECK-17)
- [x] `resolve` runs a bounded number of queries for any number of references
- [x] Gate check passes (Quick N2) -- 370 runs, 0 failures/errors/skips

**Tests**: unit
**Gate**: quick

**Commit**: `feat(deck-builder): resolver nomes de carta em listas de texto`

---

### T13: Canonical deck text export builder

**What**: `Deck::TextExport.new(deck).to_s` per design "Text export": `Deck Name:` line, `Crypt (N cards)` and `Library (N cards)` headers with totals, `<q>x <label>` lines ordered by label, empty sections with `(0 cards)`, UTF-8, `\n`, trailing newline.
**Where**: `app/models/deck/text_export.rb`
**Also**: `test/models/deck/text_export_test.rb`
**Depends on**: T12
**Reuses**: `Catalog::CardReference.label`, `Deck#lines`
**Requirement**: DECK-16, DECK-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: exact expected string for a deck with 2 crypt and 2 library cards (headers, totals, order, `x` format, trailing newline) (DECK-16); empty deck → both headers with `(0 cards)`; accented names exported as UTF-8 unchanged; advanced and group homonyms use their canonical labels
- [x] Gate check passes (Quick N2) -- 374 runs, 0 failures/errors/skips

**Tests**: unit
**Gate**: quick

**Commit**: `feat(deck-builder): gerar texto canônico do deck`

---

### T14: Deck text import parser and classifier

**What**: `Deck::TextImport.call(text, resolutions: {})` per design "Text import": limits, grammar (metadata before first header, section headers with optional declared total, mandatory `x`, crypt name cut at tab/2+ spaces, library sub-headers ignored), structural errors, line errors, ambiguity candidates and resolutions (only a listed candidate is accepted), consolidation, `declared_total_mismatch` warning; pt-BR messages `deck_imports.errors.*` / `deck_imports.warnings.*`. No writes.
**Where**: `app/models/deck/text_import.rb`
**Also**: `config/locales/pt-BR.yml`, `test/models/deck/text_import_test.rb`
**Depends on**: T13
**Reuses**: `Catalog::CardReference.parse/.resolve`, `DeckCard::QUANTITY_RANGE`
**Requirement**: DECK-13, DECK-14, DECK-15, DECK-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (DECK-13): text with `Deck Name:`, TWDA event header, `Crypt (12 cards, min=4, max=38, avg=5.75)`, TWDA crypt line with extra columns, `Library (90 cards)`, `Master (19; 2 trifle)` sub-header and `Nx Name` lines → every line resolved, `applicable?` true, `quantities` correct
- [x] Tests (DECK-14): unknown name → `card_not_found` with section, line number and text; ambiguous plain crypt name → `card_ambiguous` with candidate labels and `applicable?` false; a resolution naming one candidate resolves it; a resolution naming a non-candidate card id is ignored (still ambiguous)
- [x] Tests (DECK-15): blank text → `text_blank`; 64 KiB + 1 byte → `text_too_large`; 2,001 lines → `too_many_lines`; no section header, only `Crypt` or only `Library` → `section_missing` (both headers are required; an empty section is written as a header with no lines); card line before any header → `card_outside_section`; `0x Name` and `1000x Name` → `quantity_invalid`; `419 Operation` (no `x`) inside a section → `line_unparseable`; `1x 419 Operation` resolves
- [x] Tests (DECK-17 edge): two lines of the same card consolidate into one quantity; sum past 999 → `quantity_total_exceeded` on each of those lines; declared total different from parsed total → warning only
- [x] Test: `TextExport` output of a deck with homonyms parses back to the same `quantities` (DECK-17)
- [x] Gate check passes (Quick N2; ran the whole `bin/rails test` because of the locale change) -- 575 runs, 0 failures/errors/skips. Deviation: extra structural error `text_invalid` (invalid UTF-8 or NUL byte) and a leading BOM is stripped

**Tests**: unit
**Gate**: quick

**Commit**: `feat(deck-builder): interpretar e classificar texto importado`

---

### T15: Deck export route

**What**: Nested `resource :export, only: :show, controller: "deck_exports"`; `DeckExportsController#show` for the owner (`Current.user.decks.find`; public access is added in T18) sends `Deck::TextExport` as UTF-8 `text/plain` attachment `<name-parameterized>.txt`; "Exportar texto" link on the deck page.
**Where**: `app/controllers/deck_exports_controller.rb`
**Also**: `config/routes.rb`, `app/views/decks/show.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/deck_exports_controller_test.rb`
**Depends on**: T14
**Reuses**: `CollectionExportsController#show` (`send_data` pattern)
**Requirement**: DECK-16

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: owner `GET /decks/:id/export.txt` → 200, `text/plain; charset=utf-8`, attachment filename, body equal to `Deck::TextExport` (DECK-16); user two → 404 for a private deck; without session → sign-in
- [x] Gate check passes (Full N2) -- 580 runs, 0 failures/errors/skips

**Tests**: integration
**Gate**: full

**Commit**: `feat(deck-builder): exportar deck em texto`

---

### T16: Import form and preview

**What**: Nested `resource :import, only: %i[new create], controller: "deck_imports"`; `DeckImportsController#new` (textarea, format help in pt-BR) and `#create` (structural errors → 422 form; otherwise 200 preview: lines by section with status, errors, candidate select per ambiguous line, warnings, resulting totals and `Deck::Legality` of the result, "substitui o conteúdo do deck" warning, hidden text). Deck via `Current.user.decks.find`; nothing written.
**Where**: `app/controllers/deck_imports_controller.rb`
**Also**: `config/routes.rb`, `app/views/deck_imports/new.html.erb`, `app/views/deck_imports/preview.html.erb`, `app/views/decks/show.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/deck_imports_controller_test.rb`
**Depends on**: T15
**Reuses**: `Deck::TextImport`, `Deck::Legality`, `decks/_legality`
**Requirement**: DECK-13, DECK-14, DECK-15

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: valid text → 200 preview listing each card with quantity and section; deck lines unchanged after the request (DECK-13)
- [x] Tests: ambiguous line → preview shows section, line number, text and one option per candidate; unknown card → error shown (DECK-14)
- [x] Tests: blank / oversized / no-section text → 422 with the pt-BR error; deck unchanged (DECK-15)
- [x] Tests: user two → 404 on `new` and `create` for user one's deck (private and public); without session → sign-in
- [x] Gate check passes (Full N2) -- 589 runs, 0 failures/errors/skips. The preview form posts back to `create` ("Atualizar prévia") so a chosen candidate can be reviewed; T17 adds the confirm button

**Tests**: integration
**Gate**: full

**Commit**: `feat(deck-builder): pré-visualizar importação de texto`

---

### T17: Import confirm replaces deck lines

**What**: `Deck#replace_lines!(quantities_by_card_id)` (in `with_lock`: delete lines, `insert_all`, `touch`) and `post :confirm` on the import resource: `DeckImportsController#confirm` re-parses `text` with `resolutions`; not `applicable?` → 422 preview; otherwise `replace_lines!` and redirect to the deck page with a pt-BR notice.
**Where**: `app/controllers/deck_imports_controller.rb`
**Also**: `app/models/deck.rb`, `config/routes.rb`, `app/views/deck_imports/preview.html.erb`, `config/locales/pt-BR.yml`, `test/models/deck_test.rb`, `test/controllers/deck_imports_controller_test.rb`, `test/integration/deck_text_round_trip_test.rb`
**Depends on**: T16
**Reuses**: `Deck::TextImport`, `CollectionImport#apply!` transaction style
**Requirement**: DECK-14, DECK-15, DECK-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (model): `replace_lines!` replaces the lines with the given quantities; other decks and `collection_items` unchanged; an invalid quantity raises and leaves the old lines (transaction rollback)
- [x] Tests (controller): confirm with every line resolved replaces the deck's lines; confirm with an unresolved ambiguity or an error → 422, deck unchanged (DECK-14/15); confirm with resolutions picks the chosen candidates; tampered resolution → 422, unchanged; user two → 404
- [x] Integration test (DECK-17, spec "Independent Test"): a deck with crypt homonyms (base/advanced, group pair), accented names and repeated lines is exported, imported into an empty deck and confirmed with zero errors; `(card_id, quantity)` sets equal, one line per card
- [x] Gate check passes (Build N3, last task of Phase 4: `bin/ci`) -- PARTIAL (bundler-audit preexistente): all steps green except `bin/bundler-audit` (Rails 8.1.4 advisories, pre-existing, Gemfile.lock untouched); setup, rubocop (167 files, 0 offenses), importmap audit, brakeman (0 warnings), 600 tests (0 failures/errors/skips) and seeds pass

**Tests**: integration
**Gate**: build

**Commit**: `feat(deck-builder): aplicar importação de texto ao deck`

---

### T18: Public read of decks

**What**: `allow_unauthenticated_access only: :show` on `DecksController` and `DeckExportsController`; both call `authenticated?` and load `Deck.visible_to(Current.user).find`; owner-only controls rendered only for the owner; public page never renders collection data (the comparison link for authenticated readers is added with its route in T19).
**Where**: `app/controllers/decks_controller.rb`
**Also**: `app/controllers/deck_exports_controller.rb`, `app/views/decks/show.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/decks_controller_test.rb`, `test/controllers/deck_exports_controller_test.rb`
**Depends on**: None (requires Phase 4 complete)
**Reuses**: `Deck.visible_to` (T1), `Authentication#authenticated?`
**Requirement**: DECK-18, DECK-19, DECK-20, DECK-23

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (DECK-18): visitor and user two read a public deck page and its export (200) without edit/delete/import/line controls
- [x] Tests (DECK-19): after the owner unpublishes, the visitor's next request → 404; the owner still reads it (signed in, `show` and export of their own private deck → 200)
- [x] Tests (DECK-20): visitor on a private deck and on a missing id → 404 with identical body shape (no deck name in the response)
- [x] Tests (DECK-23): public page for a visitor contains no collection quantities
- [x] Gate check passes (Full N2) -- 602 runs (test/controllers + test/models), 0 failures/errors/skips; the visitor-redirect expectations for private deck show/export became 404 (DECK-20); the 404 body test uses `ProductionErrorPagesHelper` because the test env debug page echoes the id

**Tests**: integration
**Gate**: full

**Commit**: `feat(deck-builder): permitir leitura pública de decks publicados`

---

### T19: Collection comparison page

**What**: Nested `resource :comparison, only: :show, controller: "deck_comparisons"`; `DeckComparisonsController#show` (session required; deck from `Deck.visible_to(Current.user)`; collection always `Current.user`'s) rendering per section: card, required, owned, missing and the per-printing breakdown, plus section totals; link from the deck page for authenticated readers.
**Where**: `app/controllers/deck_comparisons_controller.rb`
**Also**: `config/routes.rb`, `app/views/deck_comparisons/show.html.erb`, `app/views/decks/show.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/deck_comparisons_controller_test.rb`
**Depends on**: T18
**Reuses**: `Deck::CollectionComparison`
**Requirement**: DECK-21, DECK-22, DECK-23

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (DECK-21): owner with items in two printings of a card sees required, owned (sum) and missing; a card not owned shows 0 and the full quantity missing; never a negative missing
- [x] Tests (DECK-22): breakdown lists each printing (set) with its quantity
- [x] Tests: user two comparing user one's **public** deck sees user two's own quantities, never user one's; user two on a private deck → 404
- [x] Tests (DECK-23): visitor → redirect to sign-in, no collection data in the response
- [x] Query count bounded
- [x] Gate check passes (Build N3, last task of the feature: `bin/ci`) -- PARTIAL (bundler-audit preexistente): all steps green except `bin/bundler-audit` (Rails 8.1.4 advisories, pre-existing, Gemfile.lock untouched); setup, rubocop (170 files, 0 offenses), importmap audit, brakeman (0 warnings), 618 tests (0 failures/errors/skips) and seeds pass

**Tests**: integration
**Gate**: build

**Commit**: `feat(deck-builder): exibir tenho × falta do deck com a coleção`

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1:  T1 → T2 → T3
Phase 2:  T4 → T5 → T6
Phase 3:  T7 → T8 → T9 → T10 → T11
Phase 4:  T12 → T13 → T14 → T15 → T16 → T17
Phase 5:  T18 → T19
```

Batches: B1 = Phases 1 + 2 (6), B2 = Phase 3 (5), B3 = Phases 4 + 5 (8). Batches run sequentially. 19 tasks > 8, so delegation follows the environment's orchestration skill (`orca-orchestrator`). B1 and B3 each span two roles (Desenvolvedor + Arquiteto); the orchestrator may split them at the phase boundary (then B1a/B1b and B3a/B3b).

---

## Task Granularity Check

| Task | Scope | Status |
| ---- | ----- | ------ |
| T1 | 1 model + migration | ✅ Granular |
| T2 | 1 model + migration | ✅ Granular |
| T3 | 1 rescue branch + locale key | ✅ Granular |
| T4 | 1 PORO | ✅ Granular |
| T5 | 1 PORO | ✅ Granular |
| T6 | 1 PORO | ✅ Granular |
| T7 | 3 actions + form + nav link | ⚠️ Cohesive: list → create |
| T8 | 1 action + 3 partials | ⚠️ Cohesive: one page |
| T9 | 3 actions of one resource | ⚠️ Cohesive: same ownership rule |
| T10 | 1 action + card-page form | ✅ Cohesive |
| T11 | 2 actions of one resource | ✅ Cohesive |
| T12 | 1 PORO | ✅ Granular |
| T13 | 1 PORO | ✅ Granular |
| T14 | 1 PORO | ✅ Granular |
| T15 | 1 action | ✅ Granular |
| T16 | 2 actions (form → preview) | ✅ Cohesive |
| T17 | 1 action + 1 model method + round-trip test | ⚠️ Cohesive: confirm needs the replace |
| T18 | access rule on 2 `show` actions | ✅ Cohesive |
| T19 | 1 action + view | ✅ Granular |

## Diagram-Definition Cross-Check

| Task | Depends On (task body) | Diagram Shows | Status |
| ---- | ---------------------- | ------------- | ------ |
| T1 | None | start | ✅ Match |
| T2 | T1 | T1 → T2 | ✅ Match |
| T3 | T2 | T2 → T3 | ✅ Match |
| T4 | None (Phase 1 complete) | phase start | ✅ Match |
| T5 | T4 | T4 → T5 | ✅ Match |
| T6 | T5 | T5 → T6 | ✅ Match |
| T7 | None (Phase 2 complete) | phase start | ✅ Match |
| T8 | T7 | T7 → T8 | ✅ Match |
| T9 | T8 | T8 → T9 | ✅ Match |
| T10 | T9 | T9 → T10 | ✅ Match |
| T11 | T10 | T10 → T11 | ✅ Match |
| T12 | None (Phase 3 complete) | phase start | ✅ Match |
| T13 | T12 | T12 → T13 | ✅ Match |
| T14 | T13 | T13 → T14 | ✅ Match |
| T15 | T14 | T14 → T15 | ✅ Match |
| T16 | T15 | T15 → T16 | ✅ Match |
| T17 | T16 | T16 → T17 | ✅ Match |
| T18 | None (Phase 4 complete) | phase start | ✅ Match |
| T19 | T18 | T18 → T19 | ✅ Match |

## Test Co-location Validation

| Task | Code Layer Created/Modified | Matrix Requires | Task Says | Status |
| ---- | --------------------------- | --------------- | --------- | ------ |
| T1: Decks | Deck model + migration | unit | unit | ✅ OK |
| T2: Deck lines | Deck model + migration | unit | unit | ✅ OK |
| T3: Importer boundary | F1 importer boundary | integration | integration | ✅ OK |
| T4: Legality | Domain PORO | unit | unit | ✅ OK |
| T5: Statistics | Domain PORO | unit | unit | ✅ OK |
| T6: Comparison | Domain PORO | unit | unit | ✅ OK |
| T7: List/create | Controller + route + view | integration | integration | ✅ OK |
| T8: Deck page | Controller + view | integration | integration | ✅ OK |
| T9: Edit/publish/remove | Controller + route + view | integration | integration | ✅ OK |
| T10: Add from card page | Controller + route + view | integration | integration | ✅ OK |
| T11: Line edit/remove | Controller + route + view | integration | integration | ✅ OK |
| T12: Card reference | Domain PORO | unit | unit | ✅ OK |
| T13: Text export | Domain PORO | unit | unit | ✅ OK |
| T14: Text import | Domain PORO | unit | unit | ✅ OK |
| T15: Export route | Controller + route | integration | integration | ✅ OK |
| T16: Import preview | Controller + route + view | integration | integration | ✅ OK |
| T17: Import confirm | Line replacement + controller + round-trip | integration | integration | ✅ OK |
| T18: Public read | Controller + view | integration | integration | ✅ OK |
| T19: Comparison page | Controller + route + view | integration | integration | ✅ OK |

## Requirement Traceability

| Requirement | Tasks | Status |
| ----------- | ----- | ------ |
| DECK-01 | T1, T7 | Implemented |
| DECK-02 | T2, T10, T11 | Implemented |
| DECK-03 | T7, T8, T9 | Implemented |
| DECK-04 | T1, T2, T3, T9 | Implemented |
| DECK-05 | T7, T9, T10, T11 | Implemented |
| DECK-06 | T9, T10, T11 | Implemented |
| DECK-07 | T4, T8 | Implemented |
| DECK-08 | T4, T8 | Implemented |
| DECK-09 | T4, T8 | Implemented |
| DECK-10 | T4, T8, T10, T11 | Implemented |
| DECK-11 | T5, T8 | Implemented |
| DECK-12 | T5, T8 | Implemented |
| DECK-13 | T12, T14, T16 | Implemented |
| DECK-14 | T12, T14, T16, T17 | Implemented |
| DECK-15 | T14, T16, T17 | Implemented |
| DECK-16 | T13, T15 | Implemented |
| DECK-17 | T12, T13, T14, T17 | Implemented |
| DECK-18 | T1, T9, T18 | Implemented |
| DECK-19 | T9, T18 | Implemented |
| DECK-20 | T18 | Implemented |
| DECK-21 | T6, T19 | Implemented |
| DECK-22 | T6, T19 | Implemented |
| DECK-23 | T18, T19 | Implemented |

Coverage: 23 of 23 requirements mapped. The spec's own traceability table stays as approved; the executor updates it per task (Execute rule), not this planning step.
