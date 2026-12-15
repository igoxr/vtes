# VtES Intelligence Design

**Spec**: `.specs/features/vtes-intelligence/spec.md`
**Status**: Draft
**Reviewed**: review.md

---

## Escopo deste design

Design de alto nível da feature guarda-chuva. Fixa componentes, fronteiras, fluxos, modelo de dados em nível de tabela, jobs, avaliação, spikes e o mecanismo de cada linha `## Must never`. Nomes de coluna, assinaturas finas e migrations ficam para o `design.md` de cada fase (I1–I8), que herda daqui e só pode divergir registrando o motivo. Tudo o que depende de um spike (modelo e dimensão de embeddings, modelo de chat do Ollama, porta ou socket do banco Docker, URL do ZIP VEKN) aparece aqui como **candidato**, nunca como decisão.

Restrições ativas respeitadas: AD-002 (PostgreSQL único, Solid Queue/Cache/Cable), AD-003 superada só para metadados não-domínio (AD-037), AD-006 (simulador não é motor de regras), AD-007 (código em inglês, UI pt-BR), AD-010 (seção derivada de `cards.kind`), AD-011 e `Catalog::CardReference` como resolvedor de nomes, AD-014 (sem testes de sistema em navegador), AD-016 (preferência de estilo), AD-028–AD-033 (design system em Bootstrap 5.3 com `dartsass-rails`, componentes ViewComponent `Components::*` em `app/shared/components` e partials em `app/shared/partials`, tema escuro por `data-bs-theme="dark"`, ação principal `.btn-primary`), a identidade visual v2 que elas preservam (AD-018–AD-020, AD-022, AD-023, AD-025–AD-027), e as aprovadas na spec AD-034–AD-044.

**Telas novas** (pergunta ao assistente, Minhas chaves de IA, admin de provedores e modelos, simulador, análise e versões de deck, meta) seguem o `DESIGN.md` vigente: classes Bootstrap e componentes `Components::*` já existentes em `app/shared` antes de qualquer componente novo; componente novo só quando reutilizado por mais de uma tela, também em `app/shared/components`; nada do kit anterior (partials ERB `ui-*`/`UiHelper`, removido da `main`). Texto exibido em pt-BR por I18n (AD-007).

---

## Architecture Overview

Monólito Rails modular. Quatro motores determinísticos ou de recuperação, um orquestrador de IA que só coordena, e adaptadores de provedor nas bordas. O LLM nunca valida, nunca conta e nunca decide legalidade: ele classifica, redige e explica sobre dados que os motores devolvem.

```mermaid
flowchart TD
  U[Usuário logado - Web pt-BR] --> C[Controllers finos]
  C --> ORC[Assistant::Orchestrator - job Solid Queue]
  C --> DE[Deck Engine]
  C --> ME[Meta Engine]
  C --> CE[Card Engine]
  ORC --> LIM[Assistant::DailyLimit]
  ORC --> CLS[Intent classifier - 1 chamada LLM]
  ORC --> AG[Agentes = estratégias por intenção]
  AG --> KE[Knowledge Engine - Retrieval::HybridSearch]
  AG --> DE
  AG --> ME
  AG --> CE
  AG --> GEN[Geração - 1 chamada LLM]
  GEN --> GRD[Assistant::AnswerGuard]
  GRD --> LOG[(assistant_interactions)]
  KE --> EMB[Ai::Embeddings - Ollama ou Fake]
  GEN --> LLM[Ai::Adapters - openai_compatible/Ollama, anthropic, openai, fake]
  KE --> PG[(PostgreSQL + pgvector)]
  DE --> PG
  ME --> PG
  CE --> PG
  SYNC[Sources::SyncJob - recurring, só produção] --> IMP[Importadores - Catalog, Twda, Krcg cards]
  ADM[Upload admin - demanda B] --> IMP
  IMP --> PG
  IMP --> KJ[Knowledge::IngestJob - reindexa chunks alterados]
  KJ --> KE
```

| Motor | O que é | Onde vive | Fase |
| --- | --- | --- | --- |
| **Source/Provenance** | Fontes L1–L5, versões de texto e ruling, retirada, execuções de importação, sincronização | `app/models/sources/`, `Catalog::Importer`, `Twda::Importer`, `app/jobs/sources/` | I1 |
| **Card Engine** | Catálogo, busca estruturada e textual, resolução de nomes | `Catalog::` existente, mais o filtro de retirada | I1 (delta) |
| **Deck Engine** | Validação por ruleset, simulador, análise, versões, otimizador, gerador | `Format::`, `Deck::` | I2, I3, I6 |
| **Knowledge Engine** | Documentos, chunks, embeddings, busca híbrida, avaliação de recuperação | `Knowledge::`, `Retrieval::`, `Evaluation::` | I4 |
| **Meta Engine** | Agregados da TWDA por período, arquétipo e categoria de estratégia | `Twda::MetaStats` | I7 |
| **Orquestrador e agentes** | Limite, classificação, estratégia por intenção, geração, guarda da resposta, registro | `Assistant::` | I5 (Rules Specialist, Card Researcher), I6, I7 |
| **Adaptadores de IA** | Registro de adaptadores de chat e de embeddings, credenciais, catálogo de provedores e modelos | `Ai::`, `LlmProvider`, `LlmModel`, `UserLlmCredential` | I4 (embeddings), I5 (chat) |

