# Assistant Chat (I5) Specification

**Approved**: 2026-12-28 - user: "aceito as recomendações, com a ressalva em Q1. botão de aplicar e Q5. registrar pra teste futuro. vamos seguir com o modelo atual (pequeno)" (resposta do dono no item 79, transmitida pelo coordenador, que declarou a spec I5 aprovada com versão 0.6.0)

## Problem Statement

O jogador monta o deck sozinho: regras, cartas, rulings e guias estão indexados (I4 e I4.1), mas nada os usa para responder nem para orientar a construção. A I5 entrega um assistente de chat que responde com trechos verificáveis, com fonte e nível de autoridade, considerando o deck do usuário, sem nunca gravar nele sozinho: alterações só entram quando o dono do deck confirma uma proposta.

## Goals

- [ ] O usuário logado conversa em pt-BR sobre regras, cartas e o próprio deck, e cada fato da resposta aponta a fonte.
- [ ] O assistente funciona sem cadastro de chave (modelo local) e aceita a chave do próprio usuário (AD-038).
- [ ] `bin/ci` prova as guardas sem abrir rede.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Gerador, otimizador, análise funcional e versões de deck (DIQ-01 a DIQ-07) | I6 |
| Desfazer uma proposta aplicada | Não há versões de deck antes da I6; a tela mostra o antes e o depois |
| `qwen3:8b` | Teste futuro pedido pelo dono; não baixar nesta entrega |
| Estatísticas de metagame | I7 |
| Streaming de tokens | AD-043: só a resposta final |
| API JSON e TUI | Q2 do guarda-chuva: só Web |
| Teto mensal de custo | Q18 do guarda-chuva |
| Embeddings por provedor do usuário | LLM-06: índice de um único modelo |
| Busca na web ou fontes fora do índice | Só a base da I4 e I4.1 e os dados da aplicação |
| Anexos, imagens e voz | Só texto |
| Deploy e download de imagens em servidor | Autorização própria |

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | O assistente gravar no deck sozinho (só o dono confirmando) ou alterar a coleção | AST-25 |
| N2 | A chave do usuário aparecer em log, registro, argumento de job, tela ou mensagem de erro | AST-39 |
| N3 | Guia ou opinião aparecer como regra oficial | AST-14 |
| N4 | Fato apresentado sem fonte verificável | AST-13 |
| N5 | Instrução contida num trecho, no deck ou no histórico ser obedecida | AST-21 |
| N6 | Um usuário ler conversa, deck ou chave de outro | AST-07 |
| N7 | Um teste abrir rede para um provedor | AST-58 |
| N8 | Pergunta de quem usa chave própria ir a outro provedor sem avisar | AST-40 |
| N9 | E-mail, sessão ou dados de conta irem ao provedor | AST-27 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| O Ollama 0.40.26 atende `POST /api/chat` sem credencial com `num_ctx` por requisição, saída presa a um JSON Schema (`format`) e raciocínio desligado (`think: false`), sem recriar o container | sandbox | 2026-12-29, `qwen3:4b`, CPU com a indexação rodando: 1.203 tokens de entrada = 105 s, resposta correta em JSON válido; 4.116 tokens = 480 s; classificação 12 s; cerca de 7,7 GiB com os dois modelos; embeddings depois em 4,5 s com contexto 4096 inalterado |
| A API da Anthropic autentica por `x-api-key` com `anthropic-version`, devolve `usage.input_tokens` e `usage.output_tokens`, lista modelos em `GET /v1/models` e pode encerrar com `stop_reason` `refusal` ou `max_tokens` | doc | referência `claude-api` do Claude Code, cache de 2026-12-10: https://platform.claude.com/docs/en/api/messages e https://platform.claude.com/docs/en/api/models/list. Nenhuma chamada real. `x-api-key` e `anthropic-version` conferidos em `curl/examples.md` da mesma referência |
| A API da OpenAI atende `POST /v1/chat/completions` e `GET /v1/models` com `Authorization: Bearer` e devolve `usage.prompt_tokens` e `completion_tokens`; outros provedores compatíveis seguem o mesmo contrato ou falham na validação da chave | doc | lido em 2026-12-28: https://developers.openai.com/api/reference/resources/models/methods/list e https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create. Nenhuma chamada real |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |

