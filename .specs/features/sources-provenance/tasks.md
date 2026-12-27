# sources-provenance Tasks

**Approved**: 2026-12-26 - user: "Q1 a Q9 A, Q10 aprovo"
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v -n "/SRC-[0-9]+/" | sed -E 's/#test_/# /'`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

## Slices

- [x] **S1** Importar o ZIP grava fonte, hash e versão; reimportar texto alterado mantém a anterior - SRC-01, SRC-02, SRC-03, SRC-05, SRC-08
  Where: migrations, `Source`, `Sources::Provenance`, `CardVersion`, `Catalog::Importer`, `Twda::Importer` (proveniência)
- [x] **S2** Ausente é retirado, com guarda de 1%; busca e sugestões ignoram - SRC-04, SRC-09, SRC-17, SRC-27
  Where: `retired_at`, `Catalog::Importer`, `CardSearch`, filtros, `Deck::Suggestions`
  Reescreve os testes de poda em `test/models/catalog/importer_test.rb`
- [x] **S3** Carta retirada entra em coleção, deck, importação e cópia, marcada - SRC-18, SRC-25
  Where: marca de retirada, `CardReference`, `Collection::PrintingReference`, views
- [x] **S4** Importar o `vtes.json`, ver rulings na página da carta e link para o vdb.im - SRC-07, SRC-16, SRC-19, SRC-14
  Where: `Sources::KrcgCards`, `KrcgCardsImporter`, rake, `cards/show`
- [x] **S5** Toda importação grava execução; TWDA parcial é recusada - SRC-06, SRC-15
  Where: `ImportRun`, job, controller e view admin, rakes, `Twda::Importer`
- [x] **S6** Sincronização diária com imagens - SRC-10, SRC-11, SRC-12, SRC-20, SRC-21, SRC-22
  Where: `Sources::Downloader`, `SyncJob`, `recurring.yml`, `CardImage`
- [x] **S7** Sinal com timeout: aviso na TWDA, recusa no deck - SRC-23, SRC-26
  Where: `Strategy::SignalTimeout`, `Config`, `Classifier`, `Twda::Importer`, controllers
- [x] **S8** Inteiro fora de 4 bytes no formulário de estratégia responde 422 - SRC-24
  Where: `Strategy`, `Strategy::Signal`, `Strategy::Setting`, controllers admin

## Handoff

**Settled mid-build:** none
**Dispatched:** plan review returned (design.md); Verifier sent after check_proofs at the HEAD recorded in proofs.md
**Walked:** 2026-12-27, app em development sobre banco descartável `vtes_i1_walk`, arquivos reais VEKN/KRCG. (1) Procedência e histórico: `catalog:import` + `sources:import_krcg_cards` + reimportação igual (4212 cartas, 0 versões novas); ZIP alterado (texto da 200086, sem a 201464 Watenda) por `catalog:import` deu versão 2 na 200086, 1 carta e 2 impressões retiradas, fora da busca e das sugestões (`/decks/:id/suggestions?section=crypt`), "Retirada" em `/decks/:id`, `/collection`, `/cards/201464` e nas prévias de texto e CSV; adição direta pela página da carta, coleção, cópia de `/twda/10635` e confirmação das importações de texto e CSV aceitas; lista TWDA sem marca; rulings com fonte L2 e link vdb.im na página da carta. (2) Sincronização: `Sources::SyncJob.perform_now` real, após importação por CLI: VEKN `skipped`, `vtes.json` reimportado com o mesmo hash, TWDA 4736 decks em 18,9 s com 1 aviso, total 25,7 s; segunda execução: 3 `skipped`. Banco recriado com o ZIP alterado por CLI: o job importou o ZIP real (`succeeded`, agendada, 3,4 s), reativou a Watenda e reimportou `vtes.json` e TWDA na mesma execução. Com downloader falso: falha de download, ZIP inválido, TWDA parcial, `vtes.json` sem >1% das cartas, ruling ausente (retirado, mantido), TWDA com mesmo hash reimportada após catálogo por CLI, falha de imagem (HTTP falso, diretório temporário) como aviso. Upload parcial em `/admin/twda_imports` falha com as duas contagens; a lista mostra fonte, origem e "Sistema". (3) VDB: só o link em `/cards/:id`. (4) #34: `/admin/strategies/new` com Pontos mínimos 99999999999 responde 422 com erro no campo, sem gravar nem auditar. Não exercitados: SRC-17 pelo ZIP, SRC-22 (agendamento), SRC-23/26 (sinal ruim), SRC-27 (precon), cópia real de imagem (nenhuma faltava). Observado: toda sincronização regrava a data em `public/card-images/NOTICE.md` (versionado).
