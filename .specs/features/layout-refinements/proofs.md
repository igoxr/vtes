# layout-refinements proofs

**HEAD**: efcb987
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 11 pass, 0 fail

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

## Output

`Run unit` - exit 0

```
Catalog::PreconsTest#test_quantities_are_aggregated_per_card_and_a_missing_number_is_one_copy,_as_VEKN_states_(LRF-09) = 0.00 s = .
Catalog::PreconsTest#test_only_segments_outside_the_booster_rarities_and_print-on-demand_become_products_(LRF-08) = 0.00 s = .
Catalog::PreconsTest#test_a_product_with_a_non-integer_quantity_has_no_identifiable_list_and_is_not_published_(LRF-09) = 0.00 s = .
PreconsControllerTest#test_a_product_shows_its_crypt_and_library_cards_with_the_source_quantities_(LRF-09) = 0.13 s = .
Catalog::FilterOptionsTest#test_sects_are_the_8_CAT-28_values_in_order_for_both_kinds_(CAT-28) = 0.15 s = .
Catalog::FilterOptionsTest#test_traits_come_only_from_the_structured_card_attributes_(CAT-26) = 0.12 s = .
Catalog::FilterOptionsTest#test_expansions_are_the_55_CAT-27_keys_in_order_for_both_kinds,_never_a_raw_Abbrev_(CAT-27,_CAT-32) = 0.12 s = .
Catalog::FilterOptionsTest#test_precons_are_SET_code_pairs_that_exclude_C_U_R_V_and_empty_codes_(CAT-25) = 0.19 s = .
Catalog::FilterOptionsTest#test_library_lists_types,_costs_and_its_own_clans_and_disciplines = 0.10 s = .
Catalog::FilterOptionsTest#test_superior_levels_are_listed_only_for_disciplines_some_crypt_card_has_at_superior_(LRF-07) = 0.18 s = .
Catalog::FilterOptionsTest#test_crypt_lists_only_crypt_clans,_disciplines,_groups_and_capacities = 0.10 s = .
Catalog::FilterOptionsTest#test_artists_are_card-level_name_and_id_pairs_of_the_kind = 0.13 s = .

Finished in 10.556661s, 9.0938 runs/s, 67.6350 assertions/s.
96 runs, 714 assertions, 0 failures, 0 errors, 0 skips
```
