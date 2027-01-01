# assistant-debug-query proofs

**HEAD**: bd71c82
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 8 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| ATT-25 | `run all` | pass |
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

AssistantAttachmentsTest# ATT-25_debug_a_failed_question_stores_the_model's_query_without_logging_it = 1.22 s = .
AssistantAttachmentsTest# ATT-25_neither_the_content_nor_the_file_name_reaches_the_logs_or_the_job = 0.10 s = .
AssistantAttachmentsTest# ATT-25_(consulta)_the_search's_SQL_log_carries_none_of_the_model's_query = 0.21 s = .
AssistantAttachmentsTest# ATT-29_a_later_question_reads_the_newest_file_of_its_own_conversation = 1.54 s = .
AssistantAttachmentsTest# ATT-32_a_rules_or_ruling_question_with_nothing_in_the_base_is_still_refused_without_asking = 0.13 s = .
AssistantAttachmentsTest# ATT-32_with_a_file_and_nothing_in_the_base,_a_strict_or_unknown_intent_still_asks_the_model = 0.16 s = .
AssistantAttachmentsTest# ATT-25_the_diagnostic_and_the_logs_of_an_answered_or_failed_question_carry_counts_only = 0.13 s = .
AssistantAttachmentsTest# ATT-25_a_NUL_in_the_model's_reply_is_dropped,_so_the_database_never_quotes_the_text_in_a_log = 0.08 s = .
AssistantAttachmentsTest# ATT-02_a_file_sent_with_the_question_is_stored_with_it_and_named_on_the_page = 0.42 s = .
AssistantAttachmentsTest# ATT-25_debug_the_SQL_log_of_an_answered_question_carries_none_of_the_reply's_text = 0.15 s = .
AssistantAttachmentsTest# ATT-24_another_user's_conversation_is_not_found_and_their_file_is_never_read = 0.71 s = .

Finished in 2.906406s, 3.7847 runs/s, 19.6119 assertions/s.
11 runs, 57 assertions, 0 failures, 0 errors, 0 skips
```
