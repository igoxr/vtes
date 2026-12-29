# assistant-chat proofs

**HEAD**: d8added
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 69 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| AST-01 | `run all` | pass |
| AST-02 | `run all` | pass |
| AST-03 | `run all` | pass |
| AST-04 | `run all` | pass |
| AST-05 | `run all` | pass |
| AST-06 | `run all` | pass |
| AST-07 | `run all` | pass |
| AST-08 | `run all` | pass |
| AST-09 | `run all` | pass |
| AST-10 | `run all` | pass |
| AST-11 | `run all` | pass |
| AST-12 | `run all` | pass |
| AST-13 | `run all` | pass |
| AST-14 | `run all` | pass |
| AST-15 | `run all` | pass |
| AST-16 | `run all` | pass |
| AST-17 | `run all` | pass |
| AST-18 | `run all` | pass |
| AST-19 | `run all` | pass |
| AST-20 | `run all` | pass |
| AST-21 | `run all` | pass |
| AST-22 | `run all` | pass |
| AST-23 | `run all` | pass |
| AST-24 | `run all` | pass |
| AST-25 | `run all` | pass |
| AST-26 | `run all` | pass |
| AST-27 | `run all` | pass |
| AST-28 | `run all` | pass |
| AST-29 | `run all` | pass |
| AST-30 | `run all` | pass |
| AST-31 | `run all` | pass |
| AST-32 | `run all` | pass |
| AST-33 | `run all` | pass |
| AST-34 | `run all` | pass |
| AST-35 | `run all` | pass |
| AST-36 | `run all` | pass |
| AST-37 | `run all` | pass |
| AST-38 | `run all` | pass |
| AST-39 | `run all` | pass |
| AST-40 | `run all` | pass |
| AST-41 | `run all` | pass |
| AST-42 | `run all` | pass |
| AST-43 | `run all` | pass |
| AST-44 | `run all` | pass |
| AST-45 | `run all` | pass |
| AST-46 | `run all` | pass |
| AST-47 | `run all` | pass |
| AST-48 | `run all` | pass |
| AST-49 | `run all` | pass |
| AST-50 | `run all` | pass |
| AST-51 | `run all` | pass |
| AST-52 | `run all` | pass |
| AST-53 | `run all` | pass |
| AST-54 | `run all` | pass |
| AST-55 | `run all` | pass |
| AST-56 | `run all` | pass |
| AST-57 | `run all` | pass |
| AST-61 | `run all` | pass |
| AST-62 | `run all` | pass |
| AST-63 | `run all` | pass |
| AST-64 | `run all` | pass |
| AST-65 | `run all` | pass |
| AST-66 | `run all` | pass |
| AST-67 | `run all` | pass |
| AST-68 | `run all` | pass |
| AST-58 | `run all` | pass |
| AST-59 | `run all` | pass |
| AST-60 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test P` | pass |

## Output

`Run all` - exit 0

```
Assistant::ProviderTest# AST-46_says_the_assistant_is_unavailable_and_takes_no_quota_when_the_local_provider_is_off = 0.02 s = .
Assistant::ProviderTest# AST-40_refuses_when_the_provider_of_the_key_was_deactivated,_and_never_changes_provider = 0.04 s = .
Assistant::ProviderTest# AST-39_puts_only_the_question_id_in_the_job = 0.02 s = .
Assistant::ProviderTest# AST-37_leaves_a_remote_model_room_to_think_while_classifying,_and_forgets_an_old_error = 0.05 s = .
Assistant::ProviderTest# AST-33_answers_through_the_local_model,_with_no_credential,_whoever_has_no_active_key = 0.04 s = .
Assistant::ProviderTest# AST-37_sends_the_questions_of_whoever_has_a_key_to_that_provider_and_model = 0.05 s = .
Assistant::ProviderTest# AST-45_takes_the_address_and_model_of_the_local_provider_from_the_environment = 0.02 s = .
Ai::EmbeddingsTest# LLM-06_documents_and_queries_are_embedded_by_the_single_configured_model = 0.00 s = .
Ai::EmbeddingsTest# VIN-01_a_failing_or_malformed_provider_answer_is_one_error_class = 0.00 s = .
Ai::EmbeddingsTest# VIN-02_the_test_environment_uses_the_fake,_which_needs_no_network = 0.00 s = .
Ai::EmbeddingsTest# VIN-01_the_configured_adapter_answers_the_calls,_with_the_same_interface = 0.00 s = .
Assistant::ConversationsTest# AST-07_another_user's_conversation_and_deck_are_not_found = 0.90 s = .

Finished in 6.911416s, 13.4560 runs/s, 77.6975 assertions/s.
93 runs, 537 assertions, 0 failures, 0 errors, 0 skips
```