Organização (A-02, AD-039): POROs em namespaces de `app/models/`, sem `app/services/`. Jobs em `app/jobs/<namespace>/`. Controllers finos; toda regra que muda o que o usuário vê (filtro de retirada, ranking por confiabilidade, contagem do limite, rótulo "válido", agregados de meta) roda em model ou PORO coberto por Minitest.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --- | --- | --- |
| `Catalog::Importer` (validação inteira antes de escrever, transação única, trava consultiva) | `app/models/catalog/importer.rb:14-57`, `LOCK_KEY` em `:6` | I1 troca a poda (`:70`, `:102`) por retirada e passa a gravar versões; a trava `LOCK_KEY` serve também ao job de sincronização e à ingestão de documentos. |
| `Catalog::Archive` / `Catalog::Dataset` | `app/models/catalog/archive.rb`, `dataset.rb` | Leitura do ZIP VEKN baixado pela sincronização, sem mudança de formato. |
| `Twda::Source` + `Twda::Importer` | `app/models/twda/source.rb`, `importer.rb` | Modelo para o leitor do `vtes.json` da KRCG (`Sources::KrcgCards`): validação estrutural com erros acumulados e rejeição inteira (SRC-08). |
| `Catalog::CardReference` | `app/models/catalog/card_reference.rb` | Resolve nomes citados pelo LLM (RAG-07, DIQ-05) e entidades da consulta na busca estruturada. |
| `Catalog::CardSearch` e `Search::TextTerm` | `app/models/catalog/card_search.rb:42-50` | Busca estruturada do Knowledge Engine; recebe o filtro de retirada (SRC-09). |
| `Deck::Legality` | `app/models/deck/legality.rb` | I2 mantém a interface pública (`violations`, `legal?`, `messages`) como fachada e troca `CRYPT_MIN`/`LIBRARY_RANGE` (`:7-8`) pela leitura do ruleset. `groups_legal?` passa a receber o `crypt_group_span` do ruleset (também nas chamadas de `Deck::Suggestions` em `:90` e `:168-169`, que usam o ruleset corrente do V:EKN Standard Constructed). |
| `Deck::Statistics` | `app/models/deck/statistics.rb` | Base do analisador da I6 (capacidade, clãs, disciplinas). |
| `Deck::Suggestions` + `User::StyleProfile` | `app/models/deck/suggestions.rb`, `app/models/user/style_profile.rb` | Fonte dos candidatos do otimizador (I6) e evidência de coocorrência; recebem o filtro de retirada em `:107` e `:149-153`. |
| `Twda::DeckSearch`, `Twda::Archetype` | `app/models/twda/` | Base dos agregados da I7 e dos decks de referência do gerador. |
| Demanda B: papel admin e registro de execuções | ainda não existe (pré-requisito, AD-040) | I1 estende o registro de execuções com fonte, gatilho e hash; I5 usa o papel admin nas telas de provedores e modelos. |
| Demanda C: categoria de estratégia | ainda não existe (pré-requisito, AD-040) | I6 (DIQ-08) e I7 (META-02) só a leem. |
| Solid Queue e `config/recurring.yml` | `config/recurring.yml` (bloco só `production:`) | Jobs recorrentes de sincronização (SRC-10) e de expurgo do log (VIN-07) entram só no bloco `production:`, o que já cumpre SRC-12 em dev e test. |
| `filter_parameters` | `config/initializers/filter_parameter_logging.rb` | `:_key` e `:token` já filtram `api_key`; I5 acrescenta `filter_attributes` no model da credencial. |
| copa26 (só leitura, `gap-map.md` §10) | `app/services/llm/adapters*.rb`, `UserLlmCredential`, `LlmProvider`, `LlmModel`, `LlmCall` | Padrão de registro de adaptadores, classificação de erro, validação de chave, credencial cifrada e mascarada, telas admin. Reescrito aqui em `app/models/ai/`, sem HTTParty e sem `sleep` em requisição web. |

### Integration Points

| System | Integration Method |
| --- | --- |
| VEKN (ZIP de cartas, documentos oficiais) | Download HTTPS por `Sources::Downloader` (Net::HTTP, timeout e limite de bytes) no job de sincronização; documentos oficiais por ingestão disparada pelo operador. URLs confirmadas por spike (SP-1, SP-3). |
| KRCG (`vtes.json`, `twda.json`) | Mesmo downloader; `vtes.json` vira rulings e traduções L2 (SRC-07); `twda.json` segue no `Twda::Importer`. |
| VDB | Só depois do SP-2: importação L3 com atribuição (SRC-13) ou só links (SRC-14). |
| Ollama (chat e embeddings) | HTTP para o serviço do compose; chat pelo adaptador `openai_compatible` sem credencial (SP-5), embeddings pelo adaptador `Ai::Embeddings::Ollama` (SP-4). |
| Anthropic / OpenAI-compatível | Adaptadores `anthropic`, `openai`, `openai_compatible` com a credencial do usuário (SP-6). |
| PostgreSQL com pgvector em Docker | `compose.yml` do projeto; `config/database.yml` aponta para ele em dev e test (SP-7, AD-034). |

---

## Components

### Sources::Registry e procedência (I1)

- **Purpose**: registrar fontes e dar a cada item importado procedência, hash e versão.
- **Location**: `app/models/source.rb`, `app/models/sources/`
- **Interfaces**:
  - `Source.find_by!(slug:)` - fontes semeadas (`vekn_cards`, `krcg_vtes`, `krcg_twda`, `vekn_rules`…) com nível L1–L5, licença e atribuição (SRC-01).
  - `Sources::Versioning.apply(record_kind, rows, source:, collected_at:)` - compara `content_hash` com a versão corrente, grava versão nova e marca a anterior como não corrente; hash igual não cria versão (SRC-02, SRC-03, SRC-05).
- **Dependencies**: registro de execuções da demanda B.
- **Reuses**: transação e trava do `Catalog::Importer`.

### Catalog::Importer com retirada (I1)

- **Purpose**: reimportar o ZIP VEKN sem apagar nada.
- **Location**: `app/models/catalog/importer.rb`
- **Interfaces**: `call` mantém a assinatura e o `ImportResult`; muda o efeito: carta ou impressão ausente recebe `retired_at` (SRC-04); presente de novo, `retired_at` volta a nulo; as junções (`replace_card_joins`) e a poda de tabelas de consulta (`prune_lookups`) passam a poupar o que cartas e impressões retiradas ainda referenciam.
- **Dependencies**: `Sources::Versioning`.
- **Reuses**: `Catalog::Archive`, `Dataset`, `DatasetBuilder`.

### Sources::KrcgCards (I1)

- **Purpose**: ler o `vtes.json` e anexar rulings e traduções por ID VEKN, nível L2 (SRC-07).
- **Location**: `app/models/sources/krcg_cards.rb` (leitor) e `app/models/sources/krcg_cards_importer.rb`
- **Interfaces**: `Sources::KrcgCardsImporter.new(path).call → ImportResult`.
- **Reuses**: o padrão `Twda::Source` (validação estrutural com erros acumulados, rejeição inteira).

