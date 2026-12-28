# knowledge-base proofs

**HEAD**: 5739b93
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 0 pass, 37 fail

| Check | Proof | Result |
| --- | --- | --- |
| KNW-09 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-13 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-01 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-02 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-14 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-28 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-10 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-04 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-15 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-11 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-08 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-16 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-03 | `(none)` | **no test names it** - name a test after the requirement |
| LLM-06 | `(none)` | **no test names it** - name a test after the requirement |
| VIN-01 | `(none)` | **no test names it** - name a test after the requirement |
| VIN-05 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-05 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-06 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-17 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-07 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-18 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-12 | `(none)` | **no test names it** - name a test after the requirement |
| EVAL-01 | `(none)` | **no test names it** - name a test after the requirement |
| EVAL-02 | `(none)` | **no test names it** - name a test after the requirement |
| EVAL-04 | `(none)` | **no test names it** - name a test after the requirement |
| VIN-02 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-19 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-20 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-29 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-22 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-23 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-24 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-25 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-26 | `(none)` | **no test names it** - name a test after the requirement |
| KNW-27 | `(none)` | **no test names it** - name a test after the requirement |
| Run all | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test P` | **fail** - exit 1 |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test P` | **fail** - bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error |

## Output

`Run all` - exit 1

```
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1818:in 'block in OptionParser#parse_in_order'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:930:in 'OptionParser::List#search'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1949:in 'block in OptionParser#visit'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1948:in 'Array#reverse_each'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1948:in 'OptionParser#visit'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1818:in 'OptionParser#parse_in_order'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1728:in 'OptionParser#order!'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1853:in 'OptionParser#permute!'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1878:in 'OptionParser#parse!'
	from /home/igo.rodrigues/Workspaces/workspace-vtes/vtes/.worktrees/feature/i4-knowledge-base/vendor/bundle/ruby/4.0.0/gems/minitest-6.0.6/lib/minitest.rb:254:in 'block in Minitest.process_args'
	from /home/igo.rodrigues/.asdf/installs/ruby/4.0.10/lib/ruby/4.0.0/optparse.rb:1192:in 'OptionParser#initialize'
	from /home/igo.rodrigues/Workspaces/workspace-vtes/vtes/.worktrees/feature/i4-knowledge-base/vendor/bundle/ruby/4.0.0/gems/minitest-6.0.6/lib/minitest.rb:160:in 'Class#new'
	from /home/igo.rodrigues/Workspaces/workspace-vtes/vtes/.worktrees/feature/i4-knowledge-base/vendor/bundle/ruby/4.0.0/gems/minitest-6.0.6/lib/minitest.rb:160:in 'Minitest.process_args'
	from /home/igo.rodrigues/Workspaces/workspace-vtes/vtes/.worktrees/feature/i4-knowledge-base/vendor/bundle/ruby/4.0.0/gems/minitest-6.0.6/lib/minitest.rb:300:in 'Minitest.run'
	from /home/igo.rodrigues/Workspaces/workspace-vtes/vtes/.worktrees/feature/i4-knowledge-base/vendor/bundle/ruby/4.0.0/gems/minitest-6.0.6/lib/minitest.rb:84:in 'block in Minitest.autorun'
```
