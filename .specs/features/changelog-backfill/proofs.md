# changelog-backfill proofs

**HEAD**: fc39c0e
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
ChangelogPageTest# CHG-01 a_visitor_and_a_signed-in_user_read_the_history,_each_in_their_own_layout = 0.24 s = .
ChangelogPageTest# CHG-08 each_way_out_of_format_is_refused_with_the_line_number = 0.00 s = .
ChangelogPageTest# CHG-05 items_follow_the_group_order,_each_with_its_group_in_full_in_a_badge = 0.01 s = .
ChangelogPageTest# CHG-03 a_version_marked_Sem_publicação_is_left_out = 0.01 s = .
ChangelogTest# CHG-09 the_repository_CHANGELOG_follows_every_rule_for_the_version_in_VERSION = 0.00 s = .
ChangelogTest# CHG-09 the_current_version_comes_first_without_date_and_the_older_ones_decrease,_dated_or_unpublished = 0.00 s = .
ChangelogTest# CHG-10 items_with_code,_bold,_links,_addresses,_issue_or_PR_numbers_and_vulnerability_ids_are_refused = 0.00 s = .
ChangelogTest# CHG-10 a_published_version_needs_an_item;_an_unpublished_one_does_not = 0.00 s = .
VersionIndicatorTest# VER-01 the_running_version_is_the_content_of_VERSION,_held_in_a_constant_read_at_boot = 0.00 s = .
VersionIndicatorTest# VER-02 a_missing_or_malformed_VERSION_stops_the_read_that_runs_at_boot = 0.00 s = .
VersionIndicatorTest# VER-04 the_footer_keeps_the_seal,_the_notice_and_the_credits_beside_an_in-flow_indicator = 0.01 s = .
VersionIndicatorTest# VER-03 every_page_shows_the_version_once_in_the_footer,_linked_to_the_history,_with_and_without_session = 0.03 s = .

Finished in 3.104194s, 8.3758 runs/s, 73.7712 assertions/s.
26 runs, 229 assertions, 0 failures, 0 errors, 0 skips
```
