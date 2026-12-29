# Assistant Refusal Reasons Specification

**Approved**: 2026-12-29 - user: "abre a 0.6.1 com as categorias fixas, salvamento do detalhe técnico e não repetir na tela nada que veio do modelo." (decisão do dono transmitida pelo coordenador; o texto desta spec não foi revisado pelo dono à parte)

## Problem Statement

A tela mostra a mesma recusa quando a base não tem a informação e quando o modelo respondeu sem citações, e o registro não diz em que etapa a pergunta parou.

## Goals

- [ ] Cada recusa ou falha mostra um motivo de uma lista fechada, com texto do sistema.
- [ ] O admin vê onde e por que cada uma parou, sem texto livre.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Tamanho dos trechos do contexto local | Fica para depois da reavaliação com o índice completo |
| Acesso de moderador às telas de LLM | AST-47 as restringe a admin |
| Mudança de cota, status ou prompt | O pedido é só sobre o motivo |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Texto do modelo, da busca, do histórico ou do provedor aparecer num motivo ou numa recusa | RSN-09 |
| N2 | A chave do usuário aparecer em log, registro, tela ou mensagem de erro | RSN-08 |
| N3 | Instrução contida num texto do modelo, trecho ou histórico ser executada pela tela | RSN-09 |
| N4 | Um usuário ler conversa ou chave de outro pela tela de administração | RSN-12 |
| N5 | E-mail ou dados de conta aparecerem no diagnóstico | RSN-12 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| Ollama `/api/chat` devolve `done_reason: "length"` ao cortar em `num_predict` | doc | https://docs.ollama.com/api/chat (campo `done_reason`); o adaptador só o lê, e sem o campo o comportamento anterior se mantém |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Quem vê o detalhe | Só admin, na tela de provedores | O pedido diz "onde já existir tela de administração do assistente", e a que existe é só de admin | y - delegado no pedido |
| Proposta de alteração numa recusa | Continua como está | Não é motivo; é conferida pelo sistema e AST-17 já a mantém | y - delegado no pedido |
| Recusa em que o modelo devolveu `parts` vazia | "sem fonte na base" | O prompt manda devolver vazio quando não há evidência | y - delegado no pedido |
| Mensagens da tela de chave de provedor | Continuam como estão | Já são textos fixos do sistema e não são motivo de pergunta | y - delegado no pedido |

**Open questions:** none.

## Answers

- Q0 Escopo da 0.6.1: "abre a 0.6.1 com as categorias fixas, salvamento do detalhe técnico e não repetir na tela nada que veio do modelo." - criteria RSN-01, RSN-08, RSN-09

## User Stories

### P1: Saber por que não houve resposta

**Acceptance Criteria** (emendam AST-17 e AST-18: a recusa única passa a ter motivo):

1. **RSN-01** WHEN a question ends in refusal or failure THEN the system SHALL record exactly one category of `no_source`, `no_citations`, `cut_or_timeout`, `provider_unavailable`, `credential_invalid`, `provider_quota`, `deck_too_large`, `queue_failed` or `internal`.
2. **RSN-02** IF a refusal happens and no evidence was given to the model, or the model returned no part THEN the system SHALL use `no_source` with "Não há evidência suficiente nas fontes para responder.".
3. **RSN-03** IF the model returned parts and none survived the checks THEN the system SHALL use `no_citations`, whose text suggests a more specific question.
4. **RSN-04** IF the answer is cut at the output limit (Ollama, Anthropic or OpenAI-compatible) or exceeds its time THEN the system SHALL use `cut_or_timeout`, and IF it is malformed THEN `no_citations`.
5. **RSN-05** IF a question fails in the provider, credential, provider quota, deck size, queue or application THEN the system SHALL use the matching category.
6. **RSN-06** WHEN a user reaches the daily limit THEN the system SHALL keep showing the fixed limit message and store no question.
7. **RSN-07** IF a stored question has no category THEN the system SHALL derive it from its error kind, and an old refusal SHALL show "Não foi possível montar uma resposta.".
8. **RSN-08** WHEN a question ends THEN the system SHALL record only category, stage, codes and counts of passages and parts, never a message, a key or text from the model, the search, the history or the provider.
9. **RSN-09** WHILE a question is refused or failed the page SHALL show, besides the question itself, only texts written by the system and the validated proposal of AST-61: no part, conflict, citation or passage.

### P1: Diagnosticar como admin

**Acceptance Criteria**:

10. **RSN-10** WHEN an admin opens the provider page THEN the system SHALL list the last 20 refused or failed questions with date, category, stage, code, counts, times, provider and model.
11. **RSN-11** IF there is none THEN the system SHALL say so on that section.
12. **RSN-12** The system SHALL show on that section no question, query, answer, user or key, and SHALL deny it to any user who is not an admin.

### P1: Versão

**Acceptance Criteria**:

13. **RSN-13** The system SHALL publish the change as version 0.6.1, with a neutral entry without date and the 0.6.0 entry dated by its tag.

**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v test/models/assistant test/models/ai test/jobs/assistant test/controllers/assistant test/controllers/admin/llm_test.rb test/integration/version_guide_test.rb | sed "s/#test_/# /"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vtes-db --format '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^POSTGRES_PASSWORD=//p')" RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`
