# knowledge-base proofs

**HEAD**: 464fb2b
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 36 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| KNW-09 | `run all` | pass |
| KNW-13 | `run all` | pass |
| KNW-01 | `run all` | pass |
| KNW-02 | `run all` | pass |
| KNW-14 | `run all` | pass |
| KNW-28 | `run all` | pass |
| KNW-10 | `run all` | pass |
| KNW-04 | `run all` | pass |
| KNW-15 | `run all` | pass |
| KNW-11 | `run all` | pass |
| KNW-08 | `run all` | pass |
| KNW-16 | `run all` | pass |
| KNW-03 | `run all` | pass |
| LLM-06 | `run all` | pass |
| VIN-01 | `run all` | pass |
| VIN-05 | `run all` | pass |
| KNW-05 | `run all` | pass |
| KNW-06 | `run all` | pass |
| KNW-17 | `run all` | pass |
| KNW-07 | `run all` | pass |
| KNW-18 | `run all` | pass |
| KNW-12 | `run all` | pass |
| EVAL-01 | `run all` | pass |
| EVAL-02 | `run all` | pass |
| EVAL-04 | `run all` | pass |
| VIN-02 | `run all` | pass |
| KNW-19 | `run all` | pass |
| KNW-20 | `run all` | pass |
| KNW-29 | `run all` | pass |
| KNW-22 | `run all` | pass |
| KNW-23 | `run all` | pass |
| KNW-24 | `run all` | pass |
| KNW-25 | `run all` | pass |
| KNW-26 | `run all` | pass |
| KNW-27 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test P` | pass |

## Output

`Run all` - exit 0

```
Knowledge::IngestionTest# KNW-04_only_the_changed_chunks_are_embedded_again_and_the_previous_version_is_kept = 0.08 s = .
Knowledge::IngestionTest# KNW-04_a_section_that_left_the_document_stops_being_current_and_stays_stored = 0.07 s = .
Knowledge::IngestJobTest# KNW-08_a_run_without_its_stored_content_fails_instead_of_reading_a_file = 0.01 s = .
Knowledge::IngestJobTest# KNW-08_a_run_that_already_finished_is_left_alone = 0.01 s = .
Ai::EmbeddingsTest# VIN-02_the_test_environment_uses_the_fake,_which_needs_no_network = 0.00 s = .
Ai::EmbeddingsTest# VIN-01_a_failing_or_malformed_provider_answer_is_one_error_class = 0.00 s = .
Ai::EmbeddingsTest# LLM-06_documents_and_queries_are_embedded_by_the_single_configured_model = 0.00 s = .
Ai::EmbeddingsTest# VIN-01_the_configured_adapter_answers_the_calls,_with_the_same_interface = 0.00 s = .
Knowledge::DocumentParserTest# KNW-01_reads_the_date_of_the_other_two_documents'_versions = 0.00 s = .
Knowledge::DocumentParserTest# KNW-01_leaves_out_the_navigation_and_the_scripts = 0.00 s = .
Knowledge::DocumentParserTest# KNW-01_splits_by_section_and_subsection,_with_the_numbering_as_the_hierarchy = 0.00 s = .
Knowledge::IngestionTest# KNW-08_a_failing_job_records_its_failure_in_the_run_and_publishes_nothing = 0.08 s = .

Finished in 2.303915s, 30.8171 runs/s, 328.1371 assertions/s.
71 runs, 756 assertions, 0 failures, 0 errors, 0 skips
```
