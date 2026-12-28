# formats-rulesets proofs

**HEAD**: 780f02d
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
Deck::StrategyClassificationTest# FMT-28_without_a_banlist_the_classification_fails_with_an_explicit_error = 0.07 s = .
Deck::StrategyClassificationTest# FMT-23_a_card_on_the_current_banlist_makes_the_deck_ineligible_and_names_it = 0.10 s = .
Banlist::ColumnRemovalTest# FMT-31_a_column_value_without_a_matching_banlist_entry_aborts_the_removal = 0.02 s = .
DeckValidationScreensTest# FMT-13_the_screens_say_the_deck_could_not_be_validated_and_never_call_it_legal = 0.06 s = .
Banlist::ColumnRemovalTest# FMT-31_the_removal_goes_on_when_every_column_value_is_an_active_ban_of_the_same_year = 0.01 s = .
Format::RulesetLoaderTest# FMT-30_a_file_alone_adds_a_format_that_validates_by_its_own_limits = 0.02 s = .
Format::RulesetLoaderTest# FMT-15_a_new_version_becomes_current_and_the_previous_one_is_kept_as_it_was = 0.01 s = .
Format::RulesetLoaderTest# FMT-14_loading_unchanged_files_creates_no_format_or_ruleset = 0.01 s = .
Format::RulesetLoaderTest# FMT-15_editing_a_published_version_is_refused_and_nothing_is_written = 0.01 s = .
Twda::ImporterTest# FMT-28_without_a_banlist_the_TWDA_import_fails_with_an_explicit_error_and_writes_nothing = 0.01 s = .
Banlist::ColumnRemovalTest# FMT-29_card_bans_are_persisted_only_in_the_banlist_tables = 0.13 s = .

Finished in 7.320394s, 9.0159 runs/s, 39.7520 assertions/s.
66 runs, 291 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
