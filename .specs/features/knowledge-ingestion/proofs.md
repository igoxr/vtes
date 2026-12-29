# knowledge-ingestion proofs

**HEAD**: 8b7d4f2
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
Knowledge::RoutineTest# ING-21_a_set_another_command_is_writing_is_left_for_the_next_execution = 0.03 s = .
Knowledge::RoutineTest# ING-24_a_new_embedding_model_embeds_every_published_document_again,_community_files_included = 0.15 s = .
Knowledge::RoutineTest# ING-06_markdown_chunks_keep_the_heading_path,_the_manifest_data,_the_page_and_the_source_marks = 0.05 s = .
Knowledge::RoutineTest# ING-02_a_file_under_the_three_folders_with_no_entry_stays_out_and_is_reported = 0.04 s = .
Knowledge::RoutineTest# ING-18_an_execution_out_of_time_stops_after_the_batch_and_keeps_what_it_embedded_as_pending = 0.02 s = .
Knowledge::RoutineTest# ING-23_an_execution_with_nothing_changed_creates_no_run = 0.12 s = .
Knowledge::RoutineTest# ING-29_a_file_restored_after_a_refusal_is_indexed_again_and_no_longer_failed = 0.13 s = .
Knowledge::RoutineTest# ING-13_a_changed_source_keeps_the_previous_version_of_each_changed_chunk = 0.09 s = .
Knowledge::RoutineTest# ING-07_every_part_of_a_split_table_repeats_its_header = 0.05 s = .
Knowledge::RoutineTest# ING-12_a_kind_of_the_database_that_fails_halfway_keeps_its_published_set = 0.12 s = .
Knowledge::RoutineTest# ING-08_a_section_of_links_to_other_sections_makes_no_chunk = 0.04 s = .
Knowledge::RoutineTest# ING-09_a_missing_file,_an_empty_folder_or_a_broken_manifest_retire_nothing = 0.09 s = .

Finished in 7.009725s, 19.8296 runs/s, 166.0550 assertions/s.
139 runs, 1164 assertions, 0 failures, 0 errors, 0 skips
```
