# layout-adjustments proofs

**HEAD**: 591c5db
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
DeckSuggestionsControllerTest# is_read-only:_the_GET_changes_neither_the_cards_nor_updated_at_(SUG-10) = 0.04 s = .
DeckSuggestionsControllerTest# LAY-38_the_affinity_explanation_draws_the_svg_of_a_matched_card_type = 0.05 s = .
DeckSuggestionsControllerTest# the_legal_groups_filter_starts_checked_and_the_illegal_crypt_notice_shows_only_when_it_hides_the_crypt_(USA-05,_USA-07) = 0.18 s = .
DeckSuggestionsControllerTest# PATCH_saves_the_preference_and_redirects_303_keeping_section,_filters_and_page_(USA-04,_USA-51) = 0.16 s = .
DeckSuggestionsControllerTest# style=1_with_a_non-empty_profile_still_honors_legal_groups_and_owned_(G-03) = 0.05 s = .
DeckSuggestionsControllerTest# a_clan_match_is_explained_over_the_crypt_(STY-08,_STY-12) = 0.05 s = .
DeckSuggestionsControllerTest# candidate_links_break_out_of_the_frame_to_the_card_page_(SUG-10) = 0.04 s = .
DeckSuggestionsControllerTest# ownership_shows_only_with_owned=1_and_never_for_a_candidate_with_no_copies_(SUG-08) = 0.07 s = .
DeckSuggestionsControllerTest# the_main_seed_is_a_bold_link_out_of_the_frame_and_the_other_pairs_sit_in_a_closed_section_(USA-39,_USA-40,_USA-54) = 0.06 s = .
DeckSuggestionsControllerTest# the_style_checkbox_reflects_the_saved_preference_and_submits_its_own_PATCH_form_(USA-04) = 0.06 s = .
DeckSuggestionsControllerTest# seeds_that_appear_in_no_TWDA_deck_show_the_no-suggestions_state_(SUG-09) = 0.04 s = .
DeckSuggestionsControllerTest# a_candidate_that_is_itself_the_only_seed_has_no_pair_to_show_(SUG-04) = 0.04 s = .

Finished in 13.917364s, 32.4774 runs/s, 380.2444 assertions/s.
452 runs, 5292 assertions, 0 failures, 0 errors, 0 skips
```
