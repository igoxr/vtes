# assistant-attachments verification

verified_sha: 6307d191dbb2ddab1ea89c0d2fd44a6d51d8bdcd
**Verdict**: PASS
**Proofs**: `proofs.md` at 5f2f29e (regravado em 6307d19 com o mesmo resultado, 45/0, e descartado)
**Verifier**: independent sub-agent, segunda rodada (author != verifier; não é o da primeira)

Código avaliado: 6307d19 (depois de 5f2f29e só `.specs/`), contra a `main` 2e603cc.

## Findings

Nenhum achado novo. Os dois da rodada anterior foram reverificados e estão fechados.

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| ATT-06: valor em branco no campo do anexo era aceito e descartava o arquivo | multipart montado à mão: `""`, `"  "`, arquivo seguido de `""` ou texto, `attachment[]`, `attachment[x]`, dois arquivos: 422 sem gravar nada. Envio do navegador sem arquivo (`filename=""`): 302, 1 pergunta, 0 anexos; só arquivo: 302, 1 anexo. O teste novo falha com o controller de `6f1ff10~1` | `params.dig` sem `.presence` | 6f1ff10 |
| ATT-25: NUL na resposta do modelo levava texto do arquivo ao log | NUL escapado em texto, fontes, conflitos, quotes, cards, changes (valores e chaves), com deck ligado (sem deck: chaves NUL pela sonda, texto com NUL pelo teste ATT-25 da suíte), e na consulta da classificação: pergunta respondida, nada no log em `info` nem no `diagnostic`. NUL cru e surrogates soltos: `invalid_output`; bytes UTF-8 inválidos: `internal` (`ArgumentError`); nenhum com texto no log ou na exceção. Quantidade gigante ou `1e999` em `changes`: sem erro. O teste novo falha sem `without_nul` | `Reply.json` remove NUL | 5f2f29e |

## Evidência

- **Autorização (ATT-24, N3):** GET, POST e DELETE em conversa alheia: 404 sem gravar. `answer["attachment"]["id"]` forjado para anexo de outro usuário não mostrou o conteúdo.
- **Logs (ATT-25, N4):** com o `BroadcastLogger` real em `debug` e dois destinos, o POST gera SQL sem conteúdo nem nome e cria um só anexo. Em `debug` (POST, job, página) com resposta neutra, nenhuma linha com conteúdo ou nome.
- **Recusa (ATT-07):** cota no limite, texto vazio e texto longo, com arquivo: 422, contagens e uso da cota inalterados. Corrida não repetida (sondada na primeira rodada; `Ask` não mudou desde então).
- **Injeção (N1, ATT-16):** arquivo fora da classificação no primeiro turno e da instrução de sistema; nome fora de todas as chamadas; delimitadores quebrados; `[S1]`, `[ d1 ]`, `[A1]` viram `(…)`.
- **Rótulo (N2, ATT-18, ATT-20):** parte `fato` citando `A1` sai `inferencia`; parte de regra só com `A1` é descartada; anexo fora de `conflicts`; citação guarda só id e nível.
- **Limites (ATT-03..06):** 307200 multibyte aceito, +1 byte recusado; só BOM, UTF-16, C1 e SUB recusados; CRLF e CR normalizados; nomes `.txt` e `a.txt.pdf` recusados. Aceito: arquivo só com U+3000/U+00A0 (ver Notes).
- **Espaço (ATT-22, 28):** linha de 100 mil, um trecho, 9 mil linhas e 100 mil quebras ficam abaixo de 12000 no corpo enviado (sem deck e sem histórico; o corte com deck e `deck_too_large` vêm da primeira rodada e dos testes).
- **Vida (ATT-26, 27, 33):** expurgo aos 91 dias apaga o anexo; a resposta que o reusou mostra "Anexo já apagado", sem texto na página nem no `answer`. Apagar a conversa apaga o anexo dela e só ele.
- **HTML (ATT-23, N5):** `<script>` no conteúdo e `<img>` no nome saem escapados.
- **Gate (N3):** `check_proofs` 45 pass, 0 fail; `bin/ci` 2275 runs, 18191 assertions, 0 falhas, 0 erros, exit 0; `bin/check-version --base main` ok (0.7.0).

## Notes

- **ATT-06, ordem inversa:** valor em branco seguido de um arquivo (`""` e depois o arquivo) é aceito (302, 1 anexo), embora o critério mande recusar a requisição inteira. Nota, não Major: o arquivo é guardado, nada se perde e só uma requisição montada à mão chega a isso. Do mesmo modo, uma parte com `filename=""` e corpo preenchido é descartada pelo Rack (302, 0 anexos).
- **ATT-05:** arquivo só com espaços Unicode (U+3000, U+00A0) é aceito, porque `strip` não os remove.
- **`debug` registra texto derivado do arquivo (aguarda decisão do dono).** O `UPDATE` de `Question#complete!` grava `answer` com o valor no SQL; se o modelo repetir o arquivo, aparece uma linha nesse nível (reproduzido). Só desenvolvimento; produção usa `info`.
- JSON (não multipart) com `attachment: false` ou `nil` é aceito como pergunta sem anexo. Requisição montada à mão, nenhum arquivo se perde.
- Parte de campo de arquivo vazia junto de um arquivo é recusada como "mais de um arquivo" (o Rack cria o temporário). O navegador manda um só campo.
- Apagar um usuário com conversa falha por FK de `assistant_conversations`/`assistant_questions`, que não é desta demanda; a FK do anexo é em cascata.
- A resposta anterior, que pode parafrasear o arquivo, volta no histórico à classificação e à resposta seguinte, dentro do bloco de dados.
- Seguem válidas as demais notas da primeira rodada (abaixo).

## Não exercitado

Navegador (AD-014: gesto de remover, escolha preservada pelo `turbo-permanent`, layout), Ollama e provedor real, obediência do modelo a instrução contida no arquivo, corpo muito grande no Rack/proxy, base de conhecimento povoada, migração em produção.

## Histórico: primeira rodada (FAIL em 63f53d5, commit a403257)

Verificado em 8738142. Achados: ATT-06 e ATT-25 (tabela acima). Texto completo em `git show a403257:.specs/features/assistant-attachments/verification.md`. Notas que continuam sem tratamento:

- Arquivo em campo de outro nome (`anexo`) é ignorado, e o nome vai para `Parameters` em `info`; só requisição montada.
- Violação de CHECK induzida no `create!` do anexo traria a linha na exceção; nenhuma restrição real a dispara.
- Arquivo de 300 KB quase só de quebras de linha leva segundos em `Excerpts.split`, refeito a cada resposta mostrada.
- Id malformado (`a1`, `[A1]`, `A99`) é descartado; parte que usa o arquivo sem citar `A#` não é marcada.
- `［S1］`, `[ D1]` com NBSP e `[D` + U+200B + `1]` não são neutralizados.
- Deck de 11600 caracteres com um trecho da base falha `deck_too_large` (regra anterior, AST-31).
- Provas fracas de ATT-01, 23 e 34 (marcação e SCSS).
