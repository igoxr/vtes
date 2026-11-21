# Card Catalog Design

**Spec**: `.specs/features/card-catalog/spec.md`
**Context**: `.specs/features/card-catalog/context.md`
**Status**: Draft (three pending decisions, D1, D2 and D3; the design applies the recommended option of each)

Constraints: AD-002 (single PostgreSQL), AD-003 (fully relational, no `jsonb`), AD-004 (VEKN CSV is the canonical source), AD-005 (a collection item references a printing, card × set), AD-007 (code, routes, tables, columns and I18n keys in English; displayed text in `config/locales/pt-BR.yml`), AD-008 (Ruby 4.0.10, Rails 8.1.4). There are no confirmed lessons in the store.

---

## Source Format Verified (official `vtescsv_utf8.zip`)

The official file was downloaded on 2026-11-21 from `https://www.vekn.net/images/stories/downloads/vtescsv_utf8.zip` (334,112 bytes, entries dated 2026-10-28). It was read as untrusted data with `python3 -I`. All four files are UTF-8 with no BOM, use LF line endings, are comma-separated with double quotes, and have no row whose length differs from its header.

| Entry | Rows | Real header (exact order) |
| ----- | ---- | ------------------------- |
| `vtescrypt.csv` | 1822 | `Id, Name, Aka, Type, Clan, Path, Adv, Group, Capacity, Disciplines, Card Text, Set, Title, Banned, Artist` |
| `vteslib.csv` | 2390 | `Id, Name, Aka, Type, Clan, Path, Discipline, Pool Cost, Blood Cost, Conviction Cost, Burn Option, Card Text, Flavor Text, Set, Banned, Artist, Capacity` |
| `vteslibmeta.csv` | 382 | `Id, Name, Requirement` |
| `vtessets.csv` | 120 | `Id, Abbrev, Release Date, Full Name, Company` |

**Differences from the spec assumption (Q1):**

- `vtesartist.csv` **does not exist** in the current ZIP. `vtessets.csv` does, and it is required: it holds the set ID, abbreviation, date (`YYYYMMDD`), full name and company.
- Printings are **inline** in the `Set` column of each card, as comma-separated tokens shaped `Abbrev:segment/segment`. Examples: `Jyhad:U2`, `CE:PTo3`, `KoT:C/B2`, `POD:DTC`, `Promo-20080203` (no `:`), `EK:C½`.
- Artist is **per card**, not per printing. The `Artist` column holds several names separated by `;`, as in `Né Né Thomas; Greg Simanson`. It must never be split on `,`, because of `Ken Meyer, Jr.`.

**Values observed that the design must handle (each becomes a test case):**

| Field | Observation | Treatment |
| ----- | ----------- | --------- |
| Id | Crypt 200001+, library 100001+, sets 300001+. Unique, no overlap. All 382 meta IDs exist in `vteslib`. | VEKN ID is the primary key of `cards`. |
| Name | Repeated in the crypt (advanced and group variants, e.g. `Aisling Sturbridge` 200031/201788). | The route uses the ID. The name is a readable slug only. |
| Crypt `Type` | `Vampire` (1802), `Imbued` (20). | Kept raw. |
| Crypt `Disciplines` | 3-letter codes separated by spaces; lowercase = inferior, uppercase = superior; `-none-` token; 36 codes including virtues (`def jud mar red inn ven viz`). | Fixed code→name map; `-none-` = no discipline; unknown code rejects the import. |
| Library `Discipline` | Full names; `/` = OR (`Visceratika/Thaumaturgy`), `&` = AND (`Potence & Presence`); never both in one value; 39 names. | Groups per AD-003. |
| `Clan` | Crypt: one clan. Library: `/` = OR (`Tremere/Tremere antitribu`). `Hecata ` has a trailing space. | `strip`; one `card_clans` row per clan. |
| Library `Type` | `/` combines types (`Action Modifier/Reaction`). | One `card_card_types` row per type. |
| `Group` | `1`–`7` and `ANY` (2 cards). | String; `ANY` is a value of its own. |
| Crypt `Capacity` | Integer 1–11. | `integer`. |
| Library `Capacity` | Mostly empty, but holds `+1`, `-1`, `0`… and **clan names** (`Praxis Seizure: *`). | Raw string, display only, no filter. |
| Costs | `Pool Cost`, `Blood Cost`, `Conviction Cost` contain digits and `X`. | String (`X` preserved). |
| `Burn Option` | `Y` (48), `Yes` (3), empty. | Boolean `true` for `Y`/`Yes`. |
| `Adv` | `Advanced` or empty. | Boolean. |
| `Banned` | Year (`2020`, `1995`…) or empty. | String plus a `banned` trait. |
| Crypt `Title` | `prince`, `primogen`, `2 votes`, `1 vote`… 13 values. | `title` attribute. |
| Sect | **No column.** Crypt: header of `Card Text` (`Camarilla`, `Sabbat`, `Independent`, `Anarch`, `Laibon`, optionally after `Advanced, `); 12 cards start with other words. Library: values in `vteslibmeta` `Requirement`. | Pending decision D2. |
| `Requirement` | Comma-separated list (`justicar,inner circle`), 52 values (sects, titles, `non-sterile`, `black hand`, `capacity 5 or more`, `1 Gehenna`…). | Classified into sect/title/trait by a closed list. |
| `Set` (abbreviations) | `POD` (1000 tokens), `Promo` (24), `PROMO` (1), 9 `Promo-YYYYMMDD` values **missing from `vtessets.csv`**, and `Promo:202404235`. | Pending decision D1. |
| `Set` (segments) | `C U R V` plus `A B X DTC`, `P*` codes (`PTo`, `PB`, `PSal`) and set-specific ones (`PoS`, `DoF`, `LB` in SP; `SoNY`, `NBr` in V5; `SKTz` in Third); numeric suffix (quantity) or `½`; empty segment (fixed set). No card repeats a set. | Raw code plus raw quantity; precon = code outside `C U R V` (uncertain, R4). |
| `Company` | Values with stray quotes or spaces (` "Paradox Interactive AB"`). | `strip` plus surrounding quotes removed. |
| `Release Date` | `YYYYMMDD` on all 120 rows; SoB/EoG and SoNY/NBr share a date. | `date`; a tie is neither newer nor older. |

