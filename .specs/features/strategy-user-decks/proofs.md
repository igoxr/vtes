# strategy-user-decks proofs

**HEAD**: 27a219b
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
DecksControllerTest# an_empty_deck_lists_the_crypt_and_library_violations_in_pt-BR_(DECK-10) = 0.02 s = .
TwdaDeckCopiesControllerTest# create_builds_a_private_deck_of_the_current_user_with_the_resolved_lines_and_reports_the_omitted_ones_(TWDA-22) = 0.11 s = .
TwdaDeckCopiesControllerTest# create_twice_makes_two_independent_decks = 0.04 s = .
TwdaDeckCopiesControllerTest# new_for_a_deck_with_no_resolved_line_has_the_message_and_no_confirm_button_(TWDA-23) = 0.02 s = .
TwdaDeckCopiesControllerTest# an_unknown_external_id_is_a_404_on_new_and_create = 0.02 s = .
TwdaDeckCopiesControllerTest# create_with_no_resolved_line_is_422,_writes_nothing_and_shows_the_message_(edge_TWDA-23) = 0.03 s = .
TwdaDeckCopiesControllerTest# a_visitor_is_sent_to_the_login_on_new_and_create_and_nothing_is_created_(TWDA-24) = 0.02 s = .
TwdaDeckCopiesControllerTest# STRAT-27_copying_a_TWDA_deck_classifies_the_new_user_deck = 0.08 s = .
TwdaDeckCopiesControllerTest# the_TWDA_deck_page_offers_the_copy_action = 0.03 s = .
TwdaDeckCopiesControllerTest# an_empty-name_deck_is_copied_with_the_pt-BR_fallback_name = 0.03 s = .
TwdaDeckCopiesControllerTest# new_previews_the_copy_and_lists_the_omitted_lines_without_creating_anything_(TWDA-23) = 0.03 s = .
DecksControllerTest# another_user_cannot_edit,_update_or_destroy_a_deck,_private_or_public_(DECK-06) = 0.56 s = .

Finished in 7.308911s, 22.7120 runs/s, 138.7348 assertions/s.
166 runs, 1014 assertions, 0 failures, 0 errors, 0 skips
```
