# layout-refinements proofs

**HEAD**: cb2543c
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 3 pass, 6 fail

| Check | Proof | Result |
| --- | --- | --- |
| LRF-01 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-02 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-03 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-04 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-05 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-06 | `(none)` | **no test names it** - name a test after the requirement |
| LRF-08 | `run unit` | pass |
| LRF-09 | `run unit` | pass |
| LRF-10 | `run unit` | pass |

## Output

`Run unit` - exit 0

```
CardsControllerTest#test_a_regex_that_times_out_shows_the_pt-BR_message_and_keeps_the_filters_(CAT-24) = 0.31 s = .
CardsControllerTest#test_the_default_tab_is_crypt_and_lists_only_crypt_cards_(CAT-08) = 0.14 s = .
CardsControllerTest#test_the_pagination_links_keep_the_regex_flag_(CAT-13) = 0.17 s = .
CardsControllerTest#test_a_bundle/precon_segment_of_a_printing_links_to_that_product's_page_(LRF-10) = 0.14 s = .
CardsControllerTest#test_an_invalid_page_number_falls_back_to_the_first_page = 0.22 s = .
CardsControllerTest#test_the_card_page_links_to_the_winning_decks_that_hold_it,_resolved_lines_only_(TWDA-18) = 0.20 s = .
CardsControllerTest#test_LRF-07_a_chip_offers_superior_only_where_some_card_has_it,_and_library_chips_only_one_level = 0.20 s = .
CardsControllerTest#test_the_expansion_control_lists_the_55_CAT-27_labels_in_order_with_the_canonical_key_as_value,_ANY_selected_(CAT-27) = 0.18 s = .
CardsControllerTest#test_the_total_and_the_page_position_are_shown_in_pt-BR = 0.17 s = .
CardsControllerTest#test_the_sect_control_lists_the_8_CAT-28_options_in_order,_ANY_selected_by_default_(CAT-28) = 0.12 s = .
CardsControllerTest#test_LRF-05_a_chip_label_holds_only_the_discipline_name_besides_its_glyph = 0.14 s = .
CardsControllerTest#test_LRF-06_chip_states_are_accessible_text_and_keep_the_filter's_codes_and_results = 0.21 s = .

Finished in 9.516063s, 9.5628 runs/s, 69.7768 assertions/s.
91 runs, 664 assertions, 0 failures, 0 errors, 0 skips
```