---

## Architecture Overview

Three approaches were evaluated. All of them deliver the same scope.

| Approach | Summary | Trade-off | Verdict |
| -------- | ------- | --------- | ------- |
| **A. Single `cards` table plus relational join tables; in-memory validation, then one transaction of upsert and prune** | `cards` with `kind` (`crypt`/`library`) and nullable columns specific to each kind; clans, disciplines, types, attributes, artists and printings in N:N or 1:N tables; searches use `EXISTS` subqueries. | Some columns are null depending on `kind`, which a check constraint covers. F2/F3 reference one table. Printings keep stable IDs across reimports. | **Recommended** |
| B. Separate `crypt_cards` and `library_cards` tables | Strict schema for each kind. | Printings, collection (F2) and decks (F3) would need a polymorphic reference or doubled tables, and search and pagination would be duplicated. | Rejected |
| C. Staging tables plus a swap by rename | Import into `staging_*` and swap at the end. | Breaks the FKs that F2 will create on `printings` (AD-005), doubles the schema, and needs DDL inside the import. | Rejected |

Search through PostgreSQL full-text search (`tsvector`) was also rejected, because it supports neither substring matching (CAT-09) nor regex (CAT-23).

```mermaid
graph TD
    OP[Operator: bin/rails catalog:import FILE=zip] --> RT[lib/tasks/catalog.rake]
    RT --> IM[Catalog::Importer]
    IM --> AR[Catalog::Archive: reads 4 entries in memory with a size cap]
    AR --> CT[Catalog::CsvTable: UTF-8 + CSV + header]
    CT --> DB1[Catalog::DatasetBuilder]
    DB1 --> P1[Catalog::SetField]
    DB1 --> P2[Catalog::Disciplines]
    DB1 --> P3[Catalog::AttributeClassifier]
    DB1 -->|errors: file, line, id| RES[Catalog::ImportResult]
    DB1 -->|valid dataset| TX[Transaction + pg_try_advisory_xact_lock: upsert, prune, unaccent]
    TX --> PG[(PostgreSQL)]
    TX --> RES
    V[Visitor] --> CC[CardsController index/show]
    CC --> CS[Catalog::CardSearch]
    CS --> F1[Catalog::Search::TextTerm / RegexTerm]
    CS --> F2[Catalog::Search::CryptFilters / LibraryFilters]
    CS --> F3[Catalog::Search::PrintingFilters]
    CS --> PG
    CC --> FO[Catalog::FilterOptions]
    FO --> PG
```

### Import Flow (CAT-01..07, CAT-21)

1. `Catalog::Archive.read(path)` opens the ZIP with `rubyzip`. It reads **only** the four required entries, by exact name, into memory, so nothing is extracted to disk and there is no zip-slip. It checks the bytes actually read against a cap of 10 MB per entry and 25 MB in total, and does not trust the declared size. Extra entries produce a warning. A missing entry, or a file that is not a ZIP, is an error.
2. `Catalog::CsvTable.parse(entry_name, bytes, required_headers:)` validates UTF-8 (`valid_encoding?`), strips a BOM if one is present, and parses with `CSV.parse(headers: true)`. It turns `CSV::MalformedCSVError` into an error that names the file and line. The header must contain every required column from the table above, exactly. Extra columns produce a warning (the format is versionable). A missing or duplicated column is an error (CAT-05).
3. `Catalog::DatasetBuilder` converts rows into normalized records and accumulates every error, not just the first. The errors are:
   - a non-integer or duplicated ID;
   - an empty name;
   - a non-integer crypt capacity;
   - an unknown discipline;
   - a `Set` token that does not parse;
   - a meta ID that is not in `vteslib` (CAT-06, which names the file, line and ID).
   
   Empty fields become `nil` and are never invented (CAT-20).