### Sources::SyncJob e Sources::Downloader (I1)

- **Purpose**: sincronização agendada por rede (AD-035).
- **Location**: `app/jobs/sources/sync_job.rb`, `app/models/sources/downloader.rb`, `app/models/sources/fake_downloader.rb` (test)
- **Interfaces**:
  - `Sources::Downloader#fetch(url, timeout:, max_bytes:) → Tempfile | raise Sources::DownloadError`
  - Guarda de encolhimento (SRC-15): antes de escrever, `Twda::Importer` recusa um `twda.json` cujo número de decks fica abaixo do publicado por mais que `config.x.sources.twda_max_deck_drop`; a execução é `failed` com as duas contagens e nada é podado.
  - `Sources::SyncJob#perform` - para cada fonte sincronizável, em ordem (cartas VEKN → `vtes.json` → `twda.json`, R3 da F4): baixa, calcula SHA-256, compara com o hash da última execução bem-sucedida da fonte, importa só se mudou (SRC-10) e registra a execução; falha de rede, timeout ou arquivo inválido registra falha e não toca os dados (SRC-11).
- **Dependencies**: importadores, registro de execuções de B, `config/recurring.yml` só em `production:` (SRC-12).
- **Reuses**: `Catalog::Importer::LOCK_KEY`.

### Format::Ruleset e Deck::Validation (I2)

- **Purpose**: validação determinística por ruleset versionado.
- **Location**: `app/models/format.rb`, `app/models/format/ruleset.rb`, `app/models/deck/validation.rb`; dados do ruleset em arquivo versionado no repositório (ex.: `db/rulesets/vekn_standard_constructed.yml`) carregado por seed idempotente.
- **Interfaces**:
  - `Deck::Validation.new(lines, ruleset:).call → Result(valid:, errors:, warnings:, ruleset_version:, validated_at:)` (FMT-03). Recebe linhas, não deck: `Format::Ruleset.for(deck)` devolve o ruleset corrente do formato do deck, e linhas sem deck (prévia de importação em `deck_imports_controller.rb:45`, lista em `decks/index.html.erb:12`) usam o ruleset corrente do V:EKN Standard Constructed (FMT-05).
  - `Deck::Legality` vira fachada sobre `Deck::Validation` para as telas da F3, mantendo `Deck::Legality.new(lines)` (`legality.rb:18`) com o ruleset padrão.
- **Dependencies**: `cards.retired_at` (FMT-04), banlist do ruleset.
- **Banlist canônica**: `banlist_entries` do ruleset corrente é a única fonte do validador. `cards.banned` continua vindo do CSV VEKN e é só exibição; ao importar o catálogo, uma carta com `cards.banned` preenchido que não está na banlist do ruleset corrente (ou o contrário) gera aviso na execução da importação (SRC-06), para que a banlist seja atualizada por commit.
- **Reuses**: `Deck::Legality.groups_legal?`, agora com o span do ruleset.

### Deck::Simulator (I3)

- **Purpose**: estimativas de compra por Monte Carlo com seed e valor hipergeométrico exato.
- **Location**: `app/models/deck/simulator.rb`, `app/models/deck/hypergeometric.rb`; controller `DeckSimulationsController` (GET, sem persistência).
- **Interfaces**: `Deck::Simulator.new(deck_lines, seed:, samples:).draw_probability(card_ids:, at_least:, draws:) → Estimate(monte_carlo:, exact:)`; `crypt_capacity_distribution(draws: 4)` (SIM-06). Na I3, as "duas versões" do SIM-03 são duas listas de linhas: o deck salvo e uma variante editada no formulário de simulação, sem persistência; a escolha entre versões salvas (`deck_versions`) chega com a I6.
- **Dependencies**: nenhuma de IA. `Random.new(seed)` garante SIM-01; o teto de amostras vem de configuração (SIM-04).

### Knowledge Engine (I4)

- **Purpose**: documentos e cartas indexados para busca vetorial, textual e estruturada.
- **Location**: `app/models/knowledge/` (`Document`, `Chunk`, `Chunker`, `Ingestion`), `app/models/retrieval/` (`HybridSearch`, `VectorSearch`, `LexicalSearch`, `StructuredSearch`, `Fusion`, `ReliabilityRanking`), `app/jobs/knowledge/ingest_job.rb`
- **Interfaces**:
  - `Knowledge::Ingestion.new(document_source).call` - divide por seção e subseção (KNW-01), calcula hash por chunk, re-embeda só o que mudou e preserva a versão anterior (KNW-04); roda em `Knowledge::IngestJob` e registra falha na execução (KNW-08).
  - Chunk de carta: um chunk por texto corrente de carta, inteiro (KNW-02), regenerado quando a I1 grava versão nova.
  - `Retrieval::HybridSearch.new(query, intent:, k:).call → Result(hits: [Hit(chunk, score, ranks)], degraded:)` - três listas fundidas por RRF (KNW-05, `k` de RRF configurável, candidato 60); em intenção de regra ou ruling, `ReliabilityRanking` põe L1/L2 acima de L4/L5 (KNW-06); erro do provedor de embeddings devolve só textual e estruturada com `degraded: true` (KNW-07).
- **Dependencies**: pgvector (KNW-09), `Ai::Embeddings`, `embedding_models` corrente.
- **Reuses**: `Catalog::CardSearch`, `Catalog::CardReference`.

### Ai::Embeddings (I4) e Ai::Adapters (I5)

