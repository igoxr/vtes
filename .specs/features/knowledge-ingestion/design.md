# Knowledge Ingestion (I4.1) Design

**Spec**: `.specs/features/knowledge-ingestion/spec.md`
**Status**: Approved
**Reviewed**: review.md

## Architecture Overview

Uma rotina (`Knowledge::Routine`) lê o manifesto da pasta versionada, ingere os arquivos mudados e depois atualiza cartas, rulings e TWDA. Ela reusa `Sync` (lotes em `pending`, publicação atômica por conjunto), `Submission` (um escritor por conjunto) e `ImportRun` (estado e mensagem). Roda num job do Solid Queue, numa rake e nada mais.

```mermaid
flowchart TD
  S[recurring / botão / fim do SyncJob] --> J[Knowledge::SyncJob]
  R[rake knowledge:sync] --> T
  J --> T[Routine#call]
  T --> L{advisory lock livre?}
  L -- não --> X[nada]
  L --> B{fonte nunca importada e não encadeada?}
  B -- sim --> Q[enfileira Sources::SyncJob]
  B --> M[Manifest: marca retired; um run por arquivo mudado]
  Q --> M
  M --> C[corpus: um run se Indexing.pending?]
```

## Components

- **`Knowledge::Settings`** (estende): `sources_dir`, `sync_schedule`, `sync_budget_minutes`, `sync_max_file_bytes`; `sources_path` resolve relativo a `Rails.root`. `sync_schedule` só é aceita se `Fugit.parse` devolver `Fugit::Cron`; senão o padrão, com aviso no log.
- **`Knowledge::Manifest`** (`app/models/knowledge/manifest.rb`): `Manifest.load(dir)` → `entries` (`Data`: campos do manifesto + `file` `Pathname`), `refused` (`[id, mensagem]`), `unlisted` (caminhos relativos), `present?`. Formato: YAML com a chave `sources:` (lista). `YAML.safe_load`. `path` é aceito só se o caminho expandido (e o `realpath`, quando existe) ficar dentro da pasta. YAML inválido = manifesto ausente.
- **`Knowledge::MarkdownParser`** (`markdown_parser.rb`): `call(text)` → `DocumentParser::Result` com `Section(path, title, text)` e, por linha, a página (`Section#pages`). Títulos `#`..`######`; comentários HTML e tags saem; `<!-- p. N -->` muda a página; seção só de links internos é descartada.
- **`Knowledge::Ingestion`** (estende): `new(document_key, entry: nil)`. Oficial → `Source.fetch("vekn_<id>")`; comunidade → `Source.community(entry)` (upsert de `slug "kb_<id>"`: `name` = título, `source_type` = `community_document`, `reliability_level` = `L4`, `url` ou `""`, `license` = "Documento público da comunidade", `attribution` = autor). `Item#language` vem da entrada. Formato pela extensão. O corte em partes repete o cabeçalho e o separador da tabela e guarda a página da primeira linha. `metadata`: `document`, `url`, `author`, `year`, `category`, `authority`, `note`, `page`.
- **`Knowledge::Sync`** (estende): o bloco recebe `more` (há lote depois deste); `pending?(scope, items)` diz se publicar mudaria algo; `publish` também atualiza `language`.
- **`Knowledge::Indexing`** (estende): percorre todos os `document_key` publicados, não só `DOCUMENTS`; `pending?` cobre os três tipos e todos esses documentos.
- **`Knowledge::Routine`** (`routine.rb`): `new(trigger:, chained: false, clock: Process...)`, `call` → `Report(busy, runs)`; `self.running?` sonda o lock em `pg_locks`. Ordem: lock (`pg_try_advisory_lock(hashtext('knowledge_routine'))`), `ImportRun.fail_stale!`, bootstrap, `retired` (cria antes a linha em `sources` de cada entrada válida), arquivos, corpus, unlock no `ensure`.
  - O bloco do `Sync` toca a submissão (`touch`) a cada lote, antes de olhar o prazo.
  - Impressão de um arquivo: SHA-256 de `[sha do arquivo, entrada do manifesto, modelo, dimensões]`, gravada em `import_runs.file_hash`. Sem mudança = igual à do último run `succeeded` da fonte. Recusa de conteúdo (tamanho, UTF-8, sem seção, truncado) com a mesma impressão não gera run novo.
  - Orçamento: o bloco do `Sync` levanta `Paused` quando `more` e o prazo venceu; unidade nova não começa depois do prazo. `Paused` → `ImportRun#pause!` e fim.
  - `Ai::Embeddings::Error` → run falho e fim da execução. `Ingestion::Refused` → run falho, segue. Outro erro → run falho, log, segue.
  - `Submission::Busy` → apaga o run recém-criado e segue.
