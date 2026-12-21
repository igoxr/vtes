# layout-adjustments proofs

**HEAD**: a8d433d
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 58 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `browser captures/menu.running.png` | pass |
| C2 | `browser captures/precons.running.png` | pass |
| C3 | `browser captures/twda.running.png` | pass |
| C4 | `browser captures/collection.running.png` | pass |
| C5 | `browser captures/decks-header.running.png` | pass |
| C6 | `browser captures/decks-new.running.png` | pass |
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
PreconsControllerTest# an_unknown_product_answers_not_found = 0.05 s = .
PreconsControllerTest# LAY-03_the_precon_detail_shows_the_header,_then_the_crypt_and_then_the_library = 0.06 s = .
PreconsControllerTest# TWDA_and_precon_details_render_through_the_same_deck_detail_component_(LRF-14) = 0.06 s = .
PreconsControllerTest# LAY-22_a_search_narrows_the_lists_by_name,_and_one_without_results_keeps_both_sections_and_their_totals = 0.07 s = .
PreconsControllerTest# the_listing_and_the_main_nav_link_to_the_precons_page_(LRF-08) = 0.04 s = .
PreconsControllerTest# LAY-39_each_card_line_of_the_detail_opens_a_preview,_with_no_image_request_outside_the_app = 0.05 s = .
PreconsControllerTest# list_lines_keep_count,_name,_links,_unresolved_names,_comments_and_types_as_badges,_with_no_clan_or_sect_(LRF-17) = 0.06 s = .
PreconsControllerTest# LAY-22_a_precon_crypt_line_shows_the_capacity,_the_disciplines_as_KRCG_chips_and_the_group,_without_the_clan = 0.06 s = .
PreconsControllerTest# LAY-05_card_links_and_the_breadcrumb_keep_their_destinations,_and_a_missing_release_date_leaves_nothing = 0.07 s = .
PreconsControllerTest# LAY-22_the_crypt_has_its_description_and_summaries,_and_the_header_searches_and_jumps_to_the_sections = 0.09 s = .
PreconsControllerTest# a_field_the_source_did_not_give_leaves_no_badge_and_no_value_(LRF-18) = 0.07 s = .
PreconsControllerTest# a_product_with_only_one_kind_of_card_omits_the_other_section_(LRF-09) = 0.03 s = .

Finished in 16.619001s, 27.3181 runs/s, 318.8519 assertions/s.
454 runs, 5299 assertions, 0 failures, 0 errors, 0 skips
```
