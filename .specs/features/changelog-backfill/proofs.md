# changelog-backfill proofs

**HEAD**: fd8873f
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 9 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| HIST-01 | `run all` | pass |
| HIST-02 | `run all` | pass |
| HIST-03 | `run all` | pass |
| HIST-04 | `run all` | pass |
| HIST-05 | `run all` | pass |
| HIST-06 | `run all` | pass |
| HIST-07 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |
| Build | `bin/check-version --base v0.1.0` | pass |

## Output

`Run all` - exit 0

```
ChangelogPageTest# CHG-08 each_way_out_of_format_is_refused_with_the_line_number = 0.00 s = .
ChangelogPageTest# CHG-06 markup_written_in_an_item_is_shown_as_text = 0.00 s = .
ChangelogPageTest# CHG-04 a_dated_version_shows_its_Brasília_date_in_a_time_element;_only_the_undated_current_one_says_so = 0.00 s = .
ChangelogPageTest# CHG-01 a_visitor_and_a_signed-in_user_read_the_history,_each_in_their_own_layout = 0.08 s = .
ChangelogPageTest# CHG-05 items_follow_the_group_order,_each_with_its_group_in_full_in_a_badge = 0.01 s = .
ChangelogBackfillTest# HIST-01 one_section_per_delivery,_in_descending_order,_below_0.1.0 = 0.00 s = .
ChangelogBackfillTest# HIST-04 a_security_item_never_describes_the_flaw = 0.00 s = .
ChangelogBackfillTest# HIST-02 each_delivery_carries_the_date_and_time_of_its_last_visible_commit = 0.00 s = .
ChangelogBackfillTest# HIST-06 the_guide_records_that_0.0.x_sections_are_dated_by_commit_and_have_no_tag = 0.00 s = .
ChangelogBackfillTest# HIST-03 each_delivery_section_has_one_to_six_items = 0.00 s = .
ChangelogBackfillTest# HIST-07 version_0.1.1_announces_the_earlier_history_as_an_improvement = 0.00 s = .
ChangelogBackfillTest# HIST-05 the_published_0.1.0_section_is_unchanged = 0.00 s = .

Finished in 3.305140s, 7.8665 runs/s, 69.2860 assertions/s.
26 runs, 229 assertions, 0 failures, 0 errors, 0 skips
```
