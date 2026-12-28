# knowledge-base proofs

**HEAD**: 89d422a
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
Retrieval::HybridSearchTest# KNW-18_a_blank_or_too_long_query_is_refused_before_the_provider = 0.02 s = .
Retrieval::HybridSearchTest# KNW-03_only_published_chunks_of_the_current_model_are_searched = 0.04 s = .
Retrieval::HybridSearchTest# KNW-17_TWDA_decks_are_returned_only_when_the_query_asks_for_them = 0.04 s = .
Retrieval::HybridSearchTest# KNW-05_a_card_name_is_found_whatever_its_case = 0.03 s = .
Retrieval::HybridSearchTest# KNW-03_an_index_with_no_chunk_of_the_configured_model_answers_as_degraded = 0.01 s = .
Knowledge::ChunkTest# KNW-13_db/schema.rb_is_what_the_database_dumps = 0.26 s = .
Retrieval::HybridSearchTest# KNW-06_many_matching_decks_do_not_push_the_official_text_out_of_a_rules_answer = 0.11 s = .
Retrieval::HybridSearchTest# KNW-06_in_a_rules_question_official_text_comes_before_every_L3_to_L5_chunk = 0.03 s = .
Retrieval::HybridSearchTest# KNW-05_fusion_adds_what_each_list_gives = 0.01 s = .
Retrieval::HybridSearchTest# KNW-07_a_failing_provider_leaves_the_full-text_and_structured_results,_marked_degraded = 0.02 s = .
Retrieval::HybridSearchTest# KNW-05_the_three_lists_are_merged_by_reciprocal_rank_fusion = 0.02 s = .
Retrieval::HybridSearchTest# KNW-05_a_section_number_named_in_the_query_is_a_structured_match = 0.01 s = .

Finished in 2.203811s, 31.3094 runs/s, 333.9669 assertions/s.
69 runs, 736 assertions, 0 failures, 0 errors, 0 skips
```
