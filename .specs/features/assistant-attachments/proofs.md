# assistant-attachments proofs

**HEAD**: 69b35a4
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
AssistantAttachmentsTest# ATT-25_neither_the_content_nor_the_file_name_reaches_the_logs_or_the_job = 0.02 s = .
AssistantAttachmentsTest# ATT-32_with_a_file_and_nothing_in_the_base,_a_strict_or_unknown_intent_still_asks_the_model = 0.04 s = .
Assistant::ConversationsTest# AST-03_the_owner's_deck_page_opens_a_conversation_linked_to_that_deck = 0.11 s = .
Assistant::ConversationsTest# AST-02_lists_the_user's_conversations_newest_first,_with_the_field_and_the_empty_text = 0.09 s = .
Assistant::ConversationsTest# AST-06_refuses_a_second_question_while_one_is_pending = 0.04 s = .
Assistant::ConversationsTest# AST-08_deleting_a_conversation_removes_its_questions_and_keeps_the_daily_count = 0.06 s = .
Assistant::ConversationsTest# AST-03_the_button_is_not_offered_to_who_does_not_own_the_deck = 0.03 s = .
Assistant::ConversationsTest# AST-10_a_conversation_outlives_its_deck_and_says_it_is_gone = 0.07 s = .
Assistant::ConversationsTest# AST-05_refuses_a_blank_or_too_long_question,_keeping_the_text_and_the_quota = 0.05 s = .
Assistant::ConversationsTest# AST-01_a_visitor_is_sent_to_sign-in_from_every_assistant_page_and_action = 0.03 s = .
Assistant::ConversationsTest# AST-04_stores_the_question,_queues_a_job_with_ids_only_and_replaces_the_waiting_state = 0.09 s = .
Assistant::ConversationsTest# AST-07_another_user's_conversation_and_deck_are_not_found = 0.39 s = .

Finished in 5.813931s, 24.0801 runs/s, 143.6206 assertions/s.
140 runs, 835 assertions, 0 failures, 0 errors, 0 skips
```
