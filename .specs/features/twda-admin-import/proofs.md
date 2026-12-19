# twda-admin-import proofs

**HEAD**: d6a2e12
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
DeckSuggestionsControllerTest#test_a_clan_match_is_explained_over_the_crypt_(STY-08,_STY-12) = 0.16 s = .
DeckSuggestionsControllerTest#test_another_user's_deck,_private_or_public,_and_a_missing_id_are_404;_a_visitor_goes_to_login_(SUG-11) = 0.11 s = .
DeckSuggestionsControllerTest#test_lists_candidates_with_support,_frequency_and_the_best_seed_pair_in_the_PORO_order_(SUG-03,_SUG-04) = 0.11 s = .
DeckSuggestionsControllerTest#test_the_preference_saved_on_one_deck_holds_on_the_others_(USA-01) = 0.27 s = .
DeckSuggestionsControllerTest#test_the_factor_shows_the_four_ordering_decimals,_so_1.125_is_not_rounded_to_1,13_(G-04) = 0.13 s = .
DeckSuggestionsControllerTest#test_the_affinity_explanation_escapes_the_profile_bucket_names_(G-02) = 0.15 s = .
DeckSuggestionsControllerTest#test_the_panel_has_no_style_parameter:_the_saved_preference_drives_it_and_pagination_leaves_it_out_(STY-09,_USA-52) = 0.45 s = .
DeckSuggestionsControllerTest#test_the_owned_filter_starts_unchecked_and_independent_from_the_highlight,_and_shows_the_Coleção_column_(USA-11,_USA-53,_SUG-08) = 0.31 s = .
DeckSuggestionsControllerTest#test_form_parameters_reach_the_PORO_and_the_controls_reflect_them_(SUG-05,_SUG-06,_SUG-07) = 0.08 s = .
DeckSuggestionsControllerTest#test_seeds_that_appear_in_no_TWDA_deck_show_the_no-suggestions_state_(SUG-09) = 0.12 s = .
DeckSuggestionsControllerTest#test_style=1_keeps_support,_frequency_and_pair_and_shows_the_factor_and_the_matched_buckets_in_pt-BR_(STY-08,_STY-12) = 0.08 s = .
DeckSuggestionsControllerTest#test_the_pair_says_'1_de_1_deck'_in_the_singular_(G-06) = 0.15 s = .

Finished in 26.172281s, 12.4177 runs/s, 166.9705 assertions/s.
325 runs, 4370 assertions, 0 failures, 0 errors, 0 skips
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
C2 success=true decks=4736 read=1.69s VmRSS before=100MiB after=397MiB delta=297MiB
```
