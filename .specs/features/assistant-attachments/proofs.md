# assistant-attachments proofs

**HEAD**: 5f2f29e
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
Assistant::AttachmentTest# ATT-26_the_database_removes_the_attachment_with_its_conversation,_with_no_callback = 0.02 s = .
Assistant::AttachmentTest# ATT-27_the_retention_purge_removes_the_attachment_with_its_question,_keeping_newer_ones = 0.03 s = .
Assistant::AttachmentTest# ATT-15_an_attachment_never_becomes_part_of_the_shared_knowledge_base = 0.05 s = .
AssistantAttachmentsTest# ATT-25_neither_the_content_nor_the_file_name_reaches_the_logs_or_the_job = 0.02 s = .
Assistant::LimitsControllerTest# AST-49_tells_the_limit_and_keeps_the_card_search_available = 0.17 s = .
AssistantAttachmentsTest# ATT-25_a_NUL_in_the_model's_reply_is_dropped,_so_the_database_never_quotes_the_text_in_a_log = 0.03 s = .
AssistantAttachmentsTest# ATT-32_a_rules_or_ruling_question_with_nothing_in_the_base_is_still_refused_without_asking = 0.09 s = .
AssistantAttachmentsTest# ATT-29_a_later_question_reads_the_newest_file_of_its_own_conversation = 0.13 s = .
AssistantAttachmentsTest# ATT-24_another_user's_conversation_is_not_found_and_their_file_is_never_read = 0.25 s = .
AssistantAttachmentsTest# ATT-32_with_a_file_and_nothing_in_the_base,_a_strict_or_unknown_intent_still_asks_the_model = 0.06 s = .
AssistantAttachmentsTest# ATT-02_a_file_sent_with_the_question_is_stored_with_it_and_named_on_the_page = 0.04 s = .
AssistantAttachmentsTest# ATT-25_the_diagnostic_and_the_logs_of_an_answered_or_failed_question_carry_counts_only = 0.05 s = .

Finished in 6.609976s, 22.0878 runs/s, 134.0398 assertions/s.
146 runs, 886 assertions, 0 failures, 0 errors, 0 skips
```
