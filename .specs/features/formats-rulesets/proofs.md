# formats-rulesets proofs

**HEAD**: cf36031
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
DeckFormatsTest# FMT-16_a_format_that_does_not_exist_is_refused_on_the_form = 0.10 s = .
DeckFormatsTest# FMT-12_the_preview,_the_list,_the_classification_and_the_suggestions_use_the_deck's_ruleset = 0.14 s = .
Twda::ImporterTest# FMT-28_without_a_banlist_the_TWDA_import_fails_with_an_explicit_error_and_writes_nothing = 0.01 s = .
DeckFormatsTest# FMT-12_changing_the_format_reclassifies_the_strategy_under_the_new_ruleset = 0.10 s = .
DeckValidationsTest# FMT-19_blocking_errors_and_non-blocking_warnings_are_listed_in_separate_blocks = 0.15 s = .
DeckValidationsTest# FMT-21_another_user's_revalidation_is_not_found_and_changes_nothing = 0.24 s = .
DeckValidationsTest# FMT-20_the_deck_page_shows_format,_ruleset_version_and_banlist_version = 0.14 s = .
DeckValidationsTest# FMT-06_a_deck_never_recorded_shows_no_warning = 0.12 s = .
DeckValidationsTest# FMT-06_a_newer_ruleset_or_banlist_shows_the_outdated_warning_to_owner_and_visitor = 0.27 s = .
DeckValidationsTest# FMT-18_Revalidar_records_the_current_versions_and_removes_the_warning = 0.19 s = .
DeckValidationsTest# FMT-17_a_change_of_lines_or_of_format_records_ruleset,_banlist_and_time = 0.15 s = .

Finished in 5.965144s, 10.5614 runs/s, 46.2688 assertions/s.
63 runs, 276 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
