# Assistente de chat

`/assistant`: perguntas sobre regras, cartas e construção de decks, respondidas sobre a base de consulta.

## Modelo

Sem chave própria, as perguntas vão para o Ollama local (`ASSISTANT_OLLAMA_MODEL`, `qwen3:4b`), baixado por
`bin/ollama-pull`. Só em CPU a resposta leva minutos: em um Core Ultra 7 165U, 1,2 mil tokens de entrada
levaram 105 s e 4,1 mil levaram 480 s, com cerca de 7,5 GiB de memória para o contêiner com os dois modelos.

Com chave própria (Anthropic ou compatível com OpenAI), o administrador cadastra provedor e modelo em
`/admin/llm_providers` e o usuário registra a chave em `/assistant/credential`. A URL base é informada sem
o `/v1` final. As chamadas usam o protocolo de cada serviço; o provedor cobra o usuário.

## Chaves de criptografia

Sem as três variáveis abaixo (ou `active_record_encryption` nas credentials do Rails) o cadastro de chave é
recusado. Gere com `bin/rails db:encryption:init` e guarde fora do repositório.

- `ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY`
- `ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY`
- `ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT`

## Parâmetros

| Variável | Padrão |
| --- | --- |
| `ASSISTANT_OLLAMA_URL` | o de `KNOWLEDGE_OLLAMA_URL` |
| `ASSISTANT_OLLAMA_MODEL` | `qwen3:4b` |
| `ASSISTANT_OLLAMA_CONTEXT_LENGTH` | 8192 |
| `ASSISTANT_LOCAL_TIMEOUT_SECONDS` | 600 |
| `ASSISTANT_REMOTE_TIMEOUT_SECONDS` | 180 |
| `ASSISTANT_QUEUE_TIMEOUT_SECONDS` | 900 |
| `ASSISTANT_PENDING_GRACE_SECONDS` | 60 |
| `ASSISTANT_MAX_LLM_CALLS` | 2 |
| `ASSISTANT_MESSAGE_MAX_CHARS` | 2000 |
| `ASSISTANT_HISTORY_TURNS` | 4 |
| `ASSISTANT_LOCAL_CONTEXT_MAX_CHARS` | 6000 |
| `ASSISTANT_REMOTE_CONTEXT_MAX_CHARS` | 16000 |
| `ASSISTANT_LOCAL_MAX_OUTPUT_TOKENS` | 700 |
| `ASSISTANT_REMOTE_MAX_OUTPUT_TOKENS` | 16000 |
| `ASSISTANT_MAX_CHANGES` | 40 |
| `ASSISTANT_DAILY_LIMIT` | 30 |
| `ASSISTANT_LIMIT_TIME_ZONE` | America/Sao_Paulo |
| `ASSISTANT_RETENTION_DAYS` | 90 |
| `ASSISTANT_PURGE_SCHEDULE` | every day at 4am |

As perguntas rodam na fila `assistant`, com um worker próprio de uma thread.

## Avaliação

`bin/ci` roda o golden set de `db/knowledge/conversation_golden_set.yml` com respostas roteirizadas.
`bin/rails assistant:evaluate` roda o mesmo conjunto no provedor real, grava o resultado em
`storage/assistant_evaluation.json` e lista o que piorou. `USERNAME_TO_EVALUATE` usa a chave desse usuário.

- fidelidade: parte das afirmações mostradas que se apoia em um trecho entregue ao modelo;
- cobertura de citação: parte das perguntas que exigem fonte e saíram com ao menos uma.