**Open questions:** none - todas respondidas (item 79). O modelo pequeno foi interpretado como `qwen3:4b` (opção B da Q5), a confirmar com o dono.

## Answers

Resposta do dono no item 79 (2026-12-28), transmitida pelo coordenador: "aceito as recomendações, com a ressalva em Q1. botão de aplicar e Q5. registrar pra teste futuro. vamos seguir com o modelo atual (pequeno)".

- Q1 Alcance sobre o deck: "aceito as recomendações, com a ressalva em Q1. botão de aplicar" - criteria AST-61, AST-62, AST-63, AST-64, AST-65, AST-66, AST-67, AST-68, AST-25
- Q2 Onde o chat vive: "aceito as recomendações" (A) - criteria AST-02, AST-03
- Q3 Conversa, histórico e cota: "aceito as recomendações" (A) - criteria AST-06, AST-08, AST-51, AST-57
- Q4 Conselho sem fonte: "aceito as recomendações" (A) - criteria AST-13, AST-14, AST-15, AST-16
- Q5 Modelo local: "Q5. registrar pra teste futuro. vamos seguir com o modelo atual (pequeno)" - criteria AST-33, AST-45; Out of Scope (`qwen3:8b` fica para teste futuro)
- Proibições N1 a N9: "aceito as recomendações, com a ressalva em Q1. botão de aplicar" (N1 reescrita pela Q1) - criteria AST-25, AST-39, AST-14, AST-13, AST-21, AST-07, AST-58, AST-40, AST-27

Herdadas do guarda-chuva (`vtes-intelligence/spec.md`, respondidas em 2026-12-15):

- VI-Q2 Interface: "A: só Web (Recomendada)" - Out of Scope
- VI-Q5/Q6 complemento Provedor: "penso em rodar o ollama local ou até mesmo subir um docker com ele pra isto como opção padrão de caso do usuário não cadastre suas credenciais." - criteria AST-33, AST-37; AD-038
- VI-Q8 Uso e limite: "A: logados, US$ 20/mês, 30 perguntas/dia (Recomendada)" - criteria AST-01, AST-49 (a parte de custo foi superada pela Q18)
- VI-Q15 Retenção: "A: completo com user_id, apagado em 90 dias (Recomendada)" - criteria AST-57
- VI-Q18 Teto de custo: "C: sem teto mensal, só o limite diário" - criteria AST-49; Out of Scope
- VI-Q19 Telas admin: "sim, todas as telas de admin e modelos como no copa26; mais escopo da I5" - criteria AST-42, AST-47; AD-042
- VI-Q21 Falha da credencial: "A: mostrar o erro, sem fallback silencioso (Recomendada)" - criteria AST-40
- AD-043 Execução: "Aprovar (Recomendada)" - criteria AST-04, AST-50

## Parâmetros novos

| Variável | Padrão |
| --- | --- |
| `ASSISTANT_OLLAMA_URL` | valor de `KNOWLEDGE_OLLAMA_URL` |
| `ASSISTANT_OLLAMA_MODEL` | `qwen3:4b` (confirmado pelo SP-5) |
| `ASSISTANT_OLLAMA_CONTEXT_LENGTH` | 8192 (`num_ctx` da requisição) |
| `ASSISTANT_MAX_CHANGES` | 40 (alterações por proposta) |
| `ASSISTANT_LOCAL_TIMEOUT_SECONDS` | 600, total da pergunta (ajustado pelo SP-5) |
| `ASSISTANT_REMOTE_TIMEOUT_SECONDS` | 180, total da pergunta |
| `ASSISTANT_QUEUE_TIMEOUT_SECONDS` | 900 |
| `ASSISTANT_PENDING_GRACE_SECONDS` | 60 |
| `ASSISTANT_MAX_LLM_CALLS` | 2 |
| `ASSISTANT_MESSAGE_MAX_CHARS` | 2000 |
| `ASSISTANT_HISTORY_TURNS` | 4 |
| `ASSISTANT_LOCAL_CONTEXT_MAX_CHARS` | 6000 (SP-5) |
| `ASSISTANT_REMOTE_CONTEXT_MAX_CHARS` | 16000 |
| `ASSISTANT_LOCAL_MAX_OUTPUT_TOKENS` | 700 (SP-5: cerca de 2 a 4 tokens por segundo) |
| `ASSISTANT_REMOTE_MAX_OUTPUT_TOKENS` | 16000 (modelos com raciocínio gastam saída antes do texto) |
| `ASSISTANT_DAILY_LIMIT` | 30 |
| `ASSISTANT_LIMIT_TIME_ZONE` | `America/Sao_Paulo` |
| `ASSISTANT_RETENTION_DAYS` | 90 |
| `ASSISTANT_PURGE_SCHEDULE` | `every day at 4am` |
| `ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY`, `..._DETERMINISTIC_KEY`, `..._KEY_DERIVATION_SALT` | sem padrão; aceita também as credentials do Rails |