- **Purpose**: toda chamada de IA atrás de um adaptador escolhido por configuração (VIN-01).
- **Location**: `app/models/ai/embeddings/{ollama,fake}.rb`, `app/models/ai/adapters/{base,anthropic,openai,openai_compatible,fake}.rb`, `app/models/ai/adapters.rb` (`REGISTRY` por `adapter_key`), `app/models/ai/client.rb`, `app/models/ai/credential_resolver.rb`
- **Interfaces**:
  - `Ai::Embeddings.current.embed(texts) → [[Float]]` - sempre o modelo Ollama configurado, qualquer que seja a credencial do usuário (LLM-06).
  - `Ai::Client.chat(user:, messages:, purpose:, max_tokens:) → Response(text:, input_tokens:, output_tokens:, model:, latency_ms:)` ou `raise Ai::ProviderError(kind:)` com `kind` em `timeout`, `network`, `auth`, `quota`, `provider_error`.
  - `Ai::CredentialResolver.for(user) → (provider, model, credential | nil)` - credencial ativa e validada do usuário, senão o provedor Ollama padrão sem credencial (LLM-01, LLM-03). O padrão é a linha de `llm_providers` cujo slug é `config.x.ai.default_provider_slug` (`ollama`), com o modelo em `config.x.ai.default_model_slug`. Sem fallback quando a credencial do usuário falha (LLM-05); uma credencial ativa cujo provedor ou modelo foi desativado pelo admin é tratada como essa mesma falha (erro pt-BR, `last_error`, nenhum outro provedor). Provedor ou modelo padrão inativo produz o erro pt-BR de provedor indisponível do RAG-09.
  - `Adapter#validate_key(credential)` - chamada leve ao provedor (LLM-02; endpoint confirmado no SP-6).
- **Dependencies**: `config.x.ai` por ambiente; em `test`, `Fake` para chat e embeddings e nenhuma conexão de rede (VIN-02).
- **Reuses**: padrão copa26 (`gap-map.md` §10), com Net::HTTP.

### Assistant (I5, ampliado em I6 e I7)

- **Purpose**: responder perguntas com fontes, dentro do limite diário.
- **Location**: `app/models/assistant/` (`Orchestrator`, `DailyLimit`, `IntentClassifier`, `ContextBuilder`, `AnswerGuard`, `Agents::RulesSpecialist`, `Agents::CardResearcher`; depois `Agents::DeckBuilder`, `DeckOptimizer`, `ArchetypeAnalyst`, `ComboAnalyst` na I6 e `MetaAnalyst` na I7), `app/jobs/assistant/answer_job.rb`, `AssistantQuestionsController`, `app/jobs/assistant/purge_interactions_job.rb`
- **Interfaces**:
  - `Assistant::DailyLimit.consume!(user) → true | raise Assistant::LimitReached` - incremento atômico de um contador por usuário e dia (VIN-03). O `day` é a data em `America/Sao_Paulo` (`config.x.assistant.limit_time_zone`), sem mudar o `config.time_zone` global; `release!(user)` devolve uma unidade.
  - `Assistant::Orchestrator.new(user:, question:).call → Answer(parts: [Part(kind: :fact|:inference|:opinion, text:, citations:)], status:)` - no máximo `max_llm_calls` chamadas (RAG-08; candidato 2: classificar e gerar).
  - `Assistant::ContextBuilder#build(hits)` - conteúdo recuperado só dentro de delimitadores de dados, com o delimitador de fechamento neutralizado no texto (RAG-06).
  - `Assistant::AnswerGuard#apply(answer, hits)` - remove citação a chunk não recuperado; afirmação normativa sem fonte L1/L2 é retirada (RAG-03); citação de texto de carta divergente é trocada pelo texto corrente do catálogo (RAG-07); resposta sem evidência vira a recusa padrão (RAG-02); conflito entre fontes mostra as duas com a de nível maior como prevalente (RAG-04).
- **Dependencies**: Knowledge Engine, `Ai::Client`, Deck Engine (I6), Meta Engine (I7).
- **Fluxo assíncrono**: a pergunta é aceita pelo controller, consome o limite, grava a interação como `pending` e enfileira `Assistant::AnswerJob`; a página mostra a resposta final quando o job termina (sem streaming de tokens, porque RAG-09 proíbe resposta parcial). Decisão AD-043 (aprovada). Falhas entre os passos: se o enfileiramento levanta erro (a fila fica em outro banco em produção, `config/database.yml:95-98`), a interação vira `failed` e `DailyLimit.release!` devolve a cota; uma interação `pending` mais velha que o timeout de geração mais uma margem configurada vira `failed` com `error_kind: timeout` quando a página a consulta e no expurgo diário, e a página mostra o erro do RAG-09. Falha do provedor depois de iniciada a geração não devolve a cota (a pergunta foi atendida pelo sistema); a spec da I5 confirma isso com o usuário.

### Admin de LLM e credencial própria (I5)

- **Purpose**: catálogo de provedores e modelos e "Minhas chaves de IA" (AD-038, AD-042).
- **Location**: `Admin::LlmProvidersController`, `Admin::LlmModelsController` (com o `require_admin` de B), `UserLlmCredentialsController`; models `LlmProvider`, `LlmModel`, `UserLlmCredential`.
- **Interfaces**: CRUD, ativar e desativar (LLM-08, LLM-09); credencial com `encrypts :api_key`, `key_last4`, `masked_key`, `serializable_hash` sem `api_key`, `filter_attributes` (LLM-02, LLM-04, LLM-10).
- **Dependencies**: papel admin de B; Active Record encryption configurado na I5 (chaves nas credentials do Rails; chaves de teste fixas em `config/environments/test.rb`).

### Deck Intelligence (I6)

- **Purpose**: análise, versões, otimização e geração com validador obrigatório.
- **Location**: `Deck::Analysis`, `Deck::FunctionalCategories`, `Deck::Version` (+ linhas), `Deck::VersionDiff`, `Deck::Optimizer`, `Deck::Generator`.
- **Interfaces**: `Deck::Generator#call(strategy) → Proposal(lines:, discarded_names:, validation:)` - nomes do LLM resolvidos por `Catalog::CardReference`; não resolvidos ou retirados vão para `discarded_names` (DIQ-05); `validation` vem sempre de `Deck::Validation` e só ela define o rótulo "válido" (DIQ-04). `Deck::Optimizer#substitutions → [Substitution(current, suggested, reason, benefit, drawback, evidence, confidence)]` com `confidence` calculado deterministicamente do suporte TWDA (DIQ-02). Aceitar uma substituição grava `Deck::Version` e revalida na mesma transação (DIQ-03).
- **Reuses**: `Deck::Statistics`, `Deck::Suggestions`, `User::StyleProfile`, categoria de estratégia de C.

