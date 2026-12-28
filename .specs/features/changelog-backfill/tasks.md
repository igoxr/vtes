# Changelog Backfill Tasks

**Approved**: 2026-12-28 - user: "Siga: TASKS (validate_tasks --strict), EXECUTE por slice (N2, N3 no fim com bin/ci)"
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models/changelog_backfill_test.rb test/models/changelog_test.rb test/integration/changelog_page_test.rb test/integration/version_guide_test.rb test/integration/version_indicator_test.rb`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models/changelog_backfill_test.rb test/models/changelog_test.rb test/integration/changelog_page_test.rb test/integration/version_guide_test.rb test/integration/version_indicator_test.rb -v`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`; `bin/check-version --base v0.1.0`

## Slices

- [x] **S1** Histórico anterior em `/changelog` - HIST-01, HIST-02, HIST-03, HIST-04, HIST-05, HIST-07
  Where: `CHANGELOG.md`, `test/models/changelog_backfill_test.rb`
- [ ] **S2** Exceção registrada - HIST-06
  Where: `docs/versioning.md`, `.specs/STATE.md` (AD-066), `.specs/features/version-routine/spec.md`, `test/models/changelog_backfill_test.rb`

## Handoff

**Settled mid-build:** none
**Dispatched:** none
**Walked:** none
