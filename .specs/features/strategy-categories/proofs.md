# strategy-categories proofs

**HEAD**: 441d2be
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 26 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| STRAT-01 | `run all` | pass |
| STRAT-02 | `run all` | pass |
| STRAT-03 | `run all` | pass |
| STRAT-04 | `run all` | pass |
| STRAT-05 | `run all` | pass |
| STRAT-06 | `run all` | pass |
| STRAT-07 | `run all` | pass |
| STRAT-08 | `run all` | pass |
| STRAT-09 | `run all` | pass |
| STRAT-10 | `run all` | pass |
| STRAT-11 | `run all` | pass |
| STRAT-12 | `run all` | pass |
| STRAT-13 | `run all` | pass |
| STRAT-14 | `run all` | pass |
| STRAT-15 | `run all` | pass |
| STRAT-16 | `run all` | pass |
| STRAT-17 | `run all` | pass |
| STRAT-18 | `run all` | pass |
| STRAT-19 | `run all` | pass |
| STRAT-20 | `run all` | pass |
| STRAT-21 | `run all` | pass |
| STRAT-22 | `run all` | pass |
| STRAT-29 | `run all` | pass |
| STRAT-33 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Strategy::ClassifierTest# STRAT-02_an_empty_library_or_no_qualified_strategy_gives_no_category = 0.05 s = .
Strategy::ClassifierTest# STRAT-16_Chameleon_needs_the_card_and_a_resolved_Baron,_vampire_or_Imbued = 0.04 s = .
Strategy::ClassifierTest# STRAT-01_each_copy_scores_the_signal_weight_and_a_card_scores_every_signal_it_matches = 0.05 s = .
Strategy::ClassifierTest# STRAT-01_text_signals_are_case-insensitive_regex_substrings_without_anchors_or_word_boundaries = 0.06 s = .
Strategy::ClassifierTest# STRAT-15_a_matching_Combo_signature_wins_over_a_qualified_score_strategy = 0.04 s = .
Strategy::ClassifierTest# STRAT-15_signatures_are_tried_in_position_order_across_active_combo_strategies,_skipping_inactive_ones = 0.07 s = .
Strategy::ClassifierTest# STRAT-01_type_signals_are_case-insensitive_substrings_of_the_card_type = 0.04 s = .
Strategy::ClassifierTest# STRAT-01_the_classifier_uses_the_persisted_active_strategies_and_signals_of_the_current_load = 0.04 s = .
Strategy::ClassifierTest# STRAT-02_resolved_coverage_under_the_configured_0.90_gives_no_category = 0.06 s = .
Strategy::ClassifierTest# STRAT-19_Cybelotron_needs_its_four_cards,_one_capacity_Master_and_a_resolved_Cybele = 0.05 s = .
Strategy::ClassifierTest# STRAT-20_Madness_Reversal_needs_both_cards_and_a_resolved_Malkavian_or_Malkavian_antitribu = 0.05 s = .
Strategy::ClassifierTest# STRAT-03_a_runner-up_that_did_not_qualify_is_never_the_second_best = 0.04 s = .

Finished in 7.008712s, 20.9739 runs/s, 100.1611 assertions/s.
147 runs, 702 assertions, 0 failures, 0 errors, 0 skips
```
