# layout-adjustments proofs

**HEAD**: aac2db1
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 112 pass, 1 fail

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
| C12 | `browser captures/deck.running.png` | **no picture** |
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
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
AccountNavTest# the_dropdown_toggle_announces_aria-expanded,_controls_the_menu_and_needs_no_Bootstrap_JS_(TAI-19) = 0.02 s = .
AccountNavTest# the_sidebar_card_shows_the_40x40_photo_when_attached_and_the_initials_otherwise_(TAI-25) = 0.18 s = .
AccountNavTest# Sair_in_the_card_and_in_the_dropdown_sends_a_CSRF-protected_DELETE_and_ends_the_session_(TAI-18) = 0.31 s = .
AccountNavTest# a_visitor_sees_no_account_card_and_no_Entrar_or_Cadastrar_in_the_sidebar,_only_in_the_top_bar_(TAI-17) = 0.01 s = .
AccountNavTest# signed_in,_Minha_coleção_then_Meus_decks_are_top_bar_links_and_stay_in_the_dropdown_(TAI-28) = 0.03 s = .
AccountNavTest# LAY-02_the_current_sidebar_link_keeps_aria-current_and_fill,_marked_by_a_rounded_2.5px_line_under_its_label = 0.03 s = .
AccountNavTest# the_sidebar_card_follows_the_project_design_system,_with_no_AdminLTE_classes,_inline_style_or_adornments_(TAI-23) = 0.02 s = .
AccountNavTest# the_dropdown_header_shows_the_64x64_photo_when_attached_and_has_no_Followers,_Sales,_Friends,_star,_message_or_relative_time_(TAI-23) = 0.10 s = .
AccountNavTest# a_signed-in_user_sees_the_account_dropdown_in_the_top_bar_and,_above_Início,_the_sidebar_card_with_initials,_name,_role_and_Membro_desde_(TAI-17) = 0.06 s = .
AccountNavTest# the_toggle_keeps_an_accessible_name_and_hides_the_visible_name_below_xl_(TAI-22) = 0.02 s = .
AccountNavTest# Inventário_lists_Minha_coleção_then_Meus_decks_between_Decks_and_Administração,_only_signed_in_(TAI-20) = 0.05 s = .
AccountNavTest# STRAT-23_the_Administração_group_shows_Estratégias_only_to_admins,_after_Importar_TWDA = 0.10 s = .

Finished in 29.835072s, 24.4008 runs/s, 282.6874 assertions/s.
728 runs, 8434 assertions, 0 failures, 0 errors, 0 skips
```
