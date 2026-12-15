# layout-refinements proofs

**HEAD**: 9b4b0fd
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 9 pass, 0 fail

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

## Output

`Run unit` - exit 0

```
Catalog::ImporterTest#test_a_reimport_of_the_unchanged_fixture_keeps_a_held_card_and_its_deck_line_(DECK-04) = 0.17 s = .
Catalog::ImporterTest#test_an_import_with_one_card_removed_and_one_changed_reflects_both_and_keeps_the_other_printings = 0.12 s = .
Catalog::ImporterTest#test_name_search_and_text_search_are_unaccented = 0.09 s = .
Catalog::ImporterTest#test_pruning_a_card_used_only_by_a_TWDA_line_succeeds_and_keeps_the_line_snapshot_(TWDA-08) = 0.16 s = .
Catalog::FilterOptionsTest#test_crypt_lists_only_crypt_clans,_disciplines,_groups_and_capacities = 0.12 s = .
Catalog::FilterOptionsTest#test_library_lists_types,_costs_and_its_own_clans_and_disciplines = 0.09 s = .
Catalog::FilterOptionsTest#test_artists_are_card-level_name_and_id_pairs_of_the_kind = 0.13 s = .
Catalog::FilterOptionsTest#test_traits_come_only_from_the_structured_card_attributes_(CAT-26) = 0.11 s = .
Catalog::FilterOptionsTest#test_expansions_are_the_55_CAT-27_keys_in_order_for_both_kinds,_never_a_raw_Abbrev_(CAT-27,_CAT-32) = 0.13 s = .
Catalog::FilterOptionsTest#test_sects_are_the_8_CAT-28_values_in_order_for_both_kinds_(CAT-28) = 0.12 s = .
Catalog::FilterOptionsTest#test_precons_are_SET_code_pairs_that_exclude_C_U_R_V_and_empty_codes_(CAT-25) = 0.12 s = .
Catalog::FilterOptionsTest#test_superior_levels_are_listed_only_for_disciplines_some_crypt_card_has_at_superior_(LRF-07) = 0.11 s = .

Finished in 9.816830s, 9.2698 runs/s, 67.6389 assertions/s.
91 runs, 664 assertions, 0 failures, 0 errors, 0 skips
```
