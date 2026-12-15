# bootstrap-design-system proofs

**HEAD**: 0ddb17b
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 57 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `walk - impeccable shot (ou navegador do Orca) das 26 páginas a 360, 768 e 1280px, antes do S1 e depois de S1 e` | pass (Walked) |
| C2 | `walk - roteiro a 1280px: recolher, recarregar, navegar, expandir; ler aria-expanded e localStorage.sidebar no ` | pass (Walked) |
| C3 | `walk - roteiro a 360px com teclado e mouse; conferir inert nos irmãos do aside e document.activeElement após c` | pass (Walked) |
| C4 | `walk - impeccable audit nas páginas do tour com emulação de prefers-reduced-motion: reduce` | pass (Walked) |
| C6 | `walk - letter_opener em desenvolvimento para confirmação e redefinição, a 360px e 600px, com e sem modo escuro` | pass (Walked) |
| C8 | `walk - RAILS_ENV=production local com bin/rails assets:clobber (sem app/assets/builds nem public/assets): /404` | pass (Walked) |
| C7 | `run ci / Continuous Integration passed in` | pass |
| BSD-01 | `run all` | pass |
| BSD-02 | `run all` | pass |
| BSD-03 | `run all` | pass |
| BSD-04 | `run all` | pass |
| BSD-05 | `run all` | pass |
| BSD-06 | `run all` | pass |
| BSD-07 | `run all` | pass |
| BSD-08 | `run all` | pass |
| BSD-09 | `run all` | pass |
| BSD-10 | `run all` | pass |
| BSD-11 | `run all` | pass |
| BSD-12 | `run all` | pass |
| BSD-13 | `run all` | pass |
| BSD-14 | `run all` | pass |
| BSD-15 | `run all` | pass |
| BSD-16 | `run all` | pass |
| BSD-17 | `run all` | pass |
| BSD-18 | `check C1` | pass |
| BSD-19 | `run all` | pass |
| BSD-20 | `run all` | pass |
| BSD-21 | `run all` | pass |
| BSD-22 | `run all` | pass |
| BSD-23 | `run all` | pass |
| BSD-24 | `run all` | pass |
| BSD-25 | `run all` | pass |
| BSD-26 | `run all` | pass |
| BSD-27 | `run all` | pass |
| BSD-28 | `run all` | pass |
| BSD-29 | `check C7` | pass |
| BSD-30 | `run all` | pass |
| BSD-31 | `run all` | pass |
| BSD-32 | `run all` | pass |
| BSD-33 | `run all` | pass |
| BSD-34 | `run all` | pass |
| BSD-35 | `run all` | pass |
| BSD-36 | `run all` | pass |
| BSD-37 | `run all` | pass |
| BSD-38 | `run all` | pass |
| BSD-39 | `run all` | pass |
| BSD-40 | `run all` | pass |
| BSD-41 | `run all` | pass |
| BSD-42 | `run all` | pass |
| BSD-43 | `run all` | pass |
| BSD-44 | `run all` | pass |
| BSD-45 | `run all` | pass |
| BSD-46 | `run all` | pass |
| BSD-47 | `run all` | pass |
| BSD-48 | `run all` | pass |
| Build | `env RAILS_ENV=test bin/rails zeitwerk:check` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
DeckSuggestionsControllerTest#test_an_invalid_value_falls_back_to_the_default_(SUG-05) = 0.04 s = .
DesignDocsTest#test_each_old_design_system_spec,_design_and_task_list_carries_the_validity_note_and_keeps_its_requirements_(BSD-26) = 0.00 s = .
DesignDocsTest#test_the_layout_brief_only_names_colors_of_tokens.css_and_carries_the_core_ones_(BSD-25) = 0.00 s = .
DesignDocsTest#test_DESIGN.md,_design.json_and_the_layout_brief_document_Bootstrap,_Sass_and_the_dark_theme,_and_no_replaced_framework_(BSD-25) = 0.00 s = .
DesignDocsTest#test_the_design.json_narrative_is_the_one_of_DESIGN.md_(BSD-25) = 0.00 s = .
DesignDocsTest#test_the_color_tokens_of_DESIGN.md_and_design.json_are_the_current_values_of_tokens.css_(BSD-25) = 0.00 s = .
DesignDocsTest#test_STATE.md_supersedes_AD-017,_AD-024_and_AD-021_and_records_AD-028_to_AD-033_(BSD-27) = 0.00 s = .
DesignDocsTest#test_the_old_frameworks_appear_only_in_historical_notes:_superseded_decisions_and_docs_under_a_validity_note_(BSD-28) = 0.02 s = .
DesignDocsTest#test_DESIGN.md_documents_app/shared,_every_shared_component_and_the_mail_and_error_page_surfaces_(BSD-25) = 0.00 s = .
Components::FilterGroupComponentTest#test_a_fieldset_card_whose_legend_names_the_filter_and_whose_body_holds_the_chips_(BSD-08) = 0.00 s = .
Components::FilterGroupComponentTest#test_scroll_adds_chips--scroll_to_the_body_(BSD-08) = 0.00 s = .
DeckSuggestionsControllerTest#test_the_legal_groups_filter_starts_checked_and_the_illegal_crypt_notice_shows_only_when_it_hides_the_crypt_(USA-05,_USA-07) = 0.20 s = .

Finished in 12.835293s, 37.3190 runs/s, 348.5702 assertions/s.
479 runs, 4474 assertions, 0 failures, 0 errors, 0 skips
```

`Run ci` - exit 0

```
.............................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................

Finished in 23.137415s, 46.8937 runs/s, 323.2427 assertions/s.
1085 runs, 7479 assertions, 0 failures, 0 errors, 0 skips

✅ Tests: Rails passed in 24.45s


Tests: Seeds
env RAILS_ENV=test bin/rails db:seed:replant


✅ Tests: Seeds passed in 1.36s

✅ Continuous Integration passed in 33.55s
```
