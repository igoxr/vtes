# I2 formats-rulesets Tasks

**Approved**: 2026-12-28 - user: "depois siga para DESIGN, TASKS (validate_tasks --strict) e EXECUTE slice a slice com gate, Verifier independente e validate_verification EXIT=0. A spec está aprovada."
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v -n "/FMT-[0-9]+/" | sed -E 's/#test_/# /'`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

## Slices

- [x] **S1** Ruleset Standard carregado e validador de tamanhos e grupos nas telas atuais - FMT-01, FMT-02, FMT-08, FMT-10
  Where: migration `formats`/`rulesets`, `db/rulesets/`, `app/models/format*`, `app/models/deck/validation.rb`, `legality.rb`, estatísticas, lista e sugestões, fixtures
- [x] **S2** Carga idempotente, versões imutáveis e formato só com dados - FMT-14, FMT-15, FMT-30
  Where: `Format::RulesetLoader`, `db/seeds.rb`, `lib/tasks`, `bin/docker-entrypoint`
- [ ] **S3** Banlist em tabelas, alimentada pela importação e preenchida a partir de `cards.banned` - FMT-32, FMT-36, FMT-37
  Where: migration `banlists`/`banlist_entries`, `app/models/banlist*`, `catalog/importer.rb`, `dataset_builder.rb`
- [ ] **S4** Liberação, recusas de CSV e mensagem na execução - FMT-33, FMT-34, FMT-35, FMT-22
- [ ] **S5** Cartas banidas, retiradas e inexistentes no validador, com o resultado completo - FMT-09, FMT-04, FMT-03, FMT-13
  Where: `deck/validation.rb`, `deck_imports_controller.rb`, `text_import.rb`
- [ ] **S6** Estratégia do deck pela fonte única - FMT-23, FMT-26, FMT-28
  Where: `deck/strategy_classification.rb`, `twda/importer.rb`
- [ ] **S7** TWDA, página da carta e filtro pela banlist - FMT-24, FMT-25
  Where: `twda/strategy_classification.rb`, `cards_helper.rb`, `catalog/search`, `filter_options.rb`
- [ ] **S8** Formato no deck - FMT-05, FMT-11, FMT-12, FMT-16
  Where: migration `decks`, `decks_controller.rb`, `decks/_form`, `deck_page.rb`, `list_overview.rb`
- [ ] **S9** Registro da validação, aviso de desatualizada e revalidar - FMT-17, FMT-06, FMT-18, FMT-21
  Where: `deck.rb`, `deck_card.rb`, `deck_validations_controller.rb`, rota
- [ ] **S10** Erros separados de avisos, versões na tela, reclassificação e conjunto de referência - FMT-19, FMT-20, FMT-27, FMT-07
  Where: `decks/_legality`, `deck/reclassification.rb`, `test/fixtures/files/validation_cases.yml`
- [ ] **S11** Remoção de `cards.banned` e do trait, com prova de paridade - FMT-31, FMT-29
  Where: migration, `dataset_builder.rb`, `attribute_classifier.rb`, `card_facts.rb`

## Handoff

**Settled mid-build:** none
**Dispatched:** plan review returned (design.md)
**Walked:** pendente