### Twda::MetaStats (I7)

- **Purpose**: frequências por período e por arquétipo/categoria de estratégia.
- **Location**: `app/models/twda/meta_stats.rb`, `MetaController`.
- **Interfaces**: `card_share(period:) → [(card, decks, share)]` (META-01), `archetype_share_by_year(archetypes:)` (META-02); cada resultado carrega a fonte e a data da última importação TWDA (META-03).

### Evaluation (I4, fechada na I8)

- Ver a seção **Avaliação**.

---

## Data Models

Nível de tabela. Colunas, índices e nomes finais ficam na fase. Domínio relacional; `jsonb` só nas colunas marcadas `(meta)`, permitidas pela AD-037.

### I1 - Fontes e procedência

| Tabela | Conteúdo | Notas |
| --- | --- | --- |
| `sources` | `slug` único, `name`, `url`, `source_type`, `reliability_level` (CHECK L1..L5), `license`, `attribution` | SRC-01 |
| `card_versions` | `card_id`, `source_id`, `external_id`, `content_hash`, `collected_at`, `language`, `version_label`, campos de texto da carta, `current` | Índice único parcial `(card_id) WHERE current`. `cards` continua com o texto corrente (AD-044). SRC-02, SRC-03, SRC-05 |
| `card_rulings` + `card_ruling_references` | texto, grupo, `content_hash`, `source_id`, `collected_at`, `current`; referências (URL, rótulo) em tabela própria | L2 da KRCG. SRC-07, N5 |
| `card_translations` | `card_id`, `language` (`fr`, `es`), nome e texto traduzidos, `content_hash`, `source_id`, `current` | Índice único parcial `(card_id, language) WHERE current` |
| `cards.retired_at`, `printings.retired_at` | timestamp nulo = ativo | AD-036, SRC-04, SRC-09 |
| registro de execuções (de B) | estendido com `source_id`, gatilho (`manual`/`scheduled`), `file_hash`, contagens, mensagens, status | SRC-06, SRC-10, SRC-11. Nome da tabela vem de B |

### I2 - Formatos

| Tabela | Conteúdo | Notas |
| --- | --- | --- |
| `formats` | `slug`, `name` | V:EKN Standard Constructed é o padrão (FMT-05) |
| `rulesets` | `format_id`, `version`, `effective_on`, `crypt_min`, `library_min`, `library_max`, `crypt_group_span`, `current` | FMT-01. Valores só aqui, nunca em constante |
| `banlist_entries` | `ruleset_id`, `card_id` | FMT-02 |
| `decks.format_id`, `decks.validated_ruleset_id`, `decks.validated_at` | formato escolhido e versão da última validação | FMT-05, FMT-06 |

### I3 - Simulador

Sem tabela.

### I4 - Conhecimento

| Tabela | Conteúdo | Notas |
| --- | --- | --- |
| `knowledge_documents` | `source_id`, `doc_type` (lista da proposta §4.3, restrita ao MVP), `title`, `language`, `version`, `content_hash`, `collected_at` | KNW-01 |
| `knowledge_chunks` | `knowledge_document_id` ou `card_id`, `section_path`, `position`, `content`, `content_hash`, coluna `tsvector` gerada, `superseded_at`, `metadata` (meta) | KNW-01, KNW-02, KNW-04 |
| `embedding_models` | `provider`, `name`, `dimension`, `current` (único parcial) | KNW-03, N8 |
| `chunk_embeddings` | `knowledge_chunk_id`, `embedding_model_id`, `embedding vector` | Uma linha por chunk e modelo. A forma do índice HNSW por modelo (coluna de dimensão fixa ou índice parcial com cast) sai do SP-4 |
| `evaluation_runs` | tipo (`retrieval`, `full`), versão do golden set, modelo, prompt, `metrics` (meta), `created_at` | EVAL-02, EVAL-05 |

### I5 - Assistente e LLM

| Tabela | Conteúdo | Notas |
| --- | --- | --- |
| `llm_providers` | `name`, `slug`, `adapter_key` (CHECK `anthropic`/`openai`/`openai_compatible`), `api_base_url`, `active` | LLM-08; o Ollama padrão é uma linha `openai_compatible` semeada |
| `llm_models` | `llm_provider_id`, `name`, `slug` único por provedor, `context_window`, `input_cost_per_mtok`, `output_cost_per_mtok`, `active` | LLM-09 |
| `user_llm_credentials` | `user_id`, `llm_provider_id`, `llm_model_id`, `api_key` cifrada, `key_last4`, `active`, `last_validated_at`, `last_error` | LLM-02, LLM-05 |
| `assistant_interactions` | `user_id`, pergunta, intenção, resposta, `retrieved` (meta: ids de chunk e scores), modelo, versão do prompt, tokens, custo estimado, `retrieval_ms`, `generation_ms`, `status`, `error_kind` | VIN-06; apagadas após 90 dias (VIN-07) |
| `assistant_daily_usages` | `user_id`, `day`, `count`, único `(user_id, day)` | VIN-03, N6 |

### I6 - Inteligência de deck

| Tabela | Conteúdo | Notas |
| --- | --- | --- |
| `deck_versions` + `deck_version_cards` | número sequencial por deck, motivo, retrato das linhas | DIQ-03, DIQ-07 |

### I7 - Meta

Sem tabela nova; agregados por SQL sobre `twda_*` e a categoria de C.

**Relationships**: `sources` 1:N `card_versions`, `card_rulings`, `card_translations`, `knowledge_documents` e execuções; `cards` 1:N versões, rulings, traduções e chunks de carta; `knowledge_chunks` 1:N `chunk_embeddings` N:1 `embedding_models`; `users` 1:N `user_llm_credentials`, `assistant_interactions`, `assistant_daily_usages`; `decks` N:1 `formats`, 1:N `deck_versions`; `rulesets` N:1 `formats`, 1:N `banlist_entries`.

---

## Fluxos

### Sincronização agendada (I1)

