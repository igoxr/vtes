# assistant-attachments proofs

**HEAD**: 11d5602
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 45 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| C2 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| C3 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| C4 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| ATT-01 | `run all` | pass |
| ATT-02 | `run all` | pass |
| ATT-03 | `run all` | pass |
| ATT-04 | `run all` | pass |
| ATT-05 | `run all` | pass |
| ATT-06 | `run all` | pass |
| ATT-07 | `run all` | pass |
| ATT-08 | `run all` | pass |
| ATT-09 | `run all` | pass |
| ATT-10 | `run all` | pass |
| ATT-34 | `run all` | pass |
| ATT-11 | `run all` | pass |
| ATT-12 | `run all` | pass |
| ATT-13 | `run all` | pass |
| ATT-14 | `run all` | pass |
| ATT-15 | `run all` | pass |
| ATT-16 | `run all` | pass |
| ATT-17 | `run all` | pass |
| ATT-18 | `run all` | pass |
| ATT-19 | `run all` | pass |
| ATT-20 | `run all` | pass |
| ATT-21 | `run all` | pass |
| ATT-22 | `run all` | pass |
| ATT-28 | `run all` | pass |
| ATT-29 | `run all` | pass |
| ATT-32 | `run all` | pass |
| ATT-23 | `run all` | pass |
| ATT-30 | `run all` | pass |
| ATT-33 | `run all` | pass |
| ATT-31 | `run all` | pass |
| ATT-24 | `run all` | pass |
| ATT-25 | `run all` | pass |
| ATT-26 | `run all` | pass |
| ATT-27 | `run all` | pass |
| Build | `bin/rails dartsass:build` | pass |
| Build | `bin/rubocop` | pass |
| Build | `bin/bundler-audit` | pass |
| Build | `bin/importmap audit` | pass |
| Build | `bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error` | pass |
| Build | `bin/rails test` | pass |
| Build | `env RAILS_ENV=test bin/rails db:seed:replant` | pass |

## Output

`Run all` - exit 0

```
Assistant::ExcerptsTest# ATT-12_never_calls_the_embedding_model = 0.00 s = .
Assistant::ExcerptsTest# ATT-11_cuts_whole_lines_into_excerpts_of_up_to_600_characters_with_their_line_ranges = 0.00 s = .
Assistant::ExcerptsTest# ATT-13_a_file_of_one_excerpt_is_sent_once,_and_no_room_for_both_ends_gives_nothing = 0.00 s = .
Assistant::ExcerptsTest# ATT-33_shows_the_recorded_lines_even_when_today's_cut_differs = 0.00 s = .
Assistant::ExcerptsTest# ATT-12_ranks_by_the_words_of_the_question_and_of_the_English_query,_ignoring_case_and_accents = 0.00 s = .
Assistant::ExcerptsTest# ATT-14_with_no_matching_word_sends_excerpts_from_along_the_file = 0.00 s = .
Assistant::AnswersTest# AST-18_refuses_a_rules_question_with_no_passage,_without_asking_the_model_to_answer = 0.07 s = .
Assistant::ExcerptsTest# ATT-11_slices_a_line_longer_than_an_excerpt_and_keeps_its_line_number = 0.00 s = .
Assistant::ExcerptsTest# ATT-13_sends_the_first_and_the_last_excerpt_and_as_many_others_as_fit,_in_line_order = 0.00 s = .
Assistant::GoldenSetTest# AST-60_reports_the_metrics_over_the_provider_and_lists_what_got_worse_since_the_last_run = 0.06 s = .
Assistant::GoldenSetTest# AST-60_reports_a_failing_provider_by_question = 0.03 s = .
Assistant::GoldenSetTest# AST-59_the_conversation_golden_set_routes,_refuses,_cites,_labels_authority_and_changes_no_deck = 0.24 s = .

Finished in 7.110044s, 19.6905 runs/s, 117.7208 assertions/s.
140 runs, 837 assertions, 0 failures, 0 errors, 0 skips
```
