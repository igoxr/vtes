# sources-provenance Tasks

**Approved**: 2026-12-26 - user: "Q1 a Q9 A, Q10 aprovo"
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v -n "/SRC-[0-9]+/"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

## Slices

- [x] **S1** Importar o ZIP grava fonte, hash e versão; reimportar texto alterado mantém a anterior - SRC-01, SRC-02, SRC-03, SRC-05, SRC-08
  Where: migrations, `Source`, `Sources::Provenance`, `CardVersion`, `Catalog::Importer`, `Twda::Importer` (proveniência)
- [x] **S2** Ausente é retirado, com guarda de 1%; busca e sugestões ignoram - SRC-04, SRC-09, SRC-17, SRC-27
  Where: `retired_at`, `Catalog::Importer`, `CardSearch`, filtros, `Deck::Suggestions`
  Reescreve os testes de poda em `test/models/catalog/importer_test.rb`
- [x] **S3** Carta retirada entra em coleção, deck, importação e cópia, marcada - SRC-18, SRC-25
  Where: marca de retirada, `CardReference`, `Collection::PrintingReference`, views
- [ ] **S4** Importar o `vtes.json`, ver rulings na página da carta e link para o vdb.im - SRC-07, SRC-16, SRC-19, SRC-14
  Where: `Sources::KrcgCards`, `KrcgCardsImporter`, rake, `cards/show`
- [ ] **S5** Toda importação grava execução; TWDA parcial é recusada - SRC-06, SRC-15
  Where: `ImportRun`, job, controller e view admin, rakes, `Twda::Importer`
- [ ] **S6** Sincronização diária com imagens - SRC-10, SRC-11, SRC-12, SRC-20, SRC-21, SRC-22
  Where: `Sources::Downloader`, `SyncJob`, `recurring.yml`, `CardImage`
- [ ] **S7** Sinal com timeout: aviso na TWDA, recusa no deck - SRC-23, SRC-26
  Where: `Strategy::SignalTimeout`, `Config`, `Classifier`, `Twda::Importer`, controllers
- [ ] **S8** Inteiro fora de 4 bytes no formulário de estratégia responde 422 - SRC-24
  Where: `Strategy`, `Strategy::Signal`, `Strategy::Setting`, controllers admin

## Handoff

**Settled mid-build:** none
**Dispatched:** plan review returned (design.md)
**Walked:** pending
