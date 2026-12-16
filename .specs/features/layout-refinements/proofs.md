# layout-refinements proofs

**HEAD**: 48cf8c0
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 23 pass, 2 fail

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
| LRF-24 | `run unit` | pass |
| LRF-25 | `run unit` | pass |
| LRF-26 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-27 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-20 | `run unit` | pass |
| LRF-21 | `run unit` | pass |

## Output

`Run unit` - exit 0

```
PreconsControllerTest#test_an_unknown_product_answers_not_found = 0.03 s = .
PreconsControllerTest#test_the_listing_and_the_main_nav_link_to_the_precons_page_(LRF-08) = 0.04 s = .
PreconsControllerTest#test_a_precon_header_shows_Expansão,_Código_and_the_crypt_and_library_totals;_date,_back_and_card_links_stay_(LRF-15) = 0.06 s = .
PreconsControllerTest#test_a_product_with_only_one_kind_of_card_omits_the_other_section_(LRF-09) = 0.04 s = .
Catalog::FilterOptionsTest#test_artists_are_card-level_name_and_id_pairs_of_the_kind = 0.06 s = .
Catalog::FilterOptionsTest#test_precons_are_SET_code_pairs_that_exclude_C_U_R_V_and_empty_codes_(CAT-25) = 0.05 s = .
Catalog::FilterOptionsTest#test_crypt_lists_only_crypt_clans,_disciplines,_groups_and_capacities = 0.04 s = .
Catalog::FilterOptionsTest#test_traits_come_only_from_the_structured_card_attributes_(CAT-26) = 0.04 s = .
Catalog::FilterOptionsTest#test_expansions_are_the_55_CAT-27_keys_in_order_for_both_kinds,_never_a_raw_Abbrev_(CAT-27,_CAT-32) = 0.03 s = .
Catalog::FilterOptionsTest#test_superior_levels_are_listed_only_for_disciplines_some_crypt_card_has_at_superior_(LRF-07) = 0.04 s = .
Catalog::FilterOptionsTest#test_library_lists_types,_costs_and_its_own_clans_and_disciplines = 0.04 s = .
Catalog::FilterOptionsTest#test_sects_are_the_8_CAT-28_values_in_order_for_both_kinds_(CAT-28) = 0.03 s = .

Finished in 5.407422s, 20.1575 runs/s, 174.0201 assertions/s.
109 runs, 941 assertions, 0 failures, 0 errors, 0 skips
```
