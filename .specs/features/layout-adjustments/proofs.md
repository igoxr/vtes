# layout-adjustments proofs

**HEAD**: 1bb4f5a
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 52 pass, 6 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `browser captures/menu.running.png` | **diverges** (screens.md) |
| C2 | `browser captures/precons.running.png` | **diverges** (screens.md) |
| C3 | `browser captures/twda.running.png` | **diverges** (screens.md) |
| C4 | `browser captures/collection.running.png` | **diverges** (screens.md) |
| C5 | `browser captures/decks-header.running.png` | **diverges** (screens.md) |
| C6 | `browser captures/decks-new.running.png` | **diverges** (screens.md) |
| C7 | `walk - /precons/sw-pb e /twda/10109, ponteiro, Tab e emulação de toque` | pass (Walked) |
| C8 | `walk - /decks/new, clicar em cada chip e conferir que a URL e a lista de decks não mudam` | pass (Walked) |
| C9 | `walk - /cards?kind=crypt, ciclar Animalism e Auspex` | pass (Walked) |
| C10 | `walk - página de uma carta com cada uma e comparação com static.krcg.org/svg/disc/inf/{flight,jus,vin}.svg` | pass (Walked) |
| C11 | `walk - /precons/sw-pb com a aba de rede aberta, depois da S10` | pass (Walked) |
| LAY-01 | `run all` | pass |
| LAY-02 | `run all` | pass |
| LAY-03 | `run all` | pass |
| LAY-04 | `run all` | pass |
| LAY-05 | `run all` | pass |
| LAY-22 | `run all` | pass |
| LAY-23 | `run all` | pass |
| LAY-06 | `run all` | pass |
| LAY-07 | `run all` | pass |
| LAY-08 | `run all` | pass |
| LAY-09 | `run all` | pass |
| LAY-24 | `run all` | pass |
| LAY-25 | `run all` | pass |
| LAY-26 | `run all` | pass |
| LAY-33 | `run all` | pass |
| LAY-35 | `run all` | pass |
| LAY-43 | `run all` | pass |
| LAY-10 | `run all` | pass |
| LAY-11 | `run all` | pass |
| LAY-12 | `run all` | pass |
| LAY-13 | `run all` | pass |
| LAY-27 | `run all` | pass |
| LAY-28 | `run all` | pass |
| LAY-34 | `run all` | pass |
| LAY-40 | `run all` | pass |
| LAY-37 | `run all` | pass |
| LAY-14 | `run all` | pass |
| LAY-15 | `run all` | pass |
| LAY-16 | `run all` | pass |
| LAY-36 | `run all` | pass |
| LAY-17 | `run all` | pass |
| LAY-18 | `run all` | pass |
| LAY-19 | `run all` | pass |
| LAY-20 | `run all` | pass |
| LAY-21 | `run all` | pass |
| LAY-29 | `run all` | pass |
| LAY-30 | `run all` | pass |
| LAY-31 | `run all` | pass |
| LAY-32 | `run all` | pass |
| LAY-38 | `run all` | pass |
| LAY-39 | `run all` | pass |
| LAY-42 | `run all` | pass |
| LAY-41 | `run all` | pass |
| LAY-44 | `run all` | pass |
| LAY-45 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
CardsControllerTest# the_catalog_is_public_and_needs_no_session_(CAT-15) = 0.05 s = .
CardsControllerTest# LAY-38_the_library_filters_draw_a_svg_on_each_type_and_discipline_chip = 0.05 s = .
CardsControllerTest# the_card-level_artists_are_listed_in_source_order_(CAT-17) = 0.06 s = .
CardsControllerTest# a_NUL_byte_in_the_term_does_not_break_the_public_page = 0.06 s = .
CardsControllerTest# the_breadcrumb_is_a_full-width_sticky_bar_right_below_the_top_bar,_its_items_centred_with_the_house_(LRF-24) = 0.11 s = .
CardsControllerTest# card,_precon_and_TWDA_details_share_the_detail_frame:_sidebar,_navbar,_centred_page_bar;_listings_do_not_(LRF-19) = 0.18 s = .
CardsControllerTest# the_card_page_links_to_the_winning_decks_that_hold_it,_resolved_lines_only_(TWDA-18) = 0.07 s = .
CardsControllerTest# the_official_text_keeps_its_line_breaks_and_is_escaped = 0.06 s = .
CardsControllerTest# the_breadcrumb_replaces_the_way_back_on_the_details;_the_card_bar_holds_only_the_trail_(LRF-23) = 0.10 s = .
CardsControllerTest# the_expansion_control_lists_the_55_CAT-27_labels_in_order_with_the_canonical_key_as_value,_ANY_selected_(CAT-27) = 0.07 s = .
CardsControllerTest# an_unknown_kind_falls_back_to_crypt = 0.06 s = .
CardsControllerTest# NUL_bytes_in_a_regex_term_or_in_an_array_filter_do_not_break_the_page = 0.08 s = .

Finished in 16.123571s, 27.9715 runs/s, 327.9670 assertions/s.
451 runs, 5288 assertions, 0 failures, 0 errors, 0 skips
```
