# assistant-attachments proofs

**HEAD**: 63f53d5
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
Assistant::LimitsTest# AST-51_gives_the_quota_back_exactly_once = 0.04 s = .
Assistant::LimitsTest# AST-53_records_how_a_completed_and_a_failed_question_were_produced = 0.07 s = .
Assistant::LimitsTest# AST-52_runs_on_its_own_queue,_with_its_own_worker = 0.00 s = .
Assistant::LimitsTest# AST-48_fails_an_answer_that_arrives_after_the_total_time,_and_AST-51_returns_its_quota = 0.03 s = .
Assistant::LimitsTest# AST-50_fails_what_waited_too_long_in_the_queue_or_ran_past_its_time = 0.04 s = .
Assistant::LimitsTest# AST-49_counts_the_day_in_the_default_zone_when_the_configured_one_does_not_exist = 0.00 s = .
Assistant::LimitsTest# AST-54_writes_no_question_or_answer_text_to_the_log = 0.05 s = .
Assistant::LimitsTest# AST-48_counts_the_total_time_from_the_start_of_the_job,_across_calls = 0.02 s = .
Assistant::LimitsTest# AST-49_refuses_past_the_daily_limit_of_the_configured_zone,_saying_the_limit = 0.05 s = .
Assistant::GoldenSetTest# AST-60_reports_a_failing_provider_by_question = 0.03 s = .
Assistant::GoldenSetTest# AST-60_reports_the_metrics_over_the_provider_and_lists_what_got_worse_since_the_last_run = 0.06 s = .
Assistant::GoldenSetTest# AST-59_the_conversation_golden_set_routes,_refuses,_cites,_labels_authority_and_changes_no_deck = 0.24 s = .

Finished in 6.727775s, 21.2552 runs/s, 126.7878 assertions/s.
143 runs, 853 assertions, 0 failures, 0 errors, 0 skips
```
