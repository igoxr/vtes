# Collection Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, adequacy review, Verifier, discrimination sensor).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Spec**: `.specs/features/collection/spec.md`
**Context**: `.specs/features/collection/context.md`
**Design**: `.specs/features/collection/design.md`
**Status**: Draft, with no pending decisions. D1 = B (optional 6th CSV column `card_id`, always filled on export) and D2 = A (a key whose rows sum past 9,999 is rejected; same rule on manual add), approved by the user on 2026-11-22; spec COL-07/COL-09/COL-10 and context Q4 amended.

Conventions (AD-007): code, routes, tables, columns, CSV tokens and I18n keys in English; every displayed text comes from `config/locales/pt-BR.yml` (`raise_on_missing_translations` is on in test). Card names and set abbreviations show as in the VEKN source.

Environment (never committed): `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` exported in the shell; Ruby 4.0.10 via asdf (AD-008). Every battery runs under `flock /tmp/vtes-test-db.lock`, with `RAILS_ENV=test` and an explicit `PARALLEL_WORKERS`. Nobody edits the tree while a battery is running.

Test sizing (skill `dimensionar-gate-de-testes`): **N2** on every task, before the commit (the task's tests plus the boundary named in `Gate`); **N3** (`bin/ci`) on the last task of each phase and before merge. A migration, route, locale or layout change pulls N2 up to the boundary named in the task. A green gate below the required level is PARTIAL.

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `config/ci.rb` (local gate), `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md` (N1/N2/N3); no coverage threshold configured, so strong defaults apply. Existing samples: `test/models/printing_test.rb`, `test/models/catalog/importer_test.rb`, `test/controllers/cards_controller_test.rb`, `test/controllers/accounts_controller_test.rb`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Collection models (AR) + migrations | unit | Every validation and DB constraint (check, unique, FK restrict/cascade/nullify) 1:1 to the COL-* items of the task; boundary values 0, 1, 9999, 10000, `"1.5"` | `test/models/collection_*_test.rb` | `bin/rails test test/models` |
| Collection POROs (`Collection::*`) | unit | All branches; 1:1 to the ACs; every error key of design.md has a case; every edge case of the spec touching the class | `test/models/collection/*_test.rb` | `bin/rails test test/models/collection` |
| Staging + apply (transaction, DB) | integration | Stage, apply, replace, sum, double confirm, stale preview, cancel; collection unchanged on every failure path | `test/models/collection_import_test.rb` | `bin/rails test test/models` |
| F1 importer boundary | integration | Reimport pruning a collected printing fails with the catalog and the collection intact | `test/models/catalog/importer_test.rb` | `bin/rails test test/models/catalog` |
| Controllers + routes + views | integration | Every route: happy + edge + error; owner vs other user vs no session (COL-05/COL-11); pt-BR texts | `test/controllers/collection*_controller_test.rb`, `test/integration/collection_*_test.rb` | `bin/rails test test/controllers test/integration` |
| Locale / layout / config | none at their own layer | Covered by the test of the task that uses them; N3 build gate | - | `bin/ci` |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Environment variables exported in the shell, never in the repository.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Task with unit tests only | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models` |
| Full (N2) | Task with integration tests (staging, importer, controller, route, locale) | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Build (N3) | Last task of a phase; before merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |

Report: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, plus `runs/failures/errors/skips` and `EXIT=`.

---

## Execution Plan

Phases run sequentially; tasks within a phase run in order. Planned batches (~7 tasks, whole phases): B1 = [Phase 1 + Phase 2] (6 tasks), B2 = [Phase 3 + Phase 4] (6 tasks).

### Phase 1: Collection data and catalog boundary

**Role**: Desenvolvedor

```
T1 → T2 → T3
```

### Phase 2: Manual maintenance screens

**Role**: Desenvolvedor

```
T4 → T5 → T6
```

### Phase 3: CSV domain (export, import classification, staging and apply)

**Role**: Arquiteto

```
T7 → T8 → T9
```

### Phase 4: CSV screens

**Role**: Desenvolvedor

```
T10 → T11 → T12
```

---

## Task Breakdown

### T1: Collection items table and model

**What**: Migration creating `collection_items` (design "Data Models": FKs user CASCADE and printing RESTRICT, `quantity` check 1..9999, `condition`/`language` `NOT NULL default ''` with check constraints, unique key `(user_id, printing_id, condition, language)`) and the `CollectionItem` model with `CONDITIONS`, `LANGUAGES`, `QUANTITY_RANGE`, validations and `CollectionItem.add`; `User has_many :collection_items, dependent: :delete_all`; `Printing has_many :collection_items`.
**Where**: `app/models/collection_item.rb`
**Also**: `db/migrate/*_create_collection_items.rb`, `db/schema.rb`, `app/models/user.rb`, `app/models/printing.rb`, `config/locales/pt-BR.yml` (`activerecord.attributes.collection_item.*`, `activerecord.errors` for the model), `test/models/collection_item_test.rb`
**Depends on**: None
**Reuses**: `app/models/application_record.rb`, check-constraint style of `card_attributes` (`db/schema.rb`)
**Requirement**: COL-01, COL-02, COL-06

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (validations): quantity 1 and 9999 accepted; 0, 10000, -1, `"1.5"`, `"abc"`, nil rejected (COL-02); each of the 5 conditions and `''` accepted, other values rejected; each of the 6 languages and `''` accepted, other values rejected (COL-01); printing required (COL-06)
- [x] Tests (DB): `insert_all`/`update_column` bypassing validation hits the check constraints and the unique key (same user, printing, condition `''`, language `''` twice → `RecordNotUnique`); two users may hold the same key; deleting a referenced printing raises `ActiveRecord::InvalidForeignKey` (COL-06); deleting the user deletes their items only
- [x] Tests (`CollectionItem.add`): new key creates; existing key increments; a sum that would pass 9999 returns the record with errors and leaves the stored quantity unchanged (D2:A)
- [x] Gate check passes (Quick N2 + `test/models` boundary; migration → schema load)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(collection): criar itens de coleção por impressão`

---

### T2: Catalog import fails instead of pruning a collected printing

**What**: `Catalog::Importer#apply` rescues, outside the `Card.transaction` block (the aborted PostgreSQL transaction must roll back first), `ActiveRecord::InvalidForeignKey` raised by the prune (cards → printings cascade reaching the RESTRICT FK of `collection_items`) and returns `ImportResult.failure([ImportError.new(key: :printing_in_collection)], warnings)`; the pt-BR message is added under `catalog.import.problems`. Implements AD-009 (`.specs/STATE.md`).
**Where**: `app/models/catalog/importer.rb`
**Also**: `config/locales/pt-BR.yml` (`catalog.import.problems.printing_in_collection`), `test/models/catalog/importer_test.rb`
**Depends on**: T1
**Reuses**: `CatalogImportHelper#import_catalog_fixture`, `Catalog::ImportResult.failure`
**Requirement**: COL-06

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: import the fixture, add a collection item to one printing, reimport with that card removed (and, in a second case, with only that printing removed from the card's `Set`) → result is a failure with key `printing_in_collection`; card, printing and collection item still exist; catalog counts unchanged
- [x] Test: reimport that prunes a printing nobody collects still succeeds (F1 behavior kept)
- [x] Existing `importer_test.rb` cases still pass with no edits to their assertions
- [x] Gate check passes (Full N2, boundary `test/models/catalog` + `test/integration/catalog_import_task_test.rb`)

**Tests**: integration
**Gate**: full

**Commit**: `fix(catalog): recusar importação que removeria impressão em coleção`

---

### T3: Printing reference resolution for CSV

**What**: `Collection::PrintingReference` with `Reference` and `.resolve(references)` per design ("Components"): with `card_id`, match `(card_id, set_abbrev)`; without it, exact match on set abbreviation + name; `:not_found` for zero matches, `:ambiguous` for more than one (name path only) (D1:B).
**Where**: `app/models/collection/printing_reference.rb`
**Also**: `test/models/collection/printing_reference_test.rb`
**Depends on**: T2
**Reuses**: `Printing`, `Card`, `CardSet`; test setup of `test/models/printing_test.rb`
**Requirement**: COL-07, COL-09

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: unique name in its set resolves to its printing; unknown set → `:not_found`; known set without that card → `:not_found`; name with different case or accents → `:not_found` (exact match); two printings with the same name in one set (base and advanced) → `:ambiguous` when referenced by plain name
- [x] Tests (D1:B): `card_id` + set resolves each printing of a base/advanced homonym pair in the same set to that exact printing; `card_id` + set with a wrong or blank `card_name` still resolves (name is informative); `card_id` of a card not printed in that set → `:not_found`; unknown `card_id` → `:not_found`; a name with its own parentheses (`Lodin (Olaf Holte)`) resolves by name
- [x] `resolve` runs a bounded number of queries for any number of references (asserted with `assert_queries_count` or equivalent)
- [x] Gate check passes (Build N3, last task of Phase 1: `bin/ci`)

**Tests**: unit
**Gate**: build

**Commit**: `feat(collection): resolver referência de impressão por sigla e nome`

---

### T4: Collection page with listing and empty state

**What**: `resource :collection, only: :show` (plus the nested routes of design "Controllers and views" declared as the tasks that use them land); `CollectionsController#show` listing `Current.user`'s items, 50 per page, ordered by card name, set release date, condition, language, with card name (plus group and advanced marker for crypt cards, so homonyms are told apart), set, quantity, condition and language labels in pt-BR; empty state with links to the catalog and to the import; "Minha coleção" link in the layout for authenticated users.
**Where**: `app/controllers/collections_controller.rb`
**Also**: `config/routes.rb`, `app/views/collections/show.html.erb`, `app/views/layouts/application.html.erb`, `config/locales/pt-BR.yml` (`collections.*`, `collection_items.conditions.*`, `collection_items.languages.*`, `layouts.application.collection`), `test/controllers/collections_controller_test.rb`
**Depends on**: None (requires Phase 1 complete)
**Reuses**: `Catalog::ResultPage`, pagination markup of `app/views/cards/_results.html.erb`, `SessionTestHelper#sign_in_as`
**Requirement**: COL-03, COL-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: `GET /collection` without a session → redirect to sign-in (COL-05); user one sees only their items with card, set, quantity, condition and language, and none of user two's (COL-03); empty collection shows the pt-BR empty state with links to `/cards` and `/collection/import/new`; base and advanced items of a same-set homonym pair show distinct group/advanced markers; page 2 shows item 51; empty condition/language show the pt-BR "not informed" label
- [x] Layout shows the collection link only with a session
- [x] Gate check passes (Full N2, boundary routes + `test/controllers`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(collection): exibir coleção do usuário com estado vazio`

---

### T5: Add a printing to the collection from the card page

**What**: `POST /collection/items` (`CollectionItemsController#create`) calling `CollectionItem.add` for `Current.user` and a `printing_id`; success redirects back to the card page with a pt-BR notice; failure re-renders the card page (422) with the errors. `cards/_printings` gets, per printing, a form (quantity default 1, condition and language selects with empty option) for authenticated users and a sign-in link otherwise.
**Where**: `app/controllers/collection_items_controller.rb`
**Also**: `config/routes.rb`, `app/views/cards/_printings.html.erb`, `config/locales/pt-BR.yml` (`collection_items.create.*`, `cards.printings.add_*`), `test/controllers/collection_items_controller_test.rb`, `test/controllers/cards_controller_test.rb`
**Depends on**: T4
**Reuses**: `CollectionItem.add`, `CardsController#show` includes
**Requirement**: COL-01, COL-02, COL-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: create with quantity 3, `near_mint`, `pt` → one item of the signed-in user linked to that printing (COL-01); the same key again adds the quantity; a different condition creates a second item; quantity `0`, `"1.5"`, `10000` and an add of 2 to an item of 9998 (sum past 9999, D2:A) → 422 and the collection unchanged (COL-02); unknown `printing_id` → 404 with nothing created; no session → redirect to sign-in and no item created (COL-05)
- [x] Tests: card page with a session renders one add form per printing; without a session renders the sign-in link and no form
- [x] Gate check passes (Full N2, boundary routes + `test/controllers`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(collection): adicionar impressão à coleção pela página da carta`

---

### T6: Edit and remove own items

**What**: `edit`, `update` and `destroy` in `CollectionItemsController`, always through `Current.user.collection_items.find`; edit form for quantity, condition and language; remove button with confirmation on the collection page.
**Where**: `app/controllers/collection_items_controller.rb`
**Also**: `config/routes.rb`, `app/views/collection_items/edit.html.erb`, `app/views/collections/show.html.erb`, `config/locales/pt-BR.yml` (`collection_items.edit.*`, `update.*`, `destroy.*`), `test/controllers/collection_items_controller_test.rb`
**Depends on**: T5
**Reuses**: `CollectionItem` validations, `SessionTestHelper#sign_in_as`
**Requirement**: COL-02, COL-04, COL-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: owner updates quantity/condition/language and the change persists; owner removes an item and it is gone; user two's items are unchanged in both cases (COL-04)
- [x] Tests: invalid quantity (`0`, `"1.5"`, `10000`) → 422 and the stored values unchanged (COL-02); edit colliding with an existing key of the same user → 422 with the pt-BR message and both items unchanged
- [x] Tests: user one requesting edit/update/destroy of user two's item → 404 and user two's item unchanged, its data absent from the body (COL-05 edge case); no session → redirect to sign-in for each action
- [x] Gate check passes (Build N3, last task of Phase 2: `bin/ci`)

**Tests**: integration
**Gate**: build

**Commit**: `feat(collection): editar e remover itens próprios`

---

### T7: Collection CSV export builder

**What**: `Collection::CsvExport.new(user).to_csv` returning UTF-8 CSV with header `set_abbrev,card_name,quantity,condition,language,card_id`, one row per item, ordered like the listing, `card_name` as in the catalog, `card_id` always filled (D1:B), empty condition/language as empty fields.
**Where**: `app/models/collection/csv_export.rb`
**Also**: `test/models/collection/csv_export_test.rb`
**Depends on**: None (requires Phase 2 complete)
**Reuses**: `csv` gem, `Collection::PrintingReference` (test only)
**Requirement**: COL-09

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: exact output for a user with items of two sets, one with empty condition/language and one with a name containing a comma and an accent (quoted, UTF-8 preserved); empty collection → header only; another user's items never appear (COL-09)
- [x] Test: every row has `card_id` filled, and each exported row resolves through `PrintingReference.resolve` to the item's own printing, a same-set base/advanced homonym pair included (round-trip at the reference level, D1:B)
- [x] Gate check passes (Quick N2 + `test/models` boundary)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(collection): gerar CSV de exportação da coleção`

---

### T8: CSV import validation and row classification

**What**: `Collection::CsvImport.call(upload)` per design ("Components" and "Import flow"): file-level checks (missing file, > 5 MiB before reading, `Catalog::CsvTable` encoding/BOM/malformed/header checks, > 10,000 data rows) and optional `card_id` column (no warning), per-row classification with the closed error-key vocabulary, bulk printing resolution (`card_id` + set first, name otherwise, D1:B) and the duplicate-total rule (D2:A). Writes nothing.
**Where**: `app/models/collection/csv_import.rb`
**Also**: `test/models/collection/csv_import_test.rb`, `test/fixtures/files/collection/*.csv`
**Depends on**: T7
**Reuses**: `Catalog::CsvTable.parse(name, bytes, required_headers:)`, `Collection::PrintingReference.resolve`, `CollectionItem::CONDITIONS`/`LANGUAGES`/`QUANTITY_RANGE`
**Requirement**: COL-07, COL-08, COL-10, COL-12

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (file rejected, COL-08): nil upload; 5 MiB + 1 byte (exactly 5 MiB accepted); 10,001 data rows (10,000 accepted); invalid UTF-8; malformed quote; a row with 4 fields; missing `quantity` column; duplicated `language` column. Each returns `success? == false`, the matching error key, and no rows
- [x] Tests (rows, COL-07, COL-12): BOM + extra column → success with a warning; file with the `card_id` column and file without it → both succeed with no warning; `card_id` filled resolves a same-set homonym; `card_id` `12a` → `card_id_invalid`; blank `card_name` with `card_id` filled is valid, without `card_id` → `card_name_blank`; valid row resolved to its printing; `quantity` `0`, `-1`, `1.5`, `abc`, `10000`, blank → `quantity_invalid`; ` NM `-style unknown condition → `condition_invalid`, `Near_Mint` accepted (case-insensitive); unknown language → `language_invalid`; blank set/name → `*_blank`; unknown set or card → `printing_not_found`; homonym by plain name → `printing_ambiguous`; a row with several problems lists all keys; line numbers are the physical lines (quoted multi-line field included)
- [x] Tests (duplicates, COL-10): two rows of the same key are both valid; rows of one key summing exactly 9,999 are valid; rows of one key summing 10,000 (e.g. 9,999 + 1, plus a third row of the same key) all get `quantity_total_exceeded` while other keys stay valid (D2:A); a row referencing the same printing by `card_id` and another by name count as the same key; header-only file → success with zero rows
- [x] Gate check passes (Quick N2 + `test/models` boundary)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(collection): validar e classificar linhas do CSV de importação`

---

### T9: Import staging and atomic apply

**What**: Migration creating `collection_imports` and `collection_import_rows` (design "Data Models": one import per user, status check, rows FK cascade, `printing_id` FK nullify, unique `(collection_import_id, line)`); `CollectionImport` with `stage!`, `apply!` (user row lock, status re-check, stale check, delete items, insert valid rows grouped and summed, status `applied`), `valid_rows`, `rejected_rows`, `rejected_csv`; `CollectionImportRow`; `User has_one :collection_import, dependent: :destroy`.
**Where**: `app/models/collection_import.rb`
**Also**: `app/models/collection_import_row.rb`, `db/migrate/*_create_collection_imports.rb`, `db/schema.rb`, `app/models/user.rb`, `test/models/collection_import_test.rb`
**Depends on**: T8
**Reuses**: `Collection::CsvImport::Result`, transactional style of `Catalog::Importer#apply`
**Requirement**: COL-10, COL-12, COL-13

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (stage, COL-12): staging stores every row with line, raw values (`card_id` included), `printing_id` and error keys, status `pending`; the collection is unchanged; staging again replaces the user's previous import (pending or applied); another user's import is untouched
- [x] Tests (apply, COL-13, COL-10): the collection becomes exactly the valid rows (previous items absent from the file are gone); two rows of the same key become one item with the summed quantity; rejected rows are not applied; status becomes `applied` and the rejected rows remain readable; `rejected_csv` has header `line,set_abbrev,card_name,quantity,condition,language,card_id,errors` and one row per rejected line
- [x] Tests (edges): header-only import applied → the collection is empty; second `apply!` → `:already_applied` with no change; a valid row whose printing was deleted (nullified) → `:stale` and the collection unchanged; destroying a pending import leaves the collection unchanged (cancel); another user's items are never touched
- [x] Gate check passes (Build N3, last task of Phase 3: `bin/ci`)

**Tests**: integration
**Gate**: build

**Commit**: `feat(collection): preparar prévia e aplicar importação atomicamente`

---

### T10: Upload form and import preview

**What**: `CollectionImportsController#new`, `#create` and `#show` for a pending import: upload form with the required columns, the optional `card_id` column and the accepted codes explained in pt-BR; `create` runs `CsvImport`, on structural failure re-renders `new` with 422 and the pt-BR errors (nothing stored), on success calls `CollectionImport.stage!` and redirects to the preview; the preview shows counts, the current item count, the replacement warning, rows by line (100 per page, filter all/valid/rejected) with errors, and confirm/cancel buttons. Link to the import on the collection page.
**Where**: `app/controllers/collection_imports_controller.rb`
**Also**: `config/routes.rb`, `app/views/collection_imports/new.html.erb`, `app/views/collection_imports/show.html.erb`, `app/views/collections/show.html.erb`, `config/locales/pt-BR.yml` (`collection_imports.*`, error keys), `test/controllers/collection_imports_controller_test.rb`
**Depends on**: None (requires Phase 3 complete)
**Reuses**: `Collection::CsvImport`, `CollectionImport.stage!`, `Catalog::ResultPage`, `fixture_file_upload`
**Requirement**: COL-07, COL-08, COL-11, COL-12

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: no session → `new`, `create` and `show` redirect to sign-in and nothing is stored (COL-11); invalid file (bad header, invalid UTF-8, too many rows) → 422 with the pt-BR error and the collection and staging unchanged (COL-08)
- [x] Tests: mixed file → redirect to the preview listing importable and rejected rows with their pt-BR errors, and the collection unchanged (COL-07, COL-12); `status=rejected` filter shows only rejected rows; header-only file → empty preview with the warning that confirming empties the collection; `show` with no import → redirect to the collection with a notice
- [x] Tests: user two never sees user one's preview (the singular route always reads `Current.user`)
- [x] Gate check passes (Full N2, boundary routes + `test/controllers`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(collection): enviar CSV e exibir prévia da importação`

---

### T11: Confirm, cancel and rejected-rows report

**What**: `CollectionImportsController#confirm` (calls `apply!` and maps `:applied`, `:already_applied`, `:stale` to redirects with pt-BR messages), `#destroy` (cancels a pending import) and `#show` for an applied import (summary + rejected rows) with `format.csv` sending `rejected_csv`.
**Where**: `app/controllers/collection_imports_controller.rb`
**Also**: `config/routes.rb`, `app/views/collection_imports/show.html.erb`, `config/locales/pt-BR.yml` (`collection_imports.confirm.*`, `destroy.*`, `report.*`), `test/controllers/collection_imports_controller_test.rb`
**Depends on**: T10
**Reuses**: `CollectionImport#apply!`, `#rejected_csv`
**Requirement**: COL-12, COL-13

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: confirm → the collection equals the valid rows with duplicates summed, and the report page lists the rejected rows (COL-13); `GET /collection/import.csv` → `text/csv` with the rejected rows; confirm twice → applied once; stale preview → message and the collection unchanged
- [x] Tests: cancel → the import is gone and the collection is identical to before (COL-12); confirm or cancel without a pending import → redirect with a notice and no change; no session → redirect to sign-in for confirm, destroy and the CSV report
- [x] Gate check passes (Full N2, boundary routes + `test/controllers`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(collection): confirmar, cancelar e relatar importação`

---

### T12: Export download and CSV round-trip

**What**: `resource :export` with `CollectionExportsController#show` sending `Collection::CsvExport` as `text/csv` (`collection-YYYY-MM-DD.csv`); export link on the collection page; integration test of export → import → confirm → equivalent collection.
**Where**: `app/controllers/collection_exports_controller.rb`
**Also**: `config/routes.rb`, `app/views/collections/show.html.erb`, `config/locales/pt-BR.yml` (`collections.show.export`), `test/controllers/collection_exports_controller_test.rb`, `test/integration/collection_csv_round_trip_test.rb`
**Depends on**: T11
**Reuses**: `Collection::CsvExport`, `CollectionImportsController`, `fixture_file_upload`
**Requirement**: COL-09, COL-11

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [ ] Tests: `GET /collection/export.csv` with a session → 200, `text/csv`, attachment filename, body equal to `CsvExport` of that user only (COL-09); without a session → redirect to sign-in and no CSV body (COL-11)
- [ ] Integration test: a collection with several sets, conditions, languages and a same-set base/advanced homonym pair is exported, the collection is emptied, the file is imported and confirmed with zero rejected rows, and the resulting `(printing_id, condition, language, quantity)` set equals the original (spec "Independent Test", D1:B)
- [ ] Gate check passes (Build N3, last task of the feature: `bin/ci`)

**Tests**: integration
**Gate**: build

**Commit**: `feat(collection): exportar coleção em CSV reimportável`

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4

Phase 1:  T1 → T2 → T3
Phase 2:  T4 → T5 → T6
Phase 3:  T7 → T8 → T9
Phase 4:  T10 → T11 → T12
```

Batches: B1 = Phases 1 + 2 (6), B2 = Phases 3 + 4 (6). Batches run sequentially. 12 tasks > 8, so delegation follows the environment's orchestration skill (`orca-orchestrator`). The Phase 3 worker runs with the Arquiteto role; B2 therefore spans two roles and the orchestrator may split it at the Phase 3/4 boundary.

---

## Task Granularity Check

| Task | Scope | Status |
| ---- | ----- | ------ |
| T1 | 1 model + migration | ✅ Granular |
| T2 | 1 rescue in the importer + locale key | ✅ Granular |
| T3 | 1 PORO | ✅ Granular |
| T4 | 1 action + route + view + nav link | ⚠️ Cohesive: the link exists for the page |
| T5 | 1 action + form partial | ✅ Cohesive |
| T6 | 3 actions of the same resource + 1 view | ⚠️ Cohesive: one resource, same ownership rule |
| T7 | 1 PORO | ✅ Granular |
| T8 | 1 PORO + CSV fixtures | ✅ Granular |
| T9 | 2 models of one aggregate + migration | ⚠️ Cohesive: rows exist only inside the import |
| T10 | 3 actions of one resource (pending state) | ⚠️ Cohesive: upload → preview |
| T11 | 2 actions + report format | ✅ Cohesive |
| T12 | 1 action + round-trip test | ✅ Granular |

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
| T10 | None (Phase 3 complete) | phase start | ✅ Match |
| T11 | T10 | T10 → T11 | ✅ Match |
| T12 | T11 | T11 → T12 | ✅ Match |

## Test Co-location Validation

| Task | Code Layer Created/Modified | Matrix Requires | Task Says | Status |
| ---- | --------------------------- | --------------- | --------- | ------ |
| T1: Collection items | Collection model + migration | unit | unit | ✅ OK |
| T2: Importer boundary | F1 importer boundary | integration | integration | ✅ OK |
| T3: Printing reference | Collection PORO | unit | unit | ✅ OK |
| T4: Collection page | Controller + route + view | integration | integration | ✅ OK |
| T5: Add from card page | Controller + route + view | integration | integration | ✅ OK |
| T6: Edit/remove | Controller + route + view | integration | integration | ✅ OK |
| T7: CSV export builder | Collection PORO | unit | unit | ✅ OK |
| T8: CSV import classification | Collection PORO | unit | unit | ✅ OK |
| T9: Staging + apply | Staging + apply (DB transaction) | integration | integration | ✅ OK |
| T10: Upload + preview | Controller + route + view | integration | integration | ✅ OK |
| T11: Confirm/cancel/report | Controller + route + view | integration | integration | ✅ OK |
| T12: Export + round-trip | Controller + route + integration test | integration | integration | ✅ OK |

## Requirement Traceability

| Requirement | Tasks | Status |
| ----------- | ----- | ------ |
| COL-01 | T1, T5 | Implemented |
| COL-02 | T1, T5, T6 | Implemented |
| COL-03 | T4 | Implemented |
| COL-04 | T6 | Implemented |
| COL-05 | T4, T5, T6 | Implemented |
| COL-06 | T1, T2 | Implemented |
| COL-07 | T3, T8, T10 | Implemented |
| COL-08 | T8, T10 | Implemented |
| COL-09 | T3, T7, T12 | In Progress |
| COL-10 | T8, T9 | Implemented |
| COL-11 | T10, T12 | In Progress |
| COL-12 | T8, T9, T10, T11 | Implemented |
| COL-13 | T9, T11 | Implemented |

Coverage: 13 of 13 requirements mapped. The spec's own traceability table stays as approved; the executor updates it per task (Execute rule), not this planning step.
