# Deck Builder Design

**Spec**: `.specs/features/deck-builder/spec.md`
**Context**: `.specs/features/deck-builder/context.md` (DKB-01..06 = A, adopted in autonomous mode on 2026-11-24)
**Status**: Draft, no pending decisions. Feature-local choices left to the Design by the context ("Agent's Discretion") are fixed in "Tech Decisions"; project-level ones are AD-010 and AD-011 in `.specs/STATE.md`.

---

## Architecture Overview

Two relational tables owned by the user (AD-002, AD-003): `decks` (name, visibility) and `deck_cards` (logical card × quantity, DKB-01). The section of a line is `cards.kind` (`crypt` / `library`); there is no section column, so a line can never sit in the wrong section (0 names exist in both kinds in the catalog). Legality, statistics, the text format and the collection comparison are read-only POROs computed from the lines on every request: nothing derived is stored, so every change is re-evaluated (DKB-02).

```mermaid
graph TD
    U[Owner, authenticated] --> DC[DecksController index/new/create/edit/update/destroy]
    V[Visitor or other user] --> DS[DecksController#show]
    U --> DS
    DS --> VIS[Deck.visible_to user]
    DC --> OWN[Current.user.decks]
    U --> CP[cards/show: add-to-deck form]
    CP --> DCC[DeckCardsController create/update/destroy]
    DCC --> DCD[(deck_cards)]
    OWN --> D[(decks)]
    DS --> LG[Deck::Legality]
    DS --> ST[Deck::Statistics]
    U --> EX[DeckExportsController#show .txt] --> TE[Deck::TextExport] --> CR[Catalog::CardReference]
    U --> IM[DeckImportsController new/create/confirm] --> TI[Deck::TextImport] --> CR
    TI -- confirm: replace lines under deck lock --> DCD
    U --> CMP[DeckComparisonsController#show] --> CC[Deck::CollectionComparison]
    CC --> CI[(collection_items, F2)]
    DCD -- card_id FK RESTRICT --> C[(cards, F1)]
    KI[Catalog::Importer, F1] -- prune blocked: card_in_deck --> C
```

### Maintenance flow (DECK-01..06, DECK-10)

1. `/decks` lists the owner's decks (name, visibility, crypt total, library total, legal/illegal badge), ordered by `updated_at DESC`. Empty state in pt-BR with a link to create a deck. Layout gets "Meus decks" when authenticated.
2. `POST /decks` creates a private deck (DECK-01) with a name (1..100 chars, no line break). Redirect to the deck page.
3. Cards are added from the card page (F1 `cards/show`): for an authenticated user with at least one deck, a form with a deck select (own decks only) and a quantity (default 1) posts to `POST /deck_cards`. An existing line of that card is incremented; otherwise a line is created (DECK-02). Success redirects to the deck page, so the changed deck's legality is shown (DECK-10). Without decks, a link to create one; without a session, a link to sign in.
4. The deck page lists Crypt then Library lines (canonical label, quantity, link to the card page; crypt lines also show capacity, clan and group), the legality panel (each violated rule in pt-BR, or "Deck legal"), and the statistics. For the owner each line has a quantity field and a remove button (`PATCH/DELETE /decks/:deck_id/cards/:id`), plus links to edit, delete, export, import and compare.
5. `edit/update` changes the name and the `public` flag (DECK-18, DECK-19). `destroy` deletes the deck and its lines (`ON DELETE CASCADE`), nothing else (DECK-04).

### Public read (DECK-18..20)

`DecksController#show` and `DeckExportsController#show` use `allow_unauthenticated_access only: :show`. That skip also skips `resume_session`, so the action calls `authenticated?` first, then looks up `Deck.visible_to(Current.user).find(params[:id])`:

```ruby
scope :visible_to, ->(user) { user ? where(public: true).or(where(user_id: user.id)) : where(public: true) }
```

A visitor or another user asking for a private or missing deck gets `RecordNotFound` → 404 with the same body (DECK-06, DECK-20). Every write action and `index` use `Current.user.decks.find`, never the visible scope. The public page never renders collection data (DECK-23); an authenticated non-owner sees a "Comparar com minha coleção" link.

### Text export (DECK-16)

`GET /decks/:deck_id/export.txt` (deck from `visible_to`) sends UTF-8 `text/plain` as an attachment named `<deck-name-parameterized>.txt`. Canonical format (AD-011):

