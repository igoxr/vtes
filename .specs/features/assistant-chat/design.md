# Assistant Chat (I5) Design

**Spec**: `.specs/features/assistant-chat/spec.md`
**Status**: Draft
**Reviewed**: review.md

## Architecture Overview

```mermaid
sequenceDiagram
  participant U as Página /assistant
  participant S as Assistant::Ask
  participant J as Assistant::AnswerJob (fila assistant)
  participant A as Assistant::Answerer
  participant K as Retrieval::HybridSearch
  participant C as Ai::Chat
  U->>S: POST pergunta
  S->>S: transação: cria pending (índice único por usuário) + consome cota
  S->>J: perform_later(question_id)
  J->>J: marca started_at (só se ainda pending)
  J->>A: call(question)
  A->>C: 1. intenção e consulta (JSON Schema)
  A->>K: busca
  A->>C: 2. partes, conflitos, cartas, alterações (JSON Schema)
  A->>A: parser, guardas, proposta
  J->>J: trava a linha; grava só se ainda pending
  J-->>U: Turbo::StreamsChannel.broadcast_refresh_to(conversa)
```

O refresh recarrega a página dentro de uma requisição normal, então o botão "Aplicar" e os links saem com o token e os helpers de sempre.

## Code Reuse Analysis

| Component | Location | How to Use |
| --- | --- | --- |
| Parâmetros do ambiente | `app/models/knowledge/settings.rb` | `Assistant::Settings` segue o mesmo padrão |
| Busca híbrida | `app/models/retrieval/hybrid_search.rb` | `Hit#citation` ganha `source`, `version`, `section`, `level` |
| Adaptador por configuração | `app/models/ai/embeddings.rb` | `Ai::Chat` espelha, com `config.x.ai.chat` (`:fake` em test) |
| Resolução de nomes | `app/models/catalog/card_reference.rb` | nomes de cartas das sugestões e propostas |
| Legalidade | `app/models/deck/validation.rb` | contexto do deck e checagem antes/depois |
| Probabilidades | `app/models/deck/hypergeometric.rb`, `statistics.rb` | contexto do deck |
| Linhas do deck | `app/models/deck.rb` (`replace_lines!`) | aplicação da proposta grava a lista inteira uma vez, sob a trava, e revalida |
| Papel admin | `app/controllers/concerns/strategy_admin.rb` | as telas de provedores redirecionam quem não é admin com "Acesso restrito." |
| Avaliação | `app/models/evaluation/` | golden set de conversas ao lado |

## Components

