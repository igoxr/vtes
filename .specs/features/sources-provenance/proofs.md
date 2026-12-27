# sources-provenance proofs

**HEAD**: 9ba4e7d
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 27 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| SRC-01 | `run all` | pass |
| SRC-02 | `run all` | pass |
| SRC-03 | `run all` | pass |
| SRC-04 | `run all` | pass |
| SRC-05 | `run all` | pass |
| SRC-06 | `run all` | pass |
| SRC-07 | `run all` | pass |
| SRC-08 | `run all` | pass |
| SRC-09 | `run all` | pass |
| SRC-16 | `run all` | pass |
| SRC-17 | `run all` | pass |
| SRC-18 | `run all` | pass |
| SRC-19 | `run all` | pass |
| SRC-25 | `run all` | pass |
| SRC-27 | `run all` | pass |
| SRC-10 | `run all` | pass |
| SRC-11 | `run all` | pass |
| SRC-12 | `run all` | pass |
| SRC-15 | `run all` | pass |
| SRC-20 | `run all` | pass |
| SRC-21 | `run all` | pass |
| SRC-22 | `run all` | pass |
| SRC-23 | `run all` | pass |
| SRC-26 | `run all` | pass |
| SRC-14 | `run all` | pass |
| SRC-24 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Sources::SyncJobTest# SRC-21_an_images_directory_that_cannot_be_written_becomes_a_warning = 0.13 s = .
Sources::SyncJobTest# SRC-22_production_schedules_the_synchronization_once_a_day_at_3h_of_São_Paulo = 0.00 s = .
Sources::SyncJobTest# SRC-21_copies_the_missing_images_of_active_cards_and_records_each_failure_as_a_warning = 0.15 s = .
Sources::SyncJobTest# SRC-21_a_failed_copy_does_not_fail_the_run_that_imported_the_cards = 0.11 s = .
Sources::SyncJobTest# SRC-10_downloads_the_three_sources_and_imports_each_one,_in_scheduled_runs_with_the_file_hash = 0.09 s = .
Sources::SyncJobTest# SRC-20_a_reimport_that_failed_is_tried_again,_derived_from_the_recorded_runs = 0.28 s = .
Sources::SyncJobTest# SRC-12_development_and_test_schedule_nothing_and_tests_use_a_fake_downloader = 0.00 s = .
Sources::SyncJobTest# SRC-20_a_catalog_change_reimports_vtes.json_and_twda.json_with_unchanged_hashes = 0.20 s = .
Sources::SyncJobTest# SRC-11_an_unexpected_error_in_one_source_fails_its_run_and_the_next_ones_still_run = 0.05 s = .
Catalog::CardImageTest# SRC-21_an_image_copied_by_another_process_is_seen_once_the_directory_changes = 0.00 s = .
Sources::SyncJobTest# SRC-10_does_not_import_a_file_whose_hash_equals_the_last_imported_one = 0.17 s = .

Finished in 8.921097s, 12.1061 runs/s, 85.3034 assertions/s.
108 runs, 761 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