```
Deck Name: <name>

Crypt (12 cards)
2x Alan Sovereign (G3 ADV)
3x Lodin (Olaf Holte) (G4)
...

Library (90 cards)
4x Blood Doll
...
```

- One line per card, `<quantity>x <label>`, ordered by label (case-insensitive) inside each section; an empty section still prints its header with `(0 cards)`.
- Label: library → `cards.name`. Crypt → `name (G<n>)`, or `name (G<n> ADV)` for an advanced vampire; group `ANY` → `name` or `name (ADV)`. This matches KRCG's `full_name` (README "Completion and search": `Enzo Giovanni, Pentex Board of Directors (G2)` / `(G2 ADV)`, `Tegyrius, Vizier (G2 ADV)`), so every crypt line is unambiguous: `(kind, lower(name_search), crypt_group, advanced)` has 0 duplicates in the development catalog (4212 cards).

### Text import (DECK-13..15, DECK-17)

```mermaid
sequenceDiagram
    participant U as Owner
    participant C as DeckImportsController
    participant P as Deck::TextImport
    participant D as deck_cards
    U->>C: POST /decks/:id/import (text)
    C->>P: parse(text)
    alt structural error (DECK-15)
        P-->>C: errors
        C-->>U: 422, form with pt-BR errors; deck untouched
    else parsed
        P-->>C: lines classified (resolved / ambiguous+candidates / errors) + warnings
        C-->>U: 200 preview: lines, totals, legality of the result, "replaces the deck" warning
        U->>C: POST /decks/:id/import/confirm (text + resolutions[line]=card_id)
        C->>P: parse(text, resolutions)
        alt any error or unresolved ambiguity (DECK-14)
            C-->>U: 422, preview again; deck untouched
        else all lines resolved
            C->>D: deck.with_lock: delete lines, insert consolidated lines
            C-->>U: redirect to deck page with notice
        end
    end
```

- **Target**: always an existing deck of the owner; confirm **replaces** its lines (the preview states it). A new deck from text is "create deck, then import". The optional `Deck Name:` header is accepted and ignored (the deck keeps its name).
- **Stateless preview**: no staging tables. The preview form carries the original text in a hidden field plus one select per ambiguous line (`resolutions[<line>]`, options = candidates). Confirm re-parses the text with the resolutions; a resolution that is not one of the line's candidates is ignored, so the line stays ambiguous (tamper-safe). A catalog change between preview and confirm simply shows up as an error on confirm.
- **Limits**: text present; `bytesize <= 64 KiB`; `<= 2,000` lines; per-line quantity 1..999; per-card total (after consolidation) <= 999.
- **Grammar** (line by line, `\r\n`/`\n`, values stripped):
  - blank lines are ignored;
  - section header: `/\A(crypt|library)\b[^\n]*\z/i` (covers `Crypt`, `Crypt:`, `Crypt (12 cards, min=4, max=38, avg=5.75)`, `Library (90 cards)`). A number in parentheses directly after the header word is the declared total; a mismatch with the parsed total is a **warning** (`declared_total_mismatch`), not an error;
  - lines before the first section header are metadata (TWDA event header, `Deck Name:`, `Author:`, `-- comments`) and ignored, except that a card line (`/\A\d+\s*x\s/i`) there is a structural error `card_outside_section`;
  - card line inside a section: `/\A(\d+)\s*x\s+(.+)\z/i`; the `x` is mandatory, so `419 Operation` alone is not a quantity line (`1x 419 Operation` is). In the Crypt section the name is cut at the first tab or run of 2+ spaces, which drops TWDA's extra crypt columns (`2x Gustaphe Brunnelle   5  OBF ani  Nosferatu:2`);
  - library sub-header inside a section: a line not starting with a digit that ends with a parenthesised group starting with a number (`Master (19; 2 trifle)`, `Action Modifier/Reaction (2)`) is ignored;
  - anything else inside a section is a line error `line_unparseable`.