- **`Assistant::Settings`** - todos os parâmetros da spec.
- **`Ai::Chat`** - `Ai::Chat.for(adapter_key:, base_url:, api_key:, default:)`; `complete(model:, system:, user:, schema:, max_tokens:, timeout:) → Response(text:, input_tokens:, output_tokens:)`; `validate!`. Erros `Ai::Chat::Error(kind)`: `timeout`, `network`, `auth`, `quota`, `provider`, `invalid_output`. Adaptadores: `Ollama` (API nativa `/api/chat`, só o provedor padrão: `num_ctx`, `format`, `think: false`), `OpenaiCompatible` (também `openai`, com `response_format`), `Anthropic` (`/v1/messages`, blocos `text`; `stop_reason` `refusal` ou `max_tokens` vira `invalid_output`), `Fake` (respostas roteirizadas em test). Net::HTTP, sem gem. Limite de saída: `openai` usa `max_completion_tokens`, `openai_compatible` `max_tokens`, `anthropic` `max_tokens`, Ollama `num_predict`. Esquema: Ollama em `format`; `openai` e `openai_compatible` em `response_format` `json_schema`, repetindo sem ele se o provedor responder 400; Anthropic recebe o esquema no prompt. Em todos, `Reply.parse` confere o resultado.
- **`Assistant::Provider`** - resolve usuário → provedor, modelo, chave, limites (local ou remoto). `Ask` grava provedor, modelo e `credential_id` na pergunta; o job usa só esses e falha se a credencial gravada não existir ou não estiver ativa. Credencial ativa prevalece; inativa de provedor/modelo ou ilegível é falha, sem outro provedor. O padrão é a linha `ollama` de `llm_providers` (`default: true`), criada no primeiro uso como `Source.fetch`; URL e modelo vêm do ambiente.
- **`Assistant::Ask`** - valida tamanho, pendência, disponibilidade do provedor padrão e cota; cria a pergunta e enfileira. Falha no enfileiramento marca `failed`.
- **`Assistant::Quota`** - `consume!` é um `INSERT ... ON CONFLICT ... DO UPDATE ... WHERE count < limite RETURNING`; `release!` decrementa o dia gravado na pergunta.
- **`Assistant::Question#fail!`** - `UPDATE ... WHERE status = 'pending'`; só quem mudou a linha devolve a cota.
- **`Assistant::Answerer`** - orquestra as duas chamadas; o tempo de cada uma é o que resta do total da pergunta.
- **`Assistant::Context`** - monta o bloco delimitado: deck, trechos com ids `S1..`, histórico; neutraliza `<<<` e `>>>`; corta histórico, depois trechos de menor posição, e marca `reduced`.
- **`Assistant::DeckContext`** - texto compacto do deck e sua impressão digital (`format_id` + linhas).
- **`Assistant::Guard`** - regras AST-12 a AST-20 e AST-28 a AST-30 sobre o JSON já conferido por `Assistant::Reply.parse`.
- **`Assistant::Proposal`** - resolve e valida as alterações contra o deck (erros de tamanho e grupo comparados por `key`; de carta por `key` e `name`), devolve linhas antes/depois e impressão digital, ou o motivo para mostrar só texto.
- **`Assistant::ApplyProposal`** - transação: trava a pergunta, confere `applied_at`, trava o deck, confere a impressão digital, revalida, grava o resultado com `Deck#replace_lines!`, marca `applied_at`. O controller define `signal_timeout_path`.
- **`Assistant::Retention`** + `Assistant::PurgeJob` - vence pendências, apaga o que passou do prazo.
- **Admin** - `api_base_url` e `adapter_key` não mudam enquanto o provedor tem chaves; provedor que recebe chave exige `https`.
- **Fila** - `config/queue.yml`: o worker geral passa de `*` para `default,solid_queue_recurring`; worker `assistant` com 1 thread e 1 processo.
- **Log** - `filter_parameters` ganha `question.content`.
- **Controllers** - `AssistantConversationsController` (index, show, destroy), `AssistantQuestionsController` (create), `AssistantApplicationsController` (create), `AssistantCredentialsController` (show, create, update, destroy), `Admin::LlmProvidersController`, `Admin::LlmModelsController`.
- **`Assistant::Evaluation`** - `bin/rails assistant:evaluate`; guarda o relatório em `storage/assistant_evaluation.json` e compara com o anterior.

## Saídas do modelo

Chamada 1: `{intent: <uma das dez>, query: string}`. `intent` fora da lista segue o caminho estrito.

Chamada 2:

```
parts:     [{kind: "fato"|"inferencia"|"opiniao", text: string, rule: boolean, sources: [string]}]
conflicts: [[id, id]]
quotes:    [{card: string, text: string}]
cards:     [string]
changes:   [{op: "add"|"remove"|"set", card: string, quantity: integer}]
```

`sources` usa `S1..` para trechos e `D1..` para dados do deck (linha de carta, validação, estatística); os dois vão numerados no contexto. Cartas são citadas pelo rótulo de `CardReference.label` que o contexto mostra; a resolução tenta cripta e biblioteca e só aceita resultado único.

| Intenção | `intent:` da busca | `include_twda:` | Regra estrita |
| --- | --- | --- | --- |
| rules_question, ruling_question | `:rules` | não | sem L1/L2 sai |
| card_search | `:general` | não | sem citação sai |
| archetype_research, tournament_analysis | `:general` | sim | não |
| deck_building, deck_analysis, card_recommendation, combo_research, general_strategy | `:general` | não | não |

## Limites do contexto e do deck

Corte, nesta ordem: histórico, trechos de menor posição, e por fim o último trecho truncado até 500 caracteres. Se o deck mais 500 caracteres não couber, a pergunta falha com "deck grande demais para o modelo" antes de chamar o modelo (a cota volta). Probabilidades de uma seção com menos cartas que a compra inicial são omitidas, com a nota.

## Data Models

`jsonb` só em dados de execução de IA (AD-037).

