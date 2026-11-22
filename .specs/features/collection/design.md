# Collection Design

**Spec**: `.specs/features/collection/spec.md`
**Context**: `.specs/features/collection/context.md` (Q1–Q9 approved)
**Status**: Draft, with no pending decisions. D1 resolved as B (optional 6th column `card_id`, always filled on export) and D2 as A (a key whose rows sum past 9,999 is rejected; same rule on manual add); the spec (COL-07, COL-09, COL-10) and context (Q4) were amended accordingly on 2026-11-22.

---

## Architecture Overview

The collection is three relational tables owned by the user (AD-002, AD-003): `collection_items` holds the inventory, and `collection_imports` plus `collection_import_rows` hold the one import a user may have in flight (a pending preview or the report of the last applied import). Every controller reaches data only through `Current.user`, so there are no ids that could expose another user's rows. Singular routes for the import make that structural.

```mermaid
graph TD
    U[Authenticated user] --> CC[CollectionsController#show]
    U --> CP[cards/_printings: add form per printing]
    CP --> CIC[CollectionItemsController create/edit/update/destroy]
    CIC --> CI[(collection_items)]
    CC --> CI
    U --> EX[CollectionExportsController#show .csv]
    EX --> CE[Collection::CsvExport] --> CI
    U --> IM[CollectionImportsController new/create/show/confirm/destroy]
    IM --> CSV[Collection::CsvImport]
    CSV --> CT[Catalog::CsvTable reuse]
    CSV --> PR[Collection::PrintingReference]
    IM --> CIM[(collection_imports + collection_import_rows)]
    CIM -- confirm: replace in one transaction --> CI
    CI -- printing_id FK RESTRICT --> P[(printings, F1)]
    CIM -- printing_id FK NULLIFY --> P
    KI[Catalog::Importer, F1] -- prune blocked --> P
```

### Manual maintenance flow (COL-01..06)

1. The card page lists printings (F1, `cards/_printings`). For an authenticated user each row gets a small form: quantity (default 1), condition, language, "Adicionar". Without a session the row shows a link to sign in.
2. `POST /collection/items` with `printing_id`: if the user already has the key (printing, condition, language), the quantity is added to it; otherwise a new item is created. A result outside 1..9,999, including a sum past 9,999, is rejected and nothing changes (COL-01, COL-02, D2:A).
3. `/collection` lists the user's items, 50 per page, ordered by card name, set release date, condition, language. Each row: card (link to the card page; crypt cards also show group and the advanced marker, so homonyms are told apart), set, quantity, condition, language, edit, remove. Empty state in pt-BR with links to the catalog (add) and to the import.
4. Edit changes quantity, condition and language. A change that collides with another item of the same key is rejected with a validation message, not merged.

### Export flow (COL-09, COL-11)

`GET /collection/export.csv` sends the user's items as UTF-8 CSV with the header `set_abbrev,card_name,quantity,condition,language,card_id`, ordered like the listing. `card_name` is the card's name as in the catalog; `card_id` (VEKN id) is always filled, so homonyms in one set round-trip (D1:B). Empty condition and language export as empty fields.

### Import flow (COL-07, COL-08, COL-10, COL-12, COL-13)

```mermaid
sequenceDiagram
    participant U as User
    participant C as CollectionImportsController
    participant P as Collection::CsvImport
    participant S as CollectionImport (staging)
    participant I as collection_items
    U->>C: POST /collection/import (file)
    C->>P: call(bytes)
    alt structural error or limit exceeded (COL-08)
        P-->>C: failure(errors)
        C-->>U: 422, form with errors; nothing stored
    else structurally valid
        P-->>C: rows classified (valid / rejected + error keys)
        C->>S: replace the user's previous import, store rows, status pending
        C-->>U: redirect to preview (COL-12)
        U->>C: POST /collection/import/confirm
        C->>S: apply!
        S->>I: lock user, delete items, insert summed valid rows (COL-13, COL-10)
        S-->>C: status applied
        C-->>U: report of rejected rows (+ CSV download)
    end
    U->>C: DELETE /collection/import (cancel)
    C->>S: destroy pending import; items untouched
```

