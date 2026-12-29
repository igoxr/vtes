# assistant-refusal-reasons proofs

**HEAD**: 4c4b814
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 14 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| RSN-01 | `run all` | pass |
| RSN-02 | `run all` | pass |
| RSN-03 | `run all` | pass |
| RSN-04 | `run all` | pass |
| RSN-05 | `run all` | pass |
| RSN-06 | `run all` | pass |
| RSN-07 | `run all` | pass |
| RSN-08 | `run all` | pass |
| RSN-09 | `run all` | pass |
| RSN-10 | `run all` | pass |
| RSN-11 | `run all` | pass |
| RSN-12 | `run all` | pass |
| RSN-13 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vte` | pass |

## Output

`Run all` - exit 0

```
Assistant::AnswerJobTest# AST-11_an_unknown_intent_takes_the_strict_path_and_a_blank_query_falls_back_to_the_question = 0.03 s = .
Assistant::LimitsControllerTest# AST-50_fails_a_stale_question_when_the_page_reads_it = 0.07 s = .
Assistant::LimitsControllerTest# AST-49_tells_the_limit_and_keeps_the_card_search_available = 0.16 s = .
Assistant::DeckContextTest# AST-28_links_a_suggested_card_to_its_catalog_page = 0.14 s = .
Assistant::DeckContextTest# AST-31_fails_before_the_model_when_the_deck_alone_does_not_fit = 0.14 s = .
Assistant::DeckContextTest# AST-25_asking_about_a_deck_changes_no_deck_and_no_collection = 0.14 s = .
Assistant::DeckContextTest# AST-26_states_no_odds_for_a_section_smaller_than_its_opening_draw = 0.10 s = .
Assistant::DeckContextTest# AST-27_sends_no_account_data,_no_deck_name_and_no_other_deck = 0.14 s = .
Assistant::DeckContextTest# AST-31_drops_history_first,_then_the_lowest_passages,_never_the_deck = 0.15 s = .
Assistant::DeckContextTest# AST-29_removes_a_suggestion_the_catalog_does_not_resolve_or_that_is_retired = 0.13 s = .
Assistant::DeckContextTest# AST-26_gives_the_model_format,_lines,_validation,_strategy,_statistics_and_draw_odds = 0.12 s = .
Assistant::DeckContextTest# AST-30_flags_a_banned_suggestion = 0.12 s = .

Finished in 7.321435s, 15.4341 runs/s, 97.1121 assertions/s.
113 runs, 711 assertions, 0 failures, 0 errors, 0 skips
```