4. If there is any error, the importer returns a failed `ImportResult` **without opening a write transaction**, and the published catalog stays as it was (CAT-05).
5. Otherwise it opens **one** transaction:
   - Take `pg_try_advisory_xact_lock(<constant key>)`. If another import holds it, fail with an "import in progress" message and write nothing. That is the mutual exclusion.
   - Upsert lookup tables by natural key: sets by `abbrev`, disciplines by `abbrev`, and clans, types and artists by `name`.
   - Upsert `cards` by VEKN ID, and delete the cards missing from the source.
   - Replace each card's join rows: `card_clans`, `card_disciplines`, `card_discipline_requirements`, `card_card_types`, `card_attributes`, `card_artists`.
   - Upsert `printings` by `(card_id, card_set_id)` so their IDs stay stable for F2, delete stale printings, and replace `printing_segments`.
   - Run `UPDATE cards SET name_search = unaccent(name), text_search = unaccent(text)`.
6. Any exception rolls back. PostgreSQL MVCC keeps the previous catalog visible to readers until the commit (CAT-05). Reimporting the same file produces the same rows and IDs (CAT-04).

### Search Flow (CAT-08..15, CAT-22..26)

`GET /cards?kind=crypt|library&q=…&scope=all|name|text&regex=1&<filters>&page=N` → `CardsController#index` → `Catalog::CardSearch.new(params).results` → a `Catalog::ResultPage`.

- **Kind** (CAT-08): `kind` is whitelisted and defaults to `crypt`. Every query is restricted to one kind, and the tabs switch between them.
- **Term** (CAT-09, CAT-22): `unaccent(:term)` is compared with `ILIKE` against `name_search`, `text_search` or both, as `'%' || term || '%'` with `sanitize_sql_like`. The term is capped at 200 characters.
- **Regex** (CAT-23, CAT-24):
  - The pattern is compared with `name_search ~* unaccent(:pattern)` (and/or `text_search`).
  - It is validated **in PostgreSQL**, not with Ruby's `Regexp`, because the engines differ. `SELECT '' ~* $1` runs inside a savepoint, and `PG::InvalidRegularExpression` becomes an `invalid_regex` error.
  - When the pattern is invalid, no query applies the pattern, the term and the other filters stay in the form, and the page shows the error message in pt-BR without listing results.
  - The query runs under `SET LOCAL statement_timeout = '2s'`, inside a transaction that **loads** the records and `total_count` (no lazy relation leaves the transaction). `PG::QueryCanceled` becomes a `regex_timeout` error, which protects against ReDoS.
- **Filters**:
  - Each category is an `EXISTS (…)` subquery or a `WHERE col IN (…)`.
  - Categories combine with **AND** (CAT-11), and values within one category combine with **OR** (CAT-12).
  - Values are passed only as binds.
  - An unknown value matches nothing and does not raise an error.
  - A card without the attribute never matches that filter's category (CAT-20).
- **Order and pages** (CAT-13): order by `lower(name_search), id`, 50 cards per page, `page >= 1` (an invalid value becomes 1). The form and the pagination links rebuild the URL from the normalized parameters, so the term, kind and filters are preserved.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `allow_unauthenticated_access` | `app/controllers/concerns/authentication.rb:10` | `CardsController` is public (CAT-15). |
| `HomeController` public pattern | `app/controllers/home_controller.rb:1` | Same structure for `CardsController`. |
| pt-BR locale and `rails-i18n` | `config/locales/pt-BR.yml:1`, `config/application.rb:24` | New keys under `cards.*`, `catalog.*`. |
| Layout | `app/views/layouts/application.html.erb:1` | Navigation link to the catalog; flash stays as is. |
| Test helper | `test/test_helper.rb:1`, `test/test_helpers/session_test_helper.rb` | New `test/test_helpers/catalog_import_helper.rb` imports the fixture ZIP. |
| Local gate | `config/ci.rb:1` (`bin/ci`) | N3 at the end of each phase. |
| `rubyzip` (3.7.0) | `Gemfile.lock:324` (transitive, test only) | Declared explicitly in the default group. |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| PostgreSQL 14 | `unaccent` extension via `enable_extension` (available, not installed). `pg_trgm` is not needed: about 4,200 cards. |
| F2 `collection` | References `printings.id` (AD-005). The importer preserves printing IDs across reimports. |
| F3 `deck-builder` / F4 `twda-ingest` | Reference `cards.id` = VEKN ID. |
| Routes | `resources :cards, only: %i[index show]`. `Card#to_param` = `"#{id}-#{name.parameterize}"`. `show` uses `params[:id].to_i`. |

