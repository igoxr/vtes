# assistant-refusal-reasons proofs

**HEAD**: 15c6115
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
Assistant::LimitsTest# AST-48_fails_an_answer_that_arrives_after_the_total_time,_and_AST-51_returns_its_quota = 0.03 s = .
Assistant::LimitsTest# AST-57_purges_old_questions_and_the_conversations_left_empty = 0.07 s = .
Assistant::LimitsTest# AST-49_counts_the_day_in_the_default_zone_when_the_configured_one_does_not_exist = 0.00 s = .
Assistant::LimitsTest# AST-53_counts_the_tokens_of_an_answer_that_was_cut = 0.03 s = .
Assistant::LimitsTest# AST-48_counts_the_total_time_from_the_start_of_the_job,_across_calls = 0.02 s = .
Assistant::LimitsTest# AST-52_runs_on_its_own_queue,_with_its_own_worker = 0.01 s = .
Assistant::LimitsTest# AST-54_writes_no_question_or_answer_text_to_the_log = 0.05 s = .
Assistant::LimitsTest# AST-51_gives_the_quota_back_exactly_once = 0.04 s = .
Assistant::LimitsTest# AST-49_refuses_past_the_daily_limit_of_the_configured_zone,_saying_the_limit = 0.04 s = .
Assistant::GoldenSetTest# AST-60_reports_a_failing_provider_by_question = 0.03 s = .
Assistant::GoldenSetTest# AST-60_reports_the_metrics_over_the_provider_and_lists_what_got_worse_since_the_last_run = 0.07 s = .
Assistant::GoldenSetTest# AST-59_the_conversation_golden_set_routes,_refuses,_cites,_labels_authority_and_changes_no_deck = 0.25 s = .

Finished in 6.310779s, 17.9059 runs/s, 112.1890 assertions/s.
113 runs, 708 assertions, 0 failures, 0 errors, 0 skips
```
