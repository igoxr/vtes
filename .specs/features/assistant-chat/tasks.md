# Assistant Chat Tasks

**Approved**: 2026-12-29 - user: "Siga: DESIGN, TASKS, EXECUTE por fatia, bin/ci verde (gate com vtes-db no ar; bundle install antes), Verifier independente, rotina de versão 0.6.0 (CHANGELOG sem data, texto neutro)." (instrução transmitida pelo coordenador; as fatias não foram revisadas pelo dono à parte)
**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v test/models/assistant test/models/ai test/jobs/assistant test/controllers/assistant test/controllers/admin/llm_test.rb | sed "s/#test_/# /"`
**Build**: `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

## Slices

- [x] **S1** Perguntar e ver a resposta, com o adaptador falso - AST-01, AST-02, AST-03, AST-04, AST-05, AST-06, AST-07, AST-08, AST-09, AST-10, AST-55, AST-58
  Where: migração, `app/models/assistant/`, `app/models/ai/chat*`, job, controllers e views de conversa
- [x] **S2** Respostas fundamentadas e guardas - AST-11, AST-12, AST-13, AST-14, AST-15, AST-16, AST-17, AST-18, AST-19, AST-20, AST-21, AST-22, AST-23, AST-24, AST-32
- [x] **S3** Contexto do deck - AST-25, AST-26, AST-27, AST-28, AST-29, AST-30, AST-31
- [x] **S4** Propor e aplicar - AST-61, AST-62, AST-63, AST-64, AST-65, AST-66, AST-67, AST-68
- [x] **S5** Provedores, chave própria e telas admin - AST-33, AST-34, AST-35, AST-36, AST-37, AST-38, AST-39, AST-40, AST-41, AST-42, AST-43, AST-44, AST-45, AST-46, AST-47
- [x] **S6** Limites, falhas, registro, retenção e parâmetros - AST-48, AST-49, AST-50, AST-51, AST-52, AST-53, AST-54, AST-56, AST-57
- [x] **S7** Golden set de conversas, avaliação, documentação e versão 0.6.0 - AST-59, AST-60

## Handoff

**Settled mid-build:** dono: "vamos seguir com o modelo atual (pequeno)" (qwen3:4b, a confirmar)
**Dispatched:** plan reviewer (returned, review.md, 12 achados resolvidos); Verifier opus enviado em 2026-12-29 sobre d8added
**Walked:** 2026-12-29 - servidor e banco descartáveis (vtes_walk) com o Ollama real (qwen3:4b): login, pergunta sobre um deck, espera, proposta 6→8 com antes e depois, Aplicar, segunda confirmação recusada como já aplicada, apagar conversa, telas de chave e de provedores; filas default e assistant atendidas por bin/jobs. Não percorrido pela interface: cadastro de chave (sem chaves de criptografia no ambiente e sem chamada a serviço externo) e pergunta de continuação (só testes).