---

## Components

### Catalog::Archive

- **Purpose**: read the required entries of the official ZIP in memory, with a size cap.
- **Location**: `app/models/catalog/archive.rb`
- **Interfaces**:
  - `Catalog::Archive.read(path) → Catalog::Archive::Contents` (`entries: Hash{String => String}`, `errors`, `warnings`)
  - `REQUIRED_ENTRIES = %w[vtescrypt.csv vteslib.csv vteslibmeta.csv vtessets.csv]`
- **Dependencies**: `rubyzip` and `csv` gems declared in the `Gemfile`. Ruby 4.0 ships `csv` as a bundled gem, and it is not in `Gemfile.lock`.
- **Reuses**: none.

### Catalog::CsvTable

- **Purpose**: validate encoding, CSV syntax and header for each entry.
- **Location**: `app/models/catalog/csv_table.rb`
- **Interfaces**: `Catalog::CsvTable.parse(name, bytes, required_headers:) → CsvTable` (`rows` with line number, `errors`, `warnings`); `HEADERS = { "vtescrypt.csv" => [...], ... }` holds the real headers from the table above.
- **Dependencies**: `csv`.

### Catalog::SetField

- **Purpose**: parse the `Set` column into printings and segments.
- **Location**: `app/models/catalog/set_field.rb`
- **Interfaces**: `Catalog::SetField.parse(value) → [Token(abbrev:, segments: [Segment(code:, quantity:)])]` or raises `Catalog::SetField::Invalid`.
- **Grammar**: split on `,` and `strip`; `abbrev` = the text before the first `:`, or the whole token when there is no `:`; split the rest on `/`; each segment matches `\A([A-Za-z]*)(\d+|½)?\z`. Quantity stays a string (`"2"`, `"½"`, `nil`). An empty segment produces `code: ""`. Repeated tokens for the same set in one card add their segments to the same printing, so nothing is lost (CAT-21).
- **Precon**: `PrintingSegment.precon?` is true when `code` is non-empty and outside `RARITY_CODES = %w[C U R V]` (uncertain, R4).

### Catalog::Disciplines

- **Purpose**: the fixed code ↔ name map, plus parsers for the crypt and library formats.
- **Location**: `app/models/catalog/disciplines.rb`
- **Interfaces**:
  - `MAP = { "abo" => "Abombwe", "ani" => "Animalism", ... }`: covers the 36 crypt codes and the 39 library names (including `fli` Flight, `mal` Maleficia, `str` Striga).
  - `parse_crypt("ani AUS -none-") → [[abbrev, :inferior|:superior], …]`
  - `parse_library("Potence & Presence") → [[group, abbrev], …]`, where `/` opens a new group and `&` stays in the same group.
  - An unknown token raises `Catalog::Disciplines::Unknown`, which the builder records as an error.

### Catalog::AttributeClassifier

- **Purpose**: produce `card_attributes` rows (`sect`/`title`/`trait`) from structured data only.
- **Location**: `app/models/catalog/attribute_classifier.rb`
- **Interfaces**:
  - Matching against `SECTS`/`TITLES` ignores case and surrounding spaces (`Independent` appears with a capital I in `vteslibmeta`).
  - `crypt(text:, title:, advanced:, banned:) → [[category, value], …]`. The sect comes from the first word of the text header (after an optional `Advanced, `) checked against `SECTS = %w[camarilla sabbat independent anarch laibon]`; otherwise there is no sect. Title is the `Title` column. Traits are `advanced` and `banned`.
  - `library(requirement:, burn_option:, banned:) → [[category, value], …]`. Each `Requirement` item: in `SECTS` → `sect`; in `TITLES = ["primogen", "prince", "justicar", "inner circle", "baron", "bishop", "archbishop", "priscus", "cardinal", "regent", "magaji", "titled", "city title"]` → `title`; anything else → `trait` with the official value (e.g. `non-sterile`, `black hand`). `burn_option` and `banned` are also traits.
  - It never reads the text to create traits (CAT-26).

### Catalog::DatasetBuilder

- **Purpose**: turn the four tables into a `Catalog::Dataset` validated against every rule, or into a list of errors.
- **Location**: `app/models/catalog/dataset_builder.rb`
- **Interfaces**: `Catalog::DatasetBuilder.new(tables).build → Catalog::Dataset` (`sets`, `cards`, `clans`, `types`, `artists`, `disciplines`, the join rows, `printings`, `errors: [Catalog::ImportError(file:, line:, card_id:, key:, value:)]`, `warnings`).
- **Rules**:
  - Normalization: `strip`, empty → `nil`, `Y`/`Yes` → `true`, quotes removed from `Company`.
  - Artists are split on `;` only.
  - A crypt capacity that is not an integer is an error.
  - A meta ID that is not in the library is an error (CAT-06).
  - An abbreviation missing from `vtessets.csv` becomes a derived set (`derived: true`, no date or name) plus a warning (D1).

