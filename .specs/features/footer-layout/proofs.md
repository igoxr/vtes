# footer-layout proofs

**HEAD**: abf1e80
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 0 pass, 5 fail

| Check | Proof | Result |
| --- | --- | --- |
| FTR-01 | `(none)` | **no test names it** - name a test after the requirement |
| FTR-02 | `(none)` | **no test names it** - name a test after the requirement |
| FTR-03 | `(none)` | **no test names it** - name a test after the requirement |
| FTR-04 | `(none)` | **no test names it** - name a test after the requirement |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vte` | **fail** - bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error |

## Output

`Run footer` - exit 0

```
Run options: -v --seed 47160

# Running:

FooterLayoutTest#test_FTR-04_closed,_the_two_lines_fit_inside_the_seal_height = 0.47 s = .
FooterLayoutTest#test_FTR-03_open,_the_panel_flows_below_the_notice_and_the_version = 0.51 s = .
FooterLayoutTest#test_FTR-02_closed,_the_credits_sit_under_the_one-line_notice_and_the_version_spans_both_rows = 0.05 s = .
FooterLayoutTest#test_FTR-01_the_version_is_a_filled,_one-line_badge_that_still_links_to_the_history = 0.16 s = .
VersionIndicatorTest#test_VER-03_every_page_shows_the_version_once_in_the_footer,_linked_to_the_history,_with_and_without_session = 0.07 s = .
VersionIndicatorTest#test_VER-01_the_running_version_is_the_content_of_VERSION,_held_in_a_constant_read_at_boot = 0.00 s = .
VersionIndicatorTest#test_VER-02_a_missing_or_malformed_VERSION_stops_the_read_that_runs_at_boot = 0.01 s = .
VersionIndicatorTest#test_VER-04_the_footer_keeps_the_seal,_the_notice_and_the_credits_beside_an_in-flow_indicator = 0.16 s = .

Finished in 0.902586s, 8.8634 runs/s, 85.3105 assertions/s.
8 runs, 77 assertions, 0 failures, 0 errors, 0 skips
```