- **Structural errors** (whole text rejected, DECK-15): `text_blank`, `text_too_large`, `too_many_lines`, `section_missing` (the `Crypt` or the `Library` header is absent; both are required, an empty section is a header with no lines), `card_outside_section`.
- **Line errors** (preview shows them; confirm blocked, DECK-14/15): `quantity_invalid` (0 or > 999), `line_unparseable`, `card_not_found`, `card_ambiguous` (with candidates as canonical labels), `quantity_total_exceeded` (a card's lines sum past 999; every line of that card).
- **Consolidation**: lines resolving to the same card add up into one deck line (DECK-17 edge case).

### Collection comparison (DECK-21..23)

`GET /decks/:deck_id/comparison` requires a session; the deck comes from `Deck.visible_to(Current.user)` (own or public), and the collection is always `Current.user`'s. Per deck line: required, owned (sum of `collection_items.quantity` over every printing, condition and language of that card), missing = `max(required - owned, 0)`, and the owned breakdown per printing (set name/abbrev, quantity). Cards owned zero show 0 and missing = required. Totals per section (required, owned capped at required, missing).

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Authentication` concern | `app/controllers/concerns/authentication.rb` | Session required by default (DECK-05, DECK-23); `allow_unauthenticated_access only: :show` on the public read; `authenticated?` before scoping. |
| Ownership by `Current.user` association | `app/controllers/collection_items_controller.rb` (`owned_item`) | `Current.user.decks.find` → 404 for another user's id (DECK-03, DECK-06). |
| Unique-index race rescue | `app/models/collection_item.rb` (`save` rescuing `RecordNotUnique`) | Same in `DeckCard#save`. |
| Add-or-increment | `CollectionItem.add` | Shape of `DeckCard.add(deck:, card:, quantity:)`. |
| Card page forms + 422 re-render | `app/views/cards/_printings.html.erb`, `CollectionItemsController#create` | Add-to-deck form on `cards/show`; error re-renders `cards/show` with 422. |
| Catalog FK failure | `app/models/catalog/importer.rb:47-52` | Extend the rescue with `card_in_deck` (AD-010). |
| `name_search` (unaccented name) | `app/models/catalog/importer.rb:117`, `cards.name_search` | Name match is `lower(name_search) = lower(unaccent(input))`, same normalization as the catalog. |
| Discipline/clan/type joins | `Card` associations, `CardsHelper#library_disciplines` | Statistics read `card_clans`, `card_card_types`, `card_discipline_requirements` (AD-003). |
| Pagination | `Catalog::ResultPage`, `cards/_results` | Not needed: a user's deck list and a deck's lines are small (no pagination in F3). |
| Test helpers | `SessionTestHelper#sign_in_as`, users fixtures `one`/`two`, `CatalogImportHelper#import_catalog_fixture`, direct `Card.create!` setup of `test/models/printing_test.rb` | Owner / other user / visitor tests; importer boundary test. |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| F1 cards | `deck_cards.card_id` FK `on_delete: :restrict`; `Catalog::Importer` returns `ImportResult.failure(:card_in_deck)` (AD-010). |
| F2 collection | Read-only query `collection_items ⋈ printings ⋈ card_sets` by `user_id` and `printings.card_id IN (deck cards)`; no write, no FK from decks to F2. |
| Users (F0) | `decks.user_id` FK `on_delete: :cascade`; `User has_many :decks, dependent: :destroy` (lines go by DB cascade). |
| Layout | "Meus decks" link when authenticated. |
| F4/F5 (future) | `Catalog::CardReference` is the shared card-name resolver for TWDA text; `deck_cards` by logical card is the shape suggestions read (AD-010, AD-011). |

---

## Components

### Deck (model)

- **Purpose**: A user's deck: name and visibility (DECK-01, DECK-18).
- **Location**: `app/models/deck.rb`
- **Interfaces**:
  - `NAME_LENGTH = 1..100`; `belongs_to :user`; `has_many :deck_cards, dependent: :delete_all`
  - validations: `name` presence, length, format `/\A[^\r\n]+\z/` (no line break: the name is written into the export header)
  - `scope :visible_to, ->(user)` (see "Public read")
  - `#lines -> ActiveRecord::Relation<DeckCard>` with `card: [:clans, :card_types, { card_discipline_requirements: :discipline }]` preloaded
  - `#replace_lines!(quantities_by_card_id) -> void` - in `with_lock`: `deck_cards.delete_all`, `insert_all`, `touch` (import confirm)
- **Reuses**: `ApplicationRecord`

### DeckCard (model)

- **Purpose**: One deck line: logical card × quantity (DKB-01, DECK-02).
- **Location**: `app/models/deck_card.rb`
- **Interfaces**:
  - `QUANTITY_RANGE = 1..999`; `belongs_to :deck, touch: true`; `belongs_to :card`
  - validations: `quantity numericality: { only_integer: true, in: QUANTITY_RANGE }`, `card_id uniqueness: { scope: :deck_id }`
  - `#save` rescues `RecordNotUnique` as `errors.add(:card_id, :taken)` (F2 pattern)
  - `self.add(deck:, card:, quantity:) -> DeckCard` - inside `deck.with_lock`: increments the existing line or builds one; a sum past 999 is rejected and the stored quantity is unchanged
  - `#section -> "crypt" | "library"` = `card.kind`
- **Reuses**: `CollectionItem.add` shape

### Deck::Legality (PORO)

- **Purpose**: Structural legality of a set of lines (DECK-07..10).
- **Location**: `app/models/deck/legality.rb`
- **Interfaces**:
  - `CRYPT_MIN = 12`, `LIBRARY_RANGE = 60..90`
  - `Deck::Legality.new(lines)` where `lines` is an enumerable of objects responding to `card` and `quantity` (deck lines or import preview lines)
  - `#violations -> Array<Symbol>` from `crypt_too_small`, `library_too_small`, `library_too_large`, `crypt_groups_invalid`; `#legal? -> Boolean`; `#crypt_groups -> Array<Integer>` (concrete groups, sorted)
- **Rules**: crypt total `>= 12`, no maximum; library total in `60..90`; concrete groups = distinct `crypt_group` values other than `ANY`, as integers; legal when there are 0 or 1 of them, or exactly 2 that differ by 1 (DKB-05: `ANY` neutral). Empty deck → `crypt_too_small` and `library_too_small`.
- **Messages**: `decks.legality.<key>` in pt-BR, with counts interpolated (`%{count}`, `%{groups}`).

### Deck::Statistics (PORO)

- **Purpose**: Crypt and library composition (DECK-11, DECK-12).
- **Location**: `app/models/deck/statistics.rb`
- **Interfaces**: `Deck::Statistics.new(lines)`; `#crypt -> Crypt` and `#library -> Library`:
  - `Crypt = Data.define(:total, :capacity_min, :capacity_max, :capacity_average, :clans, :groups)`; `clans` and `groups` are `Hash{String => Integer}` of copies, sorted by count desc then name
  - `Library = Data.define(:total, :types, :disciplines)`; `types` and `disciplines` are `Hash{String => Integer}` of copies; `disciplines` has the key `:none` for cards without requirement
- **Rules** (feature-local, see Tech Decisions): capacity min/max are the lowest/highest single-card capacity among crypt lines; average is weighted by copies, rounded to 2 decimals; `nil` values for an empty crypt. A card with several clans/types/required disciplines counts its copies in each, so per-bucket sums may exceed the section total (the view says so). Disciplines come from `card_discipline_requirements` (every discipline of any group).

### Deck::CollectionComparison (PORO)

- **Purpose**: "Tenho × falta" of a deck against one user's collection (DECK-21, DECK-22).
- **Location**: `app/models/deck/collection_comparison.rb`
- **Interfaces**:
  - `Deck::CollectionComparison.new(deck, user)`; `#rows -> Array<Row>`, `#totals -> Hash{section => Totals}`
  - `Row = Data.define(:card, :section, :required, :owned, :missing, :printings)`; `printings` is `Array<PrintingCount = Data.define(:printing, :quantity)>` ordered by set release date
- **Rules**: one aggregate query (`SUM(collection_items.quantity) GROUP BY printings.id`) restricted to `collection_items.user_id = user.id` and the deck's card ids; `missing = [required - owned, 0].max`.
- **Dependencies**: `CollectionItem`, `Printing`, `CardSet` (read-only)

### Catalog::CardReference (PORO)

- **Purpose**: Canonical text label of a card and bulk resolution of text references to cards (DECK-13, DECK-14, DECK-16, DECK-17; AD-011). Lives in `Catalog` because F4 reuses it for TWDA.
- **Location**: `app/models/catalog/card_reference.rb`
- **Interfaces**:
  - `Reference = Data.define(:kind, :name, :group, :advanced)` (`group` String or nil, `advanced` true/false/nil = not stated)
  - `.parse(kind, text) -> Reference` - strips a trailing qualifier `/\s*\((?:G(\d+|ANY))?\s*(ADV)?\)\z/i` only when it has a group or `ADV`; `(G2)` → group 2, advanced false; `(G2 ADV)` → group 2, advanced true; `(ADV)` → advanced true; no qualifier → both nil. Names with their own parentheses (`Lodin (Olaf Holte)`, `Khazar's Diary (Endless Night)`) are untouched
  - `.label(card) -> String` - canonical label (see "Text export")
  - `.resolve(references) -> Hash{Reference => Card | :not_found | Array<Card>}` - one query; name match `lower(cards.name_search) = lower(unaccent(name))` within `kind`, then filter by group/advanced when stated; one match → the card, zero → `:not_found`, several → the candidates (ambiguous). Never picks one of several.
- **Dependencies**: `Card`, PostgreSQL `unaccent` (already enabled)

### Deck::TextExport (PORO)

- **Purpose**: Canonical text of a deck (DECK-16).
- **Location**: `app/models/deck/text_export.rb`
- **Interfaces**: `Deck::TextExport.new(deck).to_s -> String` (UTF-8, format of "Text export", `\n` line endings, trailing newline)
- **Reuses**: `Catalog::CardReference.label`

### Deck::TextImport (PORO)

- **Purpose**: Parses and classifies an import text without writing (DECK-13..15, DECK-17).
- **Location**: `app/models/deck/text_import.rb`
- **Interfaces**:
  - `MAX_BYTES = 64.kilobytes`, `MAX_LINES = 2_000`
  - `Deck::TextImport.call(text, resolutions: {}) -> Result`
  - `Result = Data.define(:errors, :warnings, :lines)`; `#success?` (no structural error), `#applicable?` (success and every line resolved without error), `#quantities -> Hash{card_id => Integer}` (consolidated), `#preview_lines` (objects with `card` and `quantity` for `Deck::Legality`)
  - `Line = Data.define(:number, :section, :text, :quantity, :reference, :card, :candidates, :errors)`; errors are keys of "Text import"
- **Reuses**: `Catalog::CardReference.parse/.resolve`, `DeckCard::QUANTITY_RANGE`

### Controllers and views

| Controller | Routes | Requirements |
| ---------- | ------ | ------------ |
| `DecksController` | `GET /decks`, `GET /decks/new`, `POST /decks`, `GET /decks/:id`, `GET /decks/:id/edit`, `PATCH /decks/:id`, `DELETE /decks/:id` | DECK-01, 03..06, 10..12, 18..20 |
| `DeckCardsController` | `POST /deck_cards`, `PATCH /decks/:deck_id/cards/:id`, `DELETE /decks/:deck_id/cards/:id` | DECK-02, 05, 06 |
| `DeckExportsController#show` | `GET /decks/:deck_id/export(.txt)` | DECK-16, 18..20 |
| `DeckImportsController` | `GET /decks/:deck_id/import/new`, `POST /decks/:deck_id/import`, `POST /decks/:deck_id/import/confirm` | DECK-13..15, 17 |
| `DeckComparisonsController#show` | `GET /decks/:deck_id/comparison` | DECK-21..23 |

```ruby
resources :decks do
  resources :cards, only: %i[update destroy], controller: "deck_cards"
  resource :export, only: :show, controller: "deck_exports"
  resource :import, only: %i[new create], controller: "deck_imports" do
    post :confirm
  end
  resource :comparison, only: :show, controller: "deck_comparisons"
end
resources :deck_cards, only: :create
```

`Deck#to_param` is `"#{id}-#{name.parameterize}"` (readable URL, like `Card`); lookups use `find(params[:id])`, which reads the leading integer. Deck lines in nested routes are `Current.user.decks.find(params[:deck_id]).deck_cards.find(params[:id])`. `POST /deck_cards` reads `deck_id` and `card_id` from the form and loads the deck through `Current.user.decks` (another user's deck id → 404).

Views (pt-BR via `config/locales/pt-BR.yml`, `raise_on_missing_translations` on in test): `decks/index`, `decks/new`, `decks/edit`, `decks/_form`, `decks/show`, `decks/_section` (lines of one section), `decks/_legality`, `decks/_statistics`, `cards/_deck_form`, `deck_imports/new`, `deck_imports/preview`, `deck_comparisons/show`. Card names, clans, types and discipline names are catalog data and show as in the VEKN source (AD-007).

---

## Data Models

```ruby
# decks
#   id bigserial PK
#   user_id bigint NOT NULL FK users ON DELETE CASCADE
#   name string NOT NULL  CHECK (char_length(name) BETWEEN 1 AND 100)
#   public boolean NOT NULL default false                          # DKB-06: private by default
#   timestamps
#   INDEX (user_id, updated_at)
#
# deck_cards
#   id bigserial PK
#   deck_id bigint NOT NULL FK decks ON DELETE CASCADE              # DECK-04
#   card_id bigint NOT NULL FK cards ON DELETE RESTRICT             # AD-010
#   quantity integer NOT NULL  CHECK (quantity BETWEEN 1 AND 999)
#   timestamps
#   UNIQUE (deck_id, card_id)                                       # one line per card (DECK-02, DECK-17)
#   INDEX (card_id)
```

- **Relationships**: `User has_many :decks, dependent: :destroy`; `Deck has_many :deck_cards, dependent: :delete_all`; `Card has_many :deck_cards`; `DeckCard belongs_to :deck, touch: true` (deck list ordered by last change).
- No column caches legality or totals: they are recomputed from at most a few hundred lines per request.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| No session on a write route, `index`, import or comparison | `require_authentication` before any query | Sign-in page; nothing changed or revealed (DECK-05, DECK-23) |
| Another user's private deck, or missing deck, on any route | `Current.user.decks.find` / `Deck.visible_to(...).find` → `RecordNotFound` | 404, same response for private and missing (DECK-06, DECK-20) |
| Write on another user's **public** deck | Writes always use `Current.user.decks` | 404; public read never grants write |
| Deck name blank, > 100, with line break | Model validation + DB check | 422 with pt-BR message |
| Line quantity non-integer, < 1, > 999, add past 999 | Model validation + DB check; `DeckCard.add` leaves stored value | 422 with pt-BR message (DECK-02) |
| Concurrent adds of the same card | `deck.with_lock` + unique index rescue | Both increments applied in order, or a validation message; never two lines |
| Illegal deck | Saved; violations listed | "Deck ilegal" panel with each rule (DECK-10) |
| Import: blank, > 64 KiB, > 2,000 lines, `Crypt` or `Library` header missing, card line outside a section | `TextImport` structural failure | 422 with pt-BR errors; deck unchanged (DECK-15) |
| Import: unparseable line, bad quantity, unknown or ambiguous card, total past 999 | Line errors; confirm blocked | Preview lists section, line, text, error and candidates (DECK-14) |
| Import confirm with tampered resolution | Ignored; line stays ambiguous | 422 preview again |
| Catalog reimport would prune a card in a deck | FK RESTRICT aborts; importer returns `card_in_deck` | Rake task prints pt-BR error; catalog, decks, collections unchanged (AD-010) |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| Importer re-raises any FK error that is not about `collection_items` | `app/models/catalog/importer.rb:47-52` | With a RESTRICT FK from `deck_cards`, a prune would crash `catalog:import` with an unhandled exception | T3 widens the rescue to `deck_cards` → `ImportResult.failure(:card_in_deck)` with a pt-BR message and tests (AD-010). |
| Crypt homonyms: 78 duplicated names, 15 differing only by group (e.g. `Theo Bell` G2/G2 ADV/G6) | `cards` data (development catalog) | Plain-name export would not round-trip (DECK-17) | Canonical crypt label always carries `(G<n>)` / `(G<n> ADV)` (KRCG `full_name` style); `(kind, lower(name_search), crypt_group, advanced)` verified unique; T12 asserts every homonym pair round-trips. |
| A plain crypt name without qualifier matches base and advanced | `Catalog::CardReference.resolve` | TWDA pastes that omit `(ADV)` on base cards become ambiguous | Correct per DKB-04 (explicit resolution, never guess); the preview offers the candidates. |
| Card name that starts with digits (`419 Operation`) | `cards.name` | Mis-parsed quantity | The `x` after the quantity is mandatory; tested. |
| Free text after the library (TWDA comments) | `Deck::TextImport` | `line_unparseable` errors on pastes with trailing prose | Lines before the first header are metadata; inside sections only card lines and `Type (N)` sub-headers are tolerated. Documented in the import page help; accepted limit of DKB-03 A. |
| `allow_unauthenticated_access` skips `resume_session` | `app/controllers/concerns/authentication.rb:5-12` | Owner seen as visitor on their own private deck → 404 | Call `authenticated?` before `Deck.visible_to(Current.user)`; tested (owner reads own private deck on `show` and `export`). |
| Sequential ids in public URLs | `Deck#to_param` | Public decks are enumerable | Only `public: true` decks are readable without ownership, which is the purpose of publishing; private ids answer 404 like missing ones. |
| N+1 on deck page (clans, types, requirements per card) | `Deck#lines` | Slow page on 100+ lines | Preload in `Deck#lines`; comparison is one aggregate query; T8/T19 assert bounded queries. |
| Deck name injected into export header | `Deck::TextExport` | A newline in the name would forge a section | Name format forbids `\r`/`\n` (model + test). |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Section of a line | Derived from `cards.kind`, no column | No inconsistent state; 0 names exist in both kinds. |
| Per-line quantity cap | 1..999 (technical bound, not a game rule) | Spec forbids inventing copy limits; DB check needs a bound; far above any real deck. |
| Preview storage | Stateless (re-post text + resolutions; re-parse on confirm) | No post-confirm report is required (unlike F2's COL-13); no staging tables or cleanup. |
| Import target | Existing deck, lines replaced on confirm | DECK-15 "preserva o deck existente"; one flow for new and existing decks. |
| `Deck Name:` header | Accepted, ignored | The deck name is edited in the app; avoids silent renames. |
| Name matching | `lower(name_search) = lower(unaccent(input))` per kind, qualifiers then filter | Same normalization as the catalog; tolerant to case/accents in pastes; verified unique when fully qualified. |
| Section headers | Both `Crypt` and `Library` required | DECK-13/15 read plainly; the export always prints both, even with `(0 cards)`. |
| Declared section totals | Warning on mismatch | DECK-13 tolerates totals; the parsed lines are the source of truth. |
| Concurrency | `deck.with_lock` around add and import confirm; last write wins on name/visibility | Same per-owner row lock as F2's `user.lock!`; the spec's sweep asked Design to define it. |
| Capacity min/max/avg | Min/max single-card capacity; average weighted by copies, 2 decimals | Plain reading of DECK-11; TWDA's `min=`/`max=` header (sum of 4 lowest/highest) is not adopted. |
| Multi-clan / multi-type / multi-discipline cards | Copies counted in each bucket; library "sem disciplina" bucket | Data is N:N (10 multi-clan crypt cards, 81 multi-type library cards, 1470 library cards without requirement). |
| Public listing of all public decks | Not built | No AC asks for it; public decks are read by link. Deferred. |
| Export for visitors | Allowed for public decks | Same visibility as the page; text holds nothing the page does not show. |

---

## Requirement Traceability

| Requirement | Components | Tasks |
| ----------- | ---------- | ----- |
| DECK-01 | `Deck`, `DecksController#create` | T1, T7 |
| DECK-02 | `DeckCard`, `DeckCard.add`, `DeckCardsController` | T2, T10, T11 |
| DECK-03 | `Current.user.decks`, `DecksController#index/show/edit` | T7, T8, T9 |
| DECK-04 | FK cascade, FK RESTRICT + importer failure, `DecksController#destroy` | T1, T2, T3, T9 |
| DECK-05 | `Authentication` on write routes | T7, T9, T10, T11 |
| DECK-06 | `Current.user.decks.find` | T9, T10, T11 |
| DECK-07 | `Deck::Legality` | T4, T8 |
| DECK-08 | `Deck::Legality` | T4, T8 |
| DECK-09 | `Deck::Legality` (ANY neutral) | T4, T8 |
| DECK-10 | `decks/_legality`, redirects to deck page | T4, T8, T10, T11 |
| DECK-11 | `Deck::Statistics#crypt` | T5, T8 |
| DECK-12 | `Deck::Statistics#library` | T5, T8 |
| DECK-13 | `Deck::TextImport`, `Catalog::CardReference`, import preview | T12, T14, T16 |
| DECK-14 | `Catalog::CardReference.resolve`, `TextImport` line errors, resolutions | T12, T14, T16, T17 |
| DECK-15 | `TextImport` structural errors, deck untouched | T14, T16, T17 |
| DECK-16 | `Deck::TextExport`, `DeckExportsController` | T13, T15 |
| DECK-17 | Canonical labels + consolidation + `Deck#replace_lines!` | T12, T13, T14, T17 |
| DECK-18 | `Deck.visible_to`, public `show`/export | T1, T9, T18 |
| DECK-19 | `public` toggle, `visible_to` | T9, T18 |
| DECK-20 | 404 for private/missing | T18 |
| DECK-21 | `Deck::CollectionComparison`, comparison page | T6, T19 |
| DECK-22 | Per-printing breakdown | T6, T19 |
| DECK-23 | Authentication on comparison; nothing on public page | T18, T19 |