```mermaid
sequenceDiagram
  participant R as recurring.yml (produção)
  participant J as Sources::SyncJob
  participant D as Sources::Downloader
  participant I as Importador
  participant X as Registro de execuções
  R->>J: perform
  loop VEKN ZIP, vtes.json, twda.json
    J->>D: fetch(url, timeout, max_bytes)
    alt falha, timeout ou tamanho excedido
      J->>X: execução failed (SRC-11)
    else baixou
      J->>J: SHA-256 = hash da última execução ok?
      alt igual
        J->>X: execução skipped, sem importar (SRC-10)
      else diferente
        J->>I: call(arquivo) sob LOCK_KEY
        I-->>J: ImportResult
        J->>X: execução ok ou failed com mensagens (SRC-06, SRC-08)
      end
    end
  end
```

Uma falha numa fonte não impede as seguintes, exceto `twda.json`, que só roda se o catálogo não falhou nesta execução (R3 da F4).

### Pergunta ao assistente (I5)

```mermaid
sequenceDiagram
  participant U as Usuário
  participant C as AssistantQuestionsController
  participant L as DailyLimit
  participant J as AnswerJob
  participant O as Orchestrator
  participant K as HybridSearch
  participant A as Ai::Client
  participant G as AnswerGuard
  U->>C: POST pergunta
  C->>L: consume!(user)
  alt limite atingido
    C-->>U: mensagem pt-BR do limite (VIN-03)
  else
    C->>J: enqueue(interaction pending)
    C-->>U: página da pergunta (aguardando)
    J->>O: call
    O->>A: classificar intenção (chamada 1)
    O->>K: busca híbrida (intenção)
    O->>A: gerar com contexto delimitado (chamada 2)
    alt erro ou timeout do provedor
      O->>O: interação failed, sem resposta parcial (RAG-09, LLM-05)
    else
      O->>G: aplicar guardas (RAG-02, 03, 04, 05, 07)
    end
    O->>O: grava interação (VIN-06)
    J-->>U: resposta final pela página (Turbo Stream)
  end
```

O payload ao provedor é montado só com a pergunta, o contexto recuperado e o prompt versionado; nenhum atributo de `User` além do `id` entra no objeto da requisição (VIN-04).

### Geração de deck (I6)

Estratégia → agente Deck Builder recupera decks de referência e cartas → LLM propõe nomes e quantidades → `CardReference` resolve, descarta o resto (DIQ-05) → `Deck::Validation` → rótulo "válido" só sem erros (DIQ-04) → texto passa por guarda que remove alegação de taxa de vitória (DIQ-06).

---

## Jobs e sincronização por rede

| Job | Gatilho | Fase | Ambiente |
| --- | --- | --- | --- |
| `Sources::SyncJob` | `config/recurring.yml` bloco `production:` (frequência candidata: diária) | I1 | Só produção (SRC-12); em dev e test só é chamado por teste com `FakeDownloader` |
| `Knowledge::IngestJob` | operador pede ingestão de documento; nova versão de carta ou ruling | I4 | Todos; adaptador falso em test |
| `Assistant::AnswerJob` | pergunta aceita | I5 | Todos; adaptador falso em test |
| `Assistant::PurgeInteractionsJob` | `recurring.yml` produção, diário | I5 | Só produção agendado; testado chamando `perform` |

Concorrência: toda escrita de catálogo, TWDA e rulings usa `pg_try_advisory_xact_lock(Catalog::Importer::LOCK_KEY)`; uma importação que encontra a trava registra `locked` e sai sem escrever (a próxima sincronização ou o operador a repete). O `SyncJob` chama os importadores em linha, um após o outro; o upload manual usa o job da demanda B. `Knowledge::IngestJob` é enfileirado só depois do commit da importação (`after_commit`) e usa trava própria de chunks; se a encontra ocupada, levanta `Knowledge::LockBusy` e o job tem `retry_on` com espera crescente, de modo que a ingestão disparada por evento nunca se perde (KNW-02, KNW-08).

---

## Avaliação

**Golden set (EVAL-01).** Arquivo versionado no repositório (candidato `test/eval/golden_set.yml`), uma entrada por pergunta com `id`, `category`, `question`, `expected_sources`, `expected_facts`, `expected_answer_type`, `requires_citation` (proposta §10.10). Categorias: carta, regra oficial, ruling, disciplina, clã, arquétipo, estratégia, sem resposta, fontes em conflito. A I4 traz o subconjunto de recuperação sobre o índice de fixture; a I8 completa as ~60 perguntas redigidas pelo agente e revisadas pelo usuário (Q13).

**Duas camadas (Q14).**

| Camada | Roda onde | O que mede | Bloqueia? |
| --- | --- | --- | --- |
| Determinística (EVAL-04) | `bin/ci`, sem rede, adaptadores falsos, índice de fixture | validador contra os casos de referência (FMT-07), simulador (SIM-01/02), dados de carta, Recall@K/Precision@K/MRR/NDCG@K por categoria sobre o índice de fixture | Só falha de execução ou caso de referência errado bloqueia; as metas de recuperação são relatadas |
| Completa (EVAL-03) | `bin/rails eval:run` manual, com Ollama ou credencial | Faithfulness e Citation Coverage (juiz LLM na I8), P95 de recuperação e de geração separados, custo estimado por provedor | Não; relatório gravado em `evaluation_runs` e comparado com o anterior (EVAL-05) |

Métricas: Recall@K = esperados recuperados no top-K / esperados; Precision@K = relevantes no top-K / K; MRR = média de 1/posição do primeiro relevante; NDCG@K com ganho binário. Metas iniciais da proposta (Recall@5 ≥ 90%, NDCG@5 ≥ 0,80, Faithfulness ≥ 0,90, Citation Coverage ≥ 95%) aparecem no relatório como referência, não como gate.

---

## Spikes de comportamento externo

A spec tem sete linhas de `## External behavior` ainda não `sandbox`: seis `assumed` e a da VEKN, verificada só para a KRCG. Cada spike roda no início da fase indicada, antes do design dela, transforma a linha em `sandbox` com evidência datada e não instala nada global (AD-001/AD-008). Nenhum roda neste planejamento.

