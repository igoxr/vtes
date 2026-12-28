# Version Routine Tasks

**Approved**: 2026-12-28 - user: "aprova as recomendações Q1 a Q9 e a spec da rotina de versões (Q6: push da main e tag com aprovação nomeada a cada vez). (...) siga para DESIGN se couber, TASKS (validate_tasks --strict) e EXECUTE slice a slice"
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration test/controllers test/components test/models/changelog_test.rb test/lib`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/integration/version_indicator_test.rb test/integration/changelog_page_test.rb test/models/changelog_test.rb test/lib/version_scripts_test.rb test/integration/version_guide_test.rb -v`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

Sem DESIGN: os padrões existentes resolvem a mudança sem decisão de arquitetura.

## Slices

- [ ] **S1** Versão lida na partida e indicador no rodapé, com a rota `/changelog` - VER-01..04
  Where: `VERSION`, `config/initializers/version.rb`, `app/shared/partials/_legal.html.erb`, `app/assets/icons/tag.svg`, `config/locales/version.pt-BR.yml`, controller e rota
- [ ] **S2** Página do histórico a partir do CHANGELOG - CHG-01, CHG-02, CHG-05, CHG-06
  Where: `app/models/changelog.rb`, `app/views/changelogs/show.html.erb`, `CHANGELOG.md`
- [ ] **S3** Marcadores, datas e arquivo inválido - CHG-03, CHG-04, CHG-07, CHG-08
- [ ] **S4** Regras do CHANGELOG do repositório - CHG-09, CHG-10
- [ ] **S5** Scripts `bin/bump` e `bin/check-version` - VER-05..10
- [ ] **S6** Guia do processo - VER-11
  Where: `docs/versioning.md`, `README.md`

## Handoff

**Settled mid-build:** none
**Dispatched:** none
**Walked:** pending