### Catalog::Importer and Catalog::ImportResult

- **Purpose**: orchestrate read → build → apply atomically, and report the operational result.
- **Location**: `app/models/catalog/importer.rb`, `app/models/catalog/import_result.rb`
- **Interfaces**:
  - `Catalog::Importer.new(path).call → ImportResult`
  - `ImportResult#success?`, `#counts` (crypt, library, sets, printings), `#errors`, `#warnings`, `#messages` (pt-BR through `I18n.t("catalog.import.*")`)
- **Dependencies**: Archive, CsvTable, DatasetBuilder, models.

### Rake task `catalog:import`

- **Location**: `lib/tasks/catalog.rake`
- **Interface**: `bin/rails catalog:import FILE=/path/vtescsv_utf8.zip`. Prints `ImportResult#messages` and exits with 1 on failure (CAT-06: names the file, line and ID).

### Catalog::CardSearch and filters

- **Purpose**: turn normalized parameters into a paginated relation, or into an error that blocks the query.
- **Location**:
  - `app/models/catalog/card_search.rb` (orchestration, kind, order, pagination)
  - `app/models/catalog/search/text_term.rb`
  - `app/models/catalog/search/regex_term.rb`
  - `app/models/catalog/search/crypt_filters.rb`
  - `app/models/catalog/search/library_filters.rb`
  - `app/models/catalog/search/printing_filters.rb`
- **Interfaces**:
  - `Catalog::CardSearch.new(params_hash)`: `#kind`, `#criteria` (normalized hash for the form and links), `#error` (`nil` or `:invalid_regex`/`:regex_timeout`), `#results(page:) → ResultPage(records, page, per_page, total_count, total_pages)`
  - Each filter: `apply(relation, criteria) → relation`
- **Parameters** (all optional; arrays are OR):

| Kind | Parameter | Semantics |
| ---- | --------- | --------- |
| both | `q`, `scope` (`all`/`name`/`text`), `regex` (`1`) | CAT-09, CAT-22, CAT-23 |
| crypt | `clans[]` | clan name |
| crypt | `disciplines[]` | lowercase code = any level; uppercase code = superior only |
| crypt | `capacities[]`, `groups[]` (`1`–`7`, `ANY`) | equality |
| crypt/library | `sects[]`, `titles[]`, `traits[]` | `card_attributes` by category |
| library | `types[]`, `clans[]`, `disciplines[]` | any group containing the discipline |
| library | `pool_costs[]`, `blood_costs[]`, `conviction_costs[]` | equality on the string (`X` included) |
| both | `sets[]` (`card_sets.id`) + `set_mode` | see the table below |
| both | `print_status` (`first`/`reprint`) | applies only when `sets[]` is non-empty |
| both | `precons[]` (`"<card_set_id>:<code>"`) | segment with that set and code |
| both | `artists[]` (`artists.id`) | card-level artist |

- **Set modes** (OR across the selected sets `s`, with dates compared only between dated sets):

| `set_mode` | The card qualifies when… |
| ---------- | ------------------------ |
| `any` (default) | it has a printing in `s` |
| `only` | it has a printing in some selected set and none outside the selection |
| `newer` | it has a printing in a set with `release_date >= s.release_date` |
| `older` | it has a printing in a set with `release_date <= s.release_date` |
| `not_newer` | it has a dated printing and none with `release_date > s.release_date` |
| `not_older` | it has a dated printing and none with `release_date < s.release_date` |
| `print_status=first` | it has a printing in `s` and none with `release_date < s.release_date` |
| `print_status=reprint` | it has a printing in `s` and one with `release_date < s.release_date` |

A set without a date (D1) does not take part in date comparisons, and the date modes return nothing for it.

### Catalog::FilterOptions

- **Purpose**: list the values each kind offers in the form, from the published catalog (distinct values that exist).
- **Location**: `app/models/catalog/filter_options.rb`
- **Interfaces**: `Catalog::FilterOptions.for(kind) → Struct(clans, disciplines, capacities, groups, sects, titles, traits, types, pool_costs, blood_costs, conviction_costs, sets (ordered by date, undated last), precons, artists)`.

### CardsController and views

- **Location**:
  - `app/controllers/cards_controller.rb`
  - `app/views/cards/index.html.erb`
  - `app/views/cards/_search_form.html.erb`
  - `app/views/cards/_results.html.erb`
  - `app/views/cards/show.html.erb`
  - `app/views/cards/_printings.html.erb`
  - `app/views/cards/not_found.html.erb`
