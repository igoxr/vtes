# strategy-user-decks proofs

**HEAD**: c877311
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 8 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| STRAT-25 | `run all` | pass |
| STRAT-27 | `run all` | pass |
| STRAT-28 | `run all` | pass |
| STRAT-30 | `run all` | pass |
| STRAT-31 | `run all` | pass |
| STRAT-32 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
DeckCardTest# add_creates_a_line_for_a_new_card = 0.01 s = .
DeckCardTest# add_moves_the_deck's_updated_at = 0.01 s = .
DeckCardTest# add_accepts_a_sum_of_exactly_999 = 0.01 s = .
DeckCardTest# a_second_line_of_the_same_card_in_the_deck_is_a_validation_error_with_a_pt-BR_message = 0.01 s = .
DeckCardTest# add_rejects_a_sum_past_999_and_keeps_the_stored_quantity = 0.01 s = .
DeckCardTest# accepts_the_quantity_limits = 0.01 s = .
DeckCardTest# add_locks_the_deck_row_inside_a_transaction = 0.01 s = .
DeckCardTest# deleting_a_card_held_by_a_line_raises_a_foreign_key_error = 0.01 s = .
DeckCardTest# rejects_a_quantity_out_of_range_or_not_an_integer = 0.01 s = .
DeckCardTest# save_reports_a_race_on_the_unique_index_as_the_same_validation_error = 0.01 s = .
DeckCardTest# the_same_card_may_be_in_two_decks = 0.01 s = .
DeckCardTest# add_increments_an_existing_line = 0.02 s = .

Finished in 8.710402s, 19.2873 runs/s, 117.2162 assertions/s.
168 runs, 1021 assertions, 0 failures, 0 errors, 0 skips
```
