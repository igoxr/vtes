# assistant-attachments verification

verified_sha: 87381425036531f2ba4192678c0d6b1e950b331d
**Verdict**: FAIL
**Proofs**: `proofs.md` at 63f53d5
**Verifier**: independent sub-agent (author != verifier)

Código avaliado: 63f53d5 (`8738142` só acrescenta `.specs/`), contra a `main` 2e603cc.

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| ATT-06: valor que não é arquivo, em branco, no campo do anexo é aceito; depois de uma parte com arquivo, o arquivo é descartado em silêncio | POST multipart em `assistant_questions_path`: arquivo e depois `question[attachment]=""` (ou `"  "`): 302, 1 pergunta, 0 anexos; só `"   "`: 302, pergunta criada (esperado: requisição recusada, nada gravado). Só requisição montada à mão chega a isso: o campo vazio do navegador (`filename=""`) nem entra em `params` | em `AssistantQuestionsController#create`, trocar `params.dig(:question, :attachment).presence` por sem `.presence`, deixando `Upload.read` recusar qualquer valor presente | |
| ATT-25/N4: texto do arquivo vai ao log em `error` quando a resposta do modelo traz `\u0000` | `perform_now` com parte `"ZZCONT\u0000fim"` citando `A1`: `ActiveRecord::StatementInvalid` (`PG::UntranslatableCharacter`) relançado, mensagem e log em nível `info` trazem `CONTEXT: JSON data ... "text":"ZZCONT...`; a pergunta falha como `internal` (esperado: nenhum texto no log). O texto é o do modelo repetindo o arquivo, e o gatilho exige o modelo emitir um NUL: improvável | remover `\u0000` dos textos em `Reply.parse` (o caminho do erro já existia para qualquer resposta antes dos anexos) | |

## Evidência

- **Autorização (ATT-24, N3):** GET, POST com `conversation_id` e com `deck_id` alheios e DELETE deram 404, sem gravar nada. `answer["attachment"]["id"]` forjado para anexo de outro usuário não mostrou o conteúdo.
- **Logs (ATT-25, N4):** em `info`, nenhuma linha com conteúdo ou nome (POST, job, página, pergunta seguinte, exclusão). Em `debug`, com resposta do modelo neutra, nenhuma ocorrência (ver a primeira nota).
- **Recusa e corrida (ATT-07):** duas threads com conexões reais: uma aceita, outra `:pending`; 1 pergunta, 1 anexo, 1 conversa, 1 unidade de cota. Com arquivo e cota no limite, pergunta pendente ou erro de provedor: 422, contagens e cota inalteradas.
- **Espaço (ATT-22, 28):** relato longo com deck de 0, 5000 e 10000 caracteres fica dentro de 12000 (histórico/trechos da base cortados, `reduced`); chave própria dentro de 16000; arquivo de um trecho e de uma linha longa ok; com deck de 10900 ou mais a pergunta falha `deck_too_large` e devolve a cota.
- **Injeção (N1, ATT-16):** delimitadores do arquivo, da pergunta e do histórico são quebrados; `[S1]` vira `(S1)`; arquivo e nome fora da instrução de sistema e da classificação no primeiro turno; nome fora de todas as chamadas.
- **Rótulo (N2, ATT-18, ATT-20):** parte que cita `A1`, sozinho ou com `S`/`D`, em `general_strategy`, `rules_question` e `unknown`, sai como `inferencia`; nenhum `fato` vem do anexo; anexo fora de `conflicts`.
- **Limites (ATT-03..06):** 307200 aceito e 307201 recusado, também em multibyte; só BOM, NUL, UTF-16 e ESC recusados; CRLF e CR normalizados; ZWJ e hífen suave aceitos.
- **Vida do anexo (ATT-26, 27, 33):** após o expurgo da pergunta com o arquivo, a resposta que o reusou mostra "Anexo já apagado", continua "Inferência", sem texto do arquivo na página nem no `answer`.
- **Provas que já passavam antes da fatia:** com o mecanismo retirado por monkeypatch (ou FK removida na transação do teste), os testes de ATT-19, 21, 24 (escopo do `Answerer` e escopo das conversas), 26 e 27 falham. ATT-15 falha quando um `after_perform` grava o texto do anexo em `Knowledge::Chunk`.
- **Gate (N3):** `check_proofs.py` 45 pass, 0 fail em 8738142 (o `proofs.md` regravado foi descartado); `bin/ci` 2272 runs, 0 falhas; `bin/check-version --base main` ok (0.7.0); `validate_spec`/`validate_tasks --strict` 0 erros.

## Notes

- **`debug` registra texto derivado do arquivo.** O `update_all` de `Question#complete!` grava `answer` e `search_query` com o valor no SQL; se o modelo repetir trecho do arquivo, ele aparece nesse nível, e a consulta reescrita do turno seguinte também vai para os SELECTs da busca. O conteúdo bruto e o nome não aparecem. Produção registra em `info` (`RAILS_LOG_LEVEL`), mas o padrão de desenvolvimento é `debug`. Não contado como finding por exigir o nível de depuração; **decisão do dono**: N4 não abre exceção de nível, e o `Ask#attach` silencia o `debug` citando ATT-25. Silenciar o `complete!` resolve a gravação.
- Arquivo enviado em campo de outro nome (`anexo`) é ignorado sem aviso; como só `question.attachment` é filtrado, o nome vai para a linha `Parameters` em `info` (sondado). Não contado: o arquivo não vira anexo e só requisição montada chega a isso.
- Uma violação de CHECK (induzida) no `create!` do anexo levanta exceção cuja mensagem traz a linha, com o conteúdo. Não achei restrição real no esquema que a dispare.
- Arquivo de 300 KB quase só de quebras de linha: `Excerpts.split` leva 4,2 s (1,6 s alternando com `a`), e `load_excerpts` refaz o corte para cada resposta mostrada. Relato comum corta em centésimos de segundo.
- Id malformado (`a1`, `[A1]`, `A1 `, `A99`) é descartado: a parte sai como opinião sem "Seu anexo". Parte que usa o arquivo sem citar `A#` também não é marcada; o código não tem como detectar.
- `［S1］`, `[ D1]` com NBSP e `[D` + U+200B + `1]` não são neutralizados. Não viram citação nem fonte.
- Com o arquivo cabendo na reserva, um deck de 11600 caracteres e um trecho da base ainda falham `deck_too_large`, porque não sobra o mínimo de 500 para o trecho (regra anterior, AST-31).
- Arquivo chamado exatamente `.txt` é recusado por extensão.
- Provas fracas de ATT-01, 23 e 34 (marcação e SCSS, sem layout nem gesto) continuam como o pedido descreve.

## Não exercitado

Navegador (AD-014), Ollama e provedor real, obediência do modelo a instrução contida no arquivo, corpo de requisição muito grande no Rack/proxy, base de conhecimento povoada, migração em produção.