| Spike | Comportamento a verificar | Linha da spec | Fase (entrada) | Saída esperada |
| --- | --- | --- | --- | --- |
| SP-1 | URL e formato do ZIP de cartas da VEKN, servido por HTTPS sem autenticação, aceito por `Catalog::Archive` | VEKN e KRCG por HTTPS | I1 | URL fixada em configuração, tamanho e cabeçalhos medidos |
| SP-2 | Termos de uso do VDB quanto a importar decks públicos de torneio | Termos do VDB | I1 (primeira tarefa) | Decisão registrada: SRC-13 ativo ou SRC-14 |
| SP-3 | Rulebook, Tournament Rules e Judges' Guide da VEKN em HTML ou PDF com seções e versão identificáveis | Documentos oficiais | I4 | Formato, URLs, marcação de seção e versão; decide se precisa `nokogiri` (já transitivo do Rails) ou leitor de PDF (gem nova, decisão da I4) |
| SP-4 | Modelo de embeddings multilíngue no Ollama com dimensão fixa (candidatos `bge-m3`, `multilingual-e5`) | Embeddings Ollama | I4 | Modelo, dimensão, latência por lote em CPU; forma do índice HNSW |
| SP-7 | Imagem `pgvector/pgvector` em Docker acessível ao Rails, com porta ou socket que não trave no sandbox | pgvector em Docker | I4 | `compose.yml`, porta ou socket, `config/database.yml` de dev e test, `db:prepare` habilitando `vector` |
| SP-5 | Ollama atende a API de chat compatível com a OpenAI só com `api_base_url`, sem credencial; latência do modelo 7–8B em CPU | Ollama chat | I5 | Modelo padrão escolhido (Q20), timeout medido |
| SP-6 | API da Anthropic devolve contagem de tokens e tem endpoint leve para validar a chave | API Anthropic | I5 | Endpoint de validação, cabeçalhos, formato de uso de tokens |

---

## Error Handling

- **Importações**: a validação do arquivo inteiro acontece antes de qualquer escrita; a escrita é uma transação sob a trava; falha em qualquer ponto faz rollback e grava a execução como `failed` fora da transação (SRC-08, SRC-11).
- **Busca**: `Ai::ProviderError` dos embeddings é capturado só no `VectorSearch`; o resultado segue com `degraded: true` (KNW-07). Erro do banco não é capturado.
- **Assistente**: o limite é consumido antes do enfileiramento; falha do provedor marca a interação `failed` com `error_kind` e a página mostra a mensagem pt-BR (RAG-09); com credencial do usuário, `auth`/`quota` grava `last_error` na credencial (LLM-05) e não tenta outro provedor. Se a gravação da interação falhar, só gera log, sem dado de conta.
- **Ordem no aceite de substituição**: revalidar e gravar a versão na mesma transação; se a gravação falhar, o deck não muda (DIQ-03).

---

## Must never

