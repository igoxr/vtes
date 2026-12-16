# twda-admin-import proofs

**HEAD**: 3da1457
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 19 pass, 1 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `visit - servidor de desenvolvimento, usuário com users:grant_role ROLE=admin, envio de test/fixtures/files/twd` | **fail** |
| C2 | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin` | pass |
| TAI-01 | `run all` | pass |
| TAI-02 | `run all` | pass |
| TAI-03 | `run all` | pass |
| TAI-04 | `run all` | pass |
| TAI-05 | `run all` | pass |
| TAI-06 | `run all` | pass |
| TAI-07 | `run all` | pass |
| TAI-08 | `run all` | pass |
| TAI-09 | `run all` | pass |
| TAI-10 | `run all` | pass |
| TAI-11 | `run all` | pass |
| TAI-12 | `run all` | pass |
| TAI-13 | `run all` | pass |
| TAI-14 | `run all` | pass |
| TAI-15 | `run all` | pass |
| TAI-16 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Twda::ImportJobTest#test_a_redelivery_for_a_terminal_run_is_a_no-op_(TAI-12) = 0.09 s = .
Admin::TwdaImportsControllerTest#test_a_moderator_reads_the_history_without_the_form_and_gets_404_on_create,_with_or_without_CSRF_token_(TAI-13) = 0.28 s = .
Twda::ImportJobTest#test_an_unexpected_error_rolls_the_import_back,_fails_the_run_without_the_exception_text_and_re-raises_(TAI-07) = 0.15 s = .
Twda::ImportJobTest#test_a_run_whose_file_vanished_fails_with_file_missing_and_does_not_call_the_importer_(TAI-06) = 0.01 s = .
Twda::ImportJobTest#test_an_importer_failure_becomes_a_failed_run_with_the_error_message_and_the_file_removed_(TAI-06) = 0.02 s = .
Twda::ImportJobTest#test_a_lock_held_by_another_import_fails_the_run_with_the_operational_message_and_keeps_the_data_(TAI-07) = 0.03 s = .
Twda::ImportJobTest#test_the_uploaded_file_is_gone_once_the_job_has_finished_(TAI-04) = 0.07 s = .
Twda::ImportJobTest#test_the_job_runs_the_importer_for_the_run_and_records_succeeded_with_the_counts_(TAI-02) = 0.07 s = .
Twda::ImportJobTest#test_a_redelivered_job_for_a_running_run_runs_the_import_again_and_ends_succeeded_(TAI-12) = 0.08 s = .
ImportRunReaperJobTest#test_the_reaper_job_fails_a_run_stuck_for_more_than_30_minutes_and_leaves_no_file_behind_(TAI-12) = 0.02 s = .
ImportRunReaperJobTest#test_the_reaper_runs_every_10_minutes_in_production_only_(TAI-12) = 0.00 s = .
Twda::ImportJobTest#test_the_job_stores_the_importer_result_as_is,_with_every_warning_the_rake_output_caps_(TAI-10) = 0.15 s = .

Finished in 5.708716s, 18.2178 runs/s, 227.0213 assertions/s.
104 runs, 1296 assertions, 0 failures, 0 errors, 0 skips
```

`visit - servidor de desenvolvimento, usuário com users:grant_role ROLE=admin, envio de test/fixtures/files/twd` - exit 2

```
/usr/bin/bash: -c: line 1: syntax error near unexpected token `('
/usr/bin/bash: -c: line 1: `visit - servidor de desenvolvimento, usuário com `users:grant_role ROLE=admin`, envio de `test/fixtures/files/twda_sample.json` em `/admin/twda_imports`; sem teste de navegador (AD-014)'
```

`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin` - exit 0

```
C2 success=true decks=4736 read=1.71s VmRSS before=107MiB after=395MiB delta=288MiB
```
