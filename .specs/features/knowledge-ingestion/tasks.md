# Knowledge Ingestion Tasks

**Approved**: 2026-12-28 - user: "Siga: DESIGN, TASKS, EXECUTE por fatia, bin/ci verde (bundle install antes; gate com vtes-db no ar), Verifier independente, rotina de versão 0.5.0." (instrução transmitida pelo coordenador; as fatias não foram revisadas pelo dono à parte)
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v test/models/knowledge test/models/retrieval test/models/evaluation test/jobs/knowledge test/jobs/sources test/integration/knowledge test/controllers/admin/knowledge_controller_test.rb | sed "s/#test_/# /"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

## Slices

- [x] **S1** Um guia da pasta chega à busca pela rotina e pela rake - ING-01, ING-03, ING-04, ING-06, ING-34
  Where: `app/models/knowledge/{manifest,markdown_parser,ingestion,routine}.rb`, `Source.community`, `lib/tasks/knowledge.rake`
- [x] **S2** Recusas, tabelas e arquivos ausentes - ING-02, ING-05, ING-07, ING-08, ING-09, ING-11
- [x] **S3** Orçamento, retomada, concorrência e corpus - ING-12, ING-13, ING-14, ING-18, ING-19, ING-20, ING-21, ING-23, ING-24
  Where: `routine.rb`, `sync.rb`, `indexing.rb`, `ImportRun#pause!`
- [x] **S4** Autoridade, citação e fonte retirada - ING-10, ING-17, ING-25, ING-26
  Where: migration `sources.retired`, `app/models/retrieval/hybrid_search.rb`
- [x] **S5** Agenda, encadeamento, reconstrução e variáveis - ING-15, ING-16, ING-27, ING-28, ING-38, ING-39
  Where: `app/jobs/knowledge/sync_job.rb`, `Sources::SyncJob`, `config/{recurring,deploy}.yml`, `bin/stack`
- [x] **S6** Página de status - ING-29, ING-30, ING-31, ING-32, ING-37
- [x] **S7** Conteúdo real, golden set, roteiro e versão 0.5.0 - ING-22, ING-33, ING-35, ING-36

## Handoff

**Settled mid-build:** none
**Dispatched:** plan reviewer (returned, review.md); Verifier independente (Opus), escreve verification.md
**Walked:** `/admin/knowledge` no navegador, banco vazio descartável: administrador vê as fontes e o aviso de link ausente; "Sincronizar agora" com execução em andamento avisa e não enfileira; usuário sem papel recebe 404. Achado e corrigido: fonte do banco sem trecho aparecia "indexado".
