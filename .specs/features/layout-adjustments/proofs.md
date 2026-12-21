# layout-adjustments proofs

**HEAD**: be4d677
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
TwdaDecksControllerTest# STRAT-14_a_non-admin_sees_the_corrected_category_with_the_corrigida_badge,_without_the_admin_or_the_history = 0.09 s = .
TwdaDecksControllerTest# the_number_of_queries_does_not_grow_with_the_number_of_decks = 0.09 s = .
TwdaDecksControllerTest# a_deck_with_null_country,_score,_end_date,_url,_author_and_comment_renders_without_those_labels_(TWDA-05) = 0.01 s = .
TwdaDecksControllerTest# an_empty_name_shows_the_fallback_title = 0.01 s = .
TwdaDecksControllerTest# LAY-07_every_persisted_type_of_a_line_is_shown,_double_types_included = 0.04 s = .
TwdaDecksControllerTest# a_deck_without_clan_shows_Sem_clã_and_every_label_comes_from_the_locale_(TWDA-17,_TWDA-20) = 0.01 s = .
TwdaDecksControllerTest# LAY-24_the_header_gives_the_result,_event_and_strategy,_the_pilot_and_totals,_and_five_summary_cards_in_order = 0.02 s = .
TwdaDecksControllerTest# STRAT-06_the_list_shows_the_strategy_apart_from_the_archetype_and_filters_by_it = 0.08 s = .
TwdaDecksControllerTest# LAY-09_card,_archetype,_clan,_discipline_and_return_links_keep_their_destinations = 0.03 s = .
TwdaDecksControllerTest# LAY-25_a_crypt_line_carries_capacity,_group,_clan_and_disciplines,_and_the_library_boxes_count_each_card_once = 0.04 s = .
TwdaDecksControllerTest# no_results_show_the_pt-BR_empty_state = 0.01 s = .
TwdaDecksControllerTest# the_page_shows_each_line_with_quantity,_source_label,_comment_and_status_(TWDA-16,_18) = 0.04 s = .

Finished in 13.623722s, 33.1774 runs/s, 388.4401 assertions/s.
452 runs, 5292 assertions, 0 failures, 0 errors, 0 skips
```
