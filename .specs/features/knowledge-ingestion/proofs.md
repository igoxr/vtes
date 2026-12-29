# knowledge-ingestion proofs

**HEAD**: 6725d32
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 40 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| ING-01 | `run all` | pass |
| ING-02 | `run all` | pass |
| ING-03 | `run all` | pass |
| ING-04 | `run all` | pass |
| ING-05 | `run all` | pass |
| ING-06 | `run all` | pass |
| ING-07 | `run all` | pass |
| ING-08 | `run all` | pass |
| ING-09 | `run all` | pass |
| ING-10 | `run all` | pass |
| ING-11 | `run all` | pass |
| ING-36 | `run all` | pass |
| ING-37 | `run all` | pass |
| ING-12 | `run all` | pass |
| ING-13 | `run all` | pass |
| ING-14 | `run all` | pass |
| ING-15 | `run all` | pass |
| ING-16 | `run all` | pass |
| ING-18 | `run all` | pass |
| ING-19 | `run all` | pass |
| ING-20 | `run all` | pass |
| ING-21 | `run all` | pass |
| ING-23 | `run all` | pass |
| ING-24 | `run all` | pass |
| ING-38 | `run all` | pass |
| ING-39 | `run all` | pass |
| ING-17 | `run all` | pass |
| ING-25 | `run all` | pass |
| ING-26 | `run all` | pass |
| ING-22 | `run all` | pass |
| ING-27 | `run all` | pass |
| ING-28 | `run all` | pass |
| ING-35 | `run all` | pass |
| ING-29 | `run all` | pass |
| ING-30 | `run all` | pass |
| ING-31 | `run all` | pass |
| ING-32 | `run all` | pass |
| ING-33 | `run all` | pass |
| ING-34 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test P` | pass |

## Output

`Run all` - exit 0

```
Knowledge::ContentTest# ING-36_the_two_converted_guides_keep_their_headings_and_pages = 0.04 s = .
Knowledge::ContentTest# ING-36_the_folder_holds_the_three_official_documents_and_the_five_guides,_all_declared_and_readable = 0.32 s = .
Knowledge::ContentTest# ING-35_the_guide_names_the_folder,_every_manifest_field,_every_routine_variable_and_the_rebuild_steps = 0.00 s = .
Knowledge::ContentTest# ING-33_at_least_ten_strategy_questions_expect_sections_that_exist_in_the_folder = 0.35 s = .
Knowledge::ContentTest# ING-35_the_guide's_command_confirms_the_account,_so_that_the_owner_can_sign_in_without_e-mail = 0.02 s = .
Retrieval::CommunitySearchTest# ING-26_a_section_number_in_the_query_matches_only_official_documents = 0.11 s = .
Retrieval::CommunitySearchTest# ING-10_a_new_retired_entry_is_indexed_and_never_searchable = 0.18 s = .
Retrieval::CommunitySearchTest# ING-25_a_community_chunk_carries_its_title,_author,_year,_note_and_the_não_oficial_flag = 0.10 s = .
Retrieval::CommunitySearchTest# ING-17_a_rules_question_ranks_the_official_chunk_above_every_community_chunk = 0.12 s = .
Evaluation::GoldenSetTest# EVAL-01_the_versioned_golden_set_has_every_field_in_every_entry = 0.01 s = .
Evaluation::GoldenSetTest# EVAL-01_a_missing_field_or_a_repeated_id_is_refused = 0.00 s = .
Retrieval::CommunitySearchTest# ING-10_a_retired_source_stays_indexed_and_no_search_returns_it,_even_with_its_file_gone = 0.16 s = .

Finished in 10.013220s, 13.9815 runs/s, 116.5459 assertions/s.
140 runs, 1167 assertions, 0 failures, 0 errors, 0 skips
```
