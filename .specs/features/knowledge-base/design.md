# Knowledge Base Design

**Spec**: `.specs/features/knowledge-base/spec.md`
**Status**: Draft
**Reviewed**: review.md

---

## Architecture Overview

PORO em `app/models/` (AD-039), jobs do Solid Queue, `ImportRun` para registro, pgvector no PostgreSQL do container (AD-070) e Ollama em container (AD-071).

```mermaid
flowchart LR
  R[rake knowledge:ingest DOC FILE] --> S[(knowledge_submissions: conteúdo)]
  S --> J[Knowledge::IngestJob]
  I[rake knowledge:index] --> K[Knowledge::IndexJob]
  J --> Y[Knowledge::Sync]
  K --> Y
  Y --> E[Ai::Embeddings]
  Y --> C[(knowledge_chunks)]
  Q[Retrieval::HybridSearch] --> C
  Q --> E
```

## Code Reuse

| Existing | Location | How |
| --- | --- | --- |
| `ImportRun` (status, falha, `fail_stale!`) | `app/models/import_run.rb` | cada ingestão e indexação é um run |
| `Source::REGISTRY` | `app/models/source.rb` | novas entradas `vekn_rulebook`, `vekn_tournament_rules`, `vekn_judges_guide` (L1, `rules_document`); cartas usam `vekn_cards`, rulings `krcg_vtes`, TWDA `krcg_twda` |
| `Deck::SimulationSettings` | `app/models/deck/simulation_settings.rb` | mesmo padrão de leitura do ambiente para `Knowledge::Settings` |
| `lib/tasks/sources.rake` | | mesmo formato `FILE=` |
| `Dockerfile`, `bin/docker-entrypoint` | | a imagem da stack é a de produção, sem mudança |

## Data Models

**`knowledge_chunks`**: `source_id` (FK), `kind` (`document`, `card`, `ruling`, `twda_deck`; check), `reference` (string), `document_key` (nulo fora de documento), `title`, `section`, `language`, `document_version`, `collected_at`, `content`, `content_hash`, `version` (int), `current` (bool), `pending` (bool, linha preparada e ainda não publicada), `embedding` (`vector` sem dimensão fixa, AD-072), `embedding_model`, `embedding_dimensions`, `metadata` (jsonb, AD-037), `search` (`tsvector` gerada de `to_tsvector('english', title || ' ' || content)`, GIN). Índice único parcial `(reference) WHERE current`.

`reference`: `<document_key>:<slug do caminho completo da seção>[-n][:parte]` (`-n` desempata títulos repetidos, na ordem do documento; `document_key` é `rulebook`, `tournament_rules` ou `judges_guide`), `card:<card_id>`, `ruling:<card_id>:<external_id ou id>`, `twda:<external_id>`.

O nível L1..L5 vem de `sources.reliability_level`.

**`knowledge_submissions`**: `import_run_id` (FK única), `document_key` (único), `content` (text). Apagada em toda transição final do run (`ImportRun#delete_file` passa a apagá-la junto do arquivo); `submit` chama `ImportRun.fail_stale!` antes, o que libera a submissão de um processo morto, e uma falha ao enfileirar marca o run como `ImportRun.submit` faz; a unicidade de `document_key` recusa a segunda ingestão simultânea (KNW-16). `Submission.claim!`, sob um advisory lock de transação, também recusa ingestão enquanto há indexação do corpus e vice-versa, porque a indexação recalcula os documentos. Para a indexação de cartas/rulings/TWDA, `document_key = "corpus"` e `content` vazio.

A extensão `vector` entra numa migration própria, antes das tabelas (KNW-09).

## Components

