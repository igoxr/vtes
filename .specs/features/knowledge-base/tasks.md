# Knowledge Base Tasks

**Approved**: 2026-12-29 - user: "Siga: registre as respostas verbatim em spec.md ## Answers, finalize AD-070..075, DESIGN, TASKS, EXECUTE por fatia (spikes SP-7 e SP-4), Verifier independente, rotina de versão 0.4.0, bin/ci verde." (instrução transmitida pelo coordenador; as fatias não foram revisadas pelo dono à parte)
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v test/models/knowledge test/models/ai test/models/retrieval test/models/evaluation test/jobs/knowledge test/integration/knowledge | sed "s/#test_/# /"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

## Slices

- [x] **S1** Banco pgvector em container e tabelas do índice - KNW-09, KNW-13, KNW-19, VIN-05
  Where: `Gemfile` (neighbor), migrations, `db/schema.rb`, `app/models/knowledge/chunk.rb`, `bin/db-up`
- [x] **S2** Adaptadores de embeddings e parâmetros - VIN-01, VIN-02, LLM-06, KNW-12
  Where: `app/models/ai/embeddings*`, `app/models/knowledge/settings.rb`, `config/environments/test.rb`
- [x] **S3** Ingestão dos documentos oficiais - KNW-01, KNW-04, KNW-08, KNW-11, KNW-15, KNW-16
  Where: `app/models/knowledge/{document_parser,sync,ingestion}.rb`, `app/jobs/knowledge/`, `lib/tasks/knowledge.rake`, `ImportRun`
- [x] **S4** Cartas, rulings e decks TWDA no índice - KNW-02, KNW-28, KNW-14, KNW-10
  Where: `app/models/knowledge/corpus.rb`
- [x] **S5** Busca híbrida - KNW-03, KNW-05, KNW-06, KNW-07, KNW-17, KNW-18
  Where: `app/models/retrieval/`
- [x] **S6** Avaliação da recuperação - EVAL-01, EVAL-02, EVAL-04
  Where: `app/models/evaluation/`, `db/knowledge/golden_set.yml`
- [x] **S7** Stack em containers e cópia do banco - KNW-20, KNW-29, KNW-22, KNW-23, KNW-24, KNW-25, KNW-26, KNW-27
  Where: `bin/{db-copy,ollama-up,ollama-pull,stack}`, `config/deploy.yml`, `.kamal/secrets`

## Handoff

**Settled mid-build:** none
**Dispatched:** plan reviewer (returned, review.md); Verifier, round 1, at the proofs HEAD (returned in verification.md)
**Walked:** stack real em 127.0.0.1:8080 (`/up` e `/` 200, migrations no `vtes_production` do container); `db-copy` real para `vtes_development` e `vtes_production` (4212 cartas, 4736 decks) com a origem intocada; Rulebook real ingerido pela fila da stack e consultado em pt e en; `knowledge:evaluate` nas 19 perguntas de regras; `stack down` e `db-up` mantiveram os 69 trechos
