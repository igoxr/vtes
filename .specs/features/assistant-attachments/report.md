# Relatório da execução (item 88), 2026-12-31

## Resultado final
- `check_proofs.py`: 45 pass, 0 fail (ATT-01..34 e C1..C4).
- `bin/ci` (N3): passou; 2269 runs, 18142 assertions, 0 falhas, 0 erros; rubocop, brakeman, auditorias, Sass e seeds verdes.
- `validate_tasks --execute`: 0 erros (antes da S1 e depois da S9). `validate_spec`/`validate_tasks --strict`: 0 erros.

## Por fatia
| Fatia | Gate ao fechar | Observação |
| --- | --- | --- |
| S1 anexar e ver | 128 runs, 0 falhas | ATT-01, 02, 08, 09, 34 |
| S2 apagar e não vazar | 100 runs, 0 falhas | só ATT-25 falhou antes; 15, 26 e 27 já passavam com a migração da S1 |
| S3 recusas de arquivo | 108 runs, 0 falhas | ATT-03..06 |
| S4 recusa sem efeito | 111 runs, 0 falhas | ATT-07, 10 |
| S5 modelo lê trechos | 118 runs, 0 falhas | ATT-11, 13, 16, 17 |
| S6 busca e espaço | 125 runs, 0 falhas | ATT-12, 14, 22, 28 |
| S7 o que o anexo sustenta | 130 runs, 0 falhas | ATT-18..21; 19 e 21 já passavam antes |
| S8 seguintes e isolamento | 134 runs, 0 falhas | ATT-24, 29, 32; 24 já passava |
| S9 mostrar o lido | 172 runs, 0 falhas | ATT-23, 30, 31, 33 |

A contagem sem `layout_0_6_3_assistant_test.rb` vale para S2 a S8.

## Arquivos por commit
### ffb454e feat(assistant): anexar um arquivo de texto à pergunta
- app/assets/icons/paperclip.svg
- app/assets/stylesheets/_components.scss
- app/controllers/assistant_questions_controller.rb
- app/controllers/concerns/assistant_page.rb
- app/javascript/controllers/assistant_controller.js
- app/models/assistant/ask.rb
- app/models/assistant/attachment.rb
- app/models/assistant/question.rb
- app/models/assistant/upload.rb
- app/views/assistant_conversations/_form.html.erb
- app/views/assistant_conversations/_question.html.erb
- config/locales/pt-BR.yml
- db/migrate/20261231000000_create_assistant_attachments.rb
- db/schema.rb
- test/controllers/assistant/attachments_test.rb
- test/integration/assistant_attachments_test.rb
- test/models/assistant/upload_test.rb
- test/test_helpers/assistant_helper.rb
### 39678e3 feat(assistant): anexo some com a conversa e fica fora dos logs
- app/models/assistant/ask.rb
- config/initializers/filter_parameter_logging.rb
- test/integration/assistant_attachments_test.rb
- test/models/assistant/attachment_test.rb
### a63e68a feat(assistant): recusar anexo de tipo, tamanho ou codificação inválidos
- app/controllers/assistant_questions_controller.rb
- app/models/assistant/ask.rb
- app/models/assistant/upload.rb
- config/locales/pt-BR.yml
- test/controllers/assistant/attachments_test.rb
- test/models/assistant/upload_test.rb
### d287c91 feat(assistant): recusa de pergunta com anexo não consome cota
- app/controllers/assistant_questions_controller.rb
- app/javascript/controllers/assistant_controller.js
- config/locales/pt-BR.yml
- test/controllers/assistant/attachments_test.rb
### e86ad96 feat(assistant): enviar trechos do anexo ao modelo
- app/models/assistant/answerer.rb
- app/models/assistant/context.rb
- app/models/assistant/evidence.rb
- app/models/assistant/excerpts.rb
- app/models/assistant/prompts.rb
- test/integration/assistant_attachments_test.rb
- test/models/assistant/context_test.rb
- test/models/assistant/excerpts_test.rb
### 472a912 feat(assistant): escolher trechos por palavras dentro do limite de leitura
- app/models/assistant/context.rb
- app/models/assistant/excerpts.rb
- app/models/assistant/settings.rb
- config/deploy.yml
- test/models/assistant/context_test.rb
- test/models/assistant/excerpts_test.rb
- test/models/assistant/limits_test.rb
### df77f0c feat(assistant): anexo sustenta fato da partida e nunca regra
- app/helpers/assistant_helper.rb
- app/models/assistant/guard.rb
- test/controllers/assistant/attachments_test.rb
- test/models/assistant/guard_test.rb
### f9b52c5 feat(assistant): reusar o anexo mais recente da conversa
- app/models/assistant/answerer.rb
- test/integration/assistant_attachments_test.rb
### 2e58ee4 feat(assistant): mostrar os trechos lidos do anexo
- app/assets/stylesheets/_components.scss
- app/controllers/concerns/assistant_page.rb
- app/models/assistant/excerpts.rb
- app/views/assistant_conversations/_answer.html.erb
- app/views/assistant_conversations/_attachment_excerpts.html.erb
- app/views/assistant_conversations/_form.html.erb
- config/locales/pt-BR.yml
- test/controllers/assistant/attachments_test.rb
- test/models/assistant/excerpts_test.rb
### 734e2db fix(assistant): usar ícone existente no controle de anexar
- app/assets/icons/paperclip.svg
- app/views/assistant_conversations/_form.html.erb
- app/views/assistant_conversations/_question.html.erb
### 0e9494e fix(assistant): manter anexar, campo e enviar na mesma linha
- app/assets/stylesheets/_components.scss
- test/controllers/assistant/attachments_test.rb
### 11d5602 fix(assistant): não contar trechos quando o modelo não é chamado
- app/models/assistant/answerer.rb
- test/integration/assistant_attachments_test.rb

