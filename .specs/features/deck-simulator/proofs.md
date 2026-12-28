# deck-simulator proofs

**HEAD**: 14da52d
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 1 pass, 26 fail

| Check | Proof | Result |
| --- | --- | --- |
| SIM-01 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-02 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-09 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-04 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-10 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-11 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-12 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-05 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-13 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-07 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-08 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-14 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-15 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-20 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-21 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-22 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-23 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-24 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-03 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-16 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-17 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-06 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-18 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-19 | `(none)` | **no test names it** - name a test after the requirement |
| SIM-25 | `(none)` | **no test names it** - name a test after the requirement |
| Run all | `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-t` | **fail** - exit 1 |
| Build | `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-t` | pass |

## Output

`Run all` - exit 1

```
bin/rails: Could not load test file: test/models/deck/simulation_form_test.rb. (Rails::TestUnit::InvalidTestError)

Did you mean?  test/models/deck/simulator_test.rb
               test/models/deck/simulation_settings_test.rb
               test/models/deck/validation_test.rb
               test/models/deck/suggestions_test.rb
```