- `llm_providers`: name, slug único, adapter_key (CHECK), api_base_url, active, default.
- `llm_models`: llm_provider_id, name, slug único por provedor, context_window, input_price_per_mtok, output_price_per_mtok, active.
- `user_llm_credentials`: user_id único, llm_model_id, api_key (cifrada), key_last4, active, validated_at, last_error.
- `assistant_conversations`: user_id, deck_id (`ON DELETE SET NULL`), with_deck, title.
- `assistant_questions`: conversation_id (`ON DELETE CASCADE`), user_id, content, status, error_kind, day, started_at, finished_at, intent, search_query, answer jsonb, retrieved jsonb, proposal jsonb, applied_at, provider, model, prompt_version, input_tokens, output_tokens, estimated_cost, retrieval_ms, generation_ms. Índice único parcial `(user_id) WHERE status = 'pending'`.
- `assistant_daily_usages`: user_id, day, count; único `(user_id, day)`.

## Error Handling

`Ai::Chat::Error` para no job: a pergunta vira `failed` com o tipo, e a página traduz o tipo em pt-BR. A busca já trata a falha de embeddings e devolve `degraded`: a resposta sai com o aviso. A consulta vinda do modelo é cortada em `KNOWLEDGE_QUERY_MAX_CHARS`; vazia, usa o texto da pergunta. A mensagem do provedor não é gravada nem mostrada (pode ecoar a chave). Erro inesperado no job também marca `failed` antes de subir.

## Must never

| # | Mechanism |
| --- | --- |
| N1 | Só `Assistant::ApplyProposal` escreve em deck, chamado só pelo `POST` de aplicação do dono; `Answerer` não recebe nada que grave. Teste compara decks e coleção antes e depois de perguntar. |
| N2 | `encrypts :api_key`; `filter_attributes`; `serializable_hash` sem a coluna; job recebe só ids; erros guardam só o tipo; chave só no cabeçalho do adaptador; `:api_key` cai no `filter_parameters` (`_key`). |
| N3 | `Guard`: nível vem do registro da fonte, nunca do modelo; fato só com L3–L5 vira opinião; regra sem L1/L2 é descartada. |
| N4 | `Guard` descarta fato sem id entregue naquela pergunta. |
| N5 | Conteúdo só dentro do bloco delimitado com delimitadores neutralizados; instruções só no prompt de sistema versionado; a saída passa por `Guard` e `Proposal`, que não executam nada. |
| N6 | Toda consulta parte de `Current.user` (conversas, decks, credencial). |
| N7 | `config.x.ai.chat = :fake` e embeddings `:fake` em test; adaptadores reais são testados com `transport` injetado. |
| N8 | `Provider` não troca de provedor em falha. |
| N9 | O pedido é montado de pergunta, contexto e prompt; `Context` não recebe `User`. |

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
| --- | --- | --- | --- |
| Latência de minutos do modelo local (SP-5) | `vtes-ollama`, CPU | Espera longa; fila | Contexto local de 6000 caracteres, saída de 700 tokens, fila própria, uma pendência por usuário |
| A fila `*` pode ficar ocupada pela indexação | `config/queue.yml` | Pergunta espera | Workers separados por fila |
| Ollama atende um modelo por vez em CPU; a indexação disputa | `Knowledge::Routine` | Tempo estourado | Tempo total de 600 s configurável; falha devolve a cota |
| `bin/rails test` roda em paralelo com o mesmo banco por worker | `test/test_helper.rb:30` | Testes de concorrência | Threads com commits reais como nas lições L-001 |
| Rotas têm retrato versionado | `test/fixtures/files/routes_snapshot.txt` | Suíte falha com rota nova | Acrescentar as linhas novas ao retrato |
| Active Record encryption ausente em produção | `config/` | Cadastro de chave falha | Mensagem pt-BR (AST-41), chaves por ambiente ou credentials |

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Adaptador do padrão | API nativa do Ollama | SP-5: `num_ctx` por pedido sem recriar o container, `think: false`, saída presa ao esquema |
| Atualização da página | `broadcast_refresh_to` | Sem renderizar formulário fora de requisição |
| Pergunta e registro | Uma tabela só | Apagar a conversa apaga tudo; um estado só por pergunta |
| Conversa | Criada na primeira pergunta | Sem conversas vazias; o botão do deck só leva o `deck_id` |
