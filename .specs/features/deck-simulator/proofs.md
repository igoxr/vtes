# deck-simulator proofs

**HEAD**: 7200163
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 31 pass, 0 fail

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
| SIM-26 | `run all` | pass |
| SIM-27 | `run all` | pass |
| SIM-28 | `run all` | pass |
| SIM-29 | `run all` | pass |
| SIM-30 | `run all` | pass |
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
Deck::SimulationSettingsTest# SIM-28 reads_the_crypt_minimum_and_refuses_one_under_the_4-card_draw = 0.00 s = .
Deck::SimulationSettingsTest# SIM-27 reads_the_distinct_cards_maximum_and_falls_back_with_a_warning = 0.00 s = .
Deck::SimulationSettingsTest# SIM-30 the_deploy_configuration_passes_every_simulator_variable = 0.00 s = .
Deck::HypergeometricTest# SIM-02 gives_the_exact_chance,_checked_against_hand_calculation = 0.00 s = .
Deck::HypergeometricTest# SIM-11 is_zero_when_more_cards_are_asked_than_there_are_copies = 0.00 s = .
Deck::SimulatorTest# SIM-09 stays_within_the_default_tolerance_of_the_exact_value_in_the_reference_cases = 0.03 s = .
Deck::SimulatorTest# SIM-11 is_zero_in_both_values_when_k_exceeds_the_copies = 0.00 s = .
Deck::SimulatorTest# SIM-06 gives_average_and_chance_per_capacity,_checked_against_hand_calculation = 0.01 s = .
Deck::SimulatorTest# SIM-01 gives_identical_results_for_the_same_contents,_seed_and_samples,_in_any_line_order = 0.01 s = .
Deck::SimulatorTest# SIM-02 returns_the_estimate_together_with_the_exact_value = 0.01 s = .
Deck::SimulatorTest# SIM-18 counts_cards_without_capacity_in_their_own_row,_last = 0.00 s = .
DeckSimulationsControllerTest# SIM-15 a_visitor_sees_no_simulate_button = 0.18 s = .

Finished in 5.306621s, 9.0453 runs/s, 51.6336 assertions/s.
48 runs, 274 assertions, 0 failures, 0 errors, 0 skips
```
