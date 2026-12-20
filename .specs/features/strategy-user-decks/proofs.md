# strategy-user-decks proofs

**HEAD**: 0831b25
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
DeckStrategiesControllerTest# STRAT-28_an_ineligible_deck_loses_its_automatic_category,_hides_a_kept_correction_and_lists_the_violations_and_banned_cards = 0.10 s = .
DeckStrategiesControllerTest# STRAT-32_a_card_banned_after_the_last_classification_blocks_the_correction = 0.09 s = .
DeckStrategiesControllerTest# STRAT-30_the_deck_list_has_no_category_filter_or_column = 0.08 s = .
DeckStrategiesControllerTest# STRAT-32_another_user_and_a_visitor_cannot_correct_or_remove,_and_nothing_is_written = 0.23 s = .
DeckStrategiesControllerTest# STRAT-28_another_user_gets_not_found_and_a_visitor_is_sent_to_sign_in,_with_nothing_written = 0.15 s = .
DeckStrategiesControllerTest# STRAT-32_an_ineligible_deck_refuses_correction_and_removal_with_422_and_the_violations,_writing_nothing = 0.11 s = .
DeckStrategiesControllerTest# STRAT-30_a_deck_never_classified_shows_no_category_and_offers_the_owner_Identificar_estratégia = 0.08 s = .
DeckStrategiesControllerTest# STRAT-30_a_visitor_and_another_user_read_the_category_of_a_public_deck_without_owner_controls;_a_private_deck_is_not_found = 0.16 s = .
DeckStrategiesControllerTest# STRAT-28_the_owner's_Identificar_estratégia_classifies_an_eligible_deck_with_the_active_configuration = 0.12 s = .
DeckStrategiesControllerTest# STRAT-32_a_suspended_correction_resumes_when_the_deck_is_eligible_again = 0.12 s = .
DeckStrategiesControllerTest# STRAT-30_the_owner_sees_the_category_of_a_private_deck_in_its_own_section,_apart_from_the_lines = 0.07 s = .
DeckStrategiesControllerTest# STRAT-32_the_owner_corrects,_changes_and_removes_the_category_with_an_audit_per_change = 0.13 s = .

Finished in 7.608692s, 21.8172 runs/s, 133.2686 assertions/s.
166 runs, 1014 assertions, 0 failures, 0 errors, 0 skips
```