- **Structural checks (whole file, COL-08):** missing file; size > 5 MiB (checked on the upload size before reading); invalid UTF-8, malformed CSV, a row with a different column count, a missing or duplicated required column (all from `Catalog::CsvTable`); more than 10,000 data rows. Any of these rejects the file, stores nothing and leaves the collection untouched. `card_id` is an optional sixth column: its absence is not an error and it never produces the `extra_column` warning. Other extra columns are ignored and shown as warnings (CsvTable behavior). A UTF-8 BOM is accepted.
- **Row classification (COL-07, COL-12):** each data row keeps its physical line number. Values are stripped. Printing reference: with `card_id` filled, the printing is `(card_id, set_abbrev)` and `card_name` is informative only (not compared, may be blank); with `card_id` blank or absent, the printing is `(set_abbrev, card_name)` by exact name. Errors per row (a row may have several): `quantity_invalid` (not `/\A\d+\z/` or outside 1..9,999), `condition_invalid`, `language_invalid`, `set_abbrev_blank`, `card_id_invalid` (filled but not `/\A\d+\z/`), `card_name_blank` (only when `card_id` is blank), `printing_not_found`, `printing_ambiguous` (name path only), and `quantity_total_exceeded`: when the valid rows of one key (printing, condition, language) sum past 9,999, every row of that key gets this error (D2:A). A rejected row is never associated with another printing.
- **Preview (COL-12):** counts of importable and rejected rows, the number of items the collection has now, and an explicit warning that confirming replaces the whole collection (items absent from the importable rows are removed). Rows are listed by line number, 100 per page, with a filter `all | valid | rejected`; rejected rows show their errors. An empty file (header only) produces an empty preview; confirming it empties the collection, which the warning states.
- **Confirm (COL-13, COL-10):** one transaction: `SELECT ... FOR UPDATE` on the user's row (serializes concurrent confirms and imports of the same user), re-check `pending`, check that no valid row lost its printing (stale preview, see Error Handling), delete the user's items, insert the valid rows grouped by (printing, condition, language) with summed quantities, set `applied`. A second confirm of an applied import is a no-op that redirects to the report.
- **Report (COL-13):** after confirm, `/collection/import` shows the applied import: counts and the rejected rows with errors, plus `/collection/import.csv` with the rejected rows (`line,set_abbrev,card_name,quantity,condition,language,card_id,errors`). It stays available until the user uploads a new file.
- **Cancel (COL-12):** `DELETE /collection/import` removes a pending import; the collection is untouched.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Authentication` concern | `app/controllers/concerns/authentication.rb` | Every collection controller requires a session by default (COL-05, COL-11); `Current.user` scopes every query. |
| `Catalog::CsvTable` | `app/models/catalog/csv_table.rb` | `CsvTable.parse("collection.csv", bytes, required_headers: Collection::CsvImport::HEADERS)` gives encoding, BOM, malformed-row and header checks with line numbers. Its `Catalog::ImportError` keys map to `collection_imports.errors.*`. |
| `Catalog::ResultPage` | `app/models/catalog/result_page.rb` | Page object for the collection listing and the preview rows. |
| Pagination markup of `cards/_results` | `app/views/cards/_results.html.erb` | Same prev/next pattern for the collection list and the preview. |
| `cards/_printings` partial | `app/views/cards/_printings.html.erb` | Gains the "add to collection" form per printing. |
| `SessionTestHelper#sign_in_as` | `test/test_helpers/session_test_helper.rb` | Controller tests for owner, other user and no session. |
| Users fixtures `one`, `two` | `test/fixtures/users.yml` | Isolation tests between two users. |
| `Printing` / `Card` / `CardSet` creation in tests | `test/models/printing_test.rb` | Same direct `create!` setup for collection tests. |
| `CatalogImportHelper#import_catalog_fixture` | `test/test_helpers/catalog_import_helper.rb` | T2: reimport that prunes a collected printing. |
| Advisory/row locking and all-or-nothing transaction | `app/models/catalog/importer.rb` | Same transactional style for `CollectionImport#apply!`. |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| F1 printings | `collection_items.printing_id` FK `on_delete: :restrict` (R7 of F1 design, AD-005); `collection_import_rows.printing_id` FK `on_delete: :nullify`. |
| F1 importer | Catches the FK violation raised when a prune hits a collected printing and returns `ImportResult.failure(:printing_in_collection)` (AD-009). |
| Users (F0) | `users` FK `on_delete: :cascade` from `collection_items` and `collection_imports`; `User has_many :collection_items`, `has_one :collection_import`. |
| Layout | Navigation link "Minha coleção" when authenticated. |

