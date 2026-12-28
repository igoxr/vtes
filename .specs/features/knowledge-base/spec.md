# Knowledge Base (I4) Specification

## Problem Statement

O Assistente (I5) e o gerador de decks (I6) precisam responder com trechos verificáveis de regras, cartas e decks. Hoje não há índice pesquisável: os documentos oficiais não estão no sistema e a busca de cartas é só por filtros. A I4 entrega a base de recuperação e a avaliação que o `EVAL-04` exige no `bin/ci`.

## Goals

- [ ] Documentos oficiais, textos de carta e decks TWDA indexados com procedência e versão.
- [ ] Busca híbrida (vetorial, textual, estruturada) sem enviar dado a serviço externo.
- [ ] Recall@K, Precision@K, MRR e NDCG@K por categoria, com o índice de fixtures rodando no `bin/ci` sem rede.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Tela pública ou administrativa de busca e de ingestão | A I4 é base; telas chegam na I5 |
| Chat, LLM, credencial do usuário, sessões do assistente | I5 (AD-038) |
| Flags de TWDA, perfil de estilo e coleção na sessão de deck (#45) | I5/I6; a I4 só deixa os decks recuperáveis |
| Indexar dado de usuário (decks próprios, coleção, conta) | Só fontes públicas |
| Fontes comunitárias L4/L5 | Q10 da spec guarda-chuva |
| Banco de produção com `vector` | AD-034: decidido quando houver implantação real |
| Sincronização agendada dos documentos oficiais | Disparo manual nesta fase (Q8) |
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

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| Rulebook, Tournament Rules e Judges' Guide são servidos em HTML sem autenticação, com seções numeradas e versão ou data no corpo | production | 2026-12-28: GET nos três `vekn.net/{rulebook,tournament-rules,judges-guide}`, HTTP 200; "Version 1.1, October 2023", "Version updated 12th November 2026", "Effective August 7, 2026" |
| O `robots.txt` da VEKN não bloqueia essas três páginas (bloqueia `/images/`, onde estão os PDFs) | production | 2026-12-28: GET `vekn.net/robots.txt` |
| Sem registro do tipo, o dump do `schema.rb` pula a tabela que tem coluna `vector` | doc | `activerecord-8.1.4.1/lib/active_record/schema_dumper.rb:196` (`Unknown type`) |
| A imagem `pgvector/pgvector` sobe um PostgreSQL com `vector` acessível ao Rails (SP-7) | assumed | blocks: Q1 (baixar a imagem precisa de autorização) |
| O Ollama serve um modelo de embeddings pt/en com dimensão fixa (SP-4) | assumed | blocks: Q3 (baixar o modelo precisa de autorização) |

## Assumptions & Open Questions

Cada linha `n` é uma pergunta aberta; o padrão é a recomendação. Contexto e consequências em [perguntas.md](perguntas.md).

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1 Armazenamento vetorial | PostgreSQL com pgvector em Docker (confirma AD-034) | O PG 14 do host não tem `vector` | n |
| Q2 Dados de desenvolvimento no banco novo | Copiar o `vtes_development` inteiro; o original fica intocado | Só reimportar perde usuários, decks e coleções | n |
| Q3 Provedor e modelo de embeddings | Ollama local (confirma AD-038), `bge-m3`, 1024 dimensões | Sem chave, sem custo, nada sai da máquina | n |
| Q4 Onde roda o Ollama | O já instalado no host, por `KNOWLEDGE_OLLAMA_URL` | Sem segunda cópia em Docker | n |
| Q5 Gem para o tipo `vector` | Gem `neighbor` | Mantém o `schema.rb` | n |
| Q6 Decks TWDA na recuperação | Um trecho por deck, só devolvido quando a consulta pedir | O índice serve a I6 sem refazer | n |
| Q7 Texto integral dos documentos | Guardado só no banco local; fixtures com texto inventado | Os documentos são "All rights reserved" | n |
| Q8 Como disparar a ingestão | Tarefa rake que baixa o HTML e enfileira o job | Sem tela nem agendamento | n |
| Q9 Avaliação no `bin/ci` | Embeddings falsos sobre fixtures; qualidade semântica medida por comando local com o modelo real | CI sem rede e sem Ollama | n |
| Q10 Idiomas | Documentos e cartas em inglês; consulta em pt ou en, com FTS `english` e o vetorial cobrindo o pt | Não há documento oficial em pt nas três páginas | n |
| Q11 Parâmetros por ambiente | `KNOWLEDGE_*` com os padrões de KNW-12 | Preferência do dono | n |
| Q12 Lista Must never | N1 a N6 | Proposta do agente | n |
| Versão | 0.4.0, entrada no `CHANGELOG.md` sem data e sem promessa de tela nova | AD-064, AD-065 | n |

**Open questions:** Q1 a Q12 e a versão, em [perguntas.md](perguntas.md). Q1 (blocks) e Q3 (blocks) seguram os spikes SP-7 e SP-4.

## Answers

none - no question was answered yet

## User Stories

### P1: Índice com procedência ⭐ MVP

**User Story**: As a operador, I want indexar os documentos oficiais, as cartas e os decks TWDA so that as próximas fases recuperem trechos citáveis.

**Why P1**: sem índice não há recuperação.

**Acceptance Criteria**:

1. **KNW-09** WHEN `bin/rails db:prepare` runs against the project's pgvector database in development or test THEN the system SHALL enable the `vector` extension through a migration.
2. **KNW-13** The system SHALL dump `db/schema.rb` after `db:migrate` with no diff against the committed file.
3. **KNW-01** WHEN the operator ingests an official document THEN the system SHALL split it by section and subsection and SHALL keep on every chunk the document, source, type, language, version, section and collection date.
4. **KNW-02** The system SHALL index each current card text as one whole chunk.
5. **KNW-14** The system SHALL index each TWDA deck as one chunk with its name, archetype, strategy categories, description and card names.
6. **KNW-10** The system SHALL index only official documents, card texts, rulings and TWDA decks, and no row of a user, a user deck or a collection.
7. **KNW-04** WHEN an ingested document's content hash changes THEN the system SHALL re-embed only its changed chunks and keep the previous version.
8. **KNW-15** WHEN an ingestion runs twice on unchanged content THEN the system SHALL create no chunk and call the embedding provider zero times.
9. **KNW-11** IF a downloaded document fails to download, yields no section or has less than `KNOWLEDGE_MIN_SECTION_RATIO` of the current sections THEN the system SHALL keep the published chunks unchanged.
10. **KNW-08** WHEN a document ingestion is requested THEN the system SHALL run it in a background job and record its failure in the import run.
11. **KNW-16** WHEN a second ingestion of the same document is requested while one is running THEN the system SHALL refuse it.
12. **KNW-03** The system SHALL record the embedding model and dimension of every chunk and SHALL search only chunks of the index's current model.
13. **LLM-06** The system SHALL generate every embedding with the single configured Ollama embedding model.
14. **VIN-01** The system SHALL route every embedding call through a provider adapter chosen by configuration, so that replacing the provider changes no domain class.
15. **VIN-05** The system SHALL persist all data in the PostgreSQL database alone.

**Independent Test**: ingerir as fixtures e conferir os trechos e seus metadados.

---

### P1: Busca híbrida ⭐ MVP

**User Story**: As a assistente (I5), I want uma lista única de trechos ordenados so that a resposta cite a fonte certa.

**Why P1**: é o contrato que a I5 consome.

**Acceptance Criteria**:

1. **KNW-05** WHEN a query runs THEN the system SHALL merge the vector, full-text and structured results by Reciprocal Rank Fusion.
2. **KNW-06** WHERE the query intent is a rules or ruling question the system SHALL rank a matching L1 or L2 chunk above every L4 or L5 chunk.
3. **KNW-17** WHERE the query does not ask for TWDA references the system SHALL return no TWDA deck chunk.
4. **KNW-07** IF the embedding provider fails during a query THEN the system SHALL return the full-text and structured results and mark the result as degraded.
5. **KNW-18** IF a query is blank or longer than `KNOWLEDGE_QUERY_MAX_CHARS` THEN the system SHALL refuse it without calling the embedding provider.
6. **KNW-12** The system SHALL read from the environment, with a default used when the variable is absent or invalid: `KNOWLEDGE_OLLAMA_URL` (`http://127.0.0.1:11434`), `KNOWLEDGE_EMBEDDING_MODEL` (`bge-m3`), `KNOWLEDGE_EMBEDDING_TIMEOUT_SECONDS` (30), `KNOWLEDGE_EMBEDDING_BATCH_SIZE` (32), `KNOWLEDGE_CHUNK_MAX_CHARS` (4000), `KNOWLEDGE_MIN_SECTION_RATIO` (0.8), `KNOWLEDGE_SEARCH_K` (8), `KNOWLEDGE_CANDIDATES` (40), `KNOWLEDGE_RRF_K` (60) and `KNOWLEDGE_QUERY_MAX_CHARS` (500).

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

## Decisões propostas

Entram em `.specs/STATE.md` só com a aprovação. AD-068 e AD-069 já são do `deck-simulator`.

| AD | Decisão | Depende de |
| --- | --- | --- |
| AD-070 | O banco de dev e test passa a ser o pgvector em Docker; o gate troca de `PGHOST`/porta e vale para toda branch depois do merge | Q1, Q2 |
| AD-071 | Embeddings `bge-m3` no Ollama do host; trocar de modelo cria índice novo | Q3, Q4 |
| AD-072 | Busca vetorial exata, sem HNSW, enquanto o índice tiver cerca de 10 mil trechos | SP-4 |
| AD-073 | O índice só tem fontes públicas; texto oficial integral nunca vai ao repositório nem a página pública | Q7, Q12 |

## Sources

- Issues #38 (fase), #39 (SP-7), #40 (SP-4), #41 (SP-3), #37 (dump do `schema.rb`), #45 (TWDA como referência).
- `.specs/features/vtes-intelligence/spec.md` - KNW, EVAL, VIN, LLM-06 e as respostas Q6, Q7, Q10, Q12, Q14.
- `.specs/STATE.md` - AD-034, AD-037, AD-038, AD-064, AD-065.