| # | Mechanism |
| --- | --- |
| N1 | O rótulo "válido" só é renderizado a partir de `Deck::Validation::Result#valid` (I2), e o gerador e o otimizador (I6) sempre chamam `Deck::Validation` antes de devolver `Proposal`; não existe outro caminho que produza o rótulo. Testado em DIQ-04 e FMT-02. |
| N2 | `Assistant::AnswerGuard` (I5) descarta citação a chunk que não está entre os recuperados, troca citação de texto de carta divergente pelo texto corrente do catálogo e devolve a recusa padrão quando não há evidência; `Deck::Generator` descarta nome não resolvido por `Catalog::CardReference`. Testado em RAG-02, RAG-07, DIQ-05. |
| N3 | Só fontes L1–L3 existem no MVP (Q10); `Retrieval::ReliabilityRanking` põe L1/L2 acima de L4/L5 em intenções de regra; `AnswerGuard` retira afirmação normativa sem citação L1/L2. Testado em KNW-06, RAG-03. |
| N4 | `Assistant::ContextBuilder` coloca o conteúdo recuperado só dentro de delimitadores de dados, neutraliza o delimitador de fechamento dentro do texto e mantém as instruções só na mensagem de sistema versionada; nenhum campo de documento é interpolado no prompt de sistema. Testado em RAG-06 com um chunk de fixture que contém instruções. |
| N5 | `Catalog::Importer` troca `delete_all` (`importer.rb:70`, `:102`) por `retired_at`; `Twda::Importer` recusa encolhimento acima do limite antes de podar (SRC-15); versões de texto, ruling e tradução e chunks só são inseridos ou marcados não correntes, nunca apagados, por `Sources::Versioning`; falha de sincronização não escreve. Testado em SRC-03, SRC-04, SRC-11, SRC-15. |
| N6 | `Assistant::DailyLimit.consume!` faz `INSERT … ON CONFLICT (user_id, day) DO UPDATE SET count = count + 1 … RETURNING count` e recusa quando passa do limite, antes de enfileirar o job; duas requisições simultâneas não passam juntas do teto. Testado em VIN-03. |
| N7 | O objeto de requisição ao provedor é montado a partir de uma lista fechada (pergunta, contexto, prompt), sem acesso a `User`; `UserLlmCredential` usa `encrypts :api_key`, `filter_attributes`, `serializable_hash` sem a chave e só expõe `masked_key`; a chave vai só no cabeçalho de autenticação do próprio adaptador; as telas admin não leem a coluna. Testado em VIN-04, LLM-04, LLM-10. |
| N8 | Cada linha de `chunk_embeddings` referencia `embedding_models`; a escrita confere a dimensão do vetor contra a do modelo; toda consulta vetorial filtra pelo `embedding_model_id` corrente. Testado em KNW-03. |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| --- | --- | --- | --- |
| Poda de cartas e impressões na reimportação | `app/models/catalog/importer.rb:70`, `:102` | Apaga histórico e contraria AD-036 | I1 troca por `retired_at`; as falhas `:card_in_deck`/`:printing_in_collection` deixam de ocorrer, e as FKs `RESTRICT` ficam como guarda contra exclusão manual (AD-036). |
| Junções de carta apagadas e reinseridas só para o dataset | `app/models/catalog/importer.rb:74-75` | Carta retirada perderia clã, disciplina e tipo, e decks que a contêm mostrariam dados incompletos | I1 limita o `delete_all` às cartas presentes no dataset. |
| Segmentos de impressão apagados e reinseridos só para o dataset | `app/models/catalog/importer.rb:103` | Impressão retirada, ainda exibida em coleções (SRC-09), perderia os segmentos usados em `app/views/cards/_printings.html.erb` | I1 limita o `delete_all` de `PrintingSegment` às impressões presentes no dataset. |
| Poda de tabelas de consulta | `app/models/catalog/importer.rb:112-117`; FK `printings → card_sets` sem `on_delete` (`db/schema.rb:370`) | A poda de uma expansão, clã ou disciplina ainda usada por carta retirada falha a importação inteira | I1 só poda linhas de consulta sem nenhuma referência restante. |
| A TWDA ainda poda decks e linhas | `app/models/twda/importer.rb:103`, `:107`; R2 da F4 | Com a sincronização automática, um `twda.json` parcial mas válido apagaria decks e anularia `deck_twda_origins` (`db/schema.rb:367`); AD-036 cobre só cartas e impressões | SRC-15 (emenda do usuário, R3 = A): `Twda::Importer` compara o número de decks do arquivo validado com o publicado antes de qualquer escrita; queda acima de `config.x.sources.twda_max_deck_drop` (limite configurável, valor fixado na spec da I1) rejeita a execução como `failed` com as duas contagens, sem podar. Vale para a sincronização e para o upload de B. |
| Sugestões e busca não conhecem retirada | `app/models/deck/suggestions.rb:107`, `:149-153`; `app/models/catalog/card_search.rb:45` | Cartas retiradas apareceriam como candidatas (SRC-09) | I1 acrescenta o filtro de ativo nesses escopos, com teste de cada um. |
| Limites de formato fixos | `app/models/deck/legality.rb:7-8` | Contraria FMT-01 | I2 lê do ruleset e mantém a fachada. |
| Sem papel admin nem registro de execuções | `app/models/user.rb`, `db/schema.rb:336-346` | I1 e I5 não têm onde se apoiar | Pré-requisito B (AD-040); a I1 só começa com B em `main`. |
| Active Record encryption não configurado | `config/` (sem `active_record_encryption`) | LLM-02 sem chave de cifra | I5 configura chaves nas credentials e chaves fixas em `config/environments/test.rb`. |
| TCP em `localhost:5432` trava no sandbox | STATE Handoff "Ambiente"; `config/database.yml:36-43` | Rails não conecta ao Docker | SP-7 na entrada da I4 define porta ou socket; `bin/ci` passa a depender do serviço Docker de pé. |
| Reimportação no banco novo | AD-034 | Dev sem catálogo e TWDA até reimportar | Passo explícito da I4: `catalog:import` e `twda:import` no banco Docker, conferindo 4.212 cartas e 4.709 decks. |
| Sem teste de navegador para a página assíncrona | AD-014 | A troca do estado "aguardando" pela resposta não é coberta em navegador | Testes de integração do controller, do job e do broadcast (`assert_broadcasts`); risco aceito pela AD-014. |
| Ollama em CPU lento | Q20; roadmap-proposto "Riscos" | Timeout frequente e fila longa | Execução em job (AD-043), timeout configurável medido no SP-5, interação `failed` com mensagem. |
| Suíte paralela com banco Docker | `test/test_helper.rb:11` | Workers paralelos precisam de bancos de teste com `vector` | `PARALLEL_WORKERS=2` do Handoff; a migração de KNW-09 roda em cada banco paralelo pelo `db:prepare`. |
| Cálculo do custo depende do preço cadastrado | `llm_models` (I5) | Custo estimado errado se o admin não cadastrar preço | O custo é informativo (Q18 sem teto); preço nulo grava custo nulo. |

---

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Cliente HTTP | Net::HTTP da biblioteca padrão, atrás de `Ai::Adapters::Base` e `Sources::Downloader` | Evita gem nova (HTTParty no copa26); timeouts de abertura e leitura explícitos. |
| Contagem do limite diário | Tabela de contador com incremento atômico | Contar `assistant_interactions` não é atômico sob concorrência (N6). |
| Texto corrente de carta | Continua nas colunas de `cards`; histórico em `card_versions` | F1–F6 leem `cards.text` e `text_search`; nada a reescrever (AD-044). |
| Classificação de intenção | Uma chamada LLM com saída restrita às 10 intenções; valor fora da lista vira `general_strategy` | RAG-08 com no máximo duas chamadas por pergunta na I5. |
| Ruleset como dado | Arquivo YAML versionado carregado por seed idempotente | FMT-01; mudar a banlist é um commit revisável, sem tela admin no MVP. |
| Retirada | Coluna `retired_at` e escopo explícito `active` nos pontos de busca, sugestão e geração | Sem `default_scope`: decks, coleções e TWDA precisam continuar vendo a carta (SRC-09). |
| Adaptadores falsos | `Ai::Adapters::Fake` e `Ai::Embeddings::Fake` (vetores determinísticos por fixture) selecionados por `config.x.ai` em `test` | VIN-02, A-06, `bin/ci` sem rede. |

### Decisões difíceis de reverter (aprovadas pelo usuário em 2026-12-15)

Reconciliadas com AD-034–AD-042 da spec: nenhuma repete ou contradiz aquelas. Aprovadas pelo usuário ("Aprovar (Recomendada)" para cada uma) e registradas em `STATE.md`.

| AD | Decisão | Motivo | Supera ou altera |
| --- | --- | --- | --- |
| AD-043 | Perguntas ao assistente rodam em job do Solid Queue; a página recebe só a resposta final por Turbo Stream (Solid Cable), sem streaming de tokens. | Ollama 7–8B em CPU (Q20) prende um processo Puma por dezenas de segundos; RAG-09 proíbe resposta parcial. Reverter exige trocar controller, página e testes. | Nenhuma. Toca o risco da AD-014. |
| AD-044 | `cards` mantém o texto corrente nas colunas atuais; o histórico fica em `card_versions` (e equivalentes para rulings e traduções), com uma versão `current` por carta. O importador grava as duas na mesma transação. | F1–F6 leem `cards.text`/`text_search`; mover o texto para outra tabela reescreveria busca, deck e TWDA. Reverter depois exige migrar dados de histórico. | Complementa AD-036. |
