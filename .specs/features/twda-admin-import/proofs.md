# twda-admin-import proofs

**HEAD**: a004d8c
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 15 pass, 5 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `visit - servidor de desenvolvimento, usuário com users:grant_role ROLE=admin, envio de test/fixtures/files/twd` | **fail** |
| C2 | `command - bin/rails runner com Twda::Source.read(<twda.json>) e VmRSS antes e depois (medição do design: 3,08 ` | **fail** |
| TAI-01 | `run all` | pass |
| TAI-02 | `run all` | pass |
| TAI-03 | `run all` | pass |
| TAI-04 | `run all` | pass |
| TAI-05 | `check C1` | **C1 not green** |
| TAI-06 | `run all` | pass |
| TAI-07 | `run all` | pass |
| TAI-08 | `run all` | pass |
| TAI-09 | `run all` | pass |
| TAI-10 | `run all` | pass |
| TAI-11 | `(none)` | **no test names it** - name a test after the requirement |
| TAI-12 | `run all` | pass |
| TAI-13 | `run all` | pass |
| TAI-14 | `run all` | pass |
| TAI-15 | `run all` | pass |
| TAI-16 | `(none)` | **no test names it** - name a test after the requirement |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Admin::TwdaImportsControllerTest#test_an_admin_upload_creates_a_queued_run_for_them_and_enqueues_the_import_(TAI-02) = 0.26 s = .
Admin::TwdaImportsControllerTest#test_admin_and_moderator_see_the_20_newest_runs_with_requester,_time,_state,_counts_and_messages_(TAI-08) = 0.18 s = .
Admin::TwdaImportsControllerTest#test_the_upload_is_stored_under_a_UUID_name_even_when_the_filename_tries_to_escape_the_directory_(TAI-04) = 0.06 s = .
Admin::TwdaImportsControllerTest#test_a_moderator_reads_the_history_without_the_form_and_gets_404_on_create,_with_or_without_CSRF_token_(TAI-13) = 0.89 s = .
Admin::TwdaImportsControllerTest#test_an_admin_opens_the_page_with_the_upload_form_and_the_history_(TAI-01) = 0.11 s = .
Admin::TwdaImportsControllerTest#test_a_POST_without_a_valid_CSRF_token_creates_no_run_and_the_form_token_is_accepted_(TAI-09) = 0.35 s = .
ImportRunReaperJobTest#test_the_reaper_job_fails_a_run_stuck_for_more_than_30_minutes_and_leaves_no_file_behind_(TAI-12) = 0.04 s = .
ImportRunReaperJobTest#test_the_reaper_runs_every_10_minutes_in_production_only_(TAI-12) = 0.00 s = .
UsersRoleTasksTest#test_an_unknown_role,_an_unknown_user_or_missing_arguments_exit_1_and_store_nothing_(TAI-15) = 0.04 s = .
UsersRoleTasksTest#test_revoke_role_removes_the_role_and_is_idempotent_(TAI-15) = 0.02 s = .
UsersRoleTasksTest#test_grant_role_gives_an_existing_user_admin_or_moderator,_repeating_changes_nothing_(TAI-15) = 0.05 s = .
Admin::TwdaImportsControllerTest#test_a_person_with_no_role_gets_404_on_every_route,_without_data_or_writes,_with_or_without_CSRF_token_(TAI-14) = 0.60 s = .

Finished in 5.713024s, 9.6271 runs/s, 66.6897 assertions/s.
55 runs, 381 assertions, 0 failures, 0 errors, 0 skips
```

`visit - servidor de desenvolvimento, usuário com users:grant_role ROLE=admin, envio de test/fixtures/files/twd` - exit 2

```
/usr/bin/bash: -c: line 1: syntax error near unexpected token `('
/usr/bin/bash: -c: line 1: `visit - servidor de desenvolvimento, usuário com `users:grant_role ROLE=admin`, envio de `test/fixtures/files/twda_sample.json` em `/admin/twda_imports`; sem teste de navegador (AD-014)'
```

`command - bin/rails runner com Twda::Source.read(<twda.json>) e VmRSS antes e depois (medição do design: 3,08 ` - exit 2

```
/usr/bin/bash: -c: line 1: syntax error near unexpected token `('
/usr/bin/bash: -c: line 1: `command - `bin/rails runner` com `Twda::Source.read(<twda.json>)` e `VmRSS` antes e depois (medição do design: 3,08 s, +266 MiB)'
```
