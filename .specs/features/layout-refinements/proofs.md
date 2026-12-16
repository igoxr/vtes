# layout-refinements proofs

**HEAD**: f0a7d43
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 22 pass, 0 fail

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
| LRF-20 | `run unit` | pass |
| LRF-21 | `run unit` | pass |

## Output

`Run unit` - exit 0

```
Catalog::ImporterTest#test_valid_import_publishes_the_fixture_counts = 0.02 s = .
Catalog::ImporterTest#test_a_reimport_of_the_unchanged_fixture_keeps_a_held_card_and_its_deck_line_(DECK-04) = 0.06 s = .
Catalog::ImporterTest#test_pruning_a_card_used_only_by_a_TWDA_line_succeeds_and_keeps_the_line_snapshot_(TWDA-08) = 0.05 s = .
Catalog::ImporterTest#test_an_import_that_prunes_a_card_in_nobody's_deck_or_collection_still_succeeds_(DECK-04) = 0.05 s = .
Catalog::ImporterTest#test_pruning_the_clan_and_disciplines_a_TWDA_deck_snapshot_names_succeeds_and_keeps_the_archetype_(TWDA-08) = 0.08 s = .
Catalog::ImporterTest#test_imported_relations_match_the_source_(CAT-01,_CAT-02,_CAT-03) = 0.04 s = .
Catalog::ImporterTest#test_an_import_that_would_prune_a_collected_printing_fails_and_leaves_catalog_and_collection_intact_(COL-06) = 0.07 s = .
Catalog::PreconsTest#test_only_segments_outside_the_booster_rarities_and_print-on-demand_become_products_(LRF-08) = 0.00 s = .
Catalog::PreconsTest#test_quantities_are_aggregated_per_card_and_a_missing_number_is_one_copy,_as_VEKN_states_(LRF-09) = 0.00 s = .
Catalog::PreconsTest#test_two_products_that_would_share_a_slug_are_an_error = 0.00 s = .
Catalog::PreconsTest#test_a_product_with_a_non-integer_quantity_has_no_identifiable_list_and_is_not_published_(LRF-09) = 0.00 s = .
Catalog::ImporterTest#test_an_exception_after_the_upserts_rolls_everything_back = 0.05 s = .

Finished in 5.706866s, 18.9246 runs/s, 160.8589 assertions/s.
108 runs, 918 assertions, 0 failures, 0 errors, 0 skips
```