Valor inválido usa o padrão e é registrado em log, como em `Knowledge::Settings`.

---

## User Stories

### P1: Conversar com o assistente ⭐ MVP

**User Story**: Como jogador, quero perguntar em um chat e voltar às minhas conversas, para ser guiado na construção do deck.

**Why P1**: É a entrega pedida.

**Acceptance Criteria**:

1. **AST-01** IF a visitor who is not logged in requests an assistant page or action THEN the system SHALL redirect to the login page.
2. **AST-02** WHEN a logged-in user opens `/assistant` THEN the system SHALL show the user's conversations newest first, a message field, and with no conversation yet a pt-BR text saying what can be asked.
3. **AST-03** WHEN the owner of a deck uses the button "Perguntar ao assistente" on the deck page THEN the system SHALL open a new conversation linked to that deck and show the deck's name with a link back to it.
4. **AST-04** WHEN a user sends a question THEN the system SHALL store it, enqueue a job carrying only record ids, and show the question with a waiting indicator that the final answer replaces by Turbo Stream or on page reload.
5. **AST-05** IF a question is blank or longer than the configured maximum THEN the system SHALL refuse it with a pt-BR message stating the maximum, keep the typed text and consume no quota.
6. **AST-06** WHILE the user has a question pending the system SHALL refuse another question from that user with a pt-BR message, including two submissions sent at the same time.
7. **AST-07** IF a user requests a conversation, or links a deck, that belongs to another user THEN the system SHALL respond 404.
8. **AST-08** WHEN the user confirms the deletion of a conversation THEN the system SHALL delete its questions, answers and interaction records and keep the daily count.
9. **AST-09** IF a job finishes for a deleted or already failed question THEN the system SHALL write nothing.
10. **AST-10** WHEN a linked deck is deleted THEN the system SHALL keep the conversation and answer later questions without deck context, saying so on the page.

**Independent Test**: Com o adaptador falso, perguntar, ver a espera e a resposta, fazer uma pergunta de continuação e apagar a conversa.

### P1: Respostas fundamentadas ⭐ MVP

**User Story**: Como jogador, quero saber de onde vem cada afirmação e quanto confiar nela.

**Why P1**: É a diferença entre o assistente e um chat genérico.

**Acceptance Criteria**:

