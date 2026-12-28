# Release 0.1.1 Tasks

**Approved**: 2026-12-28 - user: "retire a largura que foi fixada em d-flex gap-2 align-items-baseline"
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration test/controllers test/components test/models/changelog_test.rb test/lib`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/lib/dependency_patches_test.rb test/integration/changelog_page_test.rb -v | sed -E 's/#test_/# /'`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

Sem DESIGN: os padrões existentes resolvem a mudança.

## Slices

- [x] **S1** Patches de nokogiri e puma, versão 0.1.1 - DEP-01
  Where: `Gemfile.lock`, `VERSION`, `CHANGELOG.md`
- [x] **S2** Item do histórico sem a largura de 72ch - UI-01
  Where: `app/views/changelogs/show.html.erb`, `CHANGELOG.md`
