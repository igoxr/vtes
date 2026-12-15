# VtES Intelligence Tasks

**Slice gate**: `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-test-db.lock bin/rails test <arquivos de teste da fase>`
**Run all**: `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-test-db.lock bin/rails test -v`
**Build**: `bin/ci`
**Approved**: 2026-12-15 - user: "Aprovo o plano e o tasks.md (Recomendada)"

## Decomposição

Esta é a feature guarda-chuva (spec aprovada com 78 requisitos, oito fases). Ela não é executada aqui: nenhuma janela de executor comporta 78 requisitos, e a skill manda dividir em features uma feature maior que uma janela. Por isso:

- Cada item `Sx` abaixo é uma **fase-feature**, não uma fatia executável. Quando a vez dela chegar, ela ganha pasta própria `.specs/features/<feature>/` com `spec.md` (herda e desdobra os IDs listados, RAG-01/RAG-06/FMT-02/FMT-05 em critérios de um comportamento só), `design.md` (herda este `design.md`), `tasks.md` com fatias de 1 a 4 requisitos e os próprios `Run`/`Slice gate`, e é aprovada pelo usuário antes de executar.
- Os IDs ficam com o mesmo nome em todas as fases, para que `check_proofs.py` de cada fase prove os mesmos requisitos desta spec.
- A ordem é sequencial (Q1 = A, Q4 = B): B → C → I1 → I2 → I3 → I4 → I5 → I6 → I7 → I8, salvo autorização explícita de paralelismo.
- Só a I1 tem fatias detalhadas (seção "I1 - fatias propostas"); as demais ficam no nível de fase, porque dependem de spikes e do que as fases anteriores entregarem.
- As linhas `Run all` e `Slice gate` acima são o molde; cada fase troca `<arquivos de teste da fase>` pelos seus arquivos. A partir da I4, `PGHOST`/porta passam a ser os do banco Docker definidos no SP-7.

## Slices

- [ ] **S1** I1 `sources-provenance`: fontes L1–L5, versões, retirada, rulings e traduções KRCG, sincronização agendada, VDB condicional, guarda de encolhimento da TWDA - SRC-01..15
  Entrada: demanda B em `main` (papel admin e registro de execuções); SP-1 (ZIP VEKN) e SP-2 (termos do VDB).
  Aceite: duas versões preservadas, carta removida fica retirada, reimportação idêntica não cria versão, download falso com hash igual não importa, falha de download mantém os dados, `twda.json` com encolhimento acima do limite é recusado sem podar, termos do VDB registrados com a decisão, `bin/ci` verde.
- [ ] **S2** I2 `formats-rulesets`: formatos e rulesets versionados, banlist, validação com erros e avisos, formato no deck - FMT-01..07
  Entrada: I1 em `main` (retirada, usada por FMT-04).
  Aceite: 100% dos casos de referência corretos; nenhuma constante de formato no validador.
- [ ] **S3** I3 `deck-simulator`: Monte Carlo com seed, valor exato, comparação de versões, capacidade da cripta - SIM-01..06
  Entrada: F3 (já em `main`). Pode antecipar a I2 só com autorização de paralelismo.
  Aceite: resultados idênticos com a mesma seed; estimativa dentro da tolerância fixada na spec da I3.
- [ ] **S4** I4 `knowledge-base`: pgvector e Ollama em Docker, reimportação nesse banco, embeddings, ingestão de documentos, FTS, busca vetorial, RRF, golden set de recuperação no `bin/ci` - KNW-01..09, EVAL-01, EVAL-02, EVAL-04, VIN-01, VIN-02, VIN-05, LLM-06
  Entrada: I1 em `main`; SP-7 (pgvector em Docker), SP-4 (embeddings Ollama), SP-3 (documentos oficiais).
  Aceite: `db:prepare` habilita `vector`; catálogo e TWDA reimportados no banco Docker; relatório de Recall@K, MRR e NDCG por categoria; metas relatadas sem bloquear (Q14).
- [ ] **S5** I5 `rules-assistant`: adaptadores, Ollama padrão, credencial própria, telas admin de provedores e modelos, orquestrador com Rules Specialist e Card Researcher, respostas citadas, limite diário, log de 90 dias - RAG-01..09, LLM-01..05, LLM-07..10, VIN-03, VIN-04, VIN-06, VIN-07, EVAL-03
  Entrada: B (papel admin) e I4 em `main`; SP-5 (chat Ollama) e SP-6 (API Anthropic); AD-043 aprovada.
  Aceite: perguntas do golden set respondidas com citação pelo Ollama; recusa sem evidência; credencial nunca em log nem em tela; não admin recebe "Acesso restrito."; só modelos ativos de provedores ativos; limite diário; `eval:run` relatado.
  Tamanho: a spec da I5 decide se divide em duas features (administração de LLM e credencial: LLM-02, LLM-04, LLM-05, LLM-07..10; assistente: o resto).