## Correções depois das fatias
- Ícone novo de clipe removido (DESIGN.md proíbe adicionar ícone); o controle usa `upload`.
- Composer quebrava em três linhas; achado só no navegador.
- `diagnostic` contava trechos como enviados quando o modelo não era chamado.

## Caminhada (Chrome headless, banco descartável já apagado, `qwen3:4b` local)
Anexar, remover, recusa de `.pdf`, envio, escolha preservada quando a resposta chega, trechos com quebras de linha, larguras 1366 e 390: ok.

## Não rodou
Verifier independente, bump 0.7.0, CHANGELOG, migração em produção, push, PR, merge, tag. Caminhada sem base de conhecimento, sem deck ligado e sem chave própria; o relato real do dono não foi usado.

## Riscos
1. **O modelo afirmou um fato falso, rotulado "fato".** Na caminhada respondeu "18 turnos sem ação em 380 turnos (4,7% de ações)"; o arquivo sintético tinha 399 turnos, 266 sem ação. É o que ATT-20 (Q11) manda exibir. Recomendo rever Q11 com o dono.
2. Essa resposta levou 438 s na CPU desta máquina, contra o prazo de 600 s.
3. Pergunta classificada como regra ("houve bloqueio?"), sem nada na base, é recusada sem ler o anexo (ATT-32 como aprovado).
4. O gesto do botão "Remover" e a preservação da escolha só têm prova no navegador, não em teste automatizado (AD-014).

## Ambiente
`.bundle/config` e `vendor/bundle` foram copiados para o worktree (ignorados pelo git); sem eles o teste BSD-48 falha.

## Fase 3 (2026-12-31)
- Q11 revisada: parte que cita o anexo sai como "Inferência", com "Seu anexo" e a contagem de leitura; nenhum "Fato" vem do anexo. Substitui o risco 1 acima: uma contagem falsa ainda pode aparecer, agora rotulada como inferência.
- Versão 0.7.0, CHANGELOG, AD-084..086; `bin/check-version --base main`: ok.
- Gate: `validate_spec` e `validate_tasks --strict` 0 erros; `check_proofs` 45 pass, 0 fail; `bin/ci` 2272 runs, 18158 assertions, 0 falhas, 0 erros, exit 0.
- Falta o Verifier independente (`verifier-request.md`). A caminhada no navegador não foi repetida depois da mudança do rótulo.

## Correções do Verifier (2026-12-31)
`verification.md` deu FAIL em 63f53d5 com 2 achados; ambos corrigidos, sem nova verificação.

| Achado | Commit | Teste | Antes → depois |
| --- | --- | --- | --- |
| ATT-06: valor em branco no campo do anexo descartava o arquivo | 6f1ff10 | `ATT-06 refuses a blank value...` (e `...empty file field`, guarda do envio sem arquivo) | 302 → 422, nada gravado, pede o arquivo de novo |
| ATT-25: NUL na resposta do modelo levava texto ao log | 5f2f29e | `ATT-25 a NUL in the model's reply...` | erro do PostgreSQL → respondida, sem texto no log em `info` |

- ATT-06: a recusa também passou a pedir o arquivo de novo quando o valor é em branco (ATT-07).
- ATT-25: a limpeza fica em `Reply.json`, usado por `Reply.parse` e pela classificação (`query`).
- Gate em 5f2f29e: `bin/ci` 2275 runs, 18191 assertions, 0 falhas, 0 erros, exit 0; `check_proofs` 45 pass, 0 fail; `bin/check-version --base main` ok.
- Em aberto, decisão do dono: em `debug`, `Question#complete!` grava no SQL texto derivado do arquivo (não alterado). As demais notas do Verifier não foram tratadas.

## Log em `debug` e migração (2026-12-31, Q21)
Substitui o item "Em aberto" acima. Commit 11350d2; não passou por verificação independente (`verification.md` cobre o código anterior).

- `Question#complete!` e `#fail!` gravam sem a linha de SQL em `debug` (`Question.without_sql_log`, silêncio até `info`; avisos e erros seguem).
- `Guard` e `Proposal` também: a busca das cartas citadas pela resposta imprimia os nomes escritos pelo modelo.
- Testes `ATT-25 debug ...` (2): vermelhos antes, verdes depois.
- Migração `20261231000000_create_assistant_attachments` versionada e `db/schema.rb` com a tabela, índices e 3 FKs: vão no PR. Não rodou em produção.
- Gate em 11350d2: `bin/ci` 2277 runs, 18201 assertions, 0 falhas, 0 erros, exit 0; `check_proofs` 45 pass, 0 fail; `bin/check-version --base main` ok. CHANGELOG sem entrada: nada muda para quem usa.
- Risco que resta: a consulta reescrita pelo modelo ainda aparece em `debug` nos SELECTs da busca e, num turno seguinte, pode repetir trecho do arquivo (`HybridSearch` não alterado).

