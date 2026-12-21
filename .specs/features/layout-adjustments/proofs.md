# layout-adjustments proofs

**HEAD**: 34a3bc2
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 52 pass, 6 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `browser captures/menu.running.png` | **not judged** (screens.md) |
| C2 | `browser captures/precons.running.png` | **not judged** (screens.md) |
| C3 | `browser captures/twda.running.png` | **not judged** (screens.md) |
| C4 | `browser captures/collection.running.png` | **not judged** (screens.md) |
| C5 | `browser captures/decks-header.running.png` | **not judged** (screens.md) |
| C6 | `browser captures/decks-new.running.png` | **not judged** (screens.md) |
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
CollectionItemTest# add_rejects_a_sum_past_9999_and_keeps_the_stored_quantity = 0.01 s = .
CollectionItemTest# LAY-37_step_quantity_writes_only_inside_1..9999_and_leaves_the_record_otherwise = 0.02 s = .
CollectionItemTest# rejects_a_quantity_out_of_range_or_not_an_integer = 0.01 s = .
CollectionItemTest# add_creates_a_new_key = 0.01 s = .
StyleProfilesControllerTest# a_visitor_goes_to_the_login_(STY-06) = 0.00 s = .
StyleProfilesControllerTest# the_profile_request_writes_nothing_(STY-13) = 0.03 s = .
StyleProfilesControllerTest# the_owner_sees_totals,_the_2-decimal_average_and_the_buckets_with_copies_and_percentage_(STY-01,_STY-02,_STY-03) = 0.08 s = .
StyleProfilesControllerTest# another_user_sees_only_their_own_profile,_with_no_name_or_number_of_someone_else's_decks_(STY-06) = 0.06 s = .
StyleProfilesControllerTest# clan,_type_and_discipline_names_are_escaped,_never_rendered_as_markup_(G-02) = 0.04 s = .
StyleProfilesControllerTest# LAY-38_the_style_profile_buckets_draw_the_svgs_of_types_and_disciplines = 0.07 s = .
StyleProfilesControllerTest# an_owner_without_cards_sees_the_pt-BR_empty_state_(STY-04) = 0.03 s = .
StyleProfilesControllerTest# forged_user_id_and_id_parameters_never_reveal_another_user's_profile_(STY-06,_G-01) = 0.05 s = .

Finished in 16.317792s, 27.1483 runs/s, 320.4478 assertions/s.
443 runs, 5229 assertions, 0 failures, 0 errors, 0 skips
```
