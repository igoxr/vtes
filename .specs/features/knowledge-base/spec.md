# Knowledge Base (I4) Specification

**Approved**: 2026-12-29 - user: "Spec APROVADA, versão 0.4.0 (CHANGELOG sem data)." (resposta do dono ao item 74, transmitida pelo coordenador)

## Problem Statement

O Assistente (I5) e o gerador de decks (I6) precisam responder com trechos verificáveis de regras, cartas e decks. Hoje não há índice pesquisável: os documentos oficiais não estão no sistema e a busca de cartas é só por filtros. A I4 entrega a base de recuperação e a avaliação que o `EVAL-04` exige no `bin/ci`.

## Goals

- [ ] Documentos oficiais, textos de carta e decks TWDA indexados com procedência e versão.
- [ ] Busca híbrida (vetorial, textual, estruturada) sem enviar dado a serviço externo.
- [ ] Aplicação, PostgreSQL com pgvector e Ollama sobem em containers, por script, sem `docker compose`.
- [ ] Recall@K, Precision@K, MRR e NDCG@K por categoria, com o índice de fixtures rodando no `bin/ci` sem rede.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Tela pública ou administrativa de busca e de ingestão | A I4 é base; telas chegam na I5 |
| Chat, LLM, credencial do usuário, sessões do assistente | I5 (AD-038) |
| Flags de TWDA, perfil de estilo e coleção na sessão de deck (#45) | I5/I6; a I4 só deixa os decks recuperáveis |
| Indexar dado de usuário (decks próprios, coleção, conta) | Só fontes públicas |
| Fontes comunitárias L4/L5 | Q10 da spec guarda-chuva |
| Deploy, registry e servidor de produção | A I4 deixa os containers prontos; publicar pede autorização própria |
| `docker compose` e qualquer instalação no host | Não instalado; os scripts usam `docker run` |
| TLS, proxy, backup e monitoramento dos containers | Entram com a implantação real |
| GPU para o Ollama | A máquina não tem |
| Ruby em container para o desenvolvimento e o `bin/ci` | Q14 |
| Sincronização agendada ou download dos documentos oficiais | Q8: a rake lê arquivo local |
| Reindexação automática após a sincronização das fontes | A rake `knowledge:index` é manual; o índice pode ficar atrás das cartas |
| Ingestão de PDF | Os três documentos existem em HTML; sem gem de PDF |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Dado de conta, deck ou coleção de usuário entrar no índice ou sair da máquina | KNW-10 |
| N2 | Embeddings de modelos diferentes serem misturados numa busca | KNW-03 |
| N3 | Conteúdo não oficial aparecer acima da regra oficial numa pergunta de regra | KNW-06 |
| N4 | Uma reingestão apagar a versão anterior de um trecho | KNW-04 |
| N5 | O `bin/ci` abrir conexão com provedor ou com a VEKN | VIN-02 |
| N6 | Uma ingestão que falha ou vem truncada substituir o índice publicado | KNW-11 |
| N7 | O `vtes_development` original ser alterado ou um banco já populado ser sobrescrito pela cópia | KNW-20, KNW-29 |
| N8 | Banco ou Ollama ficarem acessíveis de fora da máquina | KNW-23, KNW-26 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| Rulebook, Tournament Rules e Judges' Guide existem em HTML com seções numeradas e versão ou data no corpo, para o operador salvar em arquivo | production | 2026-12-28: GET nos três `vekn.net/{rulebook,tournament-rules,judges-guide}`, HTTP 200; "Version 1.1, October 2023", "Version updated 12th November 2026", "Effective August 7, 2026" |
| Sem registro do tipo, o dump do `schema.rb` pula a tabela que tem coluna `vector` | doc | `activerecord-8.1.4.1/lib/active_record/schema_dumper.rb:196` (`Unknown type`) |
| `pgvector/pgvector:pg17` sobe com `vector` e `unaccent`, e responde por TCP em `127.0.0.1:5433` ao `psql` e à gem `pg` (SP-7) | sandbox | 2026-12-28: PostgreSQL 17.12, `create extension vector` ok (1.0.0), distância por `<=>` calculada; container removido depois |
| O Ollama aceita `dimensions` em `POST /api/embed` | doc | https://github.com/ollama/ollama/blob/main/docs/api.md |
| `qwen3-embedding:4b-q4_K_M` responde no Ollama em CPU com 1024 dimensões (SP-4) | sandbox | 2026-12-28, Ollama 0.40.26: consulta 0,8 s; 8 cartas (376 tokens) 9,4 s; 8 textos de deck (2672 tokens) 77 s; 3,3 GB de RAM; Rulebook real, 69 trechos, em 685 s; consulta completa na stack 0,83 s; golden set de regras (19 perguntas): Recall@8 1,00, MRR 0,80, NDCG@8 0,84 |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Tempos limite e lote dos embeddings | consulta 30 s, indexação 600 s, lote 8, provisórios | O SP-4 mede e ajusta | y - Q13 |

**Open questions:** none - all resolved or logged above.

## Answers

Resposta do dono em 2026-12-29: "Q1. Em docker, script outra porta; Q2. Copiar; Q3. Modelo melhor; Q4. Ollama em docker. Preparar todos os serviços para subir em ambiente de estejam logo todo deve estar containerizado; Q5. Gem neighbor; Q6. TWDA como referência; Q7. de acordo; Q8. Arquivo local; Q9. De acordo; Q10. De acordo; Q11. Ok; Q12. De acordo."

- Q1 Onde ficam os vetores: "Em docker, script outra porta" - criteria KNW-09, KNW-13, KNW-19; AD-070
- Q2 Dados do banco novo: "Copiar" - criteria KNW-20, KNW-29; AD-070
- Q3 Modelo de embeddings: "Modelo melhor" - criteria LLM-06, KNW-12; Assumptions Q13
- Q4 Onde roda o Ollama: "Ollama em docker. Preparar todos os serviços para subir em ambiente de estejam logo todo deve estar containerizado" - criteria KNW-22, KNW-23, KNW-24, KNW-25, KNW-26, KNW-27; AD-071, AD-074; Assumptions Q14
- Q5 Gem: "Gem neighbor" - criteria KNW-09, KNW-13; AD-075
- Q6 Decks TWDA: "TWDA como referência" - criteria KNW-14, KNW-17
- Q7 Texto dos documentos: "de acordo" - criteria KNW-10; AD-073
- Q8 Ingestão: "Arquivo local" - criteria KNW-01, KNW-08, KNW-11
- Q9 Avaliação no `bin/ci`: "De acordo" - criteria EVAL-02, EVAL-04, VIN-02
- Q10 Idiomas: "De acordo" - criteria KNW-05, EVAL-01
- Q11 Variáveis: "Ok" - criteria KNW-12
- Q12 Must never: "De acordo" - criteria KNW-03, KNW-04, KNW-06, KNW-10, KNW-11, VIN-02
- Downloads da imagem `pgvector/pgvector` e da gem `neighbor`, nas palavras do coordenador: "Também autorizou, em itens separados: baixar a imagem Docker pgvector/pgvector e a gem neighbor" - criteria KNW-19, KNW-09; AD-075
- Download do `bge-m3`: "Não, outra alternativa" - Assumptions Q13

Resposta do dono ao item 74, nas palavras do coordenador ("Dono respondeu no item 74 (todas as recomendações)"):

- Q13 Modelo de embeddings: "qwen3-embedding:4b q4 (2,5 GB), download AUTORIZADO; timeouts provisórios query 30 s, indexação 600 s, lote 8." - criteria LLM-06, KNW-12, KNW-27; AD-071; Assumptions
- Q14 Containerização: "stack completa em containers (Rails, PostgreSQL+pgvector, Ollama), acessórios no deploy.yml, cópia do banco em vtes_production; dev e bin/ci no host." - criteria KNW-20, KNW-22, KNW-26; AD-074
- Q15 Downloads: "download de ollama/ollama (3,5 GB) e imagens base do Dockerfile AUTORIZADO." - criteria KNW-22, KNW-27
- Q16 Must never novos: "N7 (nunca alterar/sobrescrever banco na cópia) e N8 (portas só em 127.0.0.1) ACEITOS." - criteria KNW-20, KNW-29, KNW-23, KNW-26
- Aprovação e versão: "Spec APROVADA, versão 0.4.0 (CHANGELOG sem data)." - Out of Scope

## User Stories

### P1: Índice com procedência ⭐ MVP

**User Story**: As a operador, I want indexar os documentos oficiais, as cartas e os decks TWDA so that as próximas fases recuperem trechos citáveis.

**Why P1**: sem índice não há recuperação.

**Acceptance Criteria**:

1. **KNW-09** WHEN `bin/rails db:prepare` runs against the project's pgvector database in development or test THEN the system SHALL enable the `vector` extension through a migration.
2. **KNW-13** The system SHALL dump `db/schema.rb` after `db:migrate` with no diff against the committed file.
3. **KNW-01** WHEN the operator ingests an official document from a local HTML file THEN the system SHALL split it by section and subsection and SHALL keep on every chunk the document, source, type, language, version, section and collection date.
4. **KNW-02** The system SHALL index each current card text as one whole chunk.
5. **KNW-14** The system SHALL index each TWDA deck as one chunk with its name, archetype, strategy categories, comment and card names, truncating only the comment so the chunk stays within `KNOWLEDGE_CHUNK_MAX_CHARS`.
6. **KNW-28** The system SHALL index each current ruling of a card as one chunk of level L2.
7. **KNW-10** The system SHALL index only official documents, card texts, rulings and TWDA decks, and no row of a user, a user deck or a collection.
8. **KNW-04** WHEN an ingested document's content hash changes THEN the system SHALL re-embed only its changed chunks and keep the previous version.
9. **KNW-15** WHEN an ingestion runs twice on unchanged content THEN the system SHALL create no chunk and call the embedding provider zero times.
10. **KNW-11** IF the file given for a document is missing, unreadable, yields no section or has less than `KNOWLEDGE_MIN_SECTION_RATIO` of the current sections THEN the system SHALL keep the published chunks unchanged.
11. **KNW-08** WHEN the ingestion rake task is run with a file THEN the system SHALL store the file content in the database before enqueueing, and the background job SHALL read that stored copy and record its failure in the import run.
12. **KNW-16** WHEN a second ingestion of the same document is requested while one is running THEN the system SHALL refuse it.
13. **KNW-03** The system SHALL record the embedding model and dimension of every chunk and SHALL search only chunks of the index's current model.
14. **LLM-06** The system SHALL generate every embedding with the single configured Ollama embedding model.
15. **VIN-01** The system SHALL route every embedding call through a provider adapter chosen by configuration, so that replacing the provider changes no domain class.
16. **VIN-05** The system SHALL persist all data in the PostgreSQL database alone.

**Independent Test**: ingerir as fixtures e conferir os trechos e seus metadados.

---

### P1: Busca híbrida ⭐ MVP

**User Story**: As a assistente (I5), I want uma lista única de trechos ordenados so that a resposta cite a fonte certa.

**Why P1**: é o contrato que a I5 consome.

**Acceptance Criteria**:

1. **KNW-05** WHEN a query runs THEN the system SHALL merge the vector, full-text and structured results by Reciprocal Rank Fusion.
2. **KNW-06** WHERE the query intent is a rules or ruling question the system SHALL rank a matching L1 or L2 chunk above every L3, L4 or L5 chunk.
3. **KNW-17** WHERE the query does not ask for TWDA references the system SHALL return no TWDA deck chunk.
4. **KNW-07** IF the embedding provider fails during a query THEN the system SHALL return the full-text and structured results and mark the result as degraded.
5. **KNW-18** IF a query is blank or longer than `KNOWLEDGE_QUERY_MAX_CHARS` THEN the system SHALL refuse it without calling the embedding provider.
6. **KNW-12** The system SHALL read from the environment, with a default used when the variable is absent or invalid: `KNOWLEDGE_OLLAMA_URL` (`http://127.0.0.1:11434`), `KNOWLEDGE_EMBEDDING_MODEL` (`qwen3-embedding:4b`), `KNOWLEDGE_EMBEDDING_DIMENSIONS` (1024), `KNOWLEDGE_EMBEDDING_QUERY_TIMEOUT_SECONDS` (30), `KNOWLEDGE_EMBEDDING_INDEX_TIMEOUT_SECONDS` (600), `KNOWLEDGE_EMBEDDING_BATCH_SIZE` (8), `KNOWLEDGE_CHUNK_MAX_CHARS` (4000), `KNOWLEDGE_MIN_SECTION_RATIO` (0.8), `KNOWLEDGE_SEARCH_K` (8), `KNOWLEDGE_CANDIDATES` (40), `KNOWLEDGE_RRF_K` (60) and `KNOWLEDGE_QUERY_MAX_CHARS` (500).

**Independent Test**: consultar o índice de fixtures com o provedor falso, com e sem falha.

---

### P1: Avaliação da recuperação ⭐ MVP

**User Story**: As a dono, I want métricas de recuperação por categoria so that uma mudança que piora a busca apareça.

**Why P1**: o `EVAL-04` da fase depende disso.

**Acceptance Criteria**:

1. **EVAL-01** The repository SHALL hold a versioned golden set whose entries have id, category, question, expected sources, expected facts, expected answer type and whether a citation is required.
2. **EVAL-02** WHEN the retrieval evaluation runs THEN the system SHALL report Recall@K, Precision@K, MRR and NDCG@K per category without failing on a missed target.
3. **EVAL-04** WHEN `bin/ci` runs THEN it SHALL execute the deterministic evaluations (validator, simulator, card data, retrieval over the fixture index) without network access.
4. **VIN-02** WHILE the application runs in the `test` environment the system SHALL use the fake embedding adapter and SHALL open no network connection to a provider.

**Independent Test**: rodar `bin/ci` sem Ollama ativo.

---

### P1: Serviços em containers ⭐ MVP

**User Story**: As a operador, I want subir todos os serviços em containers so that o sistema esteja pronto para um ambiente.

**Why P1**: pedido do dono (Q1, Q2, Q4).

**Acceptance Criteria**:

1. **KNW-19** WHEN the operator runs the database script THEN the system SHALL start a `pgvector/pgvector:pg17` container with a named volume, published on `127.0.0.1` at `VTES_DB_PORT` (5433).
2. **KNW-20** WHEN the operator runs the copy script THEN the system SHALL copy every table of the host `vtes_development` into the target container database, only reading the source.
3. **KNW-29** IF the target database of the copy already has tables THEN the system SHALL abort without changing it.
4. **KNW-22** WHEN the operator runs the stack script THEN the system SHALL start the database, Ollama and the web application built from the `Dockerfile`, with Solid Queue inside Puma, on one private Docker network with named volumes for database, models and storage.
5. **KNW-23** The scripts SHALL publish every container port only on `127.0.0.1`.
6. **KNW-24** IF `RAILS_MASTER_KEY` or `POSTGRES_PASSWORD` is absent THEN the stack script SHALL abort before creating any container, and no script SHALL write a secret to the repository or to an image.
7. **KNW-25** WHEN the operator takes the stack down THEN the system SHALL remove the containers and keep the named volumes.
8. **KNW-26** The `config/deploy.yml` SHALL declare database and Ollama accessories with the same images the scripts use and without a publicly published port.
9. **KNW-27** WHEN the operator runs the model script THEN the system SHALL pull the configured embedding model into the Ollama volume, and no other script SHALL download a model.

**Independent Test**: os testes rodam os scripts com um `docker` falso no `PATH`; a subida real é conferida à mão no fim da fase.

---

## Decisões propostas

Registradas em `.specs/STATE.md`. AD-068 e AD-069 são do `deck-simulator`.

| AD | Decisão | Origem |
| --- | --- | --- |
| AD-070 | Dev e test usam o pgvector em Docker na porta 5433, com cópia do `vtes_development`; o gate passa a usar `PGHOST=127.0.0.1 PGPORT=5433` em toda branch depois do merge | Q1, Q2 |
| AD-071 | O Ollama roda em Docker; trocar de modelo de embeddings cria índice novo | Q4, Q13 |
| AD-072 | Busca vetorial exata, sem HNSW, enquanto o índice tiver cerca de 10 mil trechos | SP-4 |
| AD-073 | O índice só tem fontes públicas; texto oficial integral nunca vai ao repositório nem a página pública | Q7, Q12 |
| AD-074 | Todos os serviços containerizados, por scripts `docker run`; estende a AD-034, que deixava a produção para depois | Q4, Q14 |
| AD-075 | Gem `neighbor` para o tipo `vector` | Q5 |

## Sources

- [modelos.md](modelos.md) - levantamento de modelos de embeddings (SP-4).
- Issues #38 (fase), #39 (SP-7), #40 (SP-4), #41 (SP-3), #37 (dump do `schema.rb`), #45 (TWDA como referência).
- `.specs/features/vtes-intelligence/spec.md` - KNW, EVAL, VIN, LLM-06 e as respostas Q6, Q7, Q10, Q12, Q14.
- `.specs/STATE.md` - AD-034, AD-037, AD-038, AD-064, AD-065.
