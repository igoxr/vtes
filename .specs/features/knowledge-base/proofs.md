# knowledge-base proofs

**HEAD**: 1b5fc07
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 36 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| KNW-09 | `run all` | pass |
| KNW-13 | `run all` | pass |
| KNW-01 | `run all` | pass |
| KNW-02 | `run all` | pass |
| KNW-14 | `run all` | pass |
| KNW-28 | `run all` | pass |
| KNW-10 | `run all` | pass |
| KNW-04 | `run all` | pass |
| KNW-15 | `run all` | pass |
| KNW-11 | `run all` | pass |
| KNW-08 | `run all` | pass |
| KNW-16 | `run all` | pass |
| KNW-03 | `run all` | pass |
| LLM-06 | `run all` | pass |
| VIN-01 | `run all` | pass |
| VIN-05 | `run all` | pass |
| KNW-05 | `run all` | pass |
| KNW-06 | `run all` | pass |
| KNW-17 | `run all` | pass |
| KNW-07 | `run all` | pass |
| KNW-18 | `run all` | pass |
| KNW-12 | `run all` | pass |
| EVAL-01 | `run all` | pass |
| EVAL-02 | `run all` | pass |
| EVAL-04 | `run all` | pass |
| VIN-02 | `run all` | pass |
| KNW-19 | `run all` | pass |
| KNW-20 | `run all` | pass |
| KNW-29 | `run all` | pass |
| KNW-22 | `run all` | pass |
| KNW-23 | `run all` | pass |
| KNW-24 | `run all` | pass |
| KNW-25 | `run all` | pass |
| KNW-26 | `run all` | pass |
| KNW-27 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test P` | pass |

## Output

`Run all` - exit 0

```
Knowledge::StackScriptsTest# KNW-22_the_stack_starts_database,_Ollama_and_the_application_on_one_network_with_named_volumes = 0.04 s = .
Knowledge::StackScriptsTest# KNW-25_taking_the_stack_down_removes_the_containers_and_keeps_the_volumes = 0.01 s = .
Knowledge::StackScriptsTest# KNW-22_the_application_reads_a_database_password_with_YAML_characters_as_it_is = 0.01 s = .
Knowledge::StackScriptsTest# KNW-20_a_failing_dump_loads_nothing = 0.01 s = .
Knowledge::StackScriptsTest# KNW-20_db-copy_dumps_the_host's_vtes_development_and_loads_it_into_the_container,_only_reading_it = 0.01 s = .
Knowledge::StackScriptsTest# KNW-29_a_target_that_already_has_tables_is_left_unchanged = 0.01 s = .
Knowledge::StackScriptsTest# KNW-24_a_missing_secret_stops_the_stack_before_any_container,_and_no_value_is_written_anywhere = 0.05 s = .
Knowledge::StackScriptsTest# KNW-20_db-copy_takes_the_target_database_as_argument = 0.01 s = .
Knowledge::StackScriptsTest# KNW-27_no_other_script_downloads_a_model = 0.00 s = .
Knowledge::StackScriptsTest# KNW-22_an_empty_production_database_stops_the_stack_before_the_application_creates_tables = 0.07 s = .
Knowledge::StackScriptsTest# KNW-22_every_KNOWLEDGE__variable_set_reaches_the_application = 0.04 s = .
Knowledge::StackScriptsTest# KNW-26_the_deploy_declares_database_and_Ollama_accessories_with_the_scripts'_images_and_no_published_port = 0.00 s = .

Finished in 2.103856s, 33.7476 runs/s, 359.3402 assertions/s.
71 runs, 756 assertions, 0 failures, 0 errors, 0 skips
```
