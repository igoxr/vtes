# layout-adjustments proofs

**HEAD**: d12b3f1
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 162 pass, 2 fail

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
| C12 | `browser captures/deck.running.png` | **diverges** (screens.md) |
| C13 | `walk - /decks/:id como dono, teclado e ponteiro, incluindo voltar no navegador` | pass (Walked) |
| C14 | `walk - /decks/:id como dono` | pass (Walked) |
| C15 | `walk - /decks/:id como dono, uma carta de cada lista` | pass (Walked) |
| C16 | `walk - /decks/:id/edit a 1024px e a 320px` | pass (Walked) |
| C17 | `walk - /cards, /decks e /decks/:id, Tab e emulação de forced-colors: active` | pass (Walked) |
| C18 | `walk - páginas de C1 a C6, /cards, /account, /admin/strategies e a prévia da importação` | pass (Walked) |
| C19 | `walk - /decks/:id e /twda/10109 lado a lado, a 320, 768, 1024 e 1440px` | pass (Walked) |
| C20 | `walk - /style_profile com e sem cartas, a 320 e 1024px` | pass (Walked) |
| C21 | `walk - /decks/:id, sugestões, /precons/sw-pb e /twda/10109, por ponteiro, Tab e toque` | pass (Walked) |
| C22 | `walk - uma carta de cripta e uma de biblioteca em cada tela de C21, e uma carta sem imagem local` | pass (Walked) |
| C23 | `browser captures/meu-estilo.running.png` | pass |
| C25 | `browser captures/estatisticas.running.png` | pass |
| C26 | `walk - /decks/:id como dono e visitante, /precons/sw-pb e /twda/10109, por ponteiro e teclado` | pass (Walked) |
| C27 | `walk - /decks/:id como dono e visitante, /style_profile, /precons/sw-pb e /twda/10109, a 320, 768 e 1024px` | pass (Walked) |
| C28 | `walk - /decks/:id como dono, Tab e emulação de forced-colors: active` | pass (Walked) |
| C29 | `walk - /decks/:id como dono e visitante, com carta de dois tipos, /precons/sw-pb e /twda/10109, a 320, 768, 10` | pass (Walked) |
| C30 | `walk - /decks/:id como dono e visitante, /precons/sw-pb e /twda/10109, nos três modos, a 320 e 1024px; como do` | pass (Walked) |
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
| LAY-46 | `run all` | pass |
| LAY-47 | `run all` | pass |
| LAY-48 | `run all` | pass |
| LAY-49 | `run all` | pass |
| LAY-50 | `run all` | pass |
| LAY-51 | `run all` | pass |
| LAY-52 | `run all` | pass |
| LAY-53 | `run all` | pass |
| LAY-54 | `run all` | pass |
| LAY-55 | `run all` | pass |
| LAY-56 | `run all` | pass |
| LAY-57 | `run all` | pass |
| LAY-58 | `run all` | pass |
| LAY-59 | `run all` | pass |
| LAY-60 | `run all` | pass |
| LAY-61 | `run all` | pass |
| LAY-62 | `run all` | pass |
| LAY-63 | `run all` | pass |
| LAY-64 | `run all` | pass |
| LAY-65 | `run all` | pass |
| LAY-66 | `run all` | pass |
| LAY-67 | `run all` | pass |
| LAY-68 | `run all` | pass |
| LAY-69 | `run all` | pass |
| LAY-70 | `run all` | pass |
| LAY-71 | `run all` | pass |
| LAY-72 | `run all` | pass |
| LAY-73 | `run all` | pass |
| LAY-74 | `run all` | pass |
| LAY-75 | `run all` | pass |
| LAY-76 | `run all` | pass |
| LAY-77 | `run all` | pass |
| LAY-78 | `run all` | pass |
| LAY-79 | `run all` | pass |
| LAY-80 | `run all` | pass |
| LAY-81 | `run all` | pass |
| LAY-82 | `run all` | pass |
| LAY-83 | `run all` | pass |
| LAY-84 | `run all` | pass |
| LAY-85 | `run all` | pass |
| LAY-86 | `run all` | pass |
| LAY-87 | `run all` | pass |
| LAY-88 | `run all` | pass |
| LAY-89 | `run all` | pass |
| LAY-90 | `run all` | pass |
| LAY-91 | `run all` | pass |
| LAY-92 | `run all` | pass |
| LAY-93 | `run all` | pass |
| LAY-94 | `run all` | pass |
| LAY-95 | `run all` | pass |
| LAY-96 | `run all` | pass |
| LAY-98 | `run all` | pass |
| LAY-99 | `run all` | pass |
| LAY-100 | `run all` | pass |
| LAY-101 | `run all` | pass |
| LAY-102 | `run all` | pass |
| LAY-103 | `run all` | pass |
| LAY-104 | `run all` | pass |
| LAY-105 | `run all` | pass |
| LAY-106 | `run all` | pass |
| LAY-107 | `run all` | pass |
| LAY-108 | `run all` | pass |
| LAY-109 | `run all` | pass |
| LAY-110 | `run all` | pass |
| LAY-111 | `run all` | pass |
| LAY-112 | `run all` | pass |
| LAY-113 | `run all` | pass |
| LAY-114 | `run all` | pass |
| LAY-115 | `run all` | pass |
| LAY-116 | `run all` | pass |
| LAY-117 | `run all` | pass |
| LAY-118 | `run all` | pass |
| LAY-119 | `run all` | pass |
| LAY-120 | `run all` | pass |
| LAY-121 | `run all` | pass |
| LAY-122 | `run all` | pass |
| LAY-123 | `run all` | pass |
| LAY-124 | `run all` | pass |
| LAY-125 | `run all` | pass |
| LAY-126 | `run all` | pass |
| LAY-127 | `run all` | pass |
| LAY-128 | `(none)` | **no test names it** - name a test after the requirement |
| LAY-129 | `run all` | pass |
| LAY-130 | `run all` | pass |
| LAY-131 | `run all` | pass |
| LAY-132 | `check C30` | pass |
| LAY-133 | `run all` | pass |
| LAY-134 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Deck::SuggestionsTest# the_owned_filter_is_off_by_default_and_for_invalid_values_(USA-08,_USA-49) = 0.20 s = .
Deck::SuggestionsTest# owned_copies_are_left_out_when_the_highlight_is_off_or_invalid_(SUG-08) = 0.16 s = .
Deck::SuggestionsTest# the_pair_is_the_seed_found_with_the_candidate_in_most_decks_(SUG-04) = 0.20 s = .
Deck::SuggestionsTest# unresolved_TWDA_lines_are_ignored,_the_resolved_lines_of_the_deck_still_count_(SUG-15) = 0.20 s = .
Deck::SuggestionsTest# the_number_of_queries_does_not_grow_with_the_candidates_(SUG-12) = 0.48 s = .
Deck::SuggestionsTest# names_equal_once_unaccented_tie_on_the_normalized_name_and_fall_back_to_id_(SUG-03,_SUG-14) = 0.15 s = .
Deck::SuggestionsTest# the_highlight_costs_one_query_whatever_the_page_size,_and_none_when_off_(SUG-12) = 0.97 s = .
Deck::SuggestionsTest# the_factor_is_0.75_with_no_bucket_in_the_profile,_1.25_at_the_top_of_every_dimension,_1.125_halfway_(STY-10) = 0.45 s = .
Deck::SuggestionsTest# an_empty_profile_stays_neutral_with_the_preference_on:_factor_1_and_F5_order_(USA-48,_STY-04) = 0.13 s = .
Deck::SuggestionsTest# the_illegal_crypt_notice_needs_the_filter_on,_an_illegal_crypt_and_a_section_with_crypt_(USA-07) = 0.25 s = .
Deck::SuggestionsTest# seeds_that_no_TWDA_deck_holds_give_an_empty_result_without_error_(SUG-09) = 0.14 s = .
Deck::SuggestionsTest# the_section_filter_keeps_crypt,_library_or_both;_invalid_means_both_(SUG-05) = 0.17 s = .

Finished in 73.916754s, 11.4724 runs/s, 125.3978 assertions/s.
848 runs, 9269 assertions, 0 failures, 0 errors, 0 skips
```
