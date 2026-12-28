# knowledge-base proofs

**HEAD**: 50e6704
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
Evaluation::RetrievalTest# EVAL-02_reports_Recall@K,_Precision@K,_MRR_and_NDCG@K_per_category = 0.13 s = .
Knowledge::CorpusTest# KNW-10_the_index_reads_no_table_of_a_user,_a_user_deck_or_a_collection = 0.05 s = .
Evaluation::RetrievalTest# EVAL-02_a_missed_target_is_reported_as_a_number_and_fails_nothing = 0.13 s = .
Knowledge::CorpusTest# KNW-15_indexing_twice_creates_nothing_the_second_time = 0.09 s = .
Knowledge::CorpusTest# KNW-14_a_corrected_strategy_is_the_one_indexed = 0.12 s = .
Knowledge::CorpusTest# KNW-02_each_current_card_text_is_one_whole_chunk = 0.05 s = .
Knowledge::CorpusTest# KNW-10_only_documents,_cards,_rulings_and_TWDA_decks_can_be_stored = 0.02 s = .
Knowledge::CorpusTest# KNW-28_each_current_ruling_of_a_card_is_one_chunk_of_level_L2 = 0.06 s = .
Knowledge::DbUpScriptTest# KNW-19_an_existing_container_is_started,_not_created_again = 0.01 s = .
Knowledge::DbUpScriptTest# KNW-19_db-up_starts_a_pgvector_container_with_a_named_volume_on_the_loopback_port = 0.01 s = .
Knowledge::DbUpScriptTest# KNW-19_VTES_DB_PORT_moves_the_published_port = 0.01 s = .
Knowledge::CorpusTest# KNW-14_each_TWDA_deck_is_one_chunk,_and_only_the_comment_is_cut_to_the_limit = 0.07 s = .

Finished in 1.903627s, 34.1453 runs/s, 378.2254 assertions/s.
65 runs, 720 assertions, 0 failures, 0 errors, 0 skips
```