- **Interfaces**:
  - `index`: tabs per kind, a GET form, the result list (name with a link, type, short attributes), pagination preserving the criteria, and an empty state with a "clear" link (CAT-14).
  - `show`: every attribute, with "Não informado" for absent values (CAT-20); the printing table (set, date, segments with quantity) and the card-level artists (CAT-17).
  - `rescue_from ActiveRecord::RecordNotFound` → `render :not_found, status: :not_found`, with text from the locale. `public/404.html` is static and in English (CAT-18).
- **Reuses**: `allow_unauthenticated_access`, the layout, plain ERB without a CSS framework (the existing pattern, so no UX exploration is needed).

---

## Data Models

Every table uses `timestamps`. FKs use `on_delete: :cascade` from `cards` to its join tables and printings.

```ruby
# card_sets
#   id bigserial PK | vekn_id integer NULL UNIQUE | abbrev string NOT NULL UNIQUE
#   full_name string NULL | release_date date NULL | company string NULL
#   derived boolean NOT NULL default false   # abbreviation from a Set token missing from vtessets.csv (D1)

# cards: PK = VEKN Id (bigint, no sequence)
#   id bigint PK | kind string NOT NULL CHECK (kind IN ('crypt','library'))
#   name string NOT NULL | aka string | card_type string NOT NULL (raw Type)
#   text text NOT NULL default '' | flavor_text text
#   name_search string NOT NULL default '' | text_search text NOT NULL default ''   # unaccent() filled by the importer in the same transaction
#   banned string (year) | path string (Path, crypt and library)
#   -- crypt
#   capacity integer | crypt_group string | advanced boolean NOT NULL default false
#   -- library
#   pool_cost string | blood_cost string | conviction_cost string
#   burn_option boolean NOT NULL default false | requirement string (raw meta) | library_capacity string (raw)
#   index: (kind, name_search)

# clans(name UNIQUE)            card_clans(card_id FK, clan_id FK)                UNIQUE(card_id, clan_id)
# card_types(name UNIQUE)       card_card_types(card_id FK, card_type_id FK)      UNIQUE(card_id, card_type_id)
# artists(name UNIQUE)          card_artists(card_id FK, artist_id FK, position)  UNIQUE(card_id, artist_id)
# disciplines(abbrev UNIQUE, name UNIQUE)
# card_disciplines(card_id FK, discipline_id FK, level string CHECK IN ('inferior','superior'))  UNIQUE(card_id, discipline_id)   # crypt
# card_discipline_requirements(card_id FK, discipline_id FK, "group" integer)  UNIQUE(card_id, discipline_id, "group")         # library, AD-003
# card_attributes(card_id FK, category string CHECK IN ('sect','title','trait'), value string)  UNIQUE(card_id, category, value)

# printings(card_id FK, card_set_id FK)                         UNIQUE(card_id, card_set_id)   # AD-005: card × set
# printing_segments(printing_id FK cascade, position integer, code string NOT NULL default '', quantity string)
#                                                               UNIQUE(printing_id, position)
```

**Relationships**:

