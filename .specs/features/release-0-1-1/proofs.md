# release-0-1-1 proofs

**HEAD**: f30fcdd
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 3 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| DEP-01 | `run all` | pass |
| UI-01 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```

ChangelogPageTest# CHG-08_each_way_out_of_format_is_refused_with_the_line_number = 0.56 s = .
ChangelogPageTest# CHG-03_a_version_marked_Sem_publicação_is_left_out = 0.19 s = .
ChangelogPageTest# CHG-04_a_dated_version_shows_its_Brasília_date_in_a_time_element;_only_the_undated_current_one_says_so = 0.01 s = .
ChangelogPageTest# CHG-07_a_missing_CHANGELOG_answers_200_with_a_warning_and_logs_why = 0.01 s = .
ChangelogPageTest# CHG-05_items_follow_the_group_order,_each_with_its_group_in_full_in_a_badge = 0.01 s = .
ChangelogPageTest# CHG-02_versions_are_listed_from_the_highest_number,_not_the_file_order,_and_the_file_is_read_on_every_visit = 0.02 s = .
ChangelogPageTest# UI-01_the_item_row_drops_the_72ch_reading_width = 0.01 s = .
ChangelogPageTest# CHG-07_a_CHANGELOG_out_of_format_answers_200_with_a_warning_and_logs_why = 0.01 s = .
ChangelogPageTest# CHG-06_markup_written_in_an_item_is_shown_as_text = 0.01 s = .
DependencyPatchesTest# DEP-01_nokogiri_e_puma_ficam_ao_menos_nas_versões_corrigidas = 0.01 s = .
ChangelogPageTest# CHG-01_a_visitor_and_a_signed-in_user_read_the_history,_each_in_their_own_layout = 0.94 s = .

Finished in 3.405521s, 3.2300 runs/s, 22.3167 assertions/s.
11 runs, 76 assertions, 0 failures, 0 errors, 0 skips
```
