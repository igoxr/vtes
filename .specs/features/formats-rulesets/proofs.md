# formats-rulesets proofs

**HEAD**: 91fc418
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 38 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| FMT-01 | `run all` | pass |
| FMT-02 | `run all` | pass |
| FMT-08 | `run all` | pass |
| FMT-09 | `run all` | pass |
| FMT-10 | `run all` | pass |
| FMT-04 | `run all` | pass |
| FMT-03 | `run all` | pass |
| FMT-05 | `run all` | pass |
| FMT-11 | `run all` | pass |
| FMT-12 | `run all` | pass |
| FMT-13 | `run all` | pass |
| FMT-07 | `run all` | pass |
| FMT-30 | `run all` | pass |
| FMT-14 | `run all` | pass |
| FMT-15 | `run all` | pass |
| FMT-16 | `run all` | pass |
| FMT-17 | `run all` | pass |
| FMT-06 | `run all` | pass |
| FMT-18 | `run all` | pass |
| FMT-19 | `run all` | pass |
| FMT-20 | `run all` | pass |
| FMT-21 | `run all` | pass |
| FMT-22 | `run all` | pass |
| FMT-27 | `run all` | pass |
| FMT-23 | `run all` | pass |
| FMT-24 | `run all` | pass |
| FMT-25 | `run all` | pass |
| FMT-26 | `run all` | pass |
| FMT-28 | `run all` | pass |
| FMT-32 | `run all` | pass |
| FMT-36 | `run all` | pass |
| FMT-33 | `run all` | pass |
| FMT-34 | `run all` | pass |
| FMT-35 | `run all` | pass |
| FMT-37 | `run all` | pass |
| FMT-31 | `run all` | pass |
| FMT-29 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Format::RulesetLoaderTest# FMT-15_a_new_version_becomes_current_and_the_previous_one_is_kept_as_it_was = 0.04 s = .
Format::RulesetLoaderTest# FMT-15_editing_a_published_version_is_refused_and_nothing_is_written = 0.02 s = .
Format::RulesetLoaderTest# FMT-14_loading_unchanged_files_creates_no_format_or_ruleset = 0.04 s = .
Banlist::SyncTest# FMT-37_the_migration_publishes_version_1_with_one_entry_and_its_year_per_banned_card = 0.02 s = .
Banlist::SyncTest# FMT-35_a_ban_that_is_not_a_four_digit_year_refuses_the_whole_file = 0.19 s = .
Banlist::SyncTest# FMT-34_a_file_marking_no_card_as_banned_is_refused_and_nothing_changes = 0.19 s = .
Banlist::SyncTest# FMT-33_a_card_in_the_file_without_its_ban_is_lifted_in_the_year_of_the_import = 0.47 s = .
Banlist::SyncTest# FMT-32_the_version_is_rolled_back_with_the_import_that_fails_after_it = 0.15 s = .
Banlist::SyncTest# FMT-32_an_import_whose_bans_differ_publishes_a_new_version_and_keeps_the_previous_ones = 0.33 s = .
Banlist::SyncTest# FMT-22_the_run_names_the_cards_banned_and_lifted = 0.41 s = .
Banlist::SyncTest# FMT-36_the_same_bans_create_no_version = 0.50 s = .

Finished in 14.971691s, 4.0744 runs/s, 18.0340 assertions/s.
61 runs, 270 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