- `Card` has_many `card_clans`/`clans`, `card_disciplines`/`disciplines`, `card_discipline_requirements`, `card_card_types`/`card_types`, `card_attributes`, `card_artists`/`artists` (ordered by `position`), and `printings` → `card_set`, `printing_segments` (ordered by `position`).
- Every join table has an index on `card_id` (from the unique index) and on the FK of the other side, so the `EXISTS` queries stay indexed.
- The `cards_kind_columns` check constraint guarantees that crypt cards have no library costs and that library cards have no `capacity`/`crypt_group`.
- CAT-07: no `json`/`jsonb` columns. A schema test asserts this.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Path missing or not a ZIP | `Archive` error; no transaction | Operator sees the error in pt-BR, exit 1 |
| Required entry missing | `Archive` error (names the entry) | Same; catalog unchanged (CAT-05) |
| Entry above the size cap (zip bomb) | Error as soon as the cap is exceeded | Same |
| Invalid UTF-8 / malformed CSV | `CsvTable` error (file + line) | Same |
| Header missing or duplicating a column | `CsvTable` error (file + column) | Same |
| Duplicated or non-integer ID; empty name; non-integer crypt capacity | `DatasetBuilder` error (file + line + ID) | Same |
| Meta ID missing from the library | Error (`vteslibmeta.csv`, line, ID) | Same (CAT-06) |
| Unknown discipline | Error (file, line, ID, value) | Same; the map needs updating |
| `Set` token that does not parse | Error (file, line, ID, token) | Same |
| Set abbreviation missing from `vtessets.csv` | Derived set plus warning | Import succeeds; the warning lists the abbreviations (D1) |
| Extra column or entry | Warning | Import succeeds |
| Concurrent import | `pg_try_advisory_xact_lock` fails → error | "Importação em andamento"; nothing changes |
| Exception while applying | Rollback | Previous catalog stays visible (CAT-05) |
| Invalid regex | `RegexTerm` validates in PG → `:invalid_regex` | pt-BR message, no results, criteria preserved (CAT-24) |
| Regex above 2 s | `PG::QueryCanceled` → `:regex_timeout` | pt-BR message, criteria preserved |
| Card ID does not exist / is not numeric | `RecordNotFound` → `not_found` 404 | pt-BR page (CAT-18) |
| No results | Empty state | pt-BR message plus a link to clear the criteria (CAT-14) |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| R1. Security: an untrusted ZIP (zip bomb, path traversal, extra entries) | `app/models/catalog/archive.rb` (new) | Memory or disk exhausted, files overwritten | Read in memory by exact name, cap on the bytes actually read, no extraction to disk; tests with an oversized entry and an extra entry (T7). |
| R2. Security/performance: public regex can cause ReDoS | `app/models/catalog/search/regex_term.rb` (new) | DB connection held, DoS | Pattern ≤ 200 chars, `SET LOCAL statement_timeout = '2s'`, validation in PG; `:regex_timeout` test (T16). |
| R3. The `unaccent` extension needs `CREATE` permission on the database | `db/schema.rb:15` (today only `plpgsql`) | The migration fails in production without the privilege | `unaccent` is a *trusted* extension in PG ≥ 13 (the DB owner can create it). Record it in the README and the deploy checklist (T29). |
| R4. Meaning of the `Set` segment codes not confirmed: the VEKN posts were not readable by automated fetch, and codes like `A`, `B`, `X`, `DTC`, `PoS`, `SoNY` are set-specific | `app/models/catalog/set_field.rb` (new) | The precon filter may list rarity codes or bundles as precons | Store raw code and quantity (nothing is lost); one `RARITY_CODES` constant covered by tests; the label shows `SET code`, never an invented name. Revisit with the official documentation before F2. |
| R5. Lookup data outside the source (discipline code↔name map) | `app/models/catalog/disciplines.rb` (new) | A new discipline in a future ZIP blocks the import | Fail-safe: the import fails and names the token, so the operator updates the map. A test ensures every code in the real ZIP (listed in this design) maps. |
| R6. Gems: `csv` is a bundled gem in Ruby 4.0 (not in `Gemfile.lock`); `rubyzip` is transitive in the test group only | `Gemfile:1`, `Gemfile.lock:324` | `LoadError` in production or development | Declare both in the default group in T7; `bin/bundler-audit` in the N3 gate. |
| R7. Pruning cards missing from the source will conflict with F2 FKs | importer (T13) | A reimport after F2 could fail or cascade-delete collection items | F1 prunes (there are no dependents yet). F2 must define the `printings` FK with `on_delete: :restrict`, so the import fails loudly instead of deleting a collection. Recorded for F2's design. |
| R8. Test gap: search tests depend on data | `test/test_helpers/` | Fragile fixtures hide filter errors | Small synthetic fixture ZIP (`test/fixtures/files/vekn/*.csv`) imported by `catalog_import_helper.rb`, with accented names, an `ANY` group, `X` costs, `/` and `&` disciplines, a multi-set printing, `½`, a derived set and a card without a sect. |
| R9. Transactional tests and a failed statement (invalid regex) abort the transaction | `test/test_helper.rb:9` | Spurious errors in later tests | Validation in a savepoint (`transaction(requires_new: true)`). |
| R10. Missing translations go unnoticed | `config/environments/test.rb:46` (commented out) | Text outside `pt-BR.yml` (CAT-19) | Enable `raise_on_missing_translations` in test (T28). |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Card primary key | `cards.id` = VEKN ID (no sequence) | Canonical ID (Q2). Routes, F3 and F4 use it directly, and no mapping table is needed. |
| Printing identity | `(card_id, card_set_id)` plus `printing_segments` children | AD-005 (card × set). The source has one token per set, and segments preserve every distribution (CAT-21). |
| Crypt sect | First word of the `Card Text` header checked against a whitelist (D2) | The source has no column for it. It comes from the structured header, not from inference about effects. |
| Crypt traits | `advanced`, `banned` | Only these structured columns exist. Black Hand, Red List, Infernal and similar are text, so they are not filters (CAT-26). |
| Library sect, title and traits | `vteslibmeta` `Requirement` classified by closed lists | Structured data from the official source. |
| Artist | Card-level (`card_artists`) | The current ZIP does not relate artist to printing. CAT-03/CAT-25 say "when provided". |
| Accent normalization | PG `unaccent` on the stored columns and on the term | The same function on both sides, so the rule is identical (CAT-09). |
| Regex validation | In PostgreSQL (ARE), not Ruby (Onigmo) | Avoids patterns accepted by one engine and rejected by the other. |
| Pagination | Manual `limit`/`offset`, 50 per page | No pagination gem in the project; one page is a simple query. |
| Import concurrency | `pg_try_advisory_xact_lock` (fails fast) | A clear message for the operator; avoids queued imports. |
| Import interface | `rake catalog:import FILE=` | The spec excludes download and a management UI; the operator provides the file. |

