# assistant-debug-query verification

**Verdict**: PASS
**Proofs**: bd71c82
Escopo: delta 0e4a3fe..bd71c82 (patch 0.7.1). Verifier independente, sem editar código.

## Findings

Nenhum.

## Evidência

Sonda descartável (fora da árvore, removida depois): `BroadcastLogger` com dois destinos em `debug`, `verbose_query_logs` ligado, 3 testes, 14 asserções, 0 falhas.

- **Job (ATT-25):** consulta com nome de carta, número de seção e o texto do anexo, em `rules_question`, `tournament_analysis` e `general_strategy` (esta com falha na geração). A busca rodou com a consulta no SQL (1 ou 2 SELECTs full-text) e o log inteiro do job teve 0 ocorrências nos dois destinos. Depois do job o SQL volta a ser registrado.
- **Controle:** sem o silêncio só na busca, a sonda acha 6 ocorrências por destino.
- **Mesmo resultado:** `retrieved` do job (ids e scores) igual à busca direta nas duas perguntas respondidas. Dentro e fora do silêncio: ids, scores, ranks e `degraded` iguais, também com o embedding fora do ar. `InvalidQuery` continua propagando e o nível volta a `debug`.
- **Fora do job:** `hybrid_search.rb` não mudou; a busca direta continua registrando seu SQL (3 ocorrências por destino).
- **Versão:** `VERSION` 0.7.1; `bin/check-version --base main` e `--base origin/main` ok. CHANGELOG 0.7.1 só diz "Melhorada a privacidade dos arquivos anexados no assistente".
- **Tag:** `## 0.7.0 - 2027-01-01 16:11` bate com a tag `v0.7.0` (16:11:59 -0300). A tag anotada e74e8a8 aponta para 0e4a3fe, igual no local e no remoto.
- **Gate (N3):** `bin/ci` exit 0, 2278 runs, 18206 assertions, 0 falhas, 0 erros, 0 skips; rubocop 587 arquivos sem ofensas; brakeman 0 avisos. `check_proofs` 8 pass, 0 fail.

## Notes

- Buscas fora do job (avaliação de recuperação) seguem registrando a consulta em `debug`; ali ela não vem de anexo.
- A `main` local está 34 commits atrás de `origin/main`.

## Não exercitado

Servidor real, provedor e Ollama reais, erro de banco dentro da busca (a mensagem da exceção não passa pelo silêncio), log do próprio PostgreSQL, produção.