- **`Knowledge::Settings`** - `.current`, `.from_env(env, logger:)`; as variáveis de KNW-12. Inteiro inválido ou não positivo usa o padrão com `warn`; `MIN_SECTION_RATIO` aceita decimal em (0, 1].
- **`Ai::Embeddings`** - `.current` devolve `Ai::Embeddings::Ollama` ou `Fake` conforme `config.x.ai.embeddings` (`:ollama`; `:fake` em `test.rb`). Interface: `model`, `dimensions`, `embed_documents(texts)`, `embed_query(text)`; erro único `Ai::Embeddings::Error`. O `Ollama` faz `POST {url}/api/embed` com `model`, `input`, `dimensions`, `truncate: true`; `embed_query` usa o tempo limite de consulta e prefixa a instrução do Qwen só na consulta; resposta com contagem ou dimensão errada é erro. `Fake` é determinístico (saco de palavras por hash, normalizado).
- **`Knowledge::DocumentParser`** - `call(html) → Result(version, sections: [Section(path, title, text)])`. Contêineres: `[itemprop=blogPost]`, `div.category-desc`, `div.item-page`, `[itemprop=articleBody]`. Cada `h1..h4` abre uma seção; título numerado (`N.` / `N.N.`) define a hierarquia e título sem número fica abaixo do último numerado, porque o nível HTML não é confiável no Rulebook. Versão: `Version 1.1, October 2023`, `Version updated <data>`, `Effective <data>`. Seção maior que `CHUNK_MAX_CHARS` é dividida em parágrafos, `:parte`.
- **Runs** - documento usa a fonte `vekn_*` do documento; a indexação do corpus usa a fonte própria `knowledge_index`, para não se passar por importação em `Sources::SyncJob`. `trigger: cli`.
- **`Knowledge::Corpus`** - lê `cards`, `card_rulings`, `twda_decks`, `twda_deck_cards`, `strategies` e `twda_strategy_corrections` (só a estratégia efetiva; `actor_id` nunca é lido). Monta os itens de cartas correntes (cartas não retiradas, um trecho inteiro, KNW-02), rulings correntes de cartas não retiradas e decks TWDA (KNW-14; só o comentário é cortado).
- **`Knowledge::Sync`** - `call(scope, items, on_progress:)`. `scope` é a relação dos trechos do conjunto. Item igual (hash, modelo e dimensão) não recalcula: só atualiza título, seção, `document_version`, `collected_at` e `metadata` na publicação. Os demais viram linhas `pending` em lotes de `EMBEDDING_BATCH_SIZE`, cada lote numa transação; uma nova execução reaproveita a linha `pending` de mesma referência, hash, modelo e dimensão, e apaga as `pending` que não correspondem mais a nada. No fim, uma única transação publica: a anterior fica `current = false`, a `pending` vira corrente com `version` seguinte, e a referência ausente fica `current = false`. A linha publicada nunca é reescrita, então trocar de modelo cria linhas novas e só vale quando o conjunto inteiro terminou. `rake knowledge:index` também recalcula os documentos, a partir do `content` já publicado.
- **`Knowledge::Ingestion`** - `.submit(document_key, path)`: lê o arquivo, valida (existe, UTF-8, tem seção, razão mínima, KNW-11), grava `ImportRun` + `knowledge_submissions` numa transação e enfileira. Arquivo recusado vira run `failed` sem submissão. O job relê a submissão e repete a validação antes do `Sync`.
- **`Knowledge::IngestJob` / `IndexJob`** - `perform(run)`; falha marca o run e apaga a submissão; cada lote atualiza `updated_at` da submissão (heartbeat). A rake usa `perform_later` quando o adaptador persiste (produção) e `perform_now` quando é `async`, que perderia o job ao sair a rake.
- **`ImportRun.fail_stale!`** - ignora o run cuja submissão foi atualizada depois do corte, senão uma indexação de horas seria dada como interrompida; os demais runs não mudam.
- **`Retrieval::HybridSearch`** - `new(query, intent: :general | :rules, include_twda: false, k: settings.search_k).call → Result(hits: [Hit(chunk, score, ranks)], degraded:)`. Consulta em branco ou longa levanta `Retrieval::InvalidQuery` antes do embedding. Três listas de até `CANDIDATES`, todas só com `current` do modelo e da dimensão configurados (KNW-03; sem nenhum trecho desse modelo o resultado sai `degraded`): vetorial (cosseno exato, `neighbor`), textual (`websearch_to_tsquery('english')` com os termos ligados por OR, `ts_rank_cd`), estruturada (nome de carta citado na consulta, `position(lower(unaccent(cards.name)) in lower(unaccent(consulta)))` → trecho da carta e rulings; número de seção citado → seções do documento). `Retrieval::Fusion` soma `1/(RRF_K + posição)`. Com `intent: :rules`, os candidatos L1/L2 são buscados e fundidos à parte e vêm antes de todo o resto (KNW-06). Sem `include_twda`, `twda_deck` sai das três listas (KNW-17).
- **`Evaluation::Retrieval`** - `call(golden_entries) → Report` com Recall@K, Precision@K, MRR, NDCG@K por categoria; fonte esperada casa por prefixo de `reference`. `rake knowledge:evaluate [GOLDEN=]` imprime a tabela. Golden set real em `db/knowledge/golden_set.yml` (cerca de 60 entradas, Q13 da guarda-chuva); o `bin/ci` usa um conjunto pequeno sobre fixtures inventadas em `test/fixtures/files/knowledge/`.
- **Scripts** (`bin/`, bash, `set -euo pipefail`):
  - `db-up`: `vtes-db`, volume `vtes_pgdata`, `127.0.0.1:${VTES_DB_PORT:-5433}`, usuário `postgres`, `-e POSTGRES_PASSWORD` pelo nome; cria ou reinicia e espera o `pg_isready`.
  - `db-copy [destino]`: padrão `vtes_development`; cria o banco de destino se faltar; aborta se o destino tem tabela; `pg_dump` (só leitura) da origem do host (`VTES_SOURCE_HOST/PORT/USER/PASSWORD`) para `psql` no container, numa transação (`--single-transaction`, `ON_ERROR_STOP`).
  - `ollama-up`: `vtes-ollama`, volume `vtes_ollama`, `127.0.0.1:11434`.
  - `ollama-pull`: único que baixa modelo (KNW-27).
  - `stack up|down`: exige `RAILS_MASTER_KEY` e `POSTGRES_PASSWORD` antes de qualquer `docker`; rede `vtes-net`; reusa `db-up` e `ollama-up` e conecta à rede; aborta se `vtes_production` não tem tabela (rodar antes `bin/db-copy vtes_production`), salvo `--empty`, porque o `db:prepare` da aplicação criaria as tabelas e a cópia seria recusada; `docker build`; `vtes-web` em `127.0.0.1:${VTES_WEB_PORT:-8080}:80` com `PGHOST=vtes-db`, `PGUSER=postgres`, `PGPASSWORD` (de `POSTGRES_PASSWORD`, pelo nome), toda `KNOWLEDGE_*` definida, `KNOWLEDGE_OLLAMA_URL=http://vtes-ollama:11434`, `SOLID_QUEUE_IN_PUMA=true`, volume `vtes_storage`. `down` remove containers e rede, nunca volumes.