- **`ImportRun#pause!`**: `running` → `skipped` com `import_runs.paused`; apaga a submissão.
- **`Knowledge::SyncJob`**: `perform(chained: false)`. `Sources::SyncJob` faz `perform_later(chained: true)` ao terminar. `config/recurring.yml`: `schedule: <%= Knowledge::Settings.current.sync_schedule %>`. `Sources::SyncJob` ganha `limits_concurrency to: 1, key: "sources_sync", on_conflict: :discard`. `config/deploy.yml` repassa `KNOWLEDGE_SYNC_SCHEDULE`, `KNOWLEDGE_SYNC_BUDGET_MINUTES` e `KNOWLEDGE_SYNC_MAX_FILE_BYTES`; `KNOWLEDGE_SOURCES_DIR` não.
- **`Retrieval::HybridSearch`** (estende): o escopo exclui `sources.retired`; o casamento por número de seção só em fontes `L1`/`L2`; `Hit#citation` → `{title, author, year, note, url, official, label}`.
- **`Knowledge::Status`** (`status.rb`): `rows` → `Row(name, state, chunks, message, warning)` para entradas, recusadas, não listadas, publicadas sem entrada (`ausente`) e os três tipos do corpus. Precedência: retirado, ausente, sem manifesto, falhou, pendente, indexado. Um arquivo é `pendente` quando a impressão difere da do último run `succeeded` ou há linhas `pending`. O corpus não recalcula itens na tela: `pendente` é haver `pending`, ou zero publicado com linhas na origem; os três tipos mostram a mensagem do último run `knowledge_index`.
- **`Admin::KnowledgeController`**: `index`, `create` (`perform_later`, nunca inline); autorização copiada de `Admin::TwdaImportsController`. Rota `namespace :admin { resources :knowledge, only: %i[index create] }`; link na sidebar.

## Data Models

Migration: `sources.retired boolean not null default false`. A rotina grava o valor de cada entrada válida em toda execução, antes de ingerir.

## Must never

| # | Mechanism |
| --- | --- |
| N1 | A rotina só chama `Sync` para arquivo presente e aceito; nada é aposentado por ausência |
| N2 | `Sync` publica numa transação por conjunto; `Paused` e erros saem antes do `publish` |
| N3 | Guias são `L4`; `HybridSearch` põe os candidatos `L1`/`L2` primeiro na intenção de regra |
| N4 | `Manifest` só aceita `official` nos três ids em HTML e recusa `community` nesses ids |
| N6 | `Sync` marca `current: false`, nunca apaga linha publicada |
| N7 | A rotina usa só o adaptador de embeddings; o download de dados públicos é do `Sources::SyncJob`, enfileirado, e o de modelo é `bin/ollama-pull` |

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
| --- | --- | --- | --- |
| `SyncJob` encadeia a rotina, que poderia reenfileirar o `SyncJob` | `app/jobs/sources/sync_job.rb` | laço de downloads | execução encadeada nunca faz bootstrap |
| Bootstrap repetido enquanto o `SyncJob` roda | `routine.rb` | dois imports | não enfileira se há run `running` dessas fontes |
| Runs `skipped` de hora em hora no primeiro índice | `ImportRun.recent` (tela da TWDA) | empurra imports antigos para fora dos 20 | aceito: só durante a construção |
| Conexão do banco cai durante job longo e solta o lock | `routine.rb` | segunda execução | `Submission` ainda impede dois escritores por conjunto |
| `knowledge:ingest` manual de HTML antigo | `lib/tasks/knowledge.rake` | a rotina volta ao arquivo da pasta | esperado: a pasta é a fonte |

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Um escritor da rotina | advisory lock de sessão | some sozinho se o processo morre; não cria run vazio |
| Marca `retired` | coluna em `sources` | vale sem arquivo e sem ler o YAML a cada busca |
| HTML oficial versionado | só os contêineres que o parser lê | sem token, formulário ou menu do site |