- [ ] **S6** I6 `deck-intelligence`: analisador, versões de deck e comparação, otimizador, gerador, agentes de deck - DIQ-01..08
  Entrada: C, I2 e I5 em `main`.
  Aceite: todo deck gerado passa pelo validador antes de ser rotulado válido; nenhuma carta fora do catálogo; substituição aceita gera versão e revalida.
- [ ] **S7** I7 `meta-analysis`: frequência de cartas por período, arquétipos e categorias de estratégia por ano, agente Meta Analyst - META-01..03
  Entrada: C e I6 em `main`.
  Aceite: estatísticas conferidas contra a TWDA de fixture, com fonte, data de importação e aviso de viés dos vencedores.
- [ ] **S8** I8 `evaluation-hardening`: golden set completo (~60 perguntas revisadas pelo usuário), juiz de fundamentação, P95 por etapa, custo por provedor, comparação com a execução anterior - EVAL-03, EVAL-05
  Entrada: I5, I6 e I7 em `main`.
  Aceite: métricas documentadas, regressões listadas e a definição de pronto da proposta §14 conferida item a item.

## I1 - fatias propostas

Rascunho para o `tasks.md` de `sources-provenance`. Vale depois que a spec da I1 for aprovada e que a demanda B estiver em `main`; os nomes do registro de execuções e do papel admin vêm de B. Cada fatia fecha os IDs listados com testes nomeados por eles e termina com um commit.

0. **Entrada (sem commit de código)**: SP-1 baixa o ZIP VEKN da URL oficial, confere que `Catalog::Archive` o lê e grava a URL na spec da I1 como `sandbox`; SP-2 lê os termos do VDB e registra a decisão (SRC-13 ou SRC-14) na spec da I1.
1. **I1.1** Fonte e versão no caminho da importação de cartas - SRC-01, SRC-02, SRC-05
   Onde: migration de `sources` e `card_versions`; `app/models/source.rb`, `app/models/sources/versioning.rb`; `Catalog::Importer#apply`; seed das fontes; testes `test/models/source_test.rb`, `test/models/sources/versioning_test.rb`, `test/models/catalog/importer_test.rb`.
2. **I1.2** Texto alterado vira versão nova e carta ausente fica retirada, sem perder junções nem tabelas de consulta - SRC-03, SRC-04
   Onde: `Catalog::Importer` (`:70`, `:74-75`, `:102`, `:103`, `:112-117`); migration de `retired_at` em `cards` e `printings`; regressão em `test/models/catalog/importer_test.rb` e `test/integration/catalog_import_task_test.rb`.
3. **I1.3** Carta retirada some da busca e das sugestões e continua em decks, coleções e TWDA - SRC-09
   Onde: `Catalog::CardSearch`, `Deck::Suggestions`, `Catalog::CardReference`; regressão em `test/models/deck/suggestions_test.rb` e testes de busca.
4. **I1.4** Execuções registradas com fonte e contagens; arquivo inválido rejeita a execução inteira - SRC-06, SRC-08
   Onde: model de execuções de B (estendido); importadores de cartas e TWDA; tarefas rake.
5. **I1.5** Rulings e traduções da KRCG `vtes.json` como L2, versionados - SRC-07
   Onde: `Sources::KrcgCards`, `Sources::KrcgCardsImporter`, migrations de `card_rulings`, `card_ruling_references`, `card_translations`; página da carta mostra rulings e fonte; fixture `test/fixtures/files/krcg/vtes_min.json`.
6. **I1.6** Sincronização agendada com downloader, hash e falha segura, desligada em dev e test - SRC-10, SRC-11, SRC-12
   Onde: `Sources::SyncJob`, `Sources::Downloader`, `Sources::FakeDownloader`, `config/recurring.yml` (bloco `production:`); `test/jobs/sources/sync_job_test.rb`.
6b. **I1.6b** Guarda de encolhimento do `twda.json` (sincronização e upload) - SRC-15
   Onde: `Twda::Importer` (antes de `:103`), limite em `config.x.sources.twda_max_deck_drop`; regressão em `test/models/twda/importer_test.rb` e `test/integration/twda_import_task_test.rb`.
7. **I1.7** VDB conforme o SP-2 - SRC-13 ou SRC-14
   Onde: links para vdb.im na página da carta (SRC-14) ou importador L3 com atribuição (SRC-13, desenho na spec da I1).

## Handoff

**Settled mid-build:** none - nenhuma fase iniciada.
**Dispatched:** revisão a frio do `design.md` - returned: 3 Blockers e 8 Majors em `review.md`; R3 respondido pelo usuário (opção A, SRC-15).
**Walked:** none.
