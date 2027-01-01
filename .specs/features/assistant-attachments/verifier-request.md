# Pedido de verificação independente: anexos (item 88, 0.7.0)

Leia o diff contra a `main` (`git diff main -- . ':!.specs'`), `spec.md` (ATT-01..34, `## Must never`, `## Answers`) e `design.md`. Siga `references/validate.md` da skill `tlc-spec-driven`: uma sonda descartável em `HEAD` confirma cada suspeita; só comportamento Major confirmado é finding, o resto é nota. Não corrija nada. Escreva `verification.md`.

Código avaliado: `HEAD` 11350d2 (depois dele só mudam arquivos em `.specs/`). Gate registrado: `check_proofs` 45/0, `bin/ci` 2277 runs, 0 falhas.

## Rodada anterior
`verification.md` (FAIL em 63f53d5) trouxe 2 achados: ATT-06 (valor em branco descartava o arquivo; corrigido em 6f1ff10) e ATT-25 (NUL na resposta do modelo levava texto ao log; corrigido em 5f2f29e). Confira as duas correções e que o envio sem arquivo pelo navegador (`filename=""`) continua aceito. O log em `debug` foi fechado depois (Q21, commit 11350d2): confira que o texto da resposta não sai no SQL; a consulta reescrita nos SELECTs da busca segue aparecendo.

## Como rodar
Uma suíte por vez: `flock /tmp/vtes-test-db.lock`, banco do contêiner `vtes-db` em `127.0.0.1:5433` (`PGUSER=postgres`, senha lida de `docker inspect` dentro do comando, sem imprimir), `RAILS_ENV=test PARALLEL_WORKERS=2`; `bin/rails dartsass:build` antes. Sondas que escrevam só no banco de teste ou em um descartável.

## Onde sondar
1. **Autorização e propriedade** (ATT-24, N3): conversa, pergunta e anexo de outro usuário, inclusive `conversation_id` e `deck_id` trocados no POST; `load_excerpts` com `answer["attachment"]["id"]` de outra conversa; `Answerer#attachment` com pergunta de id menor ou maior.
2. **Vazamento em logs** (ATT-25, N4): log em `debug` inteiro, não só o POST. Em particular o `update_all` de `Question#complete!`, que grava `answer` (texto do modelo, que pode repetir o arquivo) com o valor embutido no SQL; erro de banco no `create!` do anexo; exceção no `AnswerJob`; nome do arquivo com e sem parâmetro reconhecido pelo `filter_parameters`. Produção registra em `info`.
3. **Recusa sem efeito** (ATT-07): cada motivo, mais corrida de duas requisições (índice de uma pendente por usuário) e cota no limite: nada de pergunta, anexo, conversa ou cota.
4. **Injeção pelo texto do anexo** (N1, N2, ATT-16, ATT-18): delimitadores, rótulos `[S1]`, `[D1]`, `[A1]` em variações (espaços, Unicode, `［S1］`, `(S1)`), instrução para propor mudança de deck ou para chamar algo de regra; nome do arquivo não pode chegar ao modelo; histórico que volta à classificação.
5. **Rótulo** (ATT-20): parte que usa o anexo sem citar `A#`; parte que cita anexo e fonte oficial; anexo apagado; quotes, cards e conflitos.
6. **Limites e codificação** (ATT-03..06): 307200 e 307201 bytes, multibyte no limite, BOM, CRLF, NUL, UTF-16, nome com `%00`, `%FF`, caminho, só extensão; duas partes de mesmo nome; parâmetro não-arquivo; corpo muito grande (o app só recusa depois de o Rack gravar em disco).
7. **Vida do anexo** (ATT-26, ATT-27, ATT-33): apagar a conversa pela tela, expurgo aos 90 dias com pergunta nova na mesma conversa, resposta posterior que usou anexo já apagado, deck apagado.
8. **Espaço de leitura** (ATT-22, ATT-28): deck grande, arquivo de uma linha longa, arquivo de um trecho, chave própria, `reduced`.

## Provas fracas, já conhecidas
- ATT-34: o teste confere só a marcação; o gesto é JavaScript e só foi visto no navegador (AD-014).
- ATT-23 (quebra de linha) e ATT-01 (composer numa linha): o teste casa a regra no SCSS, não o layout.
- ATT-07 na tela (limpar a escolha) e a preservação da escolha na atualização da página: só no navegador.
- ATT-25: troca os loggers de Rails, ActiveRecord, ActionController e ActiveJob; não cobre o proxy.
- ATT-21: o assert de tempo compara só com o limite configurado.
- ATT-15, 19, 21, 24, 26 e 27 já passavam quando a fatia deles começou (o comportamento veio de fatias anteriores ou do código existente): confira se o teste falha sem o mecanismo.
- ATT-12: a ordenação é tf-idf simples; não há teste em texto misto pt/en real.

## Não exercitado
Relato real do dono, deck ligado, base de conhecimento povoada, chave própria contra provedor real, migração em produção.
