# strategy-categories proofs

**HEAD**: 4cabe59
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
TwdaDeckStrategiesControllerTest# STRAT-10_an_admin_picks_an_active_strategy_or_Sem_estratégia_definida_in_the_detail_form_and_removes_the_correction = 0.17 s = .
TwdaDeckStrategiesControllerTest# STRAT-29_only_an_admin_has_Identificar_estratégia:_others_do_not_see_it_and_cannot_trigger_it = 0.27 s = .
TwdaDeckStrategiesControllerTest# STRAT-11_the_admin_sees_each_correction_in_the_history_with_actor,_action_and_values = 0.08 s = .
TwdaDeckStrategiesControllerTest# STRAT-29_Identificar_estratégia_during_an_import_writes_nothing_and_says_why = 0.08 s = .
TwdaDeckStrategiesControllerTest# STRAT-10_a_deactivated_strategy_is_not_offered_and_is_refused_with_422_without_writes = 0.10 s = .
TwdaDeckStrategiesControllerTest# STRAT-13_only_an_admin_sees_the_correction_form_and_history = 0.10 s = .
TwdaDeckStrategiesControllerTest# STRAT-13_a_visitor_is_sent_to_sign_in_and_a_non-admin_gets_404,_with_or_without_CSRF_token,_and_nothing_changes = 0.73 s = .
Twda::StrategyClassificationTest# STRAT-33_a_library_card_banned_in_a_year_before_the_event_leaves_the_deck_without_a_category = 0.05 s = .
Twda::StrategyClassificationTest# STRAT-33_a_crypt_card_banned_before_the_event_year_excludes_the_deck_too = 0.03 s = .
Twda::StrategyClassificationTest# STRAT-33_a_card_with_an_empty_banned_value_never_excludes = 0.05 s = .
Twda::StrategyClassificationTest# STRAT-33_a_card_banned_in_the_event_year_itself_does_not_exclude = 0.04 s = .
Twda::StrategyClassificationTest# STRAT-33_the_ban_exclusion_comes_before_a_Combo_signature = 0.06 s = .

Finished in 6.710386s, 21.9063 runs/s, 104.9120 assertions/s.
147 runs, 704 assertions, 0 failures, 0 errors, 0 skips
```
