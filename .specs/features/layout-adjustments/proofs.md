# layout-adjustments proofs

**HEAD**: 7e3cb49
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
CollectionImportsControllerTest# LAY-32_the_preview_shows_file,_counts,_warning,_filters,_columns,_actions_and_pagination = 0.05 s = .
CollectionImportsControllerTest# invalid_UTF-8_and_a_missing_file_are_rejected_with_422_(COL-08) = 0.05 s = .
CollectionImportsControllerTest# status=rejected_shows_only_rejected_rows;_status=valid_only_importable_ones = 0.06 s = .
CollectionImportsControllerTest# confirming_twice_applies_once = 0.04 s = .
CollectionImportsControllerTest# bad_header:_422_with_the_pt-BR_error,_collection_and_staging_unchanged_(COL-08) = 0.03 s = .
CollectionImportsControllerTest# GET_import.csv_returns_the_rejected_rows_after_applying_(COL-13) = 0.04 s = .
CollectionImportsControllerTest# no_session:_new,_create_and_show_redirect_to_sign-in_and_store_nothing_(COL-11) = 0.03 s = .
CollectionImportsControllerTest# confirm_or_cancel_without_a_pending_import_redirects_with_a_notice_and_changes_nothing = 0.03 s = .
CollectionImportsControllerTest# another_user_without_an_import_cannot_confirm_or_cancel_someone_else's_pending_import = 0.03 s = .
CollectionImportsControllerTest# LAY-32_an_applied_import_shows_the_report_with_counts_and_the_download_of_the_rejected_rows = 0.06 s = .
CollectionCsvRoundTripTest# LAY-12_the_exported_CSV_carries_the_real_columns_and_is_accepted_back,_card_id_optional = 0.03 s = .
CollectionCsvRoundTripTest# export,_empty,_import_and_confirm_restores_the_same_collection_(COL-09,_D1:B) = 0.06 s = .

Finished in 17.019517s, 26.4402 runs/s, 310.4671 assertions/s.
450 runs, 5284 assertions, 0 failures, 0 errors, 0 skips
```
