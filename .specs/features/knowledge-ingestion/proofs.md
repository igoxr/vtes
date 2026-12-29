# knowledge-ingestion proofs

**HEAD**: 5fbf2a3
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
Knowledge::RoutineTest# ING-12_a_failed_execution_leaves_the_published_set_of_a_file_and_of_a_kind_as_it_was = 0.11 s = .
Knowledge::RoutineTest# ING-07_every_part_of_a_split_table_repeats_its_header = 0.05 s = .
Knowledge::RoutineTest# ING-34_the_routine_runs_on_synthetic_files_with_the_fake_provider = 0.03 s = .
Knowledge::RoutineTest# ING-20_with_the_provider_down_the_run_fails_in_pt-BR,_nothing_else_starts_and_the_next_one_tries_again = 0.12 s = .
Knowledge::RoutineTest# ING-11_a_changed_file_with_no_section_or_far_fewer_sections_keeps_the_published_chunks = 0.12 s = .
Knowledge::RoutineTest# ING-21_a_set_another_command_is_writing_is_left_for_the_next_execution = 0.03 s = .
Knowledge::RoutineTest# ING-09_a_missing_file,_an_empty_folder_or_a_broken_manifest_retire_nothing = 0.09 s = .
Knowledge::RoutineTest# ING-19_the_execution_after_a_stop_embeds_only_what_is_not_already_pending = 0.12 s = .
Knowledge::DocumentParserTest# KNW-01_splits_by_section_and_subsection,_with_the_numbering_as_the_hierarchy = 0.00 s = .
Knowledge::RoutineTest# ING-18_an_execution_out_of_time_stops_after_the_batch_and_keeps_what_it_embedded_as_pending = 0.03 s = .
Knowledge::DocumentParserTest# KNW-01_reads_the_date_of_the_other_two_documents'_versions = 0.00 s = .
Knowledge::DocumentParserTest# KNW-01_leaves_out_the_navigation_and_the_scripts = 0.00 s = .

Finished in 6.808277s, 20.5632 runs/s, 171.4090 assertions/s.
140 runs, 1167 assertions, 0 failures, 0 errors, 0 skips
```
