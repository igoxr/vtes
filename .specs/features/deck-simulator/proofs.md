# deck-simulator proofs

**HEAD**: 25fcf2a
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
DeckSimulationsControllerTest# SIM-24 refuses_a_variant_over_200_cards_in_a_section = 0.19 s = .
Deck::SimulationSettingsTest# SIM-20 uses_each_variable_in_place_of_its_default = 0.00 s = .
Deck::SimulationSettingsTest# SIM-27 reads_the_distinct_cards_maximum_and_falls_back_with_a_warning = 0.00 s = .
Deck::SimulationSettingsTest# SIM-22 uses_the_three_sample_defaults_when_minimum_<=_default_<=_maximum_does_not_hold = 0.00 s = .
Deck::SimulationSettingsTest# SIM-21 falls_back_to_the_default_and_logs_a_value_that_is_not_a_positive_integer = 0.00 s = .
Deck::SimulationSettingsTest# SIM-30 the_deploy_configuration_passes_every_simulator_variable = 0.01 s = .
Deck::SimulationSettingsTest# SIM-28 reads_the_crypt_minimum_and_refuses_one_under_the_4-card_draw = 0.00 s = .
Deck::SimulationSettingsTest# SIM-20 uses_the_defaults_when_nothing_is_set,_without_warning = 0.00 s = .
Deck::SimulationSettingsTest# SIM-26 reads_the_section_maximum_and_falls_back_with_a_warning = 0.00 s = .
Deck::HypergeometricTest# SIM-11 is_zero_when_more_cards_are_asked_than_there_are_copies = 0.00 s = .
Deck::HypergeometricTest# SIM-02 gives_the_exact_chance,_checked_against_hand_calculation = 0.00 s = .
DeckSimulationsControllerTest# SIM-17 rejects_a_bad_quantity_or_added_line,_naming_it = 0.71 s = .

Finished in 9.087229s, 5.2821 runs/s, 30.1522 assertions/s.
48 runs, 274 assertions, 0 failures, 0 errors, 0 skips
```
