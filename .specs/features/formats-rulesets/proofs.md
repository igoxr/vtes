# formats-rulesets proofs

**HEAD**: 44e14e6
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 37 pass, 1 fail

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
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | **fail** - Title: Error log includes unescaped request data, allowing clients to add log lines and terminal esc |

## Output

`Run all` - exit 0

```
Deck::StrategyClassificationTest# FMT-26_a_deck_holding_a_retired_card_is_ineligible = 0.22 s = .
Deck::StrategyClassificationTest# FMT-28_without_a_banlist_the_classification_fails_with_an_explicit_error = 0.26 s = .
Deck::StrategyClassificationTest# FMT-23_a_card_on_the_current_banlist_makes_the_deck_ineligible_and_names_it = 0.22 s = .
Banlist::SyncTest# FMT-35_a_ban_that_is_not_a_four_digit_year_refuses_the_whole_file = 0.21 s = .
Banlist::SyncTest# FMT-32_the_version_is_rolled_back_with_the_import_that_fails_after_it = 0.17 s = .
Banlist::SyncTest# FMT-33_a_card_in_the_file_without_its_ban_is_lifted_in_the_year_of_the_import = 0.45 s = .
Banlist::SyncTest# FMT-36_the_same_bans_create_no_version = 0.38 s = .
Banlist::SyncTest# FMT-37_the_migration_publishes_version_1_with_one_entry_and_its_year_per_banned_card = 0.08 s = .
Banlist::SyncTest# FMT-22_the_run_names_the_cards_banned_and_lifted = 0.41 s = .
Banlist::SyncTest# FMT-34_a_file_marking_no_card_as_banned_is_refused_and_nothing_changes = 0.18 s = .
Banlist::SyncTest# FMT-32_an_import_whose_bans_differ_publishes_a_new_version_and_keeps_the_previous_ones = 0.40 s = .

Finished in 12.599246s, 5.2384 runs/s, 23.0966 assertions/s.
66 runs, 291 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
