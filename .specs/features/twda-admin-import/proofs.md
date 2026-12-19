# twda-admin-import proofs

**HEAD**: 12da1b2
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 35 pass, 2 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `visit - servidor de desenvolvimento com usuários admin, moderator e sem papel (users:grant_role), um deles com` | **fail** |
| C3 | `visit - servidor de desenvolvimento, usuário logado com e sem avatar e visitante, percorrendo cartas, decks, T` | **fail** |
| C2 | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin` | pass |
| TAI-01 | `run all` | pass |
| TAI-02 | `run all` | pass |
| TAI-03 | `run all` | pass |
| TAI-04 | `run all` | pass |
| TAI-05 | `run all` | pass |
| TAI-06 | `run all` | pass |
| TAI-07 | `run all` | pass |
| TAI-08 | `run all` | pass |
| TAI-09 | `run all` | pass |
| TAI-10 | `run all` | pass |
| TAI-11 | `run all` | pass |
| TAI-12 | `run all` | pass |
| TAI-13 | `run all` | pass |
| TAI-14 | `run all` | pass |
| TAI-15 | `run all` | pass |
| TAI-16 | `run all` | pass |
| TAI-17 | `run all` | pass |
| TAI-18 | `run all` | pass |
| TAI-19 | `run all` | pass |
| TAI-20 | `run all` | pass |
| TAI-21 | `run all` | pass |
| TAI-22 | `run all` | pass |
| TAI-23 | `run all` | pass |
| TAI-24 | `run all` | pass |
| TAI-25 | `run all` | pass |
| TAI-26 | `run all` | pass |
| TAI-27 | `run all` | pass |
| TAI-28 | `run all` | pass |
| TAI-29 | `run all` | pass |
| TAI-30 | `run all` | pass |
| TAI-31 | `run all` | pass |
| TAI-32 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
DeckSuggestionsControllerTest#test_PATCH_leaves_out_a_page_that_is_not_a_positive_integer_(USA-51) = 0.12 s = .
DeckSuggestionsControllerTest#test_the_style_checkbox_reflects_the_saved_preference_and_submits_its_own_PATCH_form_(USA-04) = 0.24 s = .
DeckSuggestionsControllerTest#test_lists_candidates_with_support,_frequency_and_the_best_seed_pair_in_the_PORO_order_(SUG-03,_SUG-04) = 0.13 s = .
DeckSuggestionsControllerTest#test_the_main_seed_is_a_bold_link_out_of_the_frame_and_the_other_pairs_sit_in_a_closed_section_(USA-39,_USA-40,_USA-54) = 0.21 s = .
DeckSuggestionsControllerTest#test_the_owned_filter_starts_unchecked_and_independent_from_the_highlight,_and_shows_the_Coleção_column_(USA-11,_USA-53,_SUG-08) = 0.33 s = .
DeckSuggestionsControllerTest#test_card_and_seed_names_are_escaped,_never_rendered_as_markup_(G-04) = 0.15 s = .
DeckSuggestionsControllerTest#test_style=1_past_the_last_page_offers_the_last_page_and_no_previous_link_(G-03) = 0.60 s = .
HomeControllerTest#test_the_landing_shows_the_logo,_a_card_search_sent_to_GET_/cards_with_q,_and_one_shortcut_per_side_(DSV-06,_DSV-07,_BSD-18) = 0.10 s = .
HomeControllerTest#test_root_is_public = 0.02 s = .
HomeControllerTest#test_one_frame_joins_the_two_shortcuts,_library_first,_with_the_brand_diagonal_as_its_border_(DSV-07,_BSD-18) = 0.02 s = .
HomeControllerTest#test_the_landing_search_lands_on_the_catalog_with_the_term_and_the_chosen_side_(DSV-06,_BSD-18) = 0.05 s = .
DeckSuggestionsControllerTest#test_PATCH_requires_the_CSRF_token_(USA-04) = 0.37 s = .

Finished in 27.147995s, 12.0451 runs/s, 161.1537 assertions/s.
327 runs, 4375 assertions, 0 failures, 0 errors, 0 skips
```

`visit - servidor de desenvolvimento com usuários admin, moderator e sem papel (users:grant_role), um deles com` - exit 2

```
/usr/bin/bash: -c: line 1: syntax error near unexpected token `('
/usr/bin/bash: -c: line 1: `visit - servidor de desenvolvimento com usuários admin, moderator e sem papel (`users:grant_role`), um deles com `avatar` anexado pelo console (`user.avatar.attach(io: File.open("test/fixtures/files/avatar.png"), filename: "avatar.png")`), envio de `test/fixtures/files/twda_sample.json` em `/admin/twda_imports`, depois o roteiro (b)–(f) em janela larga e estreita, só teclado na parte (d); sem teste de navegador (AD-014)'
```

`visit - servidor de desenvolvimento, usuário logado com e sem avatar e visitante, percorrendo cartas, decks, T` - exit 2

```
/usr/bin/bash: -c: line 1: syntax error near unexpected token `('
/usr/bin/bash: -c: line 1: `visit - servidor de desenvolvimento, usuário logado com e sem avatar e visitante, percorrendo cartas, decks, TWDA, coleção, importações, administração e as páginas de autenticação; sem teste de navegador (AD-014)'
```

`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin` - exit 0

```
C2 success=true decks=4736 read=2.09s VmRSS before=100MiB after=397MiB delta=297MiB
```
