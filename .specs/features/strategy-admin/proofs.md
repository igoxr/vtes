# strategy-admin proofs

**HEAD**: 9dc876f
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
StrategyTest# STRAT-26_names_and_keys_are_unique,_and_the_strategy_kind_is_supported = 0.06 s = .
StrategyTest# STRAT-26_a_type_signal_is_a_plain_substring_and_is_not_compiled_as_a_regex = 0.05 s = .
StrategyTest# STRAT-26_key_and_kind_cannot_change_after_creation = 0.04 s = .
Admin::ComboSignaturesControllerTest# STRAT-26_a_visitor_is_sent_to_sign_in_and_a_non-admin,_moderator_included,_gets_404_with_nothing_changed = 0.71 s = .
StrategyTest# STRAT-26_a_score_strategy_needs_a_nonnegative_integer_minimum,_a_ratio_within_0..1_and_a_free_tie-break_position = 0.04 s = .
StrategyTest# STRAT-26_an_audited_save_appends_actor,_operation_and_each_field's_before_and_after_values = 0.04 s = .
StrategyTest# STRAT-26_STRAT-23_a_valid_score_strategy_with_a_signal_saves_in_the_admin_context = 0.04 s = .
StrategyTest# STRAT-26_the_settings_keep_coverage_and_Toolbox_margin_within_0..1 = 0.03 s = .
StrategyTest# STRAT-26_a_regex_that_passes_the_classifier_timeout_over_the_catalog_texts_is_refused_and_nothing_is_saved = 0.15 s = .
StrategyTest# STRAT-26_deactivating_is_audited_as_deactivate_and_an_invalid_save_writes_no_audit = 0.04 s = .
StrategyTest# STRAT-26_a_toolbox_or_combo_strategy_carries_no_score_parameters = 0.04 s = .
StrategyTest# STRAT-26_signal_weights_are_nonnegative_integers_and_the_regex_must_compile = 0.04 s = .

Finished in 5.907248s, 9.3106 runs/s, 101.0623 assertions/s.
55 runs, 597 assertions, 0 failures, 0 errors, 0 skips
```
