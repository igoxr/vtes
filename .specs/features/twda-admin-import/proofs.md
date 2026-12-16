# twda-admin-import proofs

**HEAD**: f18f11c
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 17 pass, 3 fail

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
| TAI-16 | `(none)` | **no test names it** - name a test after the requirement |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | **fail** - bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error |

## Output

`Run all` - exit 0

```
ImportRunTest#test_a_failed_enqueue_marks_the_run_failed,_deletes_the_file_and_reports_the_error_(TAI-04) = 0.01 s = .
ImportRunTest#test_a_missing_file_is_rejected_with_the_pt-BR_file_required_message_(TAI-03) = 0.00 s = .
ImportRunTest#test_a_failed_result_is_stored_as_failed_with_its_error_lines_and_no_counts_(TAI-06) = 0.02 s = .
ImportRunTest#test_an_upload_with_invalid_UTF-8_is_rejected_(TAI-03) = 0.00 s = .
ImportRunTest#test_recent_returns_the_20_newest_runs,_newest_first,_while_every_run_stays_stored_(TAI-08) = 0.03 s = .
ImportRunTest#test_fail_stale!_fails_queued_and_running_runs_older_than_30_minutes_as_interrupted_and_deletes_the_file_(TAI-12) = 0.06 s = .
ImportRunTest#test_finish!_persists_the_terminal_state,_counts,_every_pt-BR_message,_requester_and_timestamps_(TAI-06) = 0.03 s = .
ImportRunTest#test_an_upload_that_is_not_valid_JSON_is_rejected_(TAI-03) = 0.00 s = .
ImportRunTest#test_the_file_is_deleted_when_the_run_finishes_and_when_it_fails_(TAI-04) = 0.05 s = .
ImportRunTest#test_file_path_refuses_a_token_that_is_not_a_UUID_(TAI-04) = 0.00 s = .
ImportRunTest#test_the_stored_file_gets_a_server-generated_UUID_name,_whatever_the_original_filename_(TAI-04) = 0.01 s = .
ImportRunTest#test_start!_refuses_a_run_that_already_reached_a_terminal_state_(TAI-02) = 0.04 s = .

Finished in 3.405457s, 17.0315 runs/s, 152.1088 assertions/s.
58 runs, 518 assertions, 0 failures, 0 errors, 0 skips
```

`visit - servidor de desenvolvimento, usuário com users:grant_role ROLE=admin, envio de test/fixtures/files/twd` - exit 2

```
/usr/bin/bash: -c: line 1: syntax error near unexpected token `('
/usr/bin/bash: -c: line 1: `visit - servidor de desenvolvimento, usuário com `users:grant_role ROLE=admin`, envio de `test/fixtures/files/twda_sample.json` em `/admin/twda_imports`; sem teste de navegador (AD-014)'
```

`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin` - exit 0

```
C2 success=true decks=4736 read=1.41s VmRSS before=107MiB after=387MiB delta=281MiB
```