- **`config/deploy.yml`** - acessórios `db` e `ollama` sem chave `port` publicada; web define `PGHOST=vtes-db`, `PGUSER=postgres`, `KNOWLEDGE_OLLAMA_URL` e repassa as demais `KNOWLEDGE_*`; `POSTGRES_PASSWORD`/`PGPASSWORD` em `.kamal/secrets` por variável.
- **Gate**: `config/ci.rb` não muda de passos; o banco é escolhido por `PG*` (AD-070).

## Must never

| # | Mechanism |
| --- | --- |
| N1 | `Knowledge::Corpus` lê só as tabelas públicas listadas em Components, nenhuma de usuário; `kind` tem check constraint; o Ollama é local |
| N2 | as três listas filtram por modelo e dimensão configurados |
| N3 | com `intent: :rules`, candidatos L1/L2 buscados à parte e postos antes de todo o resto |
| N4 | `Sync` só muda `current` e insere; não há `delete` de trecho |
| N5 | `test.rb` fixa `:fake`; o único cliente HTTP novo é o `Ollama`, e não há download da VEKN |
| N6 | validação antes de gravar e antes do `Sync`; linhas `pending` invisíveis até a publicação única |
| N7 | `db-copy` só usa `pg_dump` na origem e aborta se o destino tem tabela |
| N8 | todo `-p` dos scripts começa com `127.0.0.1:`; acessórios sem porta publicada |

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
| --- | --- | --- | --- |
| `fail_stale!` de 30 min | `app/models/import_run.rb` | indexação longa marcada como falha | heartbeat em `updated_at` |
| Dump do `schema.rb` no PG 17 reescreve check constraints (#37) | `db/schema.rb` | diff em toda migration | commitar o dump do PG 17 e conferir `db:schema:dump` sem diff (KNW-13) |
| Depois do merge, `main` e worktrees exigem o container | `config/database.yml` | `bin/ci` falha no PG 14 | AD-070 registrada; `bin/db-up` e comando no STATE |
| Indexação em CPU leva horas | - | rake longa | lotes retomáveis: a linha `pending` já calculada é reaproveitada; SP-4 mediu cerca de 35 a 40 tokens/s, perto de 11 h no corpus inteiro |
| Corpus não se atualiza sozinho após a sincronização | - | índice com texto superado | reindexação manual, em Out of Scope |
| `structured` por nome de carta varre 4 mil nomes | `Retrieval` | custo por consulta | uma consulta SQL com `position(name_search in consulta)` e nomes com 4+ caracteres |
| `force_ssl` desligado na imagem de produção | `config/environments/production.rb` | stack local em HTTP | aceito: porta só em `127.0.0.1`; TLS fora de escopo |
