# assistant-attachments proofs

**HEAD**: 0e9494e
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 7 pass, 38 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `visita no navegador, banco descartável` | **fail** |
| C2 | `visita no navegador, banco descartável` | **fail** |
| C3 | `visita no navegador, banco descartável` | **fail** |
| C4 | `visita no navegador, banco descartável` | **fail** |
| ATT-01 | `check C1` | **C1 not green** |
| ATT-02 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-03 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-04 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-05 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-06 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-07 | `check C2` | **C2 not green** |
| ATT-08 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-09 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-10 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-34 | `check C4` | **C4 not green** |
| ATT-11 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-12 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-13 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-14 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-15 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-16 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-17 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-18 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-19 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-20 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-21 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-22 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-28 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-29 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-32 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-23 | `check C3` | **C3 not green** |
| ATT-30 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-33 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-31 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-24 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-25 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-26 | `(none)` | **no test names it** - name a test after the requirement |
| ATT-27 | `(none)` | **no test names it** - name a test after the requirement |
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
Assistant::UploadTest#test_ATT-06_refuses_a_value_that_is_not_an_uploaded_file = 0.00 s = .
Assistant::UploadTest#test_ATT-05_refuses_what_is_not_readable_text = 0.00 s = .
Assistant::UploadTest#test_ATT-05_a_name_with_NUL_or_bad_bytes_is_cleaned_instead_of_failing = 0.00 s = .
Assistant::LimitsControllerTest#test_AST-50_fails_a_stale_question_when_the_page_reads_it = 0.04 s = .
Assistant::UploadTest#test_ATT-08_drops_the_BOM_and_turns_every_line_break_into_\n = 0.00 s = .
Assistant::ContextTest#test_ATT-16_sends_excerpts_only_as_data,_without_the_file_name,_and_never_to_the_classification = 0.03 s = .
Assistant::ContextTest#test_AST-22_asks_for_pt-BR_keeping_card_names_and_game_terms_in_English = 0.00 s = .
Assistant::ContextTest#test_AST-21_sends_data_only_inside_the_delimiters,_with_the_delimiters_neutralised = 0.05 s = .
Assistant::ContextTest#test_ATT-17_gives_the_excerpts_their_own_A_ids_and_tells_the_model_they_are_the_user's_report = 0.03 s = .
Assistant::ContextTest#test_ATT-28_fails_for_lack_of_room,_and_returns_the_quota,_when_the_two_ends_do_not_fit_in_the_reserve = 0.03 s = .
Assistant::ContextTest#test_ATT-22_reads_up_to_12000_characters_locally_with_a_file,_half_for_it,_cutting_the_base_from_the_last = 0.04 s = .
Assistant::ContextTest#test_ATT-22_with_the_user's_own_key_the_limit_stays_at_16000 = 0.07 s = .

Finished in 6.523984s, 21.4593 runs/s, 127.9893 assertions/s.
140 runs, 835 assertions, 0 failures, 0 errors, 0 skips
```

`visita no navegador, banco descartável` - exit 127

```
/usr/bin/bash: line 1: visita: command not found
```
