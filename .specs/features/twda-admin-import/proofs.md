# twda-admin-import proofs

**HEAD**: 28c5be7
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 37 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `walk - servidor de desenvolvimento com usuários admin, moderator e sem papel (users:grant_role), um deles com ` | pass (Walked) |
| C3 | `walk - servidor de desenvolvimento, usuário logado com e sem avatar e visitante, percorrendo cartas, decks, TW` | pass (Walked) |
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
TwdaDeckCopiesControllerTest#test_create_with_no_resolved_line_is_422,_writes_nothing_and_shows_the_message_(edge_TWDA-23) = 0.04 s = .
TwdaDeckCopiesControllerTest#test_an_unknown_external_id_is_a_404_on_new_and_create = 0.05 s = .
TwdaDeckCopiesControllerTest#test_the_TWDA_deck_page_offers_the_copy_action = 0.03 s = .
TwdaDeckCopiesControllerTest#test_new_for_a_deck_with_no_resolved_line_has_the_message_and_no_confirm_button_(TWDA-23) = 0.04 s = .
TwdaDeckCopiesControllerTest#test_a_visitor_is_sent_to_the_login_on_new_and_create_and_nothing_is_created_(TWDA-24) = 0.02 s = .
TwdaDeckCopiesControllerTest#test_new_previews_the_copy_and_lists_the_omitted_lines_without_creating_anything_(TWDA-23) = 0.04 s = .
TwdaDeckCopiesControllerTest#test_create_builds_a_private_deck_of_the_current_user_with_the_resolved_lines_and_reports_the_omitted_ones_(TWDA-22) = 0.25 s = .
TwdaDeckCopiesControllerTest#test_an_empty-name_deck_is_copied_with_the_pt-BR_fallback_name = 0.05 s = .
Components::IconComponentTest#test_every_icon_file_is_a_single_inline-safe_svg_(TAI-29) = 0.01 s = .
Components::IconComponentTest#test_an_icon_renders_inline,_decorative_and_in_currentColor_at_the_given_size_(TAI-29) = 0.00 s = .
Components::IconComponentTest#test_an_unknown_name_or_a_path_outside_the_icon_folder_raises_(TAI-29) = 0.00 s = .
TwdaDeckCopiesControllerTest#test_create_twice_makes_two_independent_decks = 0.06 s = .

Finished in 24.263796s, 13.4769 runs/s, 180.3098 assertions/s.
327 runs, 4375 assertions, 0 failures, 0 errors, 0 skips
```

`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin` - exit 0

```
C2 success=true decks=4736 read=1.63s VmRSS before=100MiB after=398MiB delta=297MiB
```
