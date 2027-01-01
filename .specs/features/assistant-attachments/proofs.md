# assistant-attachments proofs

**HEAD**: 11350d2
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 45 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| C2 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| C3 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| C4 | `walk - visita no navegador, banco descartável` | pass (Walked) |
| ATT-01 | `run all` | pass |
| ATT-02 | `run all` | pass |
| ATT-03 | `run all` | pass |
| ATT-04 | `run all` | pass |
| ATT-05 | `run all` | pass |
| ATT-06 | `run all` | pass |
| ATT-07 | `run all` | pass |
| ATT-08 | `run all` | pass |
| ATT-09 | `run all` | pass |
| ATT-10 | `run all` | pass |
| ATT-34 | `run all` | pass |
| ATT-11 | `run all` | pass |
| ATT-12 | `run all` | pass |
| ATT-13 | `run all` | pass |
| ATT-14 | `run all` | pass |
| ATT-15 | `run all` | pass |
| ATT-16 | `run all` | pass |
| ATT-17 | `run all` | pass |
| ATT-18 | `run all` | pass |
| ATT-19 | `run all` | pass |
| ATT-20 | `run all` | pass |
| ATT-21 | `run all` | pass |
| ATT-22 | `run all` | pass |
| ATT-28 | `run all` | pass |
| ATT-29 | `run all` | pass |
| ATT-32 | `run all` | pass |
| ATT-23 | `run all` | pass |
| ATT-30 | `run all` | pass |
| ATT-33 | `run all` | pass |
| ATT-31 | `run all` | pass |
| ATT-24 | `run all` | pass |
| ATT-25 | `run all` | pass |
| ATT-26 | `run all` | pass |
| ATT-27 | `run all` | pass |
| Build | `bin/rails dartsass:build` | pass |
| Build | `bin/rubocop` | pass |
| Build | `bin/bundler-audit` | pass |
| Build | `bin/importmap audit` | pass |
| Build | `bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error` | pass |
| Build | `bin/rails test` | pass |
| Build | `env RAILS_ENV=test bin/rails db:seed:replant` | pass |

## Output

`Run all` - exit 0

```
Assistant::GuardTest# AST-13_drops_a_fact_that_cites_nothing_retrieved_and_keeps_marked_parts = 0.00 s = .
Assistant::ApplicationsTest# AST-61_shows_before_and_after_of_each_line_with_an_Aplicar_button = 0.36 s = .
Assistant::GoldenSetTest# AST-59_the_conversation_golden_set_routes,_refuses,_cites,_labels_authority_and_changes_no_deck = 0.49 s = .
Assistant::ApplicationsTest# AST-65_refuses_when_a_card_of_the_proposal_was_banned_after_it_was_made = 0.41 s = .
Assistant::ApplicationsTest# AST-66_applies_once,_however_many_times_it_is_confirmed = 0.49 s = .
Assistant::ApplicationsTest# AST-62_shows_a_broken_proposal_only_as_text,_with_no_button = 1.03 s = .
Assistant::ApplicationsTest# AST-67_keeps_the_deck_as_it_was_when_a_write_fails = 0.35 s = .
Assistant::ApplicationsTest# AST-65_refuses_a_proposal_when_the_deck_changed_since_it_was_made = 0.38 s = .
Assistant::ApplicationsTest# AST-63_withholds_the_button_when_the_change_adds_a_validation_error,_not_when_one_already_exists = 0.37 s = .
Assistant::ApplicationsTest# AST-64_applies_every_change,_revalidates_and_shows_it_as_applied = 0.36 s = .
Assistant::ApplicationsTest# AST-68_answers_404_to_whoever_is_not_the_owner_and_changes_nothing = 0.66 s = .
Assistant::ApplicationsTest# AST-17_answers_with_the_refusal_when_no_part_remains,_proposal_or_not = 0.31 s = .

Finished in 13.889124s, 10.6558 runs/s, 64.5109 assertions/s.
148 runs, 896 assertions, 0 failures, 0 errors, 0 skips
```
