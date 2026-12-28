# knowledge-ingestion proofs

**HEAD**: 67c6ae4
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 40 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| ING-01 | `run all` | pass |
| ING-02 | `run all` | pass |
| ING-03 | `run all` | pass |
| ING-04 | `run all` | pass |
| ING-05 | `run all` | pass |
| ING-06 | `run all` | pass |
| ING-07 | `run all` | pass |
| ING-08 | `run all` | pass |
| ING-09 | `run all` | pass |
| ING-10 | `run all` | pass |
| ING-11 | `run all` | pass |
| ING-36 | `run all` | pass |
| ING-37 | `run all` | pass |
| ING-12 | `run all` | pass |
| ING-13 | `run all` | pass |
| ING-14 | `run all` | pass |
| ING-15 | `run all` | pass |
| ING-16 | `run all` | pass |
| ING-18 | `run all` | pass |
| ING-19 | `run all` | pass |
| ING-20 | `run all` | pass |
| ING-21 | `run all` | pass |
| ING-23 | `run all` | pass |
| ING-24 | `run all` | pass |
| ING-38 | `run all` | pass |
| ING-39 | `run all` | pass |
| ING-17 | `run all` | pass |
| ING-25 | `run all` | pass |
| ING-26 | `run all` | pass |
| ING-22 | `run all` | pass |
| ING-27 | `run all` | pass |
| ING-28 | `run all` | pass |
| ING-35 | `run all` | pass |
| ING-29 | `run all` | pass |
| ING-30 | `run all` | pass |
| ING-31 | `run all` | pass |
| ING-32 | `run all` | pass |
| ING-33 | `run all` | pass |
| ING-34 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test P` | pass |

## Output

`Run all` - exit 0

```
Knowledge::StackScriptsTest# KNW-20_db-copy_takes_the_target_database_as_argument = 0.04 s = .
Knowledge::StackScriptsTest# KNW-27_no_other_script_downloads_a_model = 0.01 s = .
Retrieval::HybridSearchTest# KNW-06_many_matching_decks_do_not_push_the_official_text_out_of_a_rules_answer = 0.54 s = .
Knowledge::StackScriptsTest# KNW-20_a_failing_dump_loads_nothing = 0.03 s = .
Knowledge::StackScriptsTest# KNW-29_a_target_that_already_has_tables_is_left_unchanged = 0.02 s = .
Knowledge::StackScriptsTest# KNW-26_the_deploy_declares_database_and_Ollama_accessories_with_the_scripts'_images_and_no_published_port = 0.01 s = .
Knowledge::StackScriptsTest# KNW-25_taking_the_stack_down_removes_the_containers_and_keeps_the_volumes = 0.02 s = .
Knowledge::StackScriptsTest# KNW-24_a_missing_secret_stops_the_stack_before_any_container,_and_no_value_is_written_anywhere = 0.12 s = .
Knowledge::StackScriptsTest# ING-27_the_host's_source_folder_path_does_not_reach_the_application = 0.09 s = .
Knowledge::StackScriptsTest# KNW-22_the_application_reads_a_database_password_with_YAML_characters_as_it_is = 0.01 s = .
Knowledge::StackScriptsTest# KNW-22_an_empty_production_database_stops_the_stack_before_the_application_creates_tables = 0.14 s = .
Knowledge::StackScriptsTest# KNW-22_the_stack_starts_database,_Ollama_and_the_application_on_one_network_with_named_volumes = 0.08 s = .

Finished in 19.607453s, 7.0891 runs/s, 59.3652 assertions/s.
139 runs, 1164 assertions, 0 failures, 0 errors, 0 skips
```
