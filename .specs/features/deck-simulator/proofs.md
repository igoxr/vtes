# deck-simulator proofs

**HEAD**: a253cd0
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 26 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| SIM-01 | `run all` | pass |
| SIM-02 | `run all` | pass |
| SIM-09 | `run all` | pass |
| SIM-04 | `run all` | pass |
| SIM-10 | `run all` | pass |
| SIM-11 | `run all` | pass |
| SIM-12 | `run all` | pass |
| SIM-05 | `run all` | pass |
| SIM-13 | `run all` | pass |
| SIM-07 | `run all` | pass |
| SIM-08 | `run all` | pass |
| SIM-14 | `run all` | pass |
| SIM-15 | `run all` | pass |
| SIM-20 | `run all` | pass |
| SIM-21 | `run all` | pass |
| SIM-22 | `run all` | pass |
| SIM-23 | `run all` | pass |
| SIM-24 | `run all` | pass |
| SIM-03 | `run all` | pass |
| SIM-16 | `run all` | pass |
| SIM-17 | `run all` | pass |
| SIM-06 | `run all` | pass |
| SIM-18 | `run all` | pass |
| SIM-19 | `run all` | pass |
| SIM-25 | `run all` | pass |
| Build | `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-t` | pass |

## Output

`Run all` - exit 0

```
DeckSimulationsControllerTest# SIM-03 shows_one_column_when_nothing_changes = 0.04 s = .
Deck::SimulatorTest# SIM-09 stays_within_the_default_tolerance_of_the_exact_value_in_the_reference_cases = 0.02 s = .
Deck::SimulatorTest# SIM-18 counts_cards_without_capacity_in_their_own_row,_last = 0.00 s = .
Deck::SimulatorTest# SIM-11 is_zero_in_both_values_when_k_exceeds_the_copies = 0.00 s = .
Deck::SimulatorTest# SIM-01 gives_identical_results_for_the_same_contents,_seed_and_samples,_in_any_line_order = 0.01 s = .
Deck::SimulatorTest# SIM-02 returns_the_estimate_together_with_the_exact_value = 0.00 s = .
Deck::SimulatorTest# SIM-06 gives_average_and_chance_per_capacity,_checked_against_hand_calculation = 0.01 s = .
Deck::SimulationSettingsTest# SIM-20 uses_each_variable_in_place_of_its_default = 0.00 s = .
Deck::SimulationSettingsTest# SIM-20 uses_the_defaults_when_nothing_is_set,_without_warning = 0.00 s = .
DeckSimulationsControllerTest# SIM-23 shows_the_tolerance_and_warns_when_the_estimate_differs_by_more = 0.08 s = .
Deck::SimulationSettingsTest# SIM-21 falls_back_to_the_default_and_logs_a_value_that_is_not_a_positive_integer = 0.00 s = .
Deck::SimulationSettingsTest# SIM-22 uses_the_three_sample_defaults_when_minimum_<=_default_<=_maximum_does_not_hold = 0.00 s = .

Finished in 4.605882s, 8.6845 runs/s, 52.3244 assertions/s.
40 runs, 241 assertions, 0 failures, 0 errors, 0 skips
```
