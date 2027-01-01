# Anexos no assistente Tasks

**Approved**: 2026-12-31 - user: "aprovo as 9 fatias e incluir o botão de remover"

**Slice gate**: `bin/rails test test/models/assistant test/controllers/assistant test/integration/assistant_attachments_test.rb`
**Run all**: `bin/rails test test/models/assistant test/controllers/assistant test/integration/assistant_attachments_test.rb -v | sed -E 's/#test_/# /'`
**Build**: `bin/rails dartsass:build; bin/rubocop; bin/bundler-audit; bin/importmap audit; bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error; bin/rails test; env RAILS_ENV=test bin/rails db:seed:replant`

Cada requisito tem ao menos um teste cujo nome começa pelo ID. `<m>` é `test/models/assistant`, `<c>` é `test/controllers/assistant`, `<i>` é `test/integration/assistant_attachments_test.rb`.

## Slices

- [x] **S1** Anexar um .txt, guardar e ver o nome na pergunta - ATT-01, ATT-02, ATT-08, ATT-09, ATT-34
  Where: migração `create_assistant_attachments` (só dev e teste), `db/schema.rb`, `attachment.rb`, `upload.rb` (caminho feliz, nome saneado, normalização), `ask.rb`, `assistant_questions_controller.rb`, `_form`, `_question`, `assistant_controller.js`, `_components.scss`, `IconComponent` (clipe, se faltar), locales.
  Tests: `<c>/attachments_test.rb` (01, 02, 09, 34), `<m>/upload_test.rb` (02, 08), `<i>` criado aqui com o caminho ponta a ponta (02)
  Gate also runs: `bin/rails test test/integration/layout_0_6_3_assistant_test.rb`
  Commit: `feat(assistant): anexar um arquivo de texto à pergunta`
- [x] **S2** Apagar junto e não vazar - ATT-15, ATT-25, ATT-26, ATT-27
  Where: `filter_parameter_logging.rb`, `ask.rb` (`logger.silence`), `question.rb`.
  Tests: `<m>/attachment_test.rb` (15, 26, 27), `<i>` (25: log em debug e args do job; o `diagnostic` é provado na S5)
  Commit: `feat(assistant): anexo some com a conversa e fica fora dos logs`
- [x] **S3** Recusas de arquivo - ATT-03, ATT-04, ATT-05, ATT-06
  Where: `upload.rb`, controller (`rack.tempfiles`), locales.
  Tests: `<m>/upload_test.rb` (03, 04 no limite e um byte acima, 05 com NUL, Latin-1, vazio, nome com NUL), `<c>/attachments_test.rb` (06 com array e nome repetido)
  Commit: `feat(assistant): recusar anexo de tipo, tamanho ou codificação inválidos`
- [x] **S4** Recusa sem efeito e texto obrigatório - ATT-07, ATT-10
  Where: controller, `ask.rb`, `assistant_controller.js`.
  Tests: `<c>/attachments_test.rb` (07: arquivo, cota, pendente, provedor; 10)
  Commit: `feat(assistant): recusa de pergunta com anexo não consome cota`
- [x] **S5** O modelo lê os trechos - ATT-11, ATT-13, ATT-16, ATT-17
  Where: `excerpts.rb`, `evidence.rb`, `context.rb`, `answerer.rb`, `prompts.rb`.
  Tests: `<m>/excerpts_test.rb` (11, 13), `<m>/context_test.rb` (16 com delimitador e rótulo forjado, 17), `<i>` (25: `diagnostic` e log depois do `Answerer`, em sucesso e em falha)
  Commit: `feat(assistant): enviar trechos do anexo ao modelo`
- [x] **S6** Busca por palavras e espaço de leitura - ATT-12, ATT-14, ATT-22, ATT-28
  Where: `excerpts.rb`, `context.rb`, `settings.rb`, `config/deploy.yml`.
  Tests: `<m>/excerpts_test.rb` (12, 14), `<m>/context_test.rb` (22, 28), `<m>/limits_test.rb` (22)
  Commit: `feat(assistant): escolher trechos por palavras dentro do limite de leitura`
- [x] **S7** O que o anexo pode sustentar, cota e proposta - ATT-18, ATT-19, ATT-20, ATT-21
  Where: `guard.rb`, `answerer.rb`.
  Tests: `<m>/guard_test.rb` (18 com `[D1, A3]` e em conflito, 20), `<c>/attachments_test.rb` (19, 21)
  Commit: `feat(assistant): anexo sustenta fato da partida e nunca regra`
- [x] **S8** Perguntas seguintes, base vazia e isolamento - ATT-24, ATT-29, ATT-32
  Where: `answerer.rb`.
  Tests: `<i>` (24, 29, 32 com intenção desconhecida e com pergunta de regra)
  Commit: `feat(assistant): reusar o anexo mais recente da conversa`
- [x] **S9** Mostrar o que foi lido e avisar da chave própria - ATT-23, ATT-30, ATT-31, ATT-33
  Where: `_answer`, `_attachment_excerpts`, `assistant_helper.rb`, `assistant_page.rb`, `_form`, `_components.scss`, locales.
  Tests: `<c>/attachments_test.rb` (23 com `<script>` e linhas, 30 também em recusa, 31, 33 com anexo apagado)
  Gate also runs: `bin/rails test test/integration/layout_0_6_3_assistant_test.rb`
  Commit: `feat(assistant): mostrar os trechos lidos do anexo`

## Fechamento

Versão 0.7.0 (MINOR), definida pelo coordenador. Não entra em nenhuma fatia: `VERSION` e `CHANGELOG.md` mudam no fechamento, depois do rebase, com `bin/bump minor` e `bin/check-version --base main` (AD-064, `docs/versioning.md`). Migração em produção e backup só com aprovação do dono.

## Checks

**C1** - O composer com o controle de anexar, nome escolhido e foco visível, em tela larga e estreita (ATT-01)
Proof: walk - visita no navegador, banco descartável
**C2** - A escolha do arquivo sobrevive à atualização da página quando a resposta chega, some após envio ou recusa e não passa para outra conversa (ATT-07)
Proof: walk - visita no navegador, banco descartável
**C3** - Trechos com quebras de linha preservadas na tela (ATT-23)
Proof: walk - visita no navegador, banco descartável

**C4** - O botão "Remover" aparece ao escolher o arquivo, limpa a escolha sem enviar e mantém o texto (ATT-34)
Proof: walk - visita no navegador, banco descartável

## Handoff

**Settled mid-build:** o botão de remover entrou antes da S1 (ATT-34). Depois das fatias, Q11 revisada: "Rotular como Inferência, com fonte "Seu anexo" e aviso de leitura parcial; Fato só para o que o código confere" (ATT-20); teste na 3100: "Não, seguir direto para o fechamento 0.7.0 e o Verifier".
**Dispatched:** plan review (retornou: review.md, 4 achados corrigidos)
**Walked:** 2026-12-31, Chrome headless, banco descartável `vtes_walk_att`, login de um usuário criado por `runner`, `qwen3:4b` local, sem base de conhecimento. Anexar: botão com anel de foco, nome e "Remover" aparecem; remover limpa e mantém o texto; `.pdf` recusado limpa a escolha e pede de novo (ATT-07, C4). Enviar: campo e escolha limpos, nome e tamanho sob a pergunta; escolha feita enquanto a resposta não chegava sobreviveu à atualização e não passou para outra conversa (C2). Responder: "10 de 23 trechos" com quebras de linha preservadas (C3); a resposta levou 438 s. Larguras 1366 e 390: achado o composer em três linhas, corrigido e refotografado (C1).