No new AD is proposed. R7 must be considered in F2's design.

---

## Pending Decisions

### D1: Set abbreviations missing from `vtessets.csv`

The official ZIP references `POD`, `Promo`, `PROMO`, 9 `Promo-YYYYMMDD` values and `Promo:202404235`, none of which are in `vtessets.csv`. CAT-06 talks about *card* references, but rejecting these would make the official file impossible to import.

- **A (Recommended):** create a derived set (`derived: true`, no date or full name) and record a warning. Undated sets do not take part in the newer/older and first-printing/reprint comparisons. *Consequence:* the import succeeds and nothing is invented, but promos without metadata are not filterable by date.
- **B:** reject the import. *Consequence:* the current official ZIP fails, and the F1 catalog does not load.
- **C:** a fixed alias map (e.g. `POD` → its own set; the date taken from the `Promo-YYYYMMDD` name). *Consequence:* more dates are filterable, but the map must be maintained by hand and the date is derived from the name.

### D2: Sect on crypt cards

CAT-10 requires a sect filter for the crypt, but there is no column for it. The sect appears only in the header of `Card Text`.

- **A (Recommended):** read the first word of the header (after an optional `Advanced, `) against a closed list (`Camarilla`, `Sabbat`, `Independent`, `Anarch`, `Laibon`); any other start means no sect (12 cards today). Crypt traits remain `advanced`/`banned`. *Consequence:* meets CAT-10 without inferring effects. Black Hand, Red List and similar stay out of the filters (CAT-26).
- **B:** no sect filter for the crypt. *Consequence:* requires changing CAT-10 in the spec.

---

### D3: Spec text diverges from the verified ZIP (question for the spec owner; the spec was not changed)

The spec's Q1 assumption and its "Source Format Evidence" section name `vtesartist.csv`, which is not in the current ZIP, and do not mention `vtessets.csv`, which is required. CAT-03 and CAT-25 treat the artist as printing data, but the source provides it per card.

- **A (Recommended):** the spec owner updates Q1 and the evidence section to the four verified files, and records artist as card-level under the "when provided" clause of CAT-03/CAT-25. *Consequence:* spec, design and Verifier share one reference, and the artist filter is satisfied by the card-level artist.
- **B:** keep the spec as is; the design note is the only record. *Consequence:* the Verifier evaluates CAT-03/CAT-25 against a file that does not exist and may flag a false FAIL.

---

## Requirement Traceability

| Requirement | Components | Tasks |
| ----------- | ---------- | ----- |
| CAT-01 | Archive, CsvTable, DatasetBuilder, Importer, `cards` | T2, T7, T8, T12, T13 |
| CAT-02 | AttributeClassifier, DatasetBuilder (meta) | T5, T11, T12, T13 |
| CAT-03 | SetField, `printings`, `printing_segments`, `card_artists` | T3, T6, T9, T12, T13 |
| CAT-04 | Importer (upsert/prune) | T13 |
| CAT-05 | Archive, CsvTable, DatasetBuilder, Importer (transaction, lock) | T7, T8, T12, T13, T14 |
| CAT-06 | DatasetBuilder, ImportResult, rake | T12, T14 |
| CAT-07 | Migrations (relational schema) | T1–T6 |
| CAT-08 | CardSearch (kind), CardsController#index | T15, T22 |
| CAT-09 | TextTerm, `unaccent` | T1, T15 |
| CAT-10 | CryptFilters, LibraryFilters, FilterOptions, form | T17, T18, T21, T23 |
| CAT-11 | CardSearch (AND composition) | T17, T18, T19 |
| CAT-12 | Filters (OR within a category) | T17, T18, T19, T20 |
| CAT-13 | ResultPage, pagination | T15, T24 |
| CAT-14 | Empty state | T24 |
| CAT-15 | `allow_unauthenticated_access` | T22, T25 |
| CAT-16 | `show` | T25 |
| CAT-17 | `_printings` | T26 |
| CAT-18 | `not_found` | T27 |
| CAT-19 | Locale, `raise_on_missing_translations` | T14, T22–T28 |
| CAT-20 | Normalization (`nil`), filters, "Não informado" display | T12, T17, T18, T25 |
| CAT-21 | SetField, `printing_segments` | T6, T9, T26 |
| CAT-22 | TextTerm (scope) | T15 |
| CAT-23 | RegexTerm | T16 |
| CAT-24 | RegexTerm, form | T16, T23 |
| CAT-25 | PrintingFilters | T19, T20 |
| CAT-26 | AttributeClassifier | T11, T17, T18 |