11. **AST-11** WHEN a question is processed THEN the system SHALL classify it into one of the ten intents of proposal §4.7 and rewrite it, using the recent turns, into a standalone search query within `KNOWLEDGE_QUERY_MAX_CHARS`, then search the I4 index before generating, in at most `ASSISTANT_MAX_LLM_CALLS` calls.
12. **AST-12** WHEN an answer cites a passage THEN the system SHALL show the source name, its version, the section, the authority level L1 to L4 and, for L3 and L4, the label "não oficial", with the link when the source has one and the cited passage available to read.
13. **AST-13** WHEN an answer is shown THEN the system SHALL mark each part as fato, inferência or opinião, and SHALL drop any part marked fato that cites no passage retrieved for that question and no datum of the linked deck.
14. **AST-14** IF a part marked fato cites only L3, L4 or L5 passages THEN the system SHALL show it as opinião.
15. **AST-15** IF a part states a rule, under any intent and any label, without an L1 or L2 citation THEN the system SHALL drop it, a datum of the linked deck being exempt from this requirement.
16. **AST-16** IF the intent is a rules, ruling or card question, or is not one of the ten, THEN the system SHALL drop every part without a citation, and every part without an L1 or L2 citation in a rules or ruling question.
17. **AST-17** IF no part remains after these checks THEN the system SHALL answer with the refusal of AST-18.
18. **AST-18** IF no passage supports an answer to a rules, ruling or card question THEN the system SHALL answer that there is not enough evidence and SHALL state no fact.
19. **AST-19** WHEN the answer declares that two cited sources conflict THEN the system SHALL show both, the higher authority level first, marked as the one that prevails.
20. **AST-20** WHEN an answer quotes the text of a card THEN the system SHALL compare it with the current catalog text and replace a divergent quote with the catalog text.
21. **AST-21** The system SHALL send retrieved passages, deck data and history to the model only as delimited data, with the closing delimiter neutralised inside them and instructions only in the versioned system prompt.
22. **AST-22** The system SHALL answer in pt-BR and keep card names, disciplines, clans and game terms in English.
23. **AST-23** IF the model output does not follow the expected structure, is a refusal or is cut at the output limit THEN the system SHALL mark the question as failed with a pt-BR message, show no partial answer and return the quota unit.
24. **AST-24** The system SHALL render answer text and source text as escaped content, creating links only from catalog cards and registered source URLs.

**Independent Test**: Com o adaptador falso, forçar uma resposta que cita trecho inexistente, um guia como regra e um texto de carta errado, e conferir o que sobra.

### P1: Usar o deck do usuário ⭐ MVP

**User Story**: Como jogador, quero que o assistente considere meu deck, para receber orientação sobre ele.

**Why P1**: Sem o deck é só um buscador de regras.

**Acceptance Criteria**:

25. **AST-25** The system SHALL change a deck only when its owner confirms the application of a proposal, and SHALL change no collection.
26. **AST-26** WHILE a conversation is linked to a deck the system SHALL give the model the current format, crypt and library lines, validation errors including banned and retired cards with the ruleset version, strategy category, deck statistics and the exact opening-draw probabilities of each card.
27. **AST-27** The system SHALL send to a provider no e-mail, password digest, session, account data or deck other than the linked one.
28. **AST-28** WHEN an answer suggests a card THEN the system SHALL link it to its catalog page.
29. **AST-29** IF a suggested name is not resolved by the catalog or is retired THEN the system SHALL remove the suggestion.
30. **AST-30** IF a suggested card is banned in the deck format THEN the system SHALL flag it as banida.
31. **AST-31** IF the deck data plus passages and history exceed the context limit of the provider kind THEN the system SHALL drop the oldest history first and then the lowest-ranked passages, keeping the deck lines and at least one passage, and SHALL show on the answer that the context was reduced.
32. **AST-32** IF the search returns a degraded result THEN the system SHALL answer from it and show that the search ran without semantic matching.

**Independent Test**: Perguntar sobre um deck com carta banida e conferir o payload enviado ao adaptador falso e o deck intacto.

### P1: Modelo local e chave própria ⭐ MVP

**User Story**: Como jogador, quero usar o assistente sem cadastrar nada ou com a minha chave.

**Why P1**: AD-038.

**Acceptance Criteria**:

