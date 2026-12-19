# strategy-admin proofs

**HEAD**: c3ca0c4
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 5 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| STRAT-23 | `run all` | pass |
| STRAT-24 | `run all` | pass |
| STRAT-26 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Admin::StrategySettingsControllerTest# STRAT-26_a_visitor_is_sent_to_sign_in_and_a_non-admin,_moderator_included,_gets_404_with_nothing_changed = 0.35 s = .
Admin::ComboSignaturesControllerTest# STRAT-26_an_invalid_signature_is_rejected_atomically_with_field_errors = 0.10 s = .
Admin::ComboSignaturesControllerTest# STRAT-23_an_admin_edits_cards_and_crypt_requirements,_removes_rows_and_deactivates_a_signature = 0.07 s = .
Admin::ComboSignaturesControllerTest# STRAT-23_STRAT-26_an_admin_creates_a_signature_with_alternative_cards_and_a_crypt_card_through_the_form,_audited_as_create = 0.11 s = .
Admin::StrategiesControllerTest# STRAT-23_an_admin_removes_a_signal_with_its_Remover_box = 0.06 s = .
Admin::StrategiesControllerTest# STRAT-23_STRAT-26_an_admin_edits_Bleed's_threshold_and_signal_and_deactivates_Rush_through_the_edit_form;_nothing_is_deleted = 0.14 s = .
Admin::StrategiesControllerTest# STRAT-24_a_parameter_change_and_a_deactivation_leave_stored_decks_untouched_until_they_are_reclassified = 0.16 s = .
Admin::ComboSignaturesControllerTest# STRAT-26_a_visitor_is_sent_to_sign_in_and_a_non-admin,_moderator_included,_gets_404_with_nothing_changed = 0.68 s = .
Admin::StrategiesControllerTest# STRAT-26_the_key_none_is_refused_on_the_form_because_it_is_the_value_of_Sem_estratégia_definida = 0.06 s = .
Admin::StrategiesControllerTest# STRAT-26_an_invalid_submission_is_rejected_atomically_with_field_errors = 0.08 s = .
Admin::StrategiesControllerTest# STRAT-23_STRAT-26_an_admin_creates_a_strategy_with_signals_through_the_form,_audited_as_create = 0.09 s = .
Admin::StrategiesControllerTest# STRAT-26_a_visitor_is_sent_to_sign_in_and_a_non-admin,_moderator_included,_gets_404_with_nothing_changed = 0.79 s = .

Finished in 5.907467s, 9.3103 runs/s, 101.0585 assertions/s.
55 runs, 597 assertions, 0 failures, 0 errors, 0 skips
```
