# assistant-chat proofs

**HEAD**: 939dc12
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
Assistant::CredentialsTest# AST-39_keeps_the_key_out_of_logs,_logged_parameters_and_serialized_output = 0.04 s = .
Assistant::CredentialsTest# AST-38_says_what_is_sent_to_the_provider_and_that_it_may_be_charged = 0.04 s = .
Admin::LlmTest# AST-44_keeps_the_default_provider_and_any_provider_with_models_or_keys = 0.13 s = .
Admin::LlmTest# AST-43_refuses_a_compatible_provider_without_URL,_one_without_https_and_a_repeated_model_slug = 0.17 s = .
Admin::LlmTest# AST-42_an_admin_creates,_edits_and_deactivates_providers_and_models,_and_only_active_ones_are_offered = 0.15 s = .
Assistant::AnswerJobTest# AST-58_the_test_environment_uses_the_fake_chat_and_embedding_adapters = 0.01 s = .
Admin::LlmTest# AST-47_refuses_whoever_is_not_an_admin_and_shows_no_key_to_the_admin = 0.08 s = .
Assistant::AnswerJobTest# AST-11_an_unknown_intent_takes_the_strict_path_and_a_blank_query_falls_back_to_the_question = 0.04 s = .
Assistant::AnswerJobTest# AST-11_classifies_the_question_and_searches_with_a_standalone_query_before_generating = 0.04 s = .
Assistant::AnswerJobTest# AST-55_keeps_the_assistant_records_in_PostgreSQL_alone = 0.04 s = .
Assistant::AnswerJobTest# AST-09_a_job_for_a_deleted_or_already_failed_question_writes_nothing = 0.09 s = .
Assistant::ApplyProposalTest# AST-66_two_confirmations_at_the_same_time_apply_once = 0.63 s = .

Finished in 6.865988s, 14.2733 runs/s, 79.9594 assertions/s.
98 runs, 549 assertions, 0 failures, 0 errors, 0 skips
```