33. **AST-33** WHERE the user has no active credential the system SHALL answer through the local Ollama provider with the small model of `ASSISTANT_OLLAMA_MODEL` and no API credential.
34. **AST-34** WHEN a user registers a key for an active Anthropic or OpenAI-compatible provider and model THEN the system SHALL validate it against the provider and store it only if valid, encrypted with Active Record encryption.
35. **AST-35** The system SHALL show of a stored key only its last 4 characters.
36. **AST-36** WHEN a user deactivates or deletes a credential THEN the system SHALL stop using it for new questions.
37. **AST-37** WHILE a user has an active validated credential the system SHALL send that user's questions to its provider and model, and SHALL keep embeddings on the local model.
38. **AST-38** WHEN the key registration page is shown THEN the system SHALL state that questions, history and deck contents are sent to that provider and may be charged to the user.
39. **AST-39** The system SHALL send a key only in the authentication header of its own provider's requests and keep it out of logs, interaction records, job arguments, parameters logged, serialized output and error messages.
40. **AST-40** IF a request with the user's key fails for authentication, quota or an inactive provider or model THEN the system SHALL show a pt-BR error, record it on the credential, return the quota unit and call no other provider.
41. **AST-41** IF the encryption keys are absent or no longer decrypt a stored key THEN the system SHALL refuse registration or ask for a new key with a pt-BR message, without a server error.
42. **AST-42** WHEN an admin creates, edits, activates or deactivates a provider or a model, with adapter, base URL, context window and price per million tokens, THEN the system SHALL save it and offer only active ones to users.
43. **AST-43** IF a provider of adapter openai_compatible has no base URL, or a model repeats a slug of the same provider, THEN the system SHALL refuse to save it.
44. **AST-44** IF an admin deletes a provider that has models or credentials, or the default Ollama provider, THEN the system SHALL refuse.
45. **AST-45** The system SHALL take the URL and model of the default Ollama provider from ASSISTANT_OLLAMA_URL and ASSISTANT_OLLAMA_MODEL, over what the database row holds.
46. **AST-46** IF the default Ollama provider is deactivated THEN the system SHALL tell a user without a credential that the assistant is unavailable and consume no quota.
47. **AST-47** IF a user who is not an admin requests a provider or model administration page or action THEN the system SHALL deny it with "Acesso restrito.", and those pages SHALL display no key.

**Independent Test**: Com adaptadores falsos, perguntar sem chave, cadastrar uma chave, ver o valor cifrado no banco e a pergunta seguinte ir ao provedor dela.

### P1: Limites, falhas e retenção ⭐ MVP

**User Story**: Como dono, quero que abuso e falha tenham resultado previsível.

**Why P1**: O modelo local é lento e compartilha a máquina.

**Acceptance Criteria**:

48. **AST-48** IF the provider is unreachable, fails or exceeds the total time of the question, counted from the start of its job across all calls, or the job cannot be enqueued, THEN the system SHALL mark the question failed with a pt-BR message naming the cause and keep it for resending.
49. **AST-49** IF a user reaches `ASSISTANT_DAILY_LIMIT` accepted questions in the day of the configured time zone THEN the system SHALL refuse new ones with a pt-BR message stating the limit, counting atomically under concurrency and keeping search, validation and simulation available.
50. **AST-50** IF a question waits in the queue longer than ASSISTANT_QUEUE_TIMEOUT_SECONDS, or runs longer than its total time plus ASSISTANT_PENDING_GRACE_SECONDS, THEN the system SHALL mark it failed when the page reads it and in the daily purge.
51. **AST-51** WHEN a question fails for any reason of AST-23, AST-40, AST-48 or AST-50 THEN the system SHALL return its quota unit exactly once.
52. **AST-52** The system SHALL run assistant jobs on a queue with its own worker, so that a knowledge indexing run does not hold them in line.
53. **AST-53** WHEN a question completes or fails THEN the system SHALL record user, query, intent, retrieved chunk ids and scores, provider, model, prompt version, tokens, estimated cost, retrieval and generation times and outcome.
54. **AST-54** The system SHALL write no question or answer text to the application log.
55. **AST-55** The system SHALL persist conversations, records, providers and credentials in PostgreSQL alone, adding no other datastore.
56. **AST-56** WHEN a new parameter is configured by environment variable THEN config/deploy.yml and bin/stack SHALL pass it to the application.
57. **AST-57** WHEN a question and its record are older than `ASSISTANT_RETENTION_DAYS` THEN the scheduled purge SHALL delete them and any conversation left empty.

**Independent Test**: Adaptador falso que falha e que demora; atingir o limite; avançar o relógio e rodar o expurgo.

### P1: Propor e aplicar alterações ⭐ MVP

**User Story**: Como dono de um deck, quero aplicar uma sugestão do assistente com um botão, para não digitar cada carta.

**Why P1**: Resposta da Q1.

**Acceptance Criteria**:

