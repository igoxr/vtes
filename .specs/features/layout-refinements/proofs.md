# layout-refinements proofs

**HEAD**: f729de5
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
Catalog::ImporterTest#test_the_load_publishes_the_bundle/precon_segments_of_the_source_with_their_cards_and_quantities_(LRF-08,_LRF-09) = 0.10 s = .
Catalog::ImporterTest#test_imported_relations_match_the_source_(CAT-01,_CAT-02,_CAT-03) = 0.12 s = .
Catalog::ImporterTest#test_an_invalid_ZIP_leaves_the_previously_imported_catalog_identical_(CAT-05) = 0.11 s = .
Catalog::ImporterTest#test_an_import_while_another_connection_holds_the_lock_fails_and_changes_nothing = 0.04 s = .
Catalog::ImporterTest#test_an_import_that_prunes_a_printing_nobody_collects_still_succeeds_(COL-06) = 0.19 s = .
Catalog::ImporterTest#test_pruning_the_clan_and_disciplines_a_TWDA_deck_snapshot_names_succeeds_and_keeps_the_archetype_(TWDA-08) = 0.21 s = .
Catalog::ImporterTest#test_a_reimport_keeps_precon_IDs_and_slugs,_and_follows_cards_that_leave_or_change_(LRF-09) = 0.24 s = .
PreconsControllerTest#test_a_product_shows_its_crypt_and_library_cards_with_the_source_quantities_(LRF-09) = 0.11 s = .
PreconsControllerTest#test_the_listing_shows_every_loaded_bundle/precon_by_label_and_links_to_its_detail_(LRF-08) = 0.11 s = .
PreconsControllerTest#test_an_unknown_product_answers_not_found = 0.10 s = .
PreconsControllerTest#test_a_product_with_only_one_kind_of_card_omits_the_other_section_(LRF-09) = 0.10 s = .
PreconsControllerTest#test_the_listing_and_the_main_nav_link_to_the_precons_page_(LRF-08) = 0.11 s = .

Finished in 9.824421s, 9.5680 runs/s, 70.2331 assertions/s.
94 runs, 690 assertions, 0 failures, 0 errors, 0 skips
```
