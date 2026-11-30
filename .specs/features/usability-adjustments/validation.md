# Usability Adjustments Validation

**Verifier:** usa-Validador-2. This is an independent verification: the Verifier did not implement this feature. It covers tlc-spec-driven phase *validate*.
**Date:** 2026-11-30
**Branch:** `feature/usability-adjustments`, HEAD `b885dc4`
**Base:** `154209bf71c37027839fb98a60f3a178bd46d56e`
**Sources:** `spec.md` (Approved, 40 reqs), `context.md` (decisions Q1–Q6 and Q14–Q20), `tasks.md` (T1–T12), `coverage-matrix.md`
**Verdict:** ✅ **PASS**. The N3 gate is green at the required level, the sensor killed 13/13 mutants and all 40 requirements are backed by current `file:line` evidence. There are 4 Low findings and none at Critical, High or Medium.

---

## Gate Check

```text
Gate: fim de feature / antes de merge | base 154209b | nível exigido N3 | executado N3 (sem modo dual)
bin/ci (setup, rubocop, bundler-audit, importmap audit, brakeman, bin/rails test, db:seed:replant)
[test] 925 runs, 5312 assertions, 0 failures, 0 errors, 0 skips — EXIT=0
rubocop: 217 files, no offenses | bundler-audit: no vulnerabilities | importmap audit: ok
brakeman: No warnings found | seeds (RAILS_ENV=test db:seed:replant): ok
N3: exigido (antes do merge) | Não coberto: navegador (AD-014) | Veredito do gate: PASS
```

- **Command:** `orca terminal create --worktree path:<worktree> --title "usa-Validador-2-tests" --command "(flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root bin/ci > tmp/validador2-ci.log 2>&1; echo \"EXIT=\$?\" >> tmp/validador2-ci.log)"`
- **Runtime:** Ruby 4.0.10 (asdf, matching `.tool-versions`) and Rails 8.1.4.1.
- **Mode:** the project has no dual mode or transition key, so there was one mode.
- **Test count:** 869 runs before the feature. That number is the base quoted in T1's evidence; it was not re-run at `154209b`. There are 925 runs after, a delta of **+56**.
- **Skips:** 0.
- **Safe execution:**
  - Every battery ran under `flock /tmp/vtes-test-db.lock`, with `RAILS_ENV=test` and `PARALLEL_WORKERS=2` set explicitly.
  - SHA `b885dc4` and `git status --porcelain` (empty) were the same before and after every battery.
  - No edits were made while a battery ran.
  - `vtes_development` was not touched. A read-only check after the batteries matches T12's record: `max(version)=20261124132000`, `to_regclass('deck_twda_origins')=null`, `users.prioritize_style` absent (0).
- **Docs gate:** both validators report 0 errors and 0 warnings:
  - `validate_spec.py spec.md --strict`
  - `validate_tasks.py tasks.md --strict`

  `validate_state.py` only reported that this file was missing, before it was written.

## Schema and Migrations

Checked on `vtes_test` from a temporary scratch worktree, under the flock. A runner guard checked `current_database == "vtes_test"` before every load. Steps:

1. Purged the database, then ran `db:schema:load` of `db/schema.rb` from the base commit `154209b`.
2. Inserted a raw `users` row without the new column. This models a "pre-existing account".
3. Ran `db:migrate`, which applied 20261130120000 and 20261130121000.
4. Ran `db:rollback STEP=2` followed by `db:migrate`.
5. Purged again, then ran `db:schema:load` of the versioned `db/schema.rb` followed by a dump.

The first run (terminal `term_94d05a2a…`) ended with EXIT=7. This was a fault in the check script, not in the product. `db:schema:load` does not purge, so tables and `schema_migrations` rows left over in the shared test database turned `db:migrate` into a no-op and broke the rollback. I added `db:drop db:create` (test only, behind the guard) and reran it in `term_db72362e…`, which ended with EXIT=0. The results below come from that second run.

| Check | Result |
| ----- | ------ |
| Pre-existing user after the migration | `prioritize_style = true`, which proves USA-02 for an "account that already existed" |
| Rollback of the 2 migrations vs. the base dump | identical (`ROLLBACK_DIFF=none`), so the migrations are reversible |
| Re-migrate vs. first migrate | identical |
| Ruby dump after migrate vs. dump after `schema:load` of the versioned file | identical (`RUBY_DIFF=none`) |
| `pg_dump -s` after migrate vs. after `schema:load` | identical except for the random `\restrict` token of each dump |
| Versioned `db/schema.rb` vs. local dump | 4 lines differ: these PostgreSQL rewrites of the old CHECKs, a known artifact (`collection_imports_status`, `collection_items_condition`, `collection_items_language`, `twda_deck_cards_kind`). No new line differs |

