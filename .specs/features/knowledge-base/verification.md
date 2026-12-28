# Knowledge Base (I4) verification

verified_sha: 0c916215264a29fd9bc5df8fd7599334109dab48
fix_pass_sha: 3a012fd7aa2d78bbf7a4e76613545297251c6ef5
**Verdict**: FAIL
**Proofs**: `proofs.md` at 50e6704
**Verifier**: independent sub-agent (author != verifier)

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| `knowledge:index` concorrente com uma ingestão desfaz ou derruba a ingestão (KNW-04, KNW-16). O índice usa a chave `corpus`, mas também sincroniza os documentos: parte de um retrato antigo dos trechos e termina com `scope.pending.delete_all` | (a) modelo trocado, edição NEW ingerida enquanto o índice embeda o documento: as duas execuções `succeeded` e os 20 trechos atuais voltam a ser `v3 OLD` (esperado NEW). (b) mesmo modelo, índice durante o segundo lote da ingestão: os trechos em staging são apagados e a ingestão falha com `KeyError` em `sync.rb:58` (pela transação da publicação, a edição anterior permanece) | lock por documento, tomado pelo índice e pela ingestão, cobrindo o retrato dos publicados, o embedding e a publicação | 3a012fd |
| A guarda de truncamento aceita arquivo com menos de 80% das seções quando há caminhos de seção repetidos (KNW-11, N6): compara as seções lidas, com repetição, contra `distinct.count(:section)`. Depende de subtítulos repetidos sob o mesmo pai no documento | publicado: 10 seções, 3 caminhos distintos (8 "Example" sob "1. A"). Arquivo com as 4 primeiras (4/10): `succeeded`, 4 trechos atuais, 6 retirados (esperado: recusa e 10 mantidos) | contar as seções publicadas pelo slug da referência (`split_part(reference, ':', 2)` distinto), não por `section` | 3a012fd |
| Pergunta de regra com TWDA pedido devolve só decks e omite o trecho oficial que casa (KNW-06, N3): a partição L1/L2 roda depois do corte de `KNOWLEDGE_CANDIDATES` por lista. Exige `intent: :rules` com `include_twda: true` e mais de 40 decks à frente nas duas listas | 1 trecho L1 do Rulebook que casa "torpor" e 200 decks com o texto da consulta: 8 hits, todos L3, o L1 ausente (esperado L1 acima de todo L3) | quando `intent == :rules`, buscar os candidatos oficiais em separado antes da fusão | 3a012fd |

## Notes

- Colisão de slug: seções "Foo", "Foo" e "Foo 2" geram duas vezes a referência `foo-2`; a ingestão falha com `RecordNotUnique` (sondado). O índice publicado é mantido.
- `KNOWLEDGE_OLLAMA_URL` inválida não volta ao padrão, como diz o KNW-12 (`Settings.from_env` devolve "not a url", sondado); a busca apenas degrada.
- Não sondado: `RunJob#perform` retorna se a execução não está `queued`, mas `ImportRun#start!` aceita `running` para reentrega; um job reentregue fica parado até o reaper.
- Não sondado: execução de conhecimento na fila por mais de 30 min sem heartbeat é marcada como interrompida pelo reaper.
- Não sondado: `Sync#publish` não atualiza `source_id` nem `language` de trecho com texto inalterado.
- Não sondado: `Corpus#deck_text` pode passar o limite quando o cabeçalho sozinho o excede, ou sobra menos de 3 caracteres para o comentário.
- Não sondado: arquivo existente sem permissão de leitura estoura em `ImportRun.digest` antes de criar a execução; o índice fica intacto.
- Não sondado: `config/database.yml` interpola `PGPASSWORD` sem aspas; senha com caracteres especiais de YAML quebraria a aplicação na stack.
