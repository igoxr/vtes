# Base de consulta

Índice pesquisável de documentos oficiais, textos de carta, rulings e decks TWDA (só fontes públicas).

## Desenvolvimento e testes

O banco é o PostgreSQL com pgvector em container, em `127.0.0.1:5433`; o PostgreSQL do host não serve mais.

```sh
export POSTGRES_PASSWORD=...        # a senha do container
bin/db-up                           # cria ou religa o vtes-db
VTES_SOURCE_PASSWORD=... bin/db-copy          # uma vez: copia o vtes_development do host, sem alterá-lo
export PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=$POSTGRES_PASSWORD
bin/rails db:migrate
bin/ollama-up && bin/ollama-pull    # Ollama em 127.0.0.1:11434 e o modelo (2,5 GB)
```

O `bin/ci` não precisa do Ollama: os testes usam um adaptador falso.

## Indexar

```sh
bin/rails knowledge:ingest DOC=rulebook FILE=/caminho/rulebook.html     # ou tournament_rules, judges_guide
bin/rails knowledge:index                                               # cartas, rulings e decks TWDA
bin/rails knowledge:evaluate                                            # Recall@K, Precision@K, MRR, NDCG@K
```

- Os três documentos são as páginas `vekn.net/{rulebook,tournament-rules,judges-guide}` salvas em HTML. A aplicação não as baixa.
- O texto oficial fica só no banco local: não vai ao repositório nem a página pública.
- Os rulings exigem antes `bin/rails sources:import_krcg_cards FILE=/caminho/vtes.json`.
- A indexação não roda sozinha após a sincronização das fontes.
- Em CPU (Core Ultra 7 165U), o Rulebook levou 11 min; o corpus inteiro é estimado em cerca de 11 h. Interrompida, a indexação reaproveita o que já calculou.
- Trocar `KNOWLEDGE_EMBEDDING_MODEL` ou a dimensão exige rodar `knowledge:index`; até lá a busca só vê o que já foi recalculado.
- O golden set `db/knowledge/golden_set.yml` é um rascunho para revisão do dono.

## Stack completa

```sh
export POSTGRES_PASSWORD=... RAILS_MASTER_KEY=...
bin/db-up && VTES_SOURCE_PASSWORD=... bin/db-copy vtes_production
bin/ollama-up && bin/ollama-pull
bin/stack up          # aplicação em http://127.0.0.1:8080; --empty para começar sem dados
bin/stack down        # remove os containers, mantém os volumes
```

Só `127.0.0.1` é publicado. O deploy (`config/deploy.yml`) declara os acessórios `db` e `ollama`; nada foi publicado.

## Parâmetros

| Variável | Padrão |
| --- | --- |
| `KNOWLEDGE_OLLAMA_URL` | `http://127.0.0.1:11434` |
| `KNOWLEDGE_EMBEDDING_MODEL` | `qwen3-embedding:4b` |
| `KNOWLEDGE_EMBEDDING_DIMENSIONS` | 1024 |
| `KNOWLEDGE_EMBEDDING_QUERY_TIMEOUT_SECONDS` | 30 |
| `KNOWLEDGE_EMBEDDING_INDEX_TIMEOUT_SECONDS` | 600 |
| `KNOWLEDGE_EMBEDDING_BATCH_SIZE` | 8 |
| `KNOWLEDGE_CHUNK_MAX_CHARS` | 4000 |
| `KNOWLEDGE_MIN_SECTION_RATIO` | 0.8 |
| `KNOWLEDGE_SEARCH_K` | 8 |
| `KNOWLEDGE_CANDIDATES` | 40 |
| `KNOWLEDGE_RRF_K` | 60 |
| `KNOWLEDGE_QUERY_MAX_CHARS` | 500 |
