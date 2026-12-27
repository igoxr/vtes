# sources-provenance proofs

**HEAD**: 98ccf74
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
Admin::TwdaImportsControllerTest# SRC-06_the_page_lists_every_run_with_source_and_origin,_and_Sistema_when_no_user_started_it = 0.03 s = .
Catalog::ImporterTest# SRC-03_a_card_imported_before_versioning_keeps_its_old_text_as_version_1 = 0.07 s = .
KrcgImportTaskTest# SRC-07_the_operator_imports_the_vtes.json_and_reads_the_counts_and_warnings = 0.05 s = .
KrcgImportTaskTest# SRC-06_sources:import_krcg_cards_records_a_command_line_run_with_source,_hash,_counts_and_messages = 0.06 s = .
KrcgImportTaskTest# SRC-07_a_missing_file_or_FILE_exits_with_1 = 0.05 s = .
TwdaImportTaskTest# SRC-06_twda:import_records_a_command_line_run_with_source,_hash,_counts_and_messages = 0.04 s = .
Admin::ComboSignaturesControllerTest# SRC-24_the_limits_of_the_4-byte_range_are_still_accepted = 0.08 s = .
Admin::ComboSignaturesControllerTest# SRC-24_an_integer_outside_the_4-byte_range_on_the_new_form_creates_nothing_and_records_no_audit = 0.09 s = .
Admin::StrategySettingsControllerTest# SRC-24_an_integer_outside_the_4-byte_range_is_a_422_with_a_field_error_and_nothing_saved_or_audited = 0.08 s = .
Catalog::CardReferenceTest# SRC-18_the_active_card_wins_over_a_retired_homonym,_and_a_retired_card_alone_still_resolves = 0.02 s = .
Admin::ComboSignaturesControllerTest# SRC-24_an_integer_outside_the_4-byte_range_on_the_edit_form_is_a_422_with_a_field_error_and_nothing_written_or_audited = 0.41 s = .

Finished in 8.357936s, 12.9219 runs/s, 91.0512 assertions/s.
108 runs, 761 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
