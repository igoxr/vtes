# TWDA Admin Import verification

verified_sha: 15a1cbc3bdabb34935610d43bfa44ed6e84c74c4
**Verdict**: PASS
**Proofs**: `proofs.md` at 3da1457
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - probes run: `file` param as hash `{tempfile: "/etc/passwd"}`, as `"/etc/passwd"` and as `"../../etc/passwd"` (422, 0 runs, 0 files, 0 jobs); unauthenticated POST with CSRF on (302 to /session/new, 0 runs, 0 files); reaper racing an import that outlives STALE_AFTER (run failed/interrupted, finish! refused, 8 decks published); ImportRunCount.insert_all! raising after the importer committed (run failed, 8 decks published).

## Gate

Gate: fim de feature | base main..15a1cbc | nível exigido N3 | executado N3 (seleção manual: o projeto não tem script de seleção; passos do `bin/ci` menos `bin/setup`, `bin/bundler-audit` e `bin/importmap audit`)
Ambiente: PGHOST=/var/run/postgresql PGUSER=postgres RAILS_ENV=test PARALLEL_WORKERS=2 sob `flock /tmp/vtes-test-db.lock`; HEAD e `git status --short` iguais antes e depois (limpa).

- rubocop: 294 files inspected, no offenses, EXIT=0
- brakeman: 0 security warnings, EXIT=0
- db:test:prepare: EXIT=0
- bin/rails test: 1190 runs, 8655 assertions, 0 failures, 0 errors, 0 skips, EXIT=0
- db:seed:replant: EXIT=0

Não coberto: C1 (percurso manual no navegador, pendente de UAT com o usuário); `bin/bundler-audit` e `bin/importmap audit` não rodaram; aria-live e foco não conferidos com leitor de tela.

## Notes

- Reaper x importação longa (sondado): com uma execução `running` há mais de `STALE_AFTER` (30 min) cujo importador já gravou, `fail_stale!` a marca `failed` com "a execução foi interrompida... envie o arquivo novamente", apaga o arquivo, e o `finish!` seguinte é recusado; os 8 decks ficam publicados. Não há sucesso falso (TAI-12) e a carga medida dura 28–38 s, então só ocorre em execução patológica; o registro então diverge dos dados publicados.
- Falha após o commit do importador (sondado com `insert_all!` forçado a levantar): a execução vira `failed` com "erro inesperado na importação; os dados TWDA publicados não foram alterados", mas os 8 decks foram publicados. A mensagem é falsa nesse caminho; em produção só ocorre se a gravação das contagens/estado falhar (queda de conexão, deadlock) logo após o importador, pois as contagens não violam as restrições. Sugestão: mensagem neutra ("o resultado não pôde ser registrado; confira a TWDA publicada").
- Queda dura entre o commit do importador e `finish!`: o reaper marca "interrompida" embora a carga tenha sido aplicada; coerente com P1 (sem sucesso falso), mesmo descompasso de registro da primeira nota.
- `queued` também expira após 30 min: se o worker ficar parado mais que isso e voltar, o reaper (que roda no mesmo Solid Queue) pode falhar a execução antes de o job começar; o job então recusa `start!` e o usuário precisa reenviar.
- `aria-live="polite"` envolve o frame inteiro (cartão + tabela); a recarga a cada 5 s pode reanunciar todo o conteúdo no leitor de tela enquanto há execução ativa.
- O selo usa a mesma variante (`secondary`) para Concluída e Falhou; só o texto distingue sucesso de falha.
- `import_admin_access?` faz até duas consultas `roles.exists?` por página renderizada com a sidebar.
- `ImportJob` não tem `retry_on`; uma exceção marca a execução `failed` e o job fica em failed executions do Solid Queue; uma nova tentativa manual recusa `start!` (estado terminal), coerente com o reenvio do arquivo.
- Autorização: `prepend_before_action` garante 404 antes do CSRF para moderator/sem papel em `create`; não autenticado é redirecionado ao login sem criar execução (sondado).
