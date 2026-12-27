# sources-provenance proofs

**HEAD**: ac31fa2
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 1 pass, 26 fail

| Check | Proof | Result |
| --- | --- | --- |
| SRC-01 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-02 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-03 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-04 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-05 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-06 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-07 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-08 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-09 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-16 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-17 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-18 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-19 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-25 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-27 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-10 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-11 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-12 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-15 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-20 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-21 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-22 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-23 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-26 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-14 | `(none)` | **no test names it** - name a test after the requirement |
| SRC-24 | `(none)` | **no test names it** - name a test after the requirement |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
Twda::ImporterTest#test_SRC-23_drops_a_timed_out_signal_from_the_whole_import_and_records_a_warning_naming_it = 0.56 s = .
Twda::ImporterTest#test_SRC-23_records_one_warning_for_each_signal_that_times_out = 0.34 s = .
Twda::ImporterTest#test_SRC-15_compares_totals,_not_identities = 0.25 s = .
Twda::ImporterTest#test_SRC-05_a_catalog_change_alone_does_not_create_a_new_TWDA_deck_version = 0.37 s = .
Twda::ImporterTest#test_SRC-15_losing_more_than_1%_rejects_the_file_with_both_counts_and_keeps_the_published_decks = 1.49 s = .
Twda::ImporterTest#test_SRC-02_a_TWDA_deck_stores_source,_external_ID,_hash,_collection_date,_language_and_version = 0.14 s = .
Sources::DownloaderTest#test_SRC-11_any_status_other_than_200,_redirects_included,_is_a_failure = 0.00 s = .
Sources::DownloaderTest#test_SRC-10_writes_the_whole_body_to_a_file,_over_HTTPS_within_the_configured_timeouts = 0.00 s = .
Sources::DownloaderTest#test_SRC-11_a_body_over_the_size_limit,_cut_short_or_too_slow_is_a_failure = 0.06 s = .
Sources::DownloaderTest#test_SRC-11_a_URL_that_is_not_HTTPS_is_refused = 0.00 s = .
Twda::ImporterTest#test_SRC-15_losing_exactly_1%_of_the_published_decks_passes = 3.01 s = .

Finished in 28.730727s, 3.7590 runs/s, 26.4873 assertions/s.
108 runs, 761 assertions, 0 failures, 0 errors, 0 skips
Please switch from -n/--name to -i/--include
```
