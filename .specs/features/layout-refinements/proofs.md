# layout-refinements proofs

**HEAD**: f4b368c
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 21 pass, 1 fail

| Check | Proof | Result |
| --- | --- | --- |
| LRF-01 | `run unit` | pass |
| LRF-02 | `run unit` | pass |
| LRF-03 | `run unit` | pass |
| LRF-04 | `run unit` | pass |
| LRF-05 | `run unit` | pass |
| LRF-06 | `run unit` | pass |
| LRF-08 | `run unit` | pass |
| LRF-09 | `run unit` | pass |
| LRF-10 | `run unit` | pass |
| LRF-12 | `run unit` | pass |
| LRF-13 | `run unit` | pass |
| LRF-14 | `run unit` | pass |
| LRF-15 | `run unit` | pass |
| LRF-16 | `run unit` | pass |
| LRF-17 | `run unit` | pass |
| LRF-18 | `run unit` | pass |
| LRF-19 | `run unit` | pass |
| LRF-22 | `run unit` | pass |
| LRF-23 | `run unit` | pass |
| LRF-24 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-20 | `run unit` | pass |
| LRF-21 | `run unit` | pass |

## Output

`Run unit` - exit 0

```
Catalog::FilterOptionsTest#test_artists_are_card-level_name_and_id_pairs_of_the_kind = 0.03 s = .
Catalog::FilterOptionsTest#test_sects_are_the_8_CAT-28_values_in_order_for_both_kinds_(CAT-28) = 0.05 s = .
Catalog::FilterOptionsTest#test_superior_levels_are_listed_only_for_disciplines_some_crypt_card_has_at_superior_(LRF-07) = 0.04 s = .
Catalog::FilterOptionsTest#test_traits_come_only_from_the_structured_card_attributes_(CAT-26) = 0.05 s = .
Catalog::FilterOptionsTest#test_expansions_are_the_55_CAT-27_keys_in_order_for_both_kinds,_never_a_raw_Abbrev_(CAT-27,_CAT-32) = 0.04 s = .
Catalog::FilterOptionsTest#test_library_lists_types,_costs_and_its_own_clans_and_disciplines = 0.04 s = .
Components::DisciplineChipComponentTest#test_a_chip_offers_only_the_levels_the_data_has_(LRF-07) = 0.00 s = .
Components::DisciplineChipComponentTest#test_without_a_param_the_chip_only_reads_one_fixed_level,_with_its_glyph_and_accessible_level_(LRF-02) = 0.00 s = .
Catalog::FilterOptionsTest#test_crypt_lists_only_crypt_clans,_disciplines,_groups_and_capacities = 0.03 s = .
Components::DisciplineChipComponentTest#test_every_state_is_exposed_as_accessible_text_and_submits_the_filter's_codes_(LRF-06) = 0.00 s = .
Components::DisciplineChipComponentTest#test_basic_and_superior_show_only_the_name,_the_glyph_of_the_state_changes_(LRF-05) = 0.00 s = .
Components::DisciplineChipComponentTest#test_one_chip_holds_the_cycle_unselected,_basic,_superior_in_order,_each_state_on_its_own_box_(LRF-04) = 0.01 s = .

Finished in 5.608813s, 19.0771 runs/s, 159.9269 assertions/s.
107 runs, 897 assertions, 0 failures, 0 errors, 0 skips
```
