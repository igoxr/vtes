# version-routine proofs

**HEAD**: 2415dbd
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 22 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| VER-01 | `run all` | pass |
| VER-02 | `run all` | pass |
| VER-03 | `run all` | pass |
| VER-04 | `run all` | pass |
| VER-05 | `run all` | pass |
| VER-06 | `run all` | pass |
| VER-07 | `run all` | pass |
| VER-08 | `run all` | pass |
| VER-09 | `run all` | pass |
| VER-10 | `run all` | pass |
| CHG-01 | `run all` | pass |
| CHG-02 | `run all` | pass |
| CHG-03 | `run all` | pass |
| CHG-04 | `run all` | pass |
| CHG-05 | `run all` | pass |
| CHG-06 | `run all` | pass |
| CHG-07 | `run all` | pass |
| CHG-08 | `run all` | pass |
| CHG-09 | `run all` | pass |
| CHG-10 | `run all` | pass |
| VER-11 | `run all` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PAR` | pass |

## Output

`Run all` - exit 0

```
ChangelogPageTest# CHG-07_a_missing_CHANGELOG_answers_200_with_a_warning_and_logs_why = 0.01 s = .
ChangelogPageTest# CHG-01_a_visitor_and_a_signed-in_user_read_the_history,_each_in_their_own_layout = 0.07 s = .
ChangelogPageTest# CHG-06_markup_written_in_an_item_is_shown_as_text = 0.01 s = .
ChangelogPageTest# CHG-07_a_CHANGELOG_out_of_format_answers_200_with_a_warning_and_logs_why = 0.01 s = .
ChangelogPageTest# CHG-02_versions_are_listed_from_the_highest_number,_not_the_file_order,_and_the_file_is_read_on_every_visit = 0.01 s = .
ChangelogPageTest# CHG-05_items_follow_the_group_order,_each_with_its_group_in_full_in_a_badge = 0.01 s = .
ChangelogPageTest# CHG-08_each_way_out_of_format_is_refused_with_the_line_number = 0.00 s = .
ChangelogTest# CHG-10_a_published_version_needs_an_item;_an_unpublished_one_does_not = 0.00 s = .
ChangelogTest# CHG-09_the_repository_CHANGELOG_follows_every_rule_for_the_version_in_VERSION = 0.00 s = .
ChangelogTest# CHG-10_items_with_code,_bold,_links,_addresses,_issue_or_PR_numbers_and_vulnerability_ids_are_refused = 0.00 s = .
ChangelogTest# CHG-09_the_current_version_comes_first_without_date_and_the_older_ones_decrease,_dated_or_unpublished = 0.00 s = .
VersionScriptsTest# VER-05_bump_writes_the_next_number_and_zeroes_the_parts_to_its_right = 0.61 s = .

Finished in 6.632920s, 3.6183 runs/s, 34.0725 assertions/s.
24 runs, 226 assertions, 0 failures, 0 errors, 0 skips
```