The hand-edited `db/schema.rb` matches the migrations:

- `prioritize_style`: `db/schema.rb:343`
- table `deck_twda_origins`: `db/schema.rb:191-203`
- unique index: `db/schema.rb:200`
- CHECK: `db/schema.rb:202`
- foreign keys `cascade` and `nullify`: `db/schema.rb:366-367`
- version: `db/schema.rb:13`

## Test Integrity

I checked `git diff 154209b..HEAD -- test/`. It touches 12 files, with 796 lines added and 50 removed. No test was deleted, skipped or marked pending.

Each removed line was replaced by an equivalent or stronger assertion:

- The `style=` parameters in the URL became the saved preference: `@user.update!(prioritize_style: false)` in setup and `prioritize!` in the style tests. The comparisons are the same on both sides.
- `"the legal groups filter is off by default"` became `"on by default"` (`suggestions_test.rb:389`), which is the inversion USA-05 requires. A separate test still checks the full list with `legal_groups=0` (`:399`).
- `"invalid style means 1"` became `"the style parameter is ignored"` (`suggestions_test.rb:681`, `:556`), which is the inversion USA-50 requires.
- Tests that depended on the full list now pass `legal_groups=0` explicitly with the same assertions: `suggestions_test.rb:105`, `:681`, `:697`.
- In the copy tests (`twda_deck_copies_controller_test.rb:76`, `:100`, `:120` and `deck_copy_test.rb:65`, `:148`), `assert_difference`/`assert_no_difference` gained `Deck::TwdaOrigin.count` without losing the existing counters.

There is one Low gap, finding L3 below.

## Discrimination Sensor

**Depth:** P0-full (authorization, CSRF and data integrity are in scope). I applied 13 manual mutants, one at a time, in a temporary worktree (`git worktree add --detach`, then `git checkout -- .` between mutants). I removed it afterwards with `git worktree remove --force` and `prune`. `git worktree list` is back to 2 entries, and the real tree's porcelain is unchanged. I did not use `git stash`.

**Baseline** (the 7 target files with no mutant): 177 runs, 0 failures, EXIT=0.