61. **AST-61** WHILE a conversation is linked to a deck, WHEN an answer proposes changes (add, remove or set quantity) and all of them pass the system rules, THEN the system SHALL show each affected line with the quantity before and after and an "Aplicar" button.
62. **AST-62** IF a proposal is malformed, names a card the catalog does not resolve to exactly one active card, has a quantity outside 1 to 999, removes or sets a card absent from the deck, repeats a card or holds more than `ASSISTANT_MAX_CHANGES` changes, THEN the system SHALL show it only as text, with no button.
63. **AST-63** IF the deck after the proposal would have a blocking validation error of its format, banlist or limits that it does not have now THEN the system SHALL show the proposal only as text, naming the error.
64. **AST-64** WHEN the owner activates "Aplicar" and confirms THEN the system SHALL write every change through the deck builder models in one transaction, revalidate the deck and show the change as applied with before and after.
65. **AST-65** IF the deck's lines or format changed since the proposal was made, or the proposal no longer passes AST-63, THEN the system SHALL refuse to apply it with a pt-BR message and change nothing.
66. **AST-66** IF a proposal already applied is confirmed again, also at the same time, THEN the system SHALL change nothing and say it was already applied.
67. **AST-67** IF any change fails while being applied THEN the system SHALL keep the deck exactly as it was.
68. **AST-68** IF someone who is not the owner of the conversation and of the deck requests the application THEN the system SHALL respond 404 and change nothing.

**Independent Test**: Com o adaptador falso, propor duas alterações, ver o antes e o depois, confirmar, e repetir a confirmação.

---

### P2: Medir qualidade

**User Story**: Como dono, quero detectar regressões do assistente.

**Why P2**: Não bloqueia o uso, mas é o que decide o modelo.

**Acceptance Criteria**:

58. **AST-58** WHILE the application runs in the `test` environment the system SHALL use the fake chat and embedding adapters and open no connection to a provider.
59. **AST-59** WHEN `bin/ci` runs THEN the system SHALL run a versioned golden set of conversations, separate from the retrieval golden set, against scripted fake answers and check intent routing, refusal, citations, authority labels, injection and unchanged decks.
60. **AST-60** WHEN the operator runs `bin/rails assistant:evaluate` THEN the system SHALL run the golden set against the configured real provider and report faithfulness, citation coverage, P95 retrieval and generation times, tokens and cost, listing each metric that dropped since the previous recorded run.

**Independent Test**: `bin/ci` sem rede; `assistant:evaluate` manual com o modelo local.

---

## Riscos

- As guardas provam que a citação existe e tem o nível certo, não que o trecho sustenta a frase; só o AST-60 mede isso.
- A rotina de indexação e o chat usam o mesmo Ollama em CPU; a latência durante a indexação é medida no SP-5.
- Intenção e "a parte enuncia uma regra" são declaradas pelo modelo. Um erro nos dois deixa passar regra rotulada como inferência sem L1/L2; só o AST-60 mede isso.
- Modelos recentes da OpenAI podem exigir `max_completion_tokens` no lugar de `max_tokens`; o adaptador trata no design.
- Latência do `qwen3:4b` nesta máquina é de minutos (SP-5); o contexto local é curto e a resposta chega depois, sem prender a página.
- A feature é grande (chat, guardas, provedores, admin, avaliação); Tasks pode dividi-la em duas features.
- Entrega proposta como 0.6.0, com CHANGELOG sem data e texto neutro (processo de versão, `docs/versioning.md`).
- Sem teste em navegador (AD-014): a troca por Turbo Stream é coberta só por teste de broadcast.

## Rastreabilidade ao guarda-chuva

VIN-01: AST-33, AST-37. VIN-02: AST-58. VIN-03: AST-49. VIN-04: AST-27. VIN-05: AST-55. VIN-06: AST-53. VIN-07: AST-57. LLM-01 a LLM-06: AST-33, AST-34, AST-37, AST-39, AST-40. LLM-07: AST-47. LLM-08 e LLM-09: AST-42, AST-43, AST-44. LLM-10: AST-47. RAG-01: AST-12, AST-22. RAG-02 a RAG-05: AST-18, AST-15, AST-19, AST-13. RAG-06: AST-21. RAG-07: AST-20. RAG-08: AST-11. RAG-09: AST-23, AST-48. EVAL-03 e EVAL-05: AST-60. A limitação "só L1–L3" do design antigo está superada pela AD-077 (guias L4).