---

## Components

### CollectionItem (model)

- **Purpose**: One inventory line: user × printing × condition × language with a quantity (COL-01, COL-06).
- **Location**: `app/models/collection_item.rb`
- **Interfaces**:
  - `CONDITIONS = %w[near_mint lightly_played moderately_played heavily_played damaged]`
  - `LANGUAGES = %w[en pt es fr de it]`
  - `QUANTITY_RANGE = 1..9_999`
  - `belongs_to :user`, `belongs_to :printing`
  - validations: quantity `numericality: { only_integer: true, in: QUANTITY_RANGE }` (validates the raw value, so `"1.5"` is rejected), condition and language `inclusion: { in: [ "" ] + LIST }`, uniqueness of the key scoped to user
  - `self.add(user:, printing:, quantity:, condition:, language:) -> CollectionItem` - increments an existing key or builds a new item; returns the record (persisted or with errors)
- **Dependencies**: `users`, `printings`
- **Reuses**: `ApplicationRecord`, check-constraint style of `card_attributes_category`

### Collection::PrintingReference (PORO)

- **Purpose**: Resolves CSV references to printings in bulk (COL-07, COL-12 edge case).
- **Location**: `app/models/collection/printing_reference.rb`
- **Interfaces**:
  - `Reference = Data.define(:set_abbrev, :card_id, :card_name)` (`card_id` is an Integer or nil)
  - `.resolve(references) -> Hash{Reference => Printing | :not_found | :ambiguous}` - a bounded number of queries for any number of references
