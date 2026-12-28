# formats-rulesets proofs

**HEAD**: cdf6b6f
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
Deck::ValidationReferenceTest# FMT-07_reference_case:_nonexistent_card = 0.09 s = .
Deck::ValidationReferenceTest# FMT-07_reference_case:_banned_card = 0.10 s = .
Deck::ValidationReferenceTest# FMT-07_reference_case:_outdated_ruleset = 0.10 s = .
Deck::ValidationReferenceTest# FMT-07_reference_case:_non-consecutive_groups = 0.10 s = .
Deck::ValidationReferenceTest# FMT-07_reference_case:_consecutive_groups = 0.10 s = .
Deck::ValidationReferenceTest# FMT-07_reference_case:_library_at_the_maximum = 0.12 s = .
Deck::StrategyClassificationTest# FMT-23_a_card_on_the_current_banlist_makes_the_deck_ineligible_and_names_it = 0.10 s = .
Deck::StrategyClassificationTest# FMT-26_a_deck_holding_a_retired_card_is_ineligible = 0.10 s = .
Deck::StrategyClassificationTest# FMT-28_without_a_banlist_the_classification_fails_with_an_explicit_error = 0.10 s = .
DeckValidationScreensTest# FMT-13_the_screens_say_the_deck_could_not_be_validated_and_never_call_it_legal = 0.06 s = .
Twda::StrategyClassificationTest# FMT-24_a_ban_counts_only_between_the_ban_year_and_the_year_before_it_was_lifted = 0.09 s = .

Finished in 7.631904s, 7.9928 runs/s, 35.3778 assertions/s.
61 runs, 270 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
