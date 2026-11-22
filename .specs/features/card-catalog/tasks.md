# Card Catalog Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, adequacy review, Verifier, discrimination sensor).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Spec**: `.specs/features/card-catalog/spec.md`
**Context**: `.specs/features/card-catalog/context.md`
**Design**: `.specs/features/card-catalog/design.md`
**Status**: Draft, with no pending decisions. D1–D3 are resolved by the approved spec (Q1, Q8–Q17), and D4–D6 by the user's decisions Q18–Q21 (D4/Q18 segment mapping, D5/Q19=A, D6/Q20=B, Q21(1)).

Conventions (AD-007): code, routes, tables, columns and I18n keys in English; every displayed text comes from `config/locales/pt-BR.yml`. Official card content (names, texts, VEKN values) is shown as in the source.

Environment (never committed): `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` exported in the shell; Ruby 4.0.10 via asdf (AD-008). Every battery runs under `flock /tmp/vtes-test-db.lock`, with `RAILS_ENV=test` and an explicit `PARALLEL_WORKERS`. Nobody edits the tree while a battery is running.

Test sizing (skill `dimensionar-gate-de-testes`): **N2** on every task, before the commit (the task's tests plus the boundary named in `Gate`); **N3** (`bin/ci`) on the last task of each phase and before merge. A migration, route, locale or test environment config pulls N2 up to the boundary named in the task. A green gate below the required level is PARTIAL.

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `config/ci.rb` (local gate), `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md` (N1/N2/N3); no coverage threshold configured, so strong defaults apply. Existing samples: `test/models/user_test.rb`, `test/controllers/*_controller_test.rb`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Catalog model (AR) + migration | unit | Every validation, constraint (unique, check, FK cascade) and association 1:1 to the CAT-* items of the task; CAT-07 schema assertion | `test/models/*_test.rb` | `bin/rails test test/models` |
| Catalog parser/PORO (`Catalog::*`) | unit | All branches; 1:1 to the ACs; every value observed in the real ZIP (design table) has a case | `test/models/catalog/*_test.rb` | `bin/rails test test/models/catalog` |
| Importer (transaction, DB) | integration | Happy path, reimport without duplicates, every CAT-05/06 failure leaving the catalog intact, concurrency | `test/models/catalog/importer_test.rb`, `test/integration/catalog_import_task_test.rb` | `bin/rails test test/models/catalog test/integration` |
| Search (`Catalog::CardSearch` + filters, DB) | integration | Every parameter: match, non-match, AND between categories, OR within a category, absent attribute, invalid value | `test/models/catalog/card_search_test.rb`, `test/models/catalog/search/*_test.rb` | `bin/rails test test/models/catalog` |
| Controller + routes + views | integration | Every route: happy + edge + error; pt-BR texts; public access without a session | `test/controllers/cards_controller_test.rb` | `bin/rails test test/controllers` |
| Gemfile / config / locale / README | none at their own layer | Covered by the test of the task that uses them; N3 build gate | - | `bin/ci` |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Environment variables exported in the shell, never in the repository.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Task with unit tests only | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models` |
| Full (N2) | Task with integration tests (importer, search, controller, route, locale) | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Build (N3) | Last task of a phase; before merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |

Report: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, plus `runs/failures/errors/skips` and `EXIT=`.

---

## Execution Plan

Phases run sequentially; tasks within a phase run in order. Planned batches (~7 tasks, whole phases): [Phase 1], [Phase 2], [Phase 3], [Phase 4 + Phase 5].

### Phase 1: Relational catalog schema

**Role**: Arquiteto

```
T1 → T2 → T3 → T4 → T5 → T6
```

### Phase 2: Atomic VEKN ZIP importer

**Role**: Arquiteto

```
T7 → T8 → T9 → T10 → T11 → T30 → T12 → T13 → T14
```

### Phase 3: Search and filter domain

**Role**: Arquiteto

```
T15 → T16 → T17 → T18 → T19 → T20 → T21
```

### Phase 4: Catalog screens (implementation on the existing ERB pattern, no UX exploration)

**Role**: Desenvolvedor

```
T22 → T23 → T24 → T25 → T26 → T27 → T28
```

### Phase 5: Operation and closing gate

**Role**: Devops

```
T29
```

---

## Task Breakdown

### T1: Card sets table and `unaccent` extension

**What**: Migration enabling `unaccent` and creating `card_sets` (`vekn_id` unique and nullable, `abbrev` unique, `full_name`, `release_date`, `company`, `derived`), plus the `CardSet` model with validations.
**Where**: `app/models/card_set.rb`
**Also**: migration `db/migrate/*_create_card_sets.rb`, `db/schema.rb`, `test/models/card_set_test.rb`
**Depends on**: None
**Reuses**: `app/models/application_record.rb`
**Requirement**: CAT-03, CAT-07, CAT-09

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] `db/schema.rb` contains `enable_extension "unaccent"` and `card_sets` with a unique index on `abbrev` and a partial unique index on `vekn_id`
- [x] Tests: `abbrev` required and unique; `vekn_id` optional (derived set); `derived` defaults to `false`; `SELECT unaccent('Céleste')` returns `Celeste`
- [x] Gate check passes (Quick N2 + `test/models` boundary)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): criar tabela de expansões e extensão unaccent`

---

### T2: Cards table keyed by the VEKN ID

**What**: `cards` with PK = VEKN ID (no sequence), `kind` with a check constraint, common columns, crypt- and library-specific columns, `name_search`/`text_search`, and the `cards_kind_columns` check; `Card` model with `enum :kind`, the `crypt`/`library` scopes and `to_param` `"<id>-<slug>"`.
**Where**: `app/models/card.rb`
**Also**: migration `db/migrate/*_create_cards.rb`, `test/models/card_test.rb`
**Depends on**: T1
**Reuses**: `app/models/application_record.rb`
**Requirement**: CAT-01, CAT-07, CAT-20

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Creating `Card` with an explicit `id: 200001` persists that ID; there is no sequence for `cards.id`
- [x] `name_search`/`text_search` default to `''`, so inserting before the `unaccent` update does not violate NOT NULL; `path` is a common column (crypt and library)
- [x] Tests: invalid `kind` rejected by the DB; crypt card with `pool_cost` rejected by `cards_kind_columns`; library card with `capacity` rejected; `to_param` returns `"200001-aabbt-kindred"`; empty attributes stay `nil` (CAT-20)
- [x] Schema test: no `json`/`jsonb` column in any catalog table (CAT-07)
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): criar tabela de cartas com id oficial vekn`

---

### T3: Clans, types and artists with join tables

**What**: Migration creating `clans`, `card_types`, `artists` (unique name) and `card_clans`, `card_card_types`, `card_artists` (`position`), with FK `on_delete: :cascade` from `cards`; models and associations in `Card`.
**Where**: `db/migrate/*_create_card_lookups.rb`
**Also**: `app/models/clan.rb`, `app/models/card_type.rb`, `app/models/artist.rb`, the join models, `test/models/card_lookups_test.rb`
**Depends on**: T2
**Reuses**: `app/models/card.rb` (T2)
**Requirement**: CAT-03, CAT-07, CAT-10

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: unique names; duplicate pair (card, clan) rejected; `card.artists` ordered by `position`; deleting a card removes its joins (cascade) and keeps clan/type/artist
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): relacionar cartas a clãs, tipos e artistas`

---

### T4: Disciplines and discipline requirements

**What**: `disciplines` (unique `abbrev` and `name`), `card_disciplines` (`level` inferior/superior with a check), `card_discipline_requirements` (`group`, per AD-003), with models and associations.
**Where**: `app/models/discipline.rb`
**Also**: migration `db/migrate/*_create_disciplines.rb`, `app/models/card_discipline.rb`, `app/models/card_discipline_requirement.rb`, `test/models/discipline_test.rb`
**Depends on**: T3
**Reuses**: `app/models/card.rb`
**Requirement**: CAT-07, CAT-10

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: invalid `level` rejected; same discipline twice on one crypt card rejected; `Potence & Presence` represented as two rows of the same `group` and `Visceratika/Thaumaturgy` as distinct groups (AD-003)
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): modelar disciplinas e requisitos de disciplina`

---

### T5: Structured card attributes

**What**: `card_attributes` (`category` sect/title/trait with a check, `value`, unique `(card_id, category, value)`) and the `CardAttribute` model with `sects`, `titles`, `traits` scopes on `Card`.
**Where**: `app/models/card_attribute.rb`
**Also**: migration `db/migrate/*_create_card_attributes.rb`, `test/models/card_attribute_test.rb`
**Depends on**: T4
**Reuses**: `app/models/card.rb`
**Requirement**: CAT-02, CAT-07, CAT-26

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: invalid `category` rejected; duplicate triple rejected; the scopes return only their category
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): armazenar seita, título e traits estruturadas`

---

### T6: Printings and printing segments

**What**: `printings` (unique `(card_id, card_set_id)`, AD-005) and `printing_segments` (`position`, `code`, `quantity` string, unique `(printing_id, position)`); models, the `precon?` method (code outside `RARITY_CODES`) and associations ordered by `position`.
**Where**: `app/models/printing.rb`
**Also**: migration `db/migrate/*_create_printings.rb`, `app/models/printing_segment.rb`, `test/models/printing_test.rb`
**Depends on**: T5
**Reuses**: `app/models/card_set.rb`, `app/models/card.rb`
**Requirement**: CAT-03, CAT-07, CAT-21

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: duplicate (card, set) printing rejected; several segments of one printing preserved in order (CAT-21); `quantity` accepts `"½"` and `nil`; `precon?` false for `C U R V` and empty, true for `PTo`, `DoF`
- [x] Gate check passes: **Build (N3)**, end of Phase 1

**Tests**: unit
**Gate**: build

**Commit**: `feat(catalog): modelar impressões por carta e expansão`

---

### T7: Read the VEKN ZIP in memory, with caps

**What**: `Catalog::Archive.read(path)`, which reads the four required entries by exact name, with a cap on the bytes read (10 MB/entry, 25 MB total), plus a warning for extra entries; declares the `csv` and `rubyzip` gems in the `Gemfile` default group; creates the synthetic fixture CSVs and the helper that zips them.
**Where**: `app/models/catalog/archive.rb`
**Also**: `Gemfile`, `Gemfile.lock`, `test/fixtures/files/vekn/*.csv`, `test/test_helpers/catalog_import_helper.rb`, `test/models/catalog/archive_test.rb`
**Depends on**: None (requires Phase 1 complete)
**Reuses**: `rubyzip` (already resolved in `Gemfile.lock`)
**Requirement**: CAT-01, CAT-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] The fixtures use the real headers from the design and cover:
  - accented name, `Group` `ANY`, `X` cost, `/` and `&` disciplines, `-none-`, `/` clans, `Burn Option` `Y`/`Yes`, multi-segment printing, `½`, and an artist `Ken Meyer, Jr.; Other`;
  - a `POD:DTC` token, and `Promo-YYYYMMDD` without `:`, `Promo:…` and `PROMO`;
  - a crypt card without a recognized sect, an `Imbued` crypt card, a `Laibon` card, and a library card with `Requirement` `imbued`;
  - the expansion sources of the design: `KoT`, `HttB`, `SP` "Sabbat Preconstructed" 2019, `SV5`, `V5` with `PL`/`PH`/`SoNY`/`NBr`/`PTr` and one unlisted segment, `V5A`, `V5C`, `NB`, `NB2`, `NB3`, `Anthology`, the `SoNY`/`NBr` sets, and one set whose `Abbrev` has no alias entry.
- [x] Tests: valid ZIP returns four entries; missing entry → error naming it; non-ZIP file → error; oversized entry → error without reading everything; extra entry → warning; nothing is written to disk
- [x] Gate check passes (Quick N2 + `test/models/catalog`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): ler zip oficial vekn em memória com limites`

---

### T8: Validate encoding, CSV and headers

**What**: `Catalog::CsvTable.parse(name, bytes, required_headers:)` with `HEADERS` = the real headers of the four files; validates UTF-8, strips a BOM, handles malformed CSV and missing/duplicate/extra columns.
**Where**: `app/models/catalog/csv_table.rb`
**Also**: `test/models/catalog/csv_table_test.rb`
**Depends on**: T7
**Reuses**: `test/test_helpers/catalog_import_helper.rb` (T7)
**Requirement**: CAT-01, CAT-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: valid file → rows with line numbers; invalid UTF-8 → error (file); unclosed quote → error (file + line); missing column → error (file + column); duplicate column → error; extra column → warning; BOM ignored; a text field with `\n` preserved
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): validar codificação e cabeçalhos dos csv`

---

### T9: Parse the `Set` column

**What**: `Catalog::SetField.parse(value)` following the grammar in the design (token `Abbrev[:seg/seg]`, segment `code + quantity`), with `Invalid` for a token outside the grammar and repeated sets merged into one printing.
**Where**: `app/models/catalog/set_field.rb`
**Also**: `test/models/catalog/set_field_test.rb`
**Depends on**: T8
**Reuses**: none
**Requirement**: CAT-03, CAT-21

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests with real values: `Jyhad:U2`, `CE:PTo3`, `KoT:C/B2`, `SV5:PPower1`, `POD:DTC`, `Promo-20080203`, `EK:C½`, `Anthology:LARP1`, `Promo:202404235`, empty value; a segment with an invalid character → `Invalid`; repeated set → segments added in order
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): interpretar campo de impressões do csv`

---

### T10: Discipline map and parsers

**What**: `Catalog::Disciplines` with `MAP` (the 36 crypt codes and the 39 library names from the design, plus `fli`/`mal`/`str`), `parse_crypt` (case = level, `-none-`) and `parse_library` (`/` = new group, `&` = same group), raising `Unknown`.
**Where**: `app/models/catalog/disciplines.rb`
**Also**: `test/models/catalog/disciplines_test.rb`
**Depends on**: T9
**Reuses**: none
**Requirement**: CAT-01, CAT-05, CAT-10

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: every code and name listed in the design maps (an explicit list in the test); `"ani AUS"` → ani inferior, aus superior; `"-none-"` → `[]`; `"Potence & Presence"` → one group; `"Spiritus/Animalism"` → two groups; `"xyz"` → `Unknown`
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): mapear disciplinas de cripta e biblioteca`

---

### T11: Classify sect, title and traits from structured data

**What**: `Catalog::AttributeClassifier.crypt(type:, …)` (`Type=Imbued` → sect `imbued`; otherwise sect from the header against `CRYPT_SECTS`; no match → no sect, i.e. `Not Required`, per CAT-29/Q12=B; `Title` column; traits `advanced`, `banned`) and `.library` (`Requirement` items by `LIBRARY_SECTS` (incl. `imbued`)/`TITLES`/trait; traits `burn_option`, `banned`).
**Where**: `app/models/catalog/attribute_classifier.rb`
**Also**: `test/models/catalog/attribute_classifier_test.rb`
**Depends on**: T10
**Reuses**: none
**Requirement**: CAT-02, CAT-10, CAT-26, CAT-29, CAT-31

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (CAT-29, CAT-31): `type: "Imbued"` → sect `imbued` and no header sect; `"Laibon: …"` → `laibon`; `"laibon"` (lowercase header) → `laibon`; library `Requirement` `imbued` → sect `imbued`, `non-camarilla` → trait only
- [x] Tests: `"Sabbat cardinal: …"` → sect `sabbat`; `"Advanced, Camarilla: …"` → `camarilla`; `"Independent. 2 votes (titled): …"` → `independent`; `"During your …"` → no sect; `"Sabbat. Black Hand: …"` does **not** produce a `black hand` trait (CAT-26); `"justicar,inner circle"` → two titles; `"non-anarch,titled"` → trait `non-anarch` + title `titled`; `"anarch"` → sect; `"Independent"` (capital I, as in `vteslibmeta`) → sect `independent`
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): classificar seita, título e traits estruturadas`

---

### T30: Canonical expansion options and alias table

**What**: `Catalog::Expansions` with `OPTIONS` (the 55 CAT-27 keys in order), `GROUP_KEYS`, `BCP_KEYS` (D5/Q19=A), `ALIASES` (explicit rules by `Abbrev`, guarded by `Full Name`/year, optionally narrowed by segment, per the "Expansion Options" table and D4/Q18), `keys_for`, `conditions_for`, `unmapped` and `unlisted_v5_segments`.
**Where**: `app/models/catalog/expansions.rb`
**Also**: `test/models/catalog/expansions_test.rb`
**Depends on**: T11
**Reuses**: none
**Requirement**: CAT-27, CAT-30, CAT-32, CAT-33

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (CAT-27, CAT-32): `OPTIONS` equals the CAT-27 key list in order (an explicit 55-item list in the test, from `ANY` to `JYH`); no key is built from `Abbrev` + year
- [x] Tests (CAT-30), one case per row of the design table, covering all 120 real `vtessets.csv` abbreviations: `POD` → `POD`; `Promo`, `PROMO`, `Promo-20080203` and the derived `Promo-20221101` → `PROMO`; `KoT` → `KOT08` + `KOT18`; `HttB` → `HTB10` + `HTB18`; `BAnt` and `Anthology` → `ANT17`; `V5`/`V5A`/`V5C` → `5TH20`/`5TH21`/`5TH24-CMP`; `NB`/`NB2`/`NB3` → `NB22`/`NB23`/`NB25`; `Third` → `3RD`; `LotN` → `LOTN`; `Jyhad` → `JYH`
- [x] Tests (CAT-30, D4/Q18), one per segment: `V5` segments `PM`, `PN`, `PTo`, `PTr`, `PV` → `5TH20`; `PL` → `5TH24-LAS`; `PH` → `5TH25-HEC`; `NBr`, `SoNY` → `5TH26`; an unlisted `V5` segment (e.g. `PX`) → `5TH20` and listed by `unlisted_v5_segments`; `V5A` with `PB`/`PBh`/`PG`/`PMin` → `5TH21`; `V5C` with `PR`/`PSal`/`PTz` → `5TH24-CMP`; `SV5` → `5TH25-SAB`; CSV `SP` "Sabbat Preconstructed" 2019 → `SP19`, never `5TH25-SAB`; a homonymous `NB` with year 2026 does not resolve to `NB22`
- [x] Tests (CAT-33): `SV5`, and `Sabbat Paths` with year 2025, → `5TH25-SAB` (same entity); `SoNY` and `NBr` sets → `5TH26`; `Fifth Edition (SoNY & NBr)` resolves without the `'26` suffix
- [x] Tests (Q17=A, D5/Q19=A): unknown `Abbrev` → `[]` and listed by `unmapped`; `conditions_for(%w[ANY])` → `nil`; `BCP` expands to `BCP_KEYS` incl. `PROMO`, excl. `POD`; `NB26`/`UNL`/`ANT19` → no conditions (R11)
- [x] Gate check passes (Quick N2 + `test/models/catalog`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): mapear expansões às chaves canônicas do filtro`

---

### T12: Build and validate the dataset

**What**: `Catalog::DatasetBuilder#build` turns the four tables into a `Catalog::Dataset`, normalizes values (`strip`, empty → `nil`, `Y`/`Yes`, Company quotes, artists on `;`), creates derived sets (no date or name) for abbreviations missing from `vtessets.csv`, warns for every set that `Catalog::Expansions` cannot map (Q17=A), and accumulates `ImportError(file:, line:, card_id:, key:, value:)`.
**Where**: `app/models/catalog/dataset_builder.rb`
**Also**: `app/models/catalog/dataset.rb`, `app/models/catalog/import_error.rb`, `test/models/catalog/dataset_builder_test.rb`
**Depends on**: T30
**Reuses**: `Catalog::SetField` (T9), `Catalog::Disciplines` (T10), `Catalog::AttributeClassifier` (T11), `Catalog::Expansions` (T30)
**Requirement**: CAT-01, CAT-02, CAT-03, CAT-05, CAT-06, CAT-20, CAT-30

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: valid fixtures → crypt and library separated with ID, name, text and attributes (CAT-01); meta requirement associated by ID (CAT-02); printings with set, segments, quantity and artists (CAT-03); meta ID missing from the library → error with `vteslibmeta.csv`, line and ID (CAT-06); duplicate ID, empty name, non-integer crypt capacity, unknown discipline, invalid `Set` token → errors; several errors reported together; `POD` and `Promo-20221101` → derived set without a date and without a warning (mapped by T30); the fixture's unmapped `Abbrev` → one warning naming it and the import data still valid (Q17=A, CAT-30); the unlisted `V5` segment → one warning naming it, printing resolved to `5TH20` (Q18); `Imbued` crypt card → sect `imbued` (CAT-29); empty field → `nil` (CAT-20); `Hecata ` → `Hecata`; `Ken Meyer, Jr.` kept whole; library `Path` (e.g. `Caine`) preserved
- [x] Gate check passes (Quick N2)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(catalog): montar e validar conjunto de dados da importação`

---

### T13: Apply the import atomically

**What**: `Catalog::Importer#call` reads → builds → (no errors) opens one transaction with `pg_try_advisory_xact_lock`, upserts lookup tables, cards, joins and printings by natural key, prunes what left the source, recomputes `name_search`/`text_search` with `unaccent`, and returns an `ImportResult`.
**Where**: `app/models/catalog/importer.rb`
**Also**: `app/models/catalog/import_result.rb`, `test/models/catalog/importer_test.rb`, `test/test_helpers/catalog_import_helper.rb` (`import_catalog_fixture`)
**Depends on**: T12
**Reuses**: `Catalog::Archive`, `Catalog::CsvTable`, `Catalog::DatasetBuilder`, the Phase 1 models
**Requirement**: CAT-01, CAT-02, CAT-03, CAT-04, CAT-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: valid import publishes the counts from the fixtures; a second import of the same ZIP keeps the counts and the IDs of `cards` and `printings` (CAT-04); an import with one card removed and one changed reflects both and keeps the other printings' IDs; invalid ZIP (missing entry, bad header, CAT-06 error) leaves the previously imported catalog identical (CAT-05); an exception injected after the upserts rolls back everything; the lock held by another connection → failure with no change; `name_search` of an accented name is unaccented
- [x] Gate check passes (Full N2: `test/models/catalog` + `test/models`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(catalog): aplicar importação atômica e reexecutável`

---

### T14: Operator task `catalog:import`

**What**: `bin/rails catalog:import FILE=…` runs the importer, prints counts, warnings and errors (file, line, ID) in pt-BR from `catalog.import.*`, and exits 1 on failure or a missing `FILE`.
**Where**: `lib/tasks/catalog.rake`
**Also**: `config/locales/pt-BR.yml` (`catalog.import.*`), `test/integration/catalog_import_task_test.rb`
**Depends on**: T13
**Reuses**: `Catalog::Importer` (T13)
**Requirement**: CAT-05, CAT-06, CAT-19, CAT-30

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: valid file → pt-BR success message with counts; ZIP with an invalid meta ID → message naming `vteslibmeta.csv` and the ID, exit status 1; without `FILE` → pt-BR usage message, status 1
- [x] Read-only check of the real ZIP, with no DB writes: `RAILS_ENV=test bin/rails runner` calling `Archive` + `CsvTable` + `DatasetBuilder` on the official ZIP in the scratchpad → 0 errors, 0 unmapped-set warnings and 0 unlisted-`V5`-segment warnings (every real `Abbrev` and `V5` segment resolves through T30); record the card count per non-empty CAT-27 key and the empty keys (expected `NB26`, `UNL`, `ANT19`) in the task
  - Recorded 2026-11-21 (`vtescsv_utf8.zip`, entries dated 2026-10-28): 0 errors, 0 warnings; 1822 crypt, 2390 library, 120 sets + 12 derived, 9721 printings.
  - Cards per key: PROMO 161, POD 1000, 5TH26 63, 5TH25-SAB 146, NB25 131, 5TH25-HEC 39, 5TH24-LAS 36, 30TH 55, 5TH24-CMP 115, NB23 119, EOG 30, SOB 9, FOL 30, NB22 130, 5TH21 135, 5TH20 137, FB 109, 25TH 61, SP19 125, HTB18 324, KOT18 460, LK 41, ANT17 65, AU 42, TU 76, DM 34, HTB10 324, EK 62, KOT08 460, TR 60, BSC 100, LOTN 295, SOC 60, 3RD 537, NOR 60, LOB 461, KMW 314, 10TH 190, GEH 150, BH 286, ANA 260, CE 547, BL 196, FN 386, SW 437, SAB 410, AH 179, DS 173, VTES 436, JYH 437.
  - Empty keys: `NB26`, `UNL`, `ANT19` (as expected).
- [x] Gate check passes: **Build (N3)**, end of Phase 2

**Tests**: integration
**Gate**: build

**Commit**: `feat(catalog): adicionar tarefa de importação do catálogo`

---

### T15: Base search: kind, term, scope, order and pages

**What**: `Catalog::CardSearch` with `kind` whitelisted (default `crypt`), `criteria` normalized, `Catalog::Search::TextTerm` (`unaccent` + `ILIKE` + `sanitize_sql_like`, scope `all`/`name`/`text`, max 200 chars), order `lower(name_search), id`, and `ResultPage` with 50 per page.
**Where**: `app/models/catalog/card_search.rb`
**Also**: `app/models/catalog/search/text_term.rb`, `app/models/catalog/result_page.rb`, `test/models/catalog/card_search_test.rb`
**Depends on**: None (requires Phase 2 complete)
**Reuses**: `import_catalog_fixture` (T13)
**Requirement**: CAT-08, CAT-09, CAT-13, CAT-22

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: no criteria → only the selected kind, never mixed (CAT-08); `"celeste"` finds a name with `Céleste` and `"CÉLESTE"` too (CAT-09); a passage from the text found with scope `all` and `text` but not with `name` (CAT-22); `%`/`_` treated literally; alphabetical order; page 2 with the remaining items; `page=0`/`abc` → 1; invalid `kind` → `crypt`
- [x] Gate check passes (Full N2)
  - Gate: T15 | base 8a57380 | required N2 | executed N2 (`bin/rails test`): 196 runs, 983 assertions, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: integration
**Gate**: full

**Commit**: `feat(catalog): buscar cartas por tipo e termo sem acento`

---

### T16: Regex mode with validation and time limit

**What**: `Catalog::Search::RegexTerm` validates the pattern in PG within a savepoint, applies `~* unaccent(:pattern)` to the scope, runs under `SET LOCAL statement_timeout = '2s'`, and exposes `:invalid_regex`/`:regex_timeout` in `CardSearch#error` without running the pattern.
**Where**: `app/models/catalog/search/regex_term.rb`
**Also**: `test/models/catalog/search/regex_term_test.rb`
**Depends on**: T15
**Reuses**: `Catalog::CardSearch` (T15)
**Requirement**: CAT-23, CAT-24

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: `^aabbt` finds by name regardless of case; a pattern with an accent matches the text without the accent (CAT-23); scope `name` ignores the text; `"(abc"` → `:invalid_regex`, `results` empty and criteria preserved, and the next query in the same test works (CAT-24); a forced timeout (short `statement_timeout` in the test) → `:regex_timeout`; pattern > 200 chars rejected; records and `total_count` are loaded inside the timed transaction (`results` never returns a lazy relation for regex)
- [x] Gate check passes (Full N2)
  - Gate: T16 | base e865c61 | required N2 | executed N2 (`bin/rails test`): 204 runs, 1034 assertions, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: integration
**Gate**: full

**Commit**: `feat(catalog): adicionar modo regex com validação e limite de tempo`

---

### T17: Crypt filters

**What**: `Catalog::Search::CryptFilters` for `clans[]`, `disciplines[]` (lowercase = any level, uppercase = superior), `capacities[]`, `groups[]`, `sects[]` (`any` = no filter, `not_required` = no sect attribute, the five sects and `imbued`), `titles[]`, `traits[]`, each one an OR inside an `EXISTS`/`IN`, combined by AND.
**Where**: `app/models/catalog/search/crypt_filters.rb`
**Also**: `test/models/catalog/search/crypt_filters_test.rb`
**Depends on**: T16
**Reuses**: `Catalog::CardSearch` (T15)
**Requirement**: CAT-10, CAT-11, CAT-12, CAT-20, CAT-26, CAT-28, CAT-29, CAT-31

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests per category: match and non-match; two values of the same category → OR (CAT-12); clan + discipline + term → AND (CAT-11); `ANI` excludes inferior `ani`; `ani` includes both; group `ANY` only by explicit selection; card without a sect never appears under a named sect (CAT-20); `not_required` returns the card without a recognized sect and excludes the `Imbued` card (CAT-29, CAT-31); `imbued` returns only the `Imbued` card; `laibon` works; `not_required` + `camarilla` → OR; `any` (alone or with `sabbat`) → same result as no sect filter (CAT-28); trait `advanced` works and no text trait exists (CAT-26); unknown value → empty
- [x] Gate check passes (Full N2)
  - Gate: T17 | base b033878 | required N2 | executed N2 (`bin/rails test`): 217 runs, 1121 assertions, 0 failures, 0 errors, 0 skips, EXIT=0. Deviation: the sect/title/trait/clan conditions shared with T18 live in `app/models/catalog/search/card_conditions.rb`.

**Tests**: integration
**Gate**: full

**Commit**: `feat(catalog): filtrar cartas de cripta por atributos`

---

### T18: Library filters

**What**: `Catalog::Search::LibraryFilters` for `types[]`, `disciplines[]` (any requirement group), `clans[]`, `sects[]` (same values and semantics as T17), `titles[]`, `pool_costs[]`, `blood_costs[]`, `conviction_costs[]`, `traits[]`.
**Where**: `app/models/catalog/search/library_filters.rb`
**Also**: `test/models/catalog/search/library_filters_test.rb`
**Depends on**: T17
**Reuses**: `Catalog::CardSearch` (T15)
**Requirement**: CAT-10, CAT-11, CAT-12, CAT-20, CAT-26, CAT-28, CAT-31

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests per category: `Action` matches `Action/Combat`; Potence matches `Potence & Presence` and `Potence/X`; clan matches a `Tremere/Tremere antitribu` card; cost `X` filterable; card without a cost does not appear in the cost filter (CAT-20); OR within, AND between categories; trait `burn_option` and a `vteslibmeta` trait (e.g. `non-sterile`) filterable; `not_required` returns cards with no sect requirement (including a `non-camarilla`-only card) and excludes `anarch`/`imbued` requirement cards (CAT-31); `imbued` requirement found by `imbued`; `any` → no sect filter (CAT-28)
- [x] Gate check passes (Full N2)
  - Gate: T18 | base e50582e | required N2 | executed N2 (`bin/rails test`): 228 runs, 1187 assertions, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: integration
**Gate**: full

**Commit**: `feat(catalog): filtrar cartas de biblioteca por atributos`

---

### T19: Printing filters: set, set mode and first printing

**What**: `Catalog::Search::PrintingFilters` with `expansions[]` (CAT-27 keys resolved by `Catalog::Expansions.conditions_for` into set/segment conditions) + `set_mode` (`any`, `only`, `newer`, `older`, `not_newer`, `not_older`) and `print_status` (`first`/`reprint`) following the design table, comparing by the CSV `release_date` of the resolved sets (D6/Q20=B); derived sets without a date (`POD`, `Promo`, `PROMO`, undated `Promo-*`) left out of the comparisons.
**Where**: `app/models/catalog/search/printing_filters.rb`
**Also**: `test/models/catalog/search/printing_filters_test.rb`
**Depends on**: T18
**Reuses**: `Catalog::CardSearch` (T15), `Catalog::Expansions` (T30)
**Requirement**: CAT-11, CAT-12, CAT-25, CAT-27, CAT-30, CAT-33

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests with the T7 fixtures: every mode in the table with a positive and a negative case; two options in `any` → OR; `first`/`reprint` per option; `print_status` without a specific option ignored; same date (SoB/EoG) falls inside `newer`/`older` (inclusive, Q25=A) but is neither newer for `not_newer` nor older for `not_older`/`first`/`reprint`; `POD` returns nothing in date modes; combination with the term → AND
- [x] Tests (R14, D6/Q20=B): a `V5:PL`-only card compares as 2020, so `newer` than `5TH24-CMP` does not return it and `older` than `5TH21` does; `KOT18` and `KOT08` give identical results in `first`/`reprint`
- [x] Tests (CAT-27, CAT-30, CAT-33): `ANY` → same result as no expansion filter, and it includes the card of the unmapped set (Q17=A), which no specific key returns; `BCP` returns the `V5` and `Promo` cards and not a `Jyhad`-only or `POD`-only card (D5/Q19=A); `PROMO` returns `Promo-YYYYMMDD`, `Promo:…` and `PROMO` cards; `POD` returns only `POD` cards; `KOT08` and `KOT18` return the same `KoT` card (R12); `5TH24-LAS` returns the `V5:PL` card but not the `V5:PTr` card; `5TH26` returns the `V5:SoNY` card; `SP19` returns the `SP` card and `5TH25-SAB` the `SV5` card; `NB26` → empty; unknown key → empty without an exception
- [x] Gate check passes (Full N2)
  - Gate: T19 | base 75968da | required N2 | executed N2 (`bin/rails test`): 244 runs, 1406 assertions, 0 failures, 0 errors, 0 skips, EXIT=0. Interpretation: `only` works at the printing level (card × set, AD-005): a `V5` printing that matches a selected segment key counts as inside the selection even if it also carries segments of other keys.

**Tests**: integration
**Gate**: full

**Commit**: `feat(catalog): filtrar por expansão e ordem de impressão`

---

### T20: Printing filters: precon and artist

**What**: Extends `PrintingFilters` with `precons[]` (`"<card_set_id>:<code>"`, a segment with `precon?`) and `artists[]` (card-level artist).
**Where**: `app/models/catalog/search/printing_filters.rb`
**Also**: `test/models/catalog/search/printing_filters_test.rb`
**Depends on**: T19
**Reuses**: `PrintingSegment#precon?` (T6)
**Requirement**: CAT-12, CAT-25

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: precon `CE:PTo` finds the card with `CE:PTo3` and not the one with `CE:C`; two precons → OR; two-artist card found by either one; artist + set → AND; malformed value `"x:y"` → empty with no exception
- [x] Gate check passes (Full N2)
  - Gate: T20 | base d884ed5 | required N2 | executed N2 (`bin/rails test`): 247 runs, 1429 assertions, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: integration
**Gate**: full

**Commit**: `feat(catalog): filtrar por precon e artista`

---

### T21: Filter options per kind

**What**: `Catalog::FilterOptions.for(kind)` returns the distinct published values for each attribute category of the kind (precons as `SET code`), plus the fixed ordered lists `expansions` (`Catalog::Expansions::OPTIONS`) and `sects` (`any`, `not_required`, the five sects, `imbued`).
**Where**: `app/models/catalog/filter_options.rb`
**Also**: `test/models/catalog/filter_options_test.rb`
**Depends on**: T20
**Reuses**: Phase 1 models, `import_catalog_fixture`, `Catalog::Expansions` (T30)
**Requirement**: CAT-10, CAT-25, CAT-26, CAT-27, CAT-28, CAT-32

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: crypt lists only crypt clans/disciplines/groups/capacities; library lists types/costs; traits only from `card_attributes`; precon lists exclude `C U R V`; `expansions` equals the 55 CAT-27 keys in order for both kinds, including keys with no cards (`NB26`) and never a raw `Abbrev` such as `V5` (CAT-27, CAT-32); `sects` equals the 8 CAT-28 values in order for both kinds
- [x] Gate check passes: **Build (N3)**, end of Phase 3
  - Gate: T21 | base db316e8 | required N3 | executed N3 (`bin/ci`: Setup, rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds): 254 runs, 1482 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; `db/schema.rb` unchanged
  - The T21 code commit (`2fed88d`) left out this status update; it was recorded in the follow-up `docs` commit.
  - Phase 3 follow-ups: `d8a58e1` (a page past the last one skips the records query; a huge page no longer overflows the bigint OFFSET) and a `test` commit (BCP includes an old-promo-only card; `only` works per printing for mixed `V5` segments). Phase close N3 rerun on the final tree (base db316e8, `bin/ci`): 257 runs, 1498 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; `db/schema.rb` unchanged.

**Tests**: integration
**Gate**: build

**Commit**: `feat(catalog): listar opções de filtro por tipo de carta`

---

### T22: Public route and catalog listing with tabs

**What**: `resources :cards, only: %i[index show]`; `CardsController#index` with `allow_unauthenticated_access`, crypt/library tabs and a minimal list of results; the layout's `<title>` and texts from the locale.
**Where**: `app/controllers/cards_controller.rb`
**Also**: `config/routes.rb`, `app/views/cards/index.html.erb`, `config/locales/pt-BR.yml` (`cards.index.*`), `test/controllers/cards_controller_test.rb`
**Depends on**: None (requires Phase 3 complete)
**Reuses**: `app/controllers/home_controller.rb`, `Catalog::CardSearch`
**Requirement**: CAT-08, CAT-15, CAT-19

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: `GET /cards` without a session → 200 (CAT-15); default tab is crypt with only crypt cards; `kind=library` shows only library cards (CAT-08); tab texts from `pt-BR.yml`
  - Evidence: test/controllers/cards_controller_test.rb:79 (200 without session, CAT-15), :85 (crypt default), :91 (library only, CAT-08), :104 (pt-BR title and tabs), :114 (NUL byte in q returns 200)
- [x] Gate check passes (Full N2, boundary routes + `test/controllers`)
  - Gate: T22 | base e51a5e2 | required N2 | executed N2 (`bin/rails test`, 1 worker pair): 265 runs, 1523 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; rubocop and brakeman clean

**Tests**: integration
**Gate**: full

**Commit**: `feat(cards): exibir catálogo público com abas de cripta e biblioteca`

---

### T23: Search form with filters per kind

**What**: `_search_form` (GET) with term, scope, regex checkbox, and filter fieldsets per kind fed by `FilterOptions`, with the selected values marked and the pt-BR regex error message.
**Where**: `app/views/cards/_search_form.html.erb`
**Also**: `app/controllers/cards_controller.rb`, `config/locales/pt-BR.yml` (`cards.search_form.*`, `catalog.expansions.*`, `catalog.sects.*`), `test/controllers/cards_controller_test.rb`
**Depends on**: T22
**Reuses**: `Catalog::FilterOptions` (T21)
**Requirement**: CAT-10, CAT-19, CAT-22, CAT-23, CAT-24, CAT-25, CAT-27, CAT-28

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: crypt shows clan, discipline, capacity, group, sect, title, traits and printing fields; library shows type, discipline, clan, sect, title, costs, traits and printing fields (CAT-10, CAT-25); the expansion control lists the 55 CAT-27 labels exactly as in the spec and in that order, from `ANY` to `Jyhad '94`, with the canonical key as the submitted value, and `ANY` selected by default (CAT-27); the sect control lists `ANY`, `Not Required`, `Camarilla`, `Sabbat`, `Laibon`, `Independent`, `Anarch`, `Imbued` in that order (CAT-28); labels come from `pt-BR.yml` (CAT-19); a submitted filter appears checked; `regex=1&q=(abc` → pt-BR message, no results, term and filters kept in the fields (CAT-24)
  - Evidence: test/controllers/cards_controller_test.rb:133 (crypt fields), :143 (library fields), :153 (55 labels/keys in order, ANY selected), :161 (8 sects in order), :168 (submitted values selected), :175 (pt-BR labels), :186 (checked filters), :200 (invalid regex message, term/filters kept), :212 (timeout message), :228 (NUL in regex and array filter), :240 (malformed params)
- [x] Gate check passes (Full N2)
  - Gate: T23 | base bfd19cb | required N2 | executed N2 (`bin/rails test`, PARALLEL_WORKERS=2): 276 runs, 1665 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; rubocop and brakeman clean

**Tests**: integration
**Gate**: full

**Commit**: `feat(cards): adicionar formulário de busca e filtros`

---

### T24: Results, pagination and empty state

**What**: `_results` with name (link to the card), type and short attributes; pagination links built from `criteria` + `page`; empty state with a link to clear the criteria.
**Where**: `app/views/cards/_results.html.erb`
**Also**: `config/locales/pt-BR.yml` (`cards.results.*`), `test/controllers/cards_controller_test.rb`
**Depends on**: T23
**Reuses**: `Catalog::ResultPage` (T15)
**Requirement**: CAT-13, CAT-14

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: with more than 50 results (fixture repeated in the test), the "next" link keeps `kind`, `q`, `scope`, `regex` and filters (CAT-13); page 2 shows the remaining items; criteria with no result → empty state in pt-BR with a link to `/cards?kind=<kind>` (CAT-14)
  - Evidence: test/controllers/cards_controller_test.rb:263 (next link keeps kind, q, scope, groups, capacities; page 2 shows the 5 remaining), :281 (regex flag kept), :300 (empty state with link to /cards?kind=<kind>, CAT-14), :312 (page past the last), :325 (invalid page), :337 (name link, type, short attributes)
- [x] Gate check passes (Full N2)
  - Gate: T24 | base 9551b7a | required N2 | executed N2 (`bin/rails test`, PARALLEL_WORKERS=2): 283 runs, 1703 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; rubocop and brakeman clean

**Tests**: integration
**Gate**: full

**Commit**: `feat(cards): paginar resultados e exibir estado vazio`

---

### T25: Card page with attributes

**What**: `CardsController#show` (`Card.find(params[:id].to_i)`) and `show.html.erb` with name, aka, type, text and every attribute of the kind, using the pt-BR label "Não informado" for absent values.
**Where**: `app/views/cards/show.html.erb`
**Also**: `app/controllers/cards_controller.rb`, `config/locales/pt-BR.yml` (`cards.show.*`), `test/controllers/cards_controller_test.rb`
**Depends on**: T24
**Reuses**: `Card` associations (Phase 1)
**Requirement**: CAT-15, CAT-16, CAT-19, CAT-20

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: crypt card shows capacity, group, clan, disciplines with level, sect, title, traits; library card shows type, costs, discipline, clan, path, requirement, flavor text; `/cards/<id>-<slug>` and `/cards/<id>` resolve; absent attribute → "Não informado" with no invented value (CAT-20); official text shown with line breaks; no session required
  - Evidence: test/controllers/cards_controller_test.rb:349 (crypt attributes), :369 (library attributes), :391 (/cards/<id>-<slug> and /cards/<id>, no session), :401 (Não informado, CAT-20), :420 (line breaks, escaping), :434 (pt-BR texts)
- [x] Gate check passes (Full N2)
  - Gate: T25 | base 4659fe2 | required N2 | executed N2 (`bin/rails test`, PARALLEL_WORKERS=2): 289 runs, 1762 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; rubocop and brakeman clean

**Tests**: integration
**Gate**: full

**Commit**: `feat(cards): exibir página da carta com atributos`

---

### T26: Printings section on the card page

**What**: `_printings` with one row per printing: set (full name or abbreviation), date (or "Não informado"), segments with code and quantity, plus the card-level artist list.
**Where**: `app/views/cards/_printings.html.erb`
**Also**: `config/locales/pt-BR.yml` (`cards.printings.*`), `test/controllers/cards_controller_test.rb`
**Depends on**: T25
**Reuses**: `Printing`/`PrintingSegment` (T6)
**Requirement**: CAT-17, CAT-21

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: card with printings in two sets lists both with quantity; `KoT:C/B2` shows both segments, not collapsed (CAT-21); derived set without a date shows "Não informado"; artists in source order; card without printings → pt-BR message
  - Evidence: test/controllers/cards_controller_test.rb:445 (two sets with date and quantity, CAT-17), :453 (KoT:C/B2 both segments, CAT-21), :460 (derived set without date), :466 (artists in source order), :472 (no printings, pt-BR message)
- [x] Gate check passes (Full N2)
  - Gate: T26 | base 87de79d | required N2 | executed N2 (`bin/rails test`, PARALLEL_WORKERS=2): 294 runs, 1778 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; rubocop and brakeman clean

**Tests**: integration
**Gate**: full

**Commit**: `feat(cards): listar impressões e artistas da carta`

---

### T27: Not-found page in pt-BR

**What**: `rescue_from ActiveRecord::RecordNotFound` in `CardsController`, rendering `not_found` with status 404, text from the locale and a link back to the catalog.
**Where**: `app/views/cards/not_found.html.erb`
**Also**: `app/controllers/cards_controller.rb`, `config/locales/pt-BR.yml` (`cards.not_found.*`), `test/controllers/cards_controller_test.rb`
**Depends on**: T26
**Reuses**: `CardsController` (T22)
**Requirement**: CAT-18, CAT-19

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: `/cards/999999` → 404 with the pt-BR text; `/cards/abc` → 404; the page does not use `public/404.html`
  - Evidence: test/controllers/cards_controller_test.rb:482 (/cards/999999 -> 404, pt-BR text, no public/404.html), :493 (/cards/abc -> 404)
- [x] Gate check passes (Full N2)
  - Gate: T27 | base 77fb68d | required N2 | executed N2 (`bin/rails test`, PARALLEL_WORKERS=2): 296 runs, 1794 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; rubocop and brakeman clean

**Tests**: integration
**Gate**: full

**Commit**: `feat(cards): responder carta inexistente com página em pt-br`

---

### T28: Navigation link and strict translations in test

**What**: Link to the catalog in the layout; enable `config.i18n.raise_on_missing_translations = true` in `config/environments/test.rb`, so that any key missing from `pt-BR.yml` fails the suite.
**Where**: `config/environments/test.rb`
**Also**: `app/views/layouts/application.html.erb`, `config/locales/pt-BR.yml` (`layouts.application.*`), `test/controllers/cards_controller_test.rb`
**Depends on**: T27
**Reuses**: `app/views/layouts/application.html.erb`
**Requirement**: CAT-19

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: the layout shows the catalog link (pt-BR text); a missing key in a test view raises (checked once by temporarily removing a key, then reverted); the whole suite passes with the flag on (existing F0 screens included)
  - Evidence: test/controllers/cards_controller_test.rb:500 (layout catalog link in pt-BR), :510 (missing key raises MissingTranslationData); one-off check: removing cards.index.title made the controller tests fail with 'Translation missing: pt-BR.cards.index.title', then pt-BR.yml was restored byte for byte
- [x] Gate check passes: **Build (N3)**, end of Phase 4 (test env config → N3)
  - Gate: T28 | base bb172d6 | required N3 | executed N3 (`bin/ci`: Setup, rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds; PARALLEL_WORKERS=2): 298 runs, 1801 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; `db/schema.rb` unchanged; whole suite passes with raise_on_missing_translations on, F0 screens included

**Tests**: integration
**Gate**: build

**Commit**: `feat(cards): ligar catálogo na navegação e exigir traduções`

---

### T29: Operational docs and import of the real ZIP

**What**: README documents `bin/rails catalog:import FILE=…`, the required files, the `unaccent` requirement (trusted extension, DB owner) and the behavior on failure; import the official ZIP into the development database **only after explicit authorization from the user**, recording the counts; N3 gate.
**Where**: `README.md`
**Also**: `.specs/features/card-catalog/tasks.md` (evidence)
**Depends on**: None (requires Phase 4 complete)
**Reuses**: `lib/tasks/catalog.rake` (T14)
**Requirement**: CAT-01, CAT-04, CAT-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] README describes the command, the four required files, the pt-BR messages, `unaccent` and the no-change-on-failure guarantee
  - Evidence: README.md:30 (section), :35 (command), :40-43 (the four entries, size caps), :47-53 (pt-BR messages and exit codes, quoted from config/locales/pt-BR.yml `catalog.import`), :57 (no change on failure), :58 (idempotent reimport), :60-72 (`unaccent`: trusted extension on PG ≥ 13, DB owner or superuser `CREATE EXTENSION`, deploy steps; design R3)
- [x] With authorization: importing the real ZIP into development → 1822 crypt and 2390 library cards (or the counts of the ZIP in force, recorded); a second import keeps the counts (CAT-04)
  - Authorized explicitly by the user (Q26). `RAILS_ENV=development bin/rails db:migrate` applied only the six catalog migrations (20261121120000..20261121120500) to `vtes_development`; `db/schema.rb` unchanged. No other database was touched.
  - `bin/rails catalog:import FILE=<scratchpad>/vekn/vtescsv_utf8.zip`, run twice: exit 0 both times, one line each, `Importação concluída: 1822 cartas de cripta, 2390 de biblioteca, 132 expansões e 9721 impressões.`, no `Aviso:` and no `Erro:` lines
  - Per-table counts, identical after round 1 and round 2: cards=4212 (crypt=1822, library=2390), card_sets=132, printings=9721, printing_segments=11063, artists=364, card_artists=4604, clans=49, card_clans=2317, card_types=14, card_card_types=4293, disciplines=39, card_disciplines=6656, card_discipline_requirements=1224, card_attributes=2931
  - Stable IDs on the second import (md5 of the ordered IDs, identical in both rounds): cards `353f1174…`, printings (id:card_id:card_set_id) `da14a645…`, card_sets `c546a8ef…`, disciplines `6537f8f4…`, artists `93b39b74…`
  - Read-only check of the real ZIP (sha256 `940cd736ad8fe9d6490e1e9f4a735929d62ecba63f9757c4fe0869919270a520`, Archive + CsvTable + DatasetBuilder, no DB writes): 0 errors, 0 warnings; crypt=1822, library=2390, sets=132 (12 derived), printings=9721, artists=364, disciplines=39
  - Fixture-based coverage of the same paths: test/models/catalog/importer_test.rb:60 (second import keeps counts and IDs, CAT-04), :94 (invalid ZIP leaves the catalog identical, CAT-05), :109 (exception rolls back), :124 (concurrent import fails, nothing changes); test/integration/catalog_import_task_test.rb:26, :38, :50 (rake task messages and exit codes)
- [x] Gate check passes: **Build (N3)**, before merge
  - Gate: T29 | base c051531 | required N3 | executed N3 (`bin/ci` under `flock /tmp/vtes-test-db.lock`, RAILS_ENV=test, PARALLEL_WORKERS=2: Setup, rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds): 298 runs, 1801 assertions, 0 failures, 0 errors, 0 skips, EXIT=0; `db/schema.rb` unchanged (md5 d6e01e53… before and after)
  - Risk resolved (Q27, commit 8352fdd): `Gemfile.lock` had an empty CHECKSUMS entry for `csv (3.3.5)`, and `BUNDLE_FROZEN=true bundle check` exited 16 (Docker `BUNDLE_DEPLOYMENT=1`, Dockerfile:25, :42). `bundle lock` with network filled in sha256 `6e5134ac…`, which matches rubygems.org; no version changed; the frozen check now exits 0. N3 re-run: Gate: T29 | base f084741 | required N3 | executed N3: 298 runs, 1801 assertions, 0 failures, 0 errors, 0 skips, EXIT=0

**Tests**: integration
**Gate**: build

**Commit**: `docs(catalog): documentar importação do catálogo vekn`

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1:  T1 → T2 → T3 → T4 → T5 → T6
Phase 2:  T7 → T8 → T9 → T10 → T11 → T30 → T12 → T13 → T14
Phase 3:  T15 → T16 → T17 → T18 → T19 → T20 → T21
Phase 4:  T22 → T23 → T24 → T25 → T26 → T27 → T28
Phase 5:  T29
```

Batches: B1 = Phase 1 (6), B2 = Phase 2 (9), B3 = Phase 3 (7), B4 = Phases 4 + 5 (8). Batches run sequentially. 30 tasks > 8 (T30 is numbered last but runs between T11 and T12), so delegation follows the environment's orchestration skill (`orca-orchestrator`).

---

## Task Granularity Check

| Task | Scope | Status |
| ---- | ----- | ------ |
| T1 | 1 model + migration (extension + table) | ✅ Cohesive |
| T2 | 1 model + migration | ✅ Granular |
| T3 | 1 migration of lookups (3 lookups + 3 joins of the same pattern) | ⚠️ Cohesive: same structure, one migration |
| T4 | discipline model + 2 joins | ⚠️ Cohesive: AD-003 in one migration |
| T5 | 1 model + migration | ✅ Granular |
| T6 | printing + segments | ✅ Cohesive |
| T7 | 1 PORO + gems + test fixtures | ⚠️ Cohesive: the gems and fixtures exist for the reader |
| T8 | 1 PORO | ✅ Granular |
| T9 | 1 parser | ✅ Granular |
| T10 | 1 map + 2 parse functions | ✅ Granular |
| T11 | 1 classifier | ✅ Granular |
| T30 | 1 constant PORO (options + aliases) | ✅ Granular |
| T12 | 1 builder + 2 value objects | ✅ Cohesive |
| T13 | 1 service + result | ✅ Cohesive |
| T14 | 1 rake task + locale | ✅ Granular |
| T15 | 1 query object + term + page | ✅ Cohesive |
| T16 | 1 filter | ✅ Granular |
| T17 | 1 filter class | ✅ Granular |
| T18 | 1 filter class | ✅ Granular |
| T19 | 1 filter class (sets) | ✅ Granular |
| T20 | same class (precon/artist) | ✅ Granular |
| T21 | 1 PORO | ✅ Granular |
| T22 | 1 controller action + route | ✅ Granular |
| T23 | 1 partial | ✅ Granular |
| T24 | 1 partial | ✅ Granular |
| T25 | 1 action + view | ✅ Granular |
| T26 | 1 partial | ✅ Granular |
| T27 | 1 rescue + view | ✅ Granular |
| T28 | 1 config + 1 link | ✅ Cohesive |
| T29 | README + operation | ✅ Granular |

## Diagram-Definition Cross-Check

| Task | Depends On (task body) | Diagram Shows | Status |
| ---- | ---------------------- | ------------- | ------ |
| T1 | None | start | ✅ Match |
| T2 | T1 | T1 → T2 | ✅ Match |
| T3 | T2 | T2 → T3 | ✅ Match |
| T4 | T3 | T3 → T4 | ✅ Match |
| T5 | T4 | T4 → T5 | ✅ Match |
| T6 | T5 | T5 → T6 | ✅ Match |
| T7 | None (Phase 1 complete) | phase start | ✅ Match |
| T8 | T7 | T7 → T8 | ✅ Match |
| T9 | T8 | T8 → T9 | ✅ Match |
| T10 | T9 | T9 → T10 | ✅ Match |
| T11 | T10 | T10 → T11 | ✅ Match |
| T30 | T11 | T11 → T30 | ✅ Match |
| T12 | T30 | T30 → T12 | ✅ Match |
| T13 | T12 | T12 → T13 | ✅ Match |
| T14 | T13 | T13 → T14 | ✅ Match |
| T15 | None (Phase 2 complete) | phase start | ✅ Match |
| T16 | T15 | T15 → T16 | ✅ Match |
| T17 | T16 | T16 → T17 | ✅ Match |
| T18 | T17 | T17 → T18 | ✅ Match |
| T19 | T18 | T18 → T19 | ✅ Match |
| T20 | T19 | T19 → T20 | ✅ Match |
| T21 | T20 | T20 → T21 | ✅ Match |
| T22 | None (Phase 3 complete) | phase start | ✅ Match |
| T23 | T22 | T22 → T23 | ✅ Match |
| T24 | T23 | T23 → T24 | ✅ Match |
| T25 | T24 | T24 → T25 | ✅ Match |
| T26 | T25 | T25 → T26 | ✅ Match |
| T27 | T26 | T26 → T27 | ✅ Match |
| T28 | T27 | T27 → T28 | ✅ Match |
| T29 | None (Phase 4 complete) | phase start | ✅ Match |

## Test Co-location Validation

| Task | Code Layer Created/Modified | Matrix Requires | Task Says | Status |
| ---- | --------------------------- | --------------- | --------- | ------ |
| T1 | model + migration | unit | unit | ✅ OK |
| T2 | model + migration | unit | unit | ✅ OK |
| T3 | models + migration | unit | unit | ✅ OK |
| T4 | models + migration | unit | unit | ✅ OK |
| T5 | model + migration | unit | unit | ✅ OK |
| T6 | models + migration | unit | unit | ✅ OK |
| T7 | Catalog PORO + Gemfile | unit | unit | ✅ OK |
| T8 | Catalog PORO | unit | unit | ✅ OK |
| T9 | Catalog PORO | unit | unit | ✅ OK |
| T10 | Catalog PORO | unit | unit | ✅ OK |
| T11 | Catalog PORO | unit | unit | ✅ OK |
| T30 | Catalog PORO | unit | unit | ✅ OK |
| T12 | Catalog PORO | unit | unit | ✅ OK |
| T13 | importer (DB) | integration | integration | ✅ OK |
| T14 | importer (rake) + locale | integration | integration | ✅ OK |
| T15 | search (DB) | integration | integration | ✅ OK |
| T16 | search (DB) | integration | integration | ✅ OK |
| T17 | search (DB) | integration | integration | ✅ OK |
| T18 | search (DB) | integration | integration | ✅ OK |
| T19 | search (DB) | integration | integration | ✅ OK |
| T20 | search (DB) | integration | integration | ✅ OK |
| T21 | search (DB) | integration | integration | ✅ OK |
| T22 | controller + route + locale | integration | integration | ✅ OK |
| T23 | controller + view + locale | integration | integration | ✅ OK |
| T24 | view + locale | integration | integration | ✅ OK |
| T25 | controller + view + locale | integration | integration | ✅ OK |
| T26 | view + locale | integration | integration | ✅ OK |
| T27 | controller + view + locale | integration | integration | ✅ OK |
| T28 | test config + layout | integration | integration | ✅ OK |
| T29 | docs + operation | integration (N3 + real import) | integration | ✅ OK |