| # | Mutant | Target | Killed by | Result |
| - | ------ | ------ | --------- | ------ |
| M1 | `update` uses `Deck.find` instead of `Current.user.decks.find` | `deck_suggestions_controller.rb:13` | `deck_suggestions_controller_test.rb:380` (another user's deck = 404, writes nothing) | ✅ 1 failure |
| M2 | `owned_card_ids` without `where(user_id:)` (cross-user leak) | `suggestions.rb:161-163` | `suggestions_test.rb:477` (another user's collection does not count) | ✅ 1 failure |
| M3 | `DEFAULTS` `legal_groups` `"0"` | `suggestions.rb:11` | `suggestions_test.rb:389`, `:407`; `deck_suggestions_controller_test.rb:111`, `:213` | ✅ 5 failures |
| M4 | `unrecognized_copies` = `omitted_lines.size` | `twda/deck_copy.rb` (`origin_attributes`) | `deck_copy_test.rb:78`, `:105`; `twda_deck_copies_controller_test.rb:72` | ✅ 3 failures |
| M5 | badge always a link (`if twda_external_id`) | `decks_helper.rb:54` | `decks_helper_test.rb:36`; `decks_controller_test.rb:115` | ✅ 2 failures |
| M6 | `INLINE_COMMENT` requires 2+ spaces | `text_import.rb:27` | `text_import_test.rb:103`, `:116`, `:126` | ✅ 3 failures |
| M7 | copy without a transaction (`begin` in place of `transaction`) | `twda/deck_copy.rb:26` | `deck_copy_test.rb:143`, `:153` (USA-20) | ✅ 2 failures |
| M8 | pagination with `criteria` (carries `style`) | `show.html.erb:2` | `deck_suggestions_controller_test.rb:213`, `:254` (USA-52) | ✅ 2 failures |
| M9 | pairs without `together DESC` | `suggestions.rb` (`pairs_for` order) | `suggestions_test.rb:237`, `:252` (USA-41) | ✅ 2 failures |
| M10 | `page` 0 or negative kept on PATCH | `deck_suggestions_controller.rb:17` | `deck_suggestions_controller_test.rb:328` (USA-51) | ✅ 1 failure |
| M11 | notice also in the "Biblioteca" section | `suggestions.rb:88-91` | `suggestions_test.rb:407` (USA-07) | ✅ 1 failure |
| M12 | listing with `Deck.includes` (all users) | `decks_controller.rb:7` | `decks_controller_test.rb:127` (USA-21), plus 2 existing tests | ✅ 3 failures |
| M13 | URL `style=0` overrides the preference | `suggestions.rb:34` | `suggestions_test.rb:556`; `deck_suggestions_controller_test.rb:271` (USA-50) | ✅ 3 failures |

**Result**: PASS. 13/13 mutants killed. Every kill came from an assertion failure, with 0 errors, so none came from loading or syntax. ✅

## Security Review

| Item | Evidence | Result |
| ---- | -------- | ------ |
| PATCH authorization | `deck_suggestions_controller.rb:13` looks the deck up with `Current.user.decks.find` **before** `update!` (`:14`). `require_authentication` applies through the `Authentication` concern, and the controller has no `allow_unauthenticated_access`. Test `:380`: another user's deck and a nonexistent id return 404 with no write to either user, and a visitor is redirected to login. M1 killed | ✅ |
| CSRF | The test turns on `ActionController::Base.allow_forgery_protection = true` and restores it in `ensure` (`deck_suggestions_controller_test.rb:358-378`). PATCH without a token returns 422 with no write. The token comes from the panel's own form and works (303). The production default (`ActionController::Base`) is unchanged | ✅ |
| Mass assignment | `update!` writes one literal attribute, `prioritize_style: params[:prioritize_style] == "1"` (`:14`). `filters` goes through the `normalize` whitelist (`suggestions.rb:274-278`: `SECTIONS`, `FLAGS` with `0/1`). `page` goes through `Integer(..., exception: false)` and `positive?` | ✅ |
| Writes on GET | `GET` with `style=0` does not change `users` (`deck_suggestions_controller_test.rb:271`). The style comes only from the saved preference (`suggestions.rb:34`) | ✅ |
| Open redirect | `redirect_to deck_suggestions_path(deck, filters)` is an internal route with whitelisted parameters | ✅ |
| Owned-only filter (cross-user leak) | `owned_card_ids` is restricted to `user_id: @user.id` (`suggestions.rb:161-163`). `@user` is always `Current.user`, and the panel is owner-only (`deck_suggestions_controller.rb:4`). Test `suggestions_test.rb:477` (another user's collection does not count). M2 killed | ✅ |
| Badge and origin queries | `Current.user.decks.includes(:twda_origin, ...)` (`decks_controller.rb:7`). The origin is rendered only in `decks/index` (the only use of `twda_origin` in views). `decks#show`, including a public deck seen by a visitor, does not render the origin or the badge (`decks_controller_test.rb:140`). Another user does not see it (`:127`). M12 killed | ✅ |
| XSS | `pair_html` interpolates `link_to(seed.name)` (escaped) and integers. The badge uses fixed i18n text with numbers, and `twda_name` is not rendered | ✅ |
| Brakeman, bundler-audit, importmap audit | no warnings or vulnerabilities in `bin/ci` | ✅ |

## Spec-Anchored Acceptance Criteria

**Status:** ✅ All 40 acceptance criteria are covered by current evidence. The spec has one spec-precision point, recorded as finding L2. The line numbers below are re-derived at HEAD `b885dc4` and do not reuse the ones in `tasks.md` (see L1).

### P1: Suggestions panel with useful defaults

| Req | Spec outcome | Evidence (`file:line` + assertion) | Result |
| --- | ------------ | ---------------------------------- | ------ |
| USA-01 | Boolean per user, valid for all of that user's decks | `test/models/user_test.rb:26` (`false` on one user, `true` on the other); `test/controllers/deck_suggestions_controller_test.rb:339` (saved on deck A, unchecked and F5 order on deck B: `assert_equal ["Abactor","Ezra"], names`) | ✅ |
| USA-02 | New and existing accounts start on | `user_test.rb:15` (model), `:21` (row without the column); `registrations_controller_test.rb:26` (`assert_equal true, user.prioritize_style`); migration on a pre-existing row: `PREEXIST_PRIORITIZE=true` (schema check) | ✅ |
| USA-03 | Weights and checks according to the saved value | `suggestions_test.rb:539` (`criteria["style"]` `"1"` with weighted order, `"0"` with F5 order); `deck_suggestions_controller_test.rb:281` (`checked` count `preference ? 1 : 0`), `:254` ("Afinidade" column per preference) | ✅ |
| USA-04 | CSRF-protected non-GET request that shows the panel again with the saved value | `deck_suggestions_controller_test.rb:281` (form `_method=patch`, `data-controller=auto-submit`, fallback `noscript` button), `:301` (303 plus `prioritize_style == false` plus checkbox unchecked after `follow_redirect!`), `:358` (CSRF 422 without a token), `:380` (404 and login) | ✅ |
| USA-50 | `style` in the URL ignored | `suggestions_test.rb:556` (both directions), `:681` (`"0"` with `style=1`, `"1"` with `style=0`); `deck_suggestions_controller_test.rb:271` (GET `style=0` keeps "Afinidade" and writes nothing). M13 killed | ✅ |
| USA-51 | Keeps section, filters and page | `deck_suggestions_controller_test.rb:301` (`assert_redirected_to` with `section: "library", legal_groups: "0", owned: "1", page: 2`; "Página 2 de 2" after the redirect), `:328` (invalid page left out) | ✅ |
| USA-52 | Pagination without `style` | `deck_suggestions_controller_test.rb:254` (`nav a[href*=?] "style="` = 0, exact href `filters.merge(page: 2)`); `suggestions_test.rb:568` (`filters == criteria.except("style")`). M8 killed | ✅ |
| USA-05 | Without the parameter, the groups filter is on | `suggestions_test.rb:389` (`criteria["legal_groups"] == "1"`, incompatible group excluded, `ANY` passes); `deck_suggestions_controller_test.rb:111` (checkbox `[checked]`). M3 killed | ✅ |
| USA-06 | `legal_groups=0` lists without the filter | `suggestions_test.rb:399` (`everything == legal_cards(deck, {"legal_groups"=>"0"})`); `deck_suggestions_controller_test.rb:301`/`:319` (unchecked checkbox, filter preserved) | ✅ |
| USA-07 | Exact pt-BR notice, only with the filter on, the crypt illegal, and section All or Cripta | `suggestions_test.rb:407` (true for all/crypt, false for library, `legal_groups=0` or a legal crypt); `deck_suggestions_controller_test.rb:111` (exact text `count: 1` / `count: 0`). M11 killed | ✅ |
| USA-08 | Without the parameter, does not restrict by collection | `suggestions_test.rb:467` (`criteria["only_owned"] == "0"`, same list as `only_owned=0`); `deck_suggestions_controller_test.rb:160` (unchecked) | ✅ |
| USA-09 | Only owned cards (≥1 copy, any printing, condition or language) | `suggestions_test.rb:477` (`[@abactor, @ecrin]` with 2 printings, `damaged`/`pt`; `@ezra` of `users(:two)` excluded). M2 killed | ✅ |
| USA-10 | Same `base_total`, support and frequency | `suggestions_test.rb:488` (`base_total` equal; `[1, Rational(1,3)]`; only `total_count` and pages change) | ✅ |
| USA-11 | "Coleção" column even with the highlight off | `deck_suggestions_controller_test.rb:160` (`only_owned: "1", owned: "0"` → `th "Coleção"`, "Possui 3 cópias"); `suggestions_test.rb:485` | ✅ |
| USA-53 | Separate checkbox, independent of the highlight | `deck_suggestions_controller_test.rb:160` (exact labels "Somente cartas que tenho" / "Destacar cartas da minha coleção"; `owned=1` does not filter), `:146` (SUG-08 kept) | ✅ |

### P1: TWDA copy with origin and badge

| Req | Spec outcome | Evidence | Result |
| --- | ------------ | -------- | ------ |
| USA-12 | Private deck with the resolved lines | `deck_copy_test.rb:78` (`{201393 => 24}`); `twda_deck_copies_controller_test.rb:72` (name, `public == false`, owner, lines) | ✅ |
| USA-13 | Origin in the same transaction, with `external_id` and the displayed name | `deck_copy_test.rb:78` (`[@twda.id, "10009", "4 Tupdog", 2, 3]`), `:92` (pt-BR `display_name`); `twda_deck_copies_controller_test.rb:76-82` (`Deck::TwdaOrigin.sole` with all fields) | ✅ |
| USA-14 | Distinct cards (rows without `card_id`) and the sum of copies | `deck_copy_test.rb:78` (2 rows with 1+2 copies → 2/3), `:99` (0/0). M4 killed | ✅ |
| USA-15 | Counts frozen | `deck_copy_test.rb:105` (catalog and TWDA changed → `before == origin_snapshot`); `twda_origin_test.rb:26` (`attr_readonly` per field, value in the database unchanged) | ✅ |
| USA-16 | Badge with pt-BR tooltip, singular and plural | `decks_helper_test.rb:16` (3 cases: "1 cópia de 1 carta não reconhecida…", "3 cópias de 1 carta…", "3 cópias de 2 cartas não reconhecidas no catálogo"); `decks_controller_test.rb:101` (real copy flow, exact `title`) | ✅ |
| USA-17 | No badge with 0 or without an origin | `decks_helper_test.rb:24` (`nil`); `decks_controller_test.rb:101` (complete copy and ordinary deck: 0 badges) | ✅ |
| USA-18 | Icon only; accessible name = tooltip; keyboard focus | `decks_helper_test.rb:16` (`text == "⚠"`, `title == aria-label == text`, `tabindex == "0"`), `:36` (`role="img"` on the span); `decks_controller_test.rb:101`, `:115` | ✅ |
| USA-19 | Origin survives a re-import that removes the TWDA deck | `importer_test.rb:142` (real `Twda::Importer`, `counts[:removed] == 1`, `twda_deck_id` nil, snapshot the same, kept origin unchanged); FK `nullify` at `db/schema.rb:367` | ✅ |
| USA-20 | Failure in the origin rolls back the deck | `deck_copy_test.rb:153` (CHECK violated → `StatementInvalid`; `Deck.count`, `DeckCard.count` and `TwdaOrigin.count` unchanged). M7 killed | ✅ |
| USA-21 | Only the owner sees the badge and origin | `decks_controller_test.rb:127` (another user: 0 links and 0 badges), `:140` (deck page without the badge). M12 killed | ✅ |
| USA-56 | Icon is a link while the source exists; without it, unlinked but focusable, named, with a tooltip; no "Copiado de" | `decks_helper_test.rb:29` (`a href="/twda/10009"`), `:36` (span without `href`); `decks_controller_test.rb:101` (`a.twda-origin-badge[href=twda_deck_path("10009")]`), `:115` (source removed → span), `:140` (`assert_no_match "Copiado de"`). M5 killed. Edge case in L2 | ✅ |

### P2: Navigable pairs

| Req | Spec outcome | Evidence | Result |
| --- | ------------ | -------- | ------ |
| USA-38 | Main pair = highest support, tie-break per SUG-14 | `suggestions_test.rb:153`, `:164`, `:188` (SUG-04/14 unchanged), `:237` (`found.pair.deconstruct == [main, 3, 3]`) | ✅ |
| USA-39 | Seed in bold, linked outside the frame | `deck_suggestions_controller_test.rb:424` (`td > strong > a[href=card_path(@seed)][data-turbo-frame=_top]`, 1 `strong`) | ✅ |
| USA-40 | `<details>` "Ver outros pares (N)", closed, rendered on the server | `deck_suggestions_controller_test.rb:424` (`details:not([open])` = 1; `summary` "Ver outros pares (2)") | ✅ |
| USA-41 | All the other pairs; decks in common desc → normalized name → id | `suggestions_test.rb:237` (`[[third,2,2],[second,1,2]]`), `:252` (`[accented, plain, beta]`); `deck_suggestions_controller_test.rb:424` (text and href of each `li`). M9 killed | ✅ |
| USA-42 | Fixed number of queries per page | `suggestions_test.rb:272` (`assert_queries_count(small)` with 3 candidates and 2 other pairs each), `:225` (SUG-12). Default path in L3 | ✅ |
| USA-54 | No section with a single pair | `suggestions_test.rb:268` (`assert_empty other_pairs`); `deck_suggestions_controller_test.rb:424` (`ezra`: `details` = 0) | ✅ |

### P3: Inline comment

| Req | Spec outcome | Evidence | Result |
| --- | ------------ | -------- | ------ |
| USA-43 | Drops everything from `\s+--` in crypt and library | `text_import_test.rb:103` (the 3 G-04 lines → `{alamut=>1, govern=>2}`, text preserved), `:116` (crypt with 1 or 2 spaces and after columns), `:138` (`-- x` without an empty name). M6 killed | ✅ |
| USA-44 | Names with parentheses and `(G<n> ADV)` still resolve | `text_import_test.rb:126` (`Khazar's Diary (Endless Night)` and `Theo Bell (G2 ADV)`, with and without a comment), `:138` (`//` stays `card_not_found`) | ✅ |
| USA-45 | pt-BR help about " --" | `deck_imports_controller_test.rb:41` (exact text of the `li`) | ✅ |
| USA-55 | pt-BR help: other comments are errors | `deck_imports_controller_test.rb:43` (exact text of the `li`) | ✅ |

### Edge cases

| Req | Evidence | Result |
| --- | -------- | ------ |
| USA-46 (all unresolved → no deck and no origin) | `deck_copy_test.rb:59-66` (`assert_no_difference [Deck.count, TwdaOrigin.count]`); `twda_deck_copies_controller_test.rb:120` | ✅ |
| USA-47 (deleting the deck deletes its origin) | `decks_controller_test.rb:576` (`TwdaOrigin.count` −1 through `DELETE`, the sibling's origin is kept); FK `cascade` at `db/schema.rb:366` plus `dependent: :delete` | ✅ |
| USA-48 (empty profile plus preference on → STY-04 neutral) | `suggestions_test.rb:577` | ✅ |
| USA-49 (invalid filters → defaults) | `suggestions_test.rb:389` (`legal_groups=sim` → `"1"`), `:467` (`only_owned=sim` → `"0"`); `deck_suggestions_controller_test.rb:135` (SUG-05) | ✅ |

### `Done when` (tasks.md T1–T12)

I re-checked every `Done when` item against the current tree:

- Tests T1–T11: each item maps to one of the tests cited above and passes in N3.
- Schema items T1 and T7: confirmed by the schema check (consistent dump, reversible migrations).
- `test/integration/deck_text_round_trip_test.rb` is unchanged (T10). It is missing from `git diff --stat`.
- Gates: the per-task N2/N3 numbers come from the implementer and were not re-run one by one. The final N3 here covers them all (925 runs).
- T12 (measurement on a clone of `vtes_development`, AD-016, Handoff in `STATE.md`): documentary only. I did not repeat the measurement and did not touch `vtes_development`.
- The `file:line` citations in `tasks.md` T1–T5 are out of date (L1). That does not invalidate any item, because each one was re-derived here.

## Findings

No findings at **Critical**, **High** or **Medium**.

### L1 (Low): Stale `file:line` evidence in `tasks.md`

Commits from later tasks inserted tests above the earlier ones, so the lines cited in the `Done when` items moved:

| Cited in `tasks.md` | Current location |
| ------------------- | ---------------- |
| `tasks.md:113` cites `db/schema.rb:329` | `:343` |
| `tasks.md:145-149` cites `suggestions_test.rb:432/:449/:470` | `:539/:556/:577` |
| `tasks.md:181-189` cites `deck_suggestions_controller_test.rb:235/:255/:282/:293/:312/:334` | `:281/:301/:328/:339/:358/:380` |
| `tasks.md:225-229` cites `:338/:348/:356` | `:389/:399/:407` |
| `tasks.md:261-265` cites `:416/:426/:437` | `:467/:477/:488` |

- **Reproduction:** `grep -n 'test "' test/models/deck/suggestions_test.rb` and compare with `tasks.md`.
- **Fix:** traceability only. Use the evidence in this file, or update `tasks.md` at closure.

### L2 (Low, spec precision): Badge link stays off after re-import

The badge stays unlinked if the TWDA deck comes back in a later re-import. USA-19/56 null `twda_deck_id` when the source leaves the TWDA (FK `on_delete: :nullify`, `db/schema.rb:367`). The helper links only when `origin.twda_deck_id` is present (`app/helpers/decks_helper.rb:54`), and nothing restores the reference.

If a later re-import brings back a deck with the same `external_id`, it gets a new `id`. The icon then stays unlinked, even though `/twda/<external_id>` responds again.

- **Reproduction (static, deterministic):**
  1. Copy deck X.
  2. Prune X in an import.
  3. Re-import with X.
  4. `origin.twda_deck_id` stays `nil`, so the icon renders as a `span`.

  I did not run it at runtime.
- **Impact:** cosmetic; the snapshot is kept. The spec does not define this case ("WHILE o deck TWDA de origem existe"). A new record can reasonably count as "not the same source".
- **Fix:** no action, unless the user wants it relinked by `twda_external_id`.

### L3 (Low, coverage): Query bounds cover only `legal_groups=0`

The query-count bounds are pinned only with `legal_groups=0`. The USA-42 test (`suggestions_test.rb:272-286`), the STY-09 test (`:681`, 7 queries) and the SUG-12 test with style (`:697`) all use `legal_groups=0`. The reason, recorded in `:277`, is that the crypt reads can hit the query cache.

The new default path (`legal_groups=1`) adds `allowed_groups`/`current_crypt_groups`. These are memoized, so in theory they cost a constant number of queries, but no assertion bounds them.

- **Mitigation:** T12 measured 23–28 queries per request on the real TWDA with the default (`tasks.md:542-544`).
- **Fix (optional):** add `assert_queries_count` on the default path with the cache disabled.

### L4 (Low, process): Cross-feature spec edits vs. Out of Scope

Commit `0822143` edits `.specs/STATE.md` and the `context.md` files of `deck-builder`, `player-style`, `suggestions` and `twda-ingest`. Meanwhile:

- Out of Scope in `spec.md:41` lists "Alterar `STATE.md` ou specs de outras features".
- `context.md:357` says "o `STATE.md` não pode ser editado aqui".

The edits only record the user's ratification. They are documentation with no effect on code. T12 later explicitly authorized the Handoff in `STATE.md`.

- **Reproduction:** `git show --stat 0822143`.
- **Fix:** none required. Confirm with the user at closure that the ratification record in the other features is accepted.

### Informational (not a finding)

`DeckSuggestionsController#update` uses `Current.user.update!` (`:14`), which runs all of `User`'s validations. A legacy row that fails a validation added later would produce a 500 when the style is toggled. I found no evidence of such rows: `vtes_development` has 0 users, according to T12.

## Edge Cases

- [x] USA-46: a deck where every line is unresolved creates no deck and no origin.
- [x] USA-47: the origin cascades with the deck.
- [x] USA-48: an empty profile stays neutral.
- [x] USA-49: invalid filters fall back to the defaults.
- [x] Invalid page on PATCH (`0`, `-1`, `abc`) is dropped (`deck_suggestions_controller_test.rb:328`).
- [x] A name that starts with `--` is never emptied (`text_import_test.rb:138`).
- [ ] Re-import of a pruned source does not relink the badge (L2, spec precision).

## Code Quality

| Principle | Status |
| --------- | ------ |
| Minimum code | ✅ (a 7-line controller, an 18-line helper, a 13-line model, an 8-line Stimulus controller) |
| Surgical changes | ✅ (diff limited to the 12 app/config files of the scope) |
| No scope creep | ✅ (no `//` comments, no "dismiss badge" action, no `style=`) |
| Matches patterns | ✅ (`Current.user.decks.find`, `see_other`, i18n `_html`, `assert_queries_count`, `with_production_error_pages`) |
| Spec-anchored outcome check | ✅ (exact texts for USA-07/16/45/55, counts 2/3, 303, 422, 404) |
| Per-layer coverage (domain 1:1; routes happy, edge and error) | ✅ (PATCH: happy 303, edge invalid page, errors 404/422/login) |
| Every test maps to a requirement | ✅ (the new tests name a USA, SUG or STY ID; the query test in `decks_controller_test.rb:152` maps to `tasks.md:418`) |
| Documented guidelines | `coverage-matrix.md`, `dimensionar-gate-de-testes`, AD-014 ✅ |

## Not Covered (residual, AD-014)

- The Stimulus auto-submit when the style changes (`auto_submit_controller.js`). Only the fallback `noscript` button and the form markup are tested.
- The tooltip on touch devices (Q6 risk accepted).
- Visible focus and contrast of the "⚠" icon. These need a manual check in a browser against a disposable database.

## Requirement Traceability Update

I left `spec.md` unchanged: the deliverable is only this file. The proposed update:

| Requirement | Previous Status | New Status |
| ----------- | --------------- | ---------- |
| USA-01..21, USA-38..56 (40 IDs) | Implemented | ✅ Verified |

## Summary

**Overall:** ✅ Ready for closure, which still requires the user's named approval. Push, MR and merge need separate authorization.

**Spec-anchored check:** 40/40 acceptance criteria match the outcome in the spec, with 1 spec-precision point (L2).

**Sensor:** 13/13 mutants killed (P0-full).

**Gate:** N3 `bin/ci`, 925 runs, 0 failures, 0 errors, 0 skips, EXIT=0. Schema matches the migrations, and the migrations are reversible.

**Issues found:** 4 Low findings (L1–L4) and no blockers.

**Next steps:** at closure, decide on L2 and L3 and optionally update the `tasks.md` lines (L1). Closure and merge depend on the user.

---

## Retest of the L1 and L3 fixes (2026-11-30)

**Verifier:** usa-Validador-2.
**Commits under test:** `ed50ef4` (test) and `090e305` (docs), on top of `e244604`. Final HEAD is `090e305`.
**Result**: PASS. L1 and L3 are closed; L2 and L4 stay open, unchanged.

**Scope:** `git diff --stat b885dc4..090e305` lists only 4 files, none of them app code, migrations or schema:

- `test/models/deck/suggestions_test.rb` (+55)
- `.specs/STATE.md`
- `.specs/features/usability-adjustments/tasks.md`
- `.specs/features/usability-adjustments/validation.md` (committed in `e244604`)

### Gate

```text
Gate: retest antes do merge | HEAD 090e305 | nível exigido N3 | executado N3 (sem modo dual)
bin/ci: 926 runs, 5327 assertions, 0 failures, 0 errors, 0 skips — EXIT=0
rubocop 217 files no offenses | bundler-audit ok | importmap audit ok | brakeman No warnings | seeds ok
```

- **Level:** the change is only tests and docs, so N2 would be enough for this delivery on its own. It precedes the merge, so `dimensionar-gate-de-testes` requires N3 on the final HEAD.
- **Count:** 926 runs = 925 + 1, the new test.
- **Safe execution:**
  - Every run was under `flock /tmp/vtes-test-db.lock`, with `RAILS_ENV=test` and `PARALLEL_WORKERS=2`.
  - The SHA and `git status --porcelain` were identical before and after.
  - I made no edits in the tree under test.
  - `vtes_development` was not touched.

### L3: query bound on the default path

The new test is at `test/models/deck/suggestions_test.rb:727`. It turns the query cache off with `ActiveRecord::Base.uncached` and uses the default filters, with `legal_groups` asserted to be `"1"`.

It checks that the number of round trips stays the same between two scenarios, with the style preference both off and on:

- small: 2 candidates, no other pairs;
- large: 50 records per page, each with 3 other pairs, and an illegal-group crypt card filtered out.

With the preference off, the profile is never read.

**Discrimination check:** I applied the mutants in a temporary worktree outside this tree (`git worktree add --detach` in the scratchpad), not in this tree. I restored each one with `git checkout -- .` and removed the worktree with `remove --force` and `prune`. `git worktree list` is back to 2 entries, and I did not use `git stash`.

The baseline was 55 runs, 0 failures.

| # | Mutant | Killed by | Result |
| - | ------ | --------- | ------ |
| R1 | `current_crypt_groups` without memoization: one deck read per catalog crypt group, on the default path only | **only** `suggestions_test.rb:727` (assertion `:767`) | ✅ 1 failure |
| R2 | N+1 on the pair seeds (`Card.find(seed_id)` per pair) | `:727` plus the existing tests `:145`, `:225`, `:272`, `:681` | ✅ 6 failures |

R1 escapes every earlier test. This shows that the new test closes exactly the L3 gap. **L3 closed.**

### L1: references in `tasks.md`

I spot-checked these updated references at HEAD `090e305`. Each one points to the right test or line:

- `db/schema.rb:343` and `:13`
- `suggestions_test.rb`: `:108`, `:116`, `:539`, `:556`, `:577`, `:681`, `:727`
- `deck_suggestions_controller_test.rb`: `:221`, `:254`, `:258`, `:271`, `:281`, `:301`, `:328`, `:339`, `:358`, `:380`

The earlier citations (`:389/:399/:407/:467/:477/:488/:272`) did not move, because the new test was added at the end of the file. **L1 closed.**

### Status after the retest

- **Findings:** 0 Critical, 0 High, 0 Medium.
- **Low:** L1 and L3 are closed. L2 (spec precision, badge after re-import) and L4 (process) remain, unchanged and non-blocking.
- **Residual gaps (AD-014):** the same as above.
- **Terminals closed:**
  - `term_8586bc88-d8f3-44dd-9215-f510adb9fa94` (sensor)
  - `term_20ad8f77-bcd9-45de-960b-0f0cd5d09b02` (`bin/ci`)
