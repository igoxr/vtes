# Strategy User Decks verification

verified_sha: 6b6d9bdcec370f7918fae85549c26f45a7de4f15
**Verdict**: FAIL
**Proofs**: `proofs.md` at 0831b25
**Verifier**: independent sub-agent (author != verifier)

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| Two concurrent writes to different lines of the same deck leave a stale category (STRAT-27, STRAT-31; design "Escrita de linhas do deck do usuário": "na mesma transação/lock"). `DeckCardsController#update` (`line.update`) and `#destroy` (`destroy!`) do not lock the deck row. `belongs_to :deck, touch: true` touches at commit (`touch_later`). So each transaction classifies lines it read before the other one committed. | Throwaway test outside the repo, at HEAD, with real commits in the test DB under the flock: deck with crypt 12, bleed 20 and filler 38 (library 58, `ineligible`). Two threads ran the real `DeckCard#update!`: filler 38→39 and bleed 20→21. A prepended barrier on `Deck::StrategyClassification#call` only ordered the two reads before either commit; the classification logic was untouched. Result: library 60, `Deck::Legality#legal?` true, stored `strategy_state=ineligible`, so the category stays hidden (expected `classified`). The probe left no residue. | Take the deck row lock before reading the lines: `lock!` or `with_lock` on the deck inside `Deck#reclassify_strategy!` (or around update/destroy, as `DeckCard.add` and `replace_lines!` already do). Turn the probe into a test. | 9960d2f: `DeckCard` `before_save`/`before_destroy` lock the deck row (`SELECT ... FOR UPDATE`) before writing the line; regression tests `STRAT-27 two concurrent line updates ...` and `STRAT-27 a concurrent add and line removal ...` in `test/models/deck/strategy_classification_test.rb` (real commits, two threads; red without the lock, green with it, no residue) |

## Notes

- Line write paths checked against STRAT-27:
  - Covered: `DeckCard.add` (after_save, under the deck lock), quantity change and line removal (after_save/after_destroy), text import confirm and TWDA copy (`replace_lines!`, under the lock).
  - Collection import writes only `collection_items`.
  - Deck deletion removes the lines with the deck. Correction audits go with it through `on_delete: :cascade`, so that deck's audit trail is lost.
  - Card deletion by the catalog prune is blocked by `deck_cards.card_id` `on_delete: :restrict`.
  - A catalog reimport that changes `banned` or `crypt_group` writes no lines. The shown category stays until the next save or the button (Q25/N8). Correction re-checks eligibility, as tested.
- Authorization:
  - `DeckStrategiesController` finds the deck only through `Current.user.decks`, so a public deck gives a non-owner 404.
  - Correction on an ineligible, or eligible but `pending`, deck is a 422 and writes nothing.
  - The category appears only in `decks/_strategy` (detail). The deck list has no column or filter.
- `remove!` restores the stored automatic value, not a fresh classification under the current config. This is consistent with STRAT-24/N8.
- `db/schema.rb` carries dump-format churn in check constraints of unrelated tables (`collection_imports`, `collection_items`, `twda_deck_cards`). There is no behavior change.
- `tasks.md` changed in 6b6d9bd, after the proofs at 0831b25 (the `Dispatched` line). `validate_verification.py` reports "proofs.md was written at 0831b25 and .specs/features/strategy-user-decks/tasks.md changed since - run check_proofs.py again". The fix pass reruns `check_proofs.py` anyway.
- The new FKs `decks.auto_strategy_id` and `decks.corrected_strategy_id`, both `on_delete: :restrict`, cannot cause a 500 from the admin. `Admin::StrategiesController` has no `destroy`, and strategies are only deactivated (STRAT-23).

## Gate

Gate: feature strategy-user-decks (last of the demand) | base of the feature 962c185, of the demand c340cd9 | level required N3 | executed N3 at 6b6d9bd (single mode)
- `RAILS_ENV=test bin/rails zeitwerk:check` + `bin/ci` under `flock /tmp/vtes-test-db.lock`, `PARALLEL_WORKERS=2`, `PGHOST=/var/run/postgresql`.
- Result: 1379 runs, 10990 assertions, 0 failures, 0 errors, 0 skips; style, security, Sass and seeds green; EXIT=0.
- SHA and `git status` were the same before and after the run.

Not covered: browser walk of the deck page (no capture binds); concurrency of `DeckCard.add` against update/destroy beyond the probe above.