- **Rules**: with `card_id`, match `printings.card_id = card_id` and `card_sets.abbrev = set_abbrev` (unique by F1's `(card_id, card_set_id)` index, so never ambiguous); without it, exact match on `card_sets.abbrev` and `cards.name`, zero → `:not_found`, more than one → `:ambiguous`. Never picks one of several. Real-catalog evidence for D1:B: 26 (name, set) pairs cover 52 printings that share a name inside one set.
- **Dependencies**: `Card`, `CardSet`, `Printing`

### Collection::CsvExport (PORO)

- **Purpose**: Builds the export CSV of one user (COL-09).
- **Location**: `app/models/collection/csv_export.rb`
- **Interfaces**: `Collection::CsvExport.new(user).to_csv -> String` (UTF-8, header `set_abbrev,card_name,quantity,condition,language,card_id`, one row per item, ordered like the listing, `card_id` always filled)
- **Reuses**: `csv` gem (already in `Gemfile`)

### Collection::CsvImport (PORO)

- **Purpose**: Validates an uploaded file and classifies its rows without writing anything (COL-07, COL-08, COL-10, COL-12).
- **Location**: `app/models/collection/csv_import.rb`
- **Interfaces**:
  - `HEADERS = %w[set_abbrev card_name quantity condition language]` (required), `OPTIONAL_HEADERS = %w[card_id]`, `MAX_BYTES = 5.megabytes`, `MAX_ROWS = 10_000`
  - `Collection::CsvImport.call(upload) -> Result` where `upload` responds to `size` and `read` (an `ActionDispatch::Http::UploadedFile` or `nil`)
  - `Result = Data.define(:errors, :warnings, :rows)`; `success?` when `errors` is empty; each row is `Row = Data.define(:line, :set_abbrev, :card_name, :quantity, :condition, :language, :card_id, :printing_id, :errors)`
- **Rules**: tokens are the English codes of `CollectionItem::CONDITIONS` / `LANGUAGES`, compared after `strip.downcase`; empty means "not informed". Duplicate keys are summed later at apply; their total is checked here and, past 9,999, every row of the key is rejected (D2:A).
- **Reuses**: `Catalog::CsvTable`, `Collection::PrintingReference.resolve`

### CollectionImport and CollectionImportRow (models)

- **Purpose**: Hold the user's single in-flight import between upload and confirm, and the report after it (COL-12, COL-13).
- **Location**: `app/models/collection_import.rb` (rows in `app/models/collection_import_row.rb`)
- **Interfaces**:
  - `CollectionImport.stage!(user, result, filename:) -> CollectionImport` - deletes the user's previous import and stores the classified rows (`insert_all`), status `pending`
  - `#apply! -> :applied | :already_applied | :stale` - the confirm transaction described above
  - `#valid_rows`, `#rejected_rows`, `#rejected_csv -> String`
  - `enum :status, { pending: "pending", applied: "applied" }`
- **Dependencies**: `users`, `printings`, `collection_items`

### Controllers and views

| Controller | Routes | Requirements |
| ---------- | ------ | ------------ |
| `CollectionsController#show` | `GET /collection` | COL-03, COL-05, empty state |
| `CollectionItemsController` | `POST /collection/items`, `GET /collection/items/:id/edit`, `PATCH /collection/items/:id`, `DELETE /collection/items/:id` | COL-01, COL-02, COL-04, COL-05 |
| `CollectionExportsController#show` | `GET /collection/export.csv` | COL-09, COL-11 |
| `CollectionImportsController` | `GET /collection/import/new`, `POST /collection/import`, `GET /collection/import(.csv)`, `POST /collection/import/confirm`, `DELETE /collection/import` | COL-07, COL-08, COL-11, COL-12, COL-13 |

Routes:

```ruby
resource :collection, only: :show do
  resources :items, only: %i[create edit update destroy], controller: "collection_items"
  resource :export, only: :show, controller: "collection_exports"
  resource :import, only: %i[new create show destroy], controller: "collection_imports" do
    post :confirm
  end
end
```

Items are always looked up as `Current.user.collection_items.find(params[:id])`, so another user's id raises `RecordNotFound` → 404 without data (COL-05 edge case). The import is `Current.user.collection_import`, with no id in the URL. None of these controllers calls `allow_unauthenticated_access`.

---

## Data Models

```ruby
# collection_items
#   id bigserial PK
#   user_id bigint NOT NULL FK users ON DELETE CASCADE
#   printing_id bigint NOT NULL FK printings ON DELETE RESTRICT        # R7 / AD-009
#   quantity integer NOT NULL  CHECK (quantity BETWEEN 1 AND 9999)
#   condition string NOT NULL default ''  CHECK (condition IN ('', 'near_mint', 'lightly_played', 'moderately_played', 'heavily_played', 'damaged'))
#   language  string NOT NULL default ''  CHECK (language IN ('', 'en', 'pt', 'es', 'fr', 'de', 'it'))
#   timestamps
#   UNIQUE (user_id, printing_id, condition, language)
#   INDEX (printing_id)
#
# collection_imports
#   id bigserial PK
#   user_id bigint NOT NULL FK users ON DELETE CASCADE  UNIQUE        # one import per user
#   status string NOT NULL CHECK (status IN ('pending', 'applied'))
#   filename string
#   warnings_text text NOT NULL default ''                             # extra columns, one per line
#   timestamps
#
# collection_import_rows
#   id bigserial PK
#   collection_import_id bigint NOT NULL FK collection_imports ON DELETE CASCADE
#   line integer NOT NULL
#   set_abbrev, card_name, quantity, condition, language, card_id  string NOT NULL default ''   # raw, stripped
#   printing_id bigint NULL FK printings ON DELETE NULLIFY
#   error_keys string NOT NULL default ''                              # space-separated keys; '' = importable
#   UNIQUE (collection_import_id, line)
```

- Empty condition and language are `''`, not `NULL`: PostgreSQL 14.22 (AD-002 environment) has no `NULLS NOT DISTINCT`, so `NULL` would let the unique key accept duplicates. Same pattern as `printing_segments.code`.
- `error_keys` as a space-separated string keeps the staging table flat (AD-003 forbids `jsonb`; a separate errors table adds a join for a disposable report). The vocabulary is closed (the keys listed above), so it never needs escaping.
- **Relationships**: `User has_many :collection_items, dependent: :delete_all`; `User has_one :collection_import, dependent: :destroy`; `Printing has_many :collection_items`; `CollectionImport has_many :rows, class_name: "CollectionImportRow", dependent: :delete_all`.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| No session on any collection route | `require_authentication` redirects to sign-in before any query | Sign-in page; no collection data (COL-05, COL-11) |
| Item id of another user | `Current.user.collection_items.find` → 404 | Not-found response, nothing revealed |
| Quantity non-integer, < 1, > 9,999, sum > 9,999 on add (D2:A) | Model validation; DB check as backstop | 422 with pt-BR message; nothing changes (COL-02) |
| Edit collides with an existing key | Uniqueness validation; DB unique index as backstop | 422 with pt-BR message |
| File missing, > 5 MiB, > 10,000 rows, invalid UTF-8, malformed CSV, wrong header | `CsvImport` failure; nothing stored | 422 with the list of errors; collection unchanged (COL-08) |
| Row with invalid data or unresolved/ambiguous printing | Row stored with `error_keys` | Listed as rejected in the preview and the report (COL-12) |
| Confirm with no pending import | Redirect to the collection with a notice | No change |
| Double confirm (two tabs) | Row lock + status re-check → `:already_applied` | Redirect to the report; applied once |
| Catalog reimport removed a printing referenced by a valid staged row | FK nullifies it; `apply!` returns `:stale` and does nothing | Message asking to upload the file again; collection unchanged |
| Catalog reimport would delete a collected printing | FK RESTRICT aborts the transaction; importer returns `ImportResult.failure(:printing_in_collection)` | Rake task prints the pt-BR error; catalog and collections unchanged (AD-009) |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| Name alone does not identify 52 printings within their set | `printings` data; `app/models/catalog/importer.rb:94` (printings keyed by card × set) | Export → import round-trip (COL-09) would lose those printings | D1:B: export always writes `card_id`; import resolves `(card_id, set_abbrev)` first (T3, T7, T8, T12). Hand-written CSVs without `card_id` still get `printing_ambiguous` for those 52, as the spec requires. |
| F1 prune deletes cards/printings and cascades (`cards` → `printings` is `ON DELETE CASCADE`) | `app/models/catalog/importer.rb:61`, `:99` | A reimport would delete collection items or crash with an unhandled `ActiveRecord::InvalidForeignKey` | `ON DELETE RESTRICT` on `collection_items.printing_id` + rescue in the importer returning a failure result (T2, AD-009). |
| Nullable columns in a unique key on PG 14 | `db/schema.rb` (PostgreSQL 14.22) | Duplicate items with empty condition/language | `NOT NULL default ''` + check constraints. |
| Integer cast hides fractions (`"1.5"` → 1) | `CollectionItem` | COL-02 violation | `numericality: { only_integer: true }` validates the raw value; tested with `"1.5"`. |
| Large upload processed in the request | `CollectionImportsController#create` | Slow request (up to 5 MiB / 10,000 rows) | Size checked before reading; one bulk resolve query; `insert_all` for rows; limits are those approved in Q7. |
| CSV report echoes user-supplied raw values | `CollectionImport#rejected_csv` | Formula injection when the user opens their own report in a spreadsheet | Only the owner downloads it; values are what they uploaded. Accepted, no escaping (would break round-trip of their own data). |
| Concurrent confirm / manual edit during confirm | `CollectionImport#apply!` | Lost update between the delete and the insert | `user.lock!` in the transaction serializes confirms; manual edits racing a confirm are overwritten by the replace, which is the approved Q5 semantics. |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Where the preview lives | Relational staging tables, one import per user | AD-003 forbids `jsonb`; cookie session too small; `Rails.cache` is `memory_store` in test and not durable. A table makes the report (COL-13) survive the confirm. |
| Apply staged `printing_id` or re-resolve at confirm | Apply staged ids; abort as `:stale` if one was nullified | The applied rows are exactly what the user saw in the preview. |
| Staging FK behavior | `ON DELETE NULLIFY` | An abandoned preview must not block a catalog import. |
| Serialization of confirm | `SELECT ... FOR UPDATE` on the user row | Per-user lock, no global advisory key needed. |
| CSV tokens | English codes (`near_mint`, `en`, ...), case-insensitive on import; pt-BR labels only in the UI | AD-007; stable machine format. |
| Extra CSV columns | Ignored, shown as warnings | Same as `Catalog::CsvTable`; a header is invalid only when required columns are missing or duplicated. |
| CSV reference of a printing | `card_id` + `set_abbrev` when `card_id` is filled, else `set_abbrev` + exact `card_name`; `card_name` not cross-checked when `card_id` is present | D1:B; VEKN ids are stable (AD-004) and F1 keeps them as `cards.id`. |
| Manual add of an existing key | Increment quantity | COL-01 "criar ou atualizar"; same consolidation rule as the import (Q3). |
| Edit colliding with another key | Reject, no merge | Merge on edit is a silent second operation. |
| Collected printing pruned by the catalog | Import fails (`printing_in_collection`) | R7 of F1; recorded as AD-009. |

---

## Resolved Decisions

- **D1 = B** (user, 2026-11-22): optional 6th CSV column `card_id`, always filled on export; amends Q4 and COL-07/COL-09. Discarded: A (suffix `(G<n> ADV)` in `card_name`), C (accept the loss).
- **D2 = A** (user, 2026-11-22): rows of one key summing past 9,999 are all rejected with `quantity_total_exceeded`; a manual add past 9,999 is rejected too; amends COL-10. Discarded: B (cap with warning), C (reject only the rows past the running total).

---

## Requirement Traceability

| Requirement | Components | Tasks |
| ----------- | ---------- | ----- |
| COL-01 | `CollectionItem`, `CollectionItem.add`, `cards/_printings` form | T1, T5 |
| COL-02 | `CollectionItem` validations + DB check | T1, T5, T6 |
| COL-03 | `CollectionsController#show` | T4 |
| COL-04 | `CollectionItemsController` update/destroy | T6 |
| COL-05 | `Authentication`, `Current.user` scoping | T4, T5, T6 |
| COL-06 | `collection_items.printing_id` FK RESTRICT, importer failure | T1, T2 |
| COL-07 | `Collection::CsvImport`, `Collection::PrintingReference.resolve`, upload form | T3, T8, T10 |
| COL-08 | `Collection::CsvImport` structural checks | T8, T10 |
| COL-09 | `Collection::CsvExport` (`card_id` always filled), `PrintingReference.resolve` by `card_id`, export route | T3, T7, T12 |
| COL-10 | `CsvImport` key totals (D2:A), `CollectionImport#apply!` grouping | T8, T9 |
| COL-11 | `Authentication` on export and import | T10, T12 |
| COL-12 | `CollectionImport` staging, preview, cancel | T8, T9, T10, T11 |
| COL-13 | `CollectionImport#apply!`, report page and CSV | T9, T11 |
