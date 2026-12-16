# TWDA Admin Import Tasks

**Approved**: 2026-12-16 - user: "Aprovar e implementar"

**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos do "Gate" da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models/user/roles_test.rb test/integration/users_role_tasks_test.rb test/models/import_run_test.rb test/models/twda/import_result_test.rb test/jobs/twda/import_job_test.rb test/jobs/import_run_reaper_job_test.rb test/controllers/admin/twda_imports_controller_test.rb test/integration/design_system_markup_test.rb -v`
**Build**: `env RAILS_ENV=test bin/rails zeitwerk:check; flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

Pré-condição da worktree (antes de `validate_tasks.py --execute`): `bundle config set --local path vendor/bundle && bundle install` (BSD-48; sem `.bundle/config` o `bin/rails` não acha as gems). Bateria sempre sob o `flock`, sem editar a árvore enquanto roda. Cada teste começa pelo ID (`test "TAI-07 ..."`). Executor sugerido entre colchetes; **[Designer]** marca fatia de UI (claude-opus-5-5).

## Slices

- [x] **S1** Caminho mínimo: admin concedido por rake envia um `twda.json` válido, o run é criado `queued`, o job roda e grava `succeeded`, a página lista o run - TAI-01, TAI-02, TAI-15 **[Desenvolvedor]**
  Where: migrations `roles`, `user_roles`, `import_runs`, `import_run_counts`; `app/models/role.rb`, `user_role.rb`, `user.rb`, `import_run.rb`, `import_run_count.rb`; `lib/tasks/users.rake`; `app/jobs/twda/import_job.rb` (caminho feliz: `start!`, importador, `finish!`); `app/controllers/admin/twda_imports_controller.rb` (`index`, `create`, `prepend_before_action :authorize_import_access` exigindo `admin` nas duas ações, antes do CSRF); `config/routes.rb`; `app/views/admin/twda_imports/index.html.erb` funcional mínima (formulário + lista simples, componentes existentes); `config/application.rb` + `config/environments/test.rb` (`x.import_runs_dir`); `config/locales/pt-BR.yml` (`users.roles.*`, `import_runs.statuses.*`, `admin.twda_imports.*`); `test/fixtures/files/routes_snapshot.txt`
  Gate: `test/models/user/roles_test.rb test/integration/users_role_tasks_test.rb test/models/import_run_test.rb test/jobs/twda/import_job_test.rb test/controllers/admin/twda_imports_controller_test.rb test/integration/bootstrap_integration_test.rb`
- [x] **S2** Upload validado e arquivo interno: rejeições síncronas sem run nem job, nome UUID fora do controle do usuário, CSRF exigido, arquivo apagado na transição terminal - TAI-03, TAI-04, TAI-09 **[Desenvolvedor]**
  Where: `ImportRun.submit` (passos 2–7 do design), `#file_path`, remoção em `finish!`/`fail!`, mensagens `import_runs.problems.file_required`/`enqueue_failed`; testes com `stub_const` para 64 MiB, `original_filename` `../../etc/passwd`, falha de enqueue simulada
  Gate: `test/models/import_run_test.rb test/jobs/twda/import_job_test.rb test/controllers/admin/twda_imports_controller_test.rb`
- [x] **S3** Resultado terminal completo: contagens, todas as mensagens pt-BR, falha do importador, conflito de lock e erro inesperado sem dados parciais - TAI-06, TAI-07, TAI-10 **[Desenvolvedor]**
  Where: `Twda::ImportResult#full_messages`; `ImportRun#finish!`/`#fail!` (`file_missing`, `unexpected_error`); `Twda::ImportJob` rescue; teste de lock com segunda conexão `PG.connect` (padrão `test/models/twda/importer_test.rb:241-254`) conferindo tabelas TWDA intactas
  Gate: `test/models/twda/import_result_test.rb test/models/import_run_test.rb test/jobs/twda/import_job_test.rb test/models/twda/importer_test.rb test/integration/twda_import_task_test.rb`
- [x] **S4** Recuperação após reinício do worker: reentrega reexecuta (P1 = A), run preso vira `failed` (`interrupted`) e o arquivo some - TAI-12 **[Desenvolvedor]**
  Where: `ImportRun#start!` (`queued`/`running` → `running`), `ImportRun.fail_stale!` com `STALE_AFTER`, `app/jobs/import_run_reaper_job.rb`, `config/recurring.yml` (`production:`); testes com `travel_to`.
  Gate: `test/models/import_run_test.rb test/jobs/twda/import_job_test.rb test/jobs/import_run_reaper_job_test.rb`
- [x] **S5** Histórico e papéis: 20 mais recentes para admin e moderator, moderator só lê (404 em `create`, sem formulário), quem não tem papel recebe 404 em tudo sem dado nem escrita - TAI-08, TAI-13, TAI-14 **[Desenvolvedor]**
  Where: `ImportRun.recent`; `authorize_import_access` aceitando `admin`/`moderator` em `index`; testes de integração de POST de moderator e de usuário sem papel com `allow_forgery_protection = true`, com e sem token válido, sempre 404 e sem run
  Gate: `test/models/import_run_test.rb test/controllers/admin/twda_imports_controller_test.rb`
- [x] **S6** Tela no design system: painel da execução atual com estado e timestamps, tabela do histórico, `turbo-frame` com `src` e elemento `refresh` interno só enquanto há run ativo, formulário acessível com erro ligado ao campo, link de administração na sidebar - TAI-05, TAI-11, TAI-16 **[Designer]**
  Where: `app/views/admin/twda_imports/index.html.erb`, `_runs.html.erb`, `app/javascript/controllers/refresh_controller.js`, `config/locales/pt-BR.yml`; componentes `FormFieldComponent`, `CardComponent`, `BadgeComponent`, `ButtonComponent`, `app/shared/partials/_table.html.erb`; sem estilo inline, um `.btn-primary`; grupo "Administração" > "Importar TWDA" na sidebar só para admin/moderator (`app/shared/partials/_sidebar.html.erb` + helper)
  Gate: `test/controllers/admin/twda_imports_controller_test.rb test/integration/design_system_markup_test.rb test/integration/bootstrap_integration_test.rb`

## Checks

**C1** - Em navegador, com um run `queued`/`running`, o frame do estado se atualiza sozinho até `concluída`/`falhou` e deixa de se recarregar depois; o arquivo escolhido no formulário não se perde (TAI-05)
Proof: visit - servidor de desenvolvimento, usuário com `users:grant_role ROLE=admin`, envio de `test/fixtures/files/twda_sample.json` em `/admin/twda_imports`; sem teste de navegador (AD-014)

**C2** - Custo da validação síncrona medido de novo com o `twda.json` real: tempo e RSS de `Twda::Source.read` registrados no Handoff (TAI-03)
Proof: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test bin/rails runner 'rss = -> { File.read("/proc/self/status")[/VmRSS:\s+(\d+) kB/, 1].to_i / 1024.0 }; b = rss.call; t = Process.clock_gettime(Process::CLOCK_MONOTONIC); r = Twda::Source.read("tmp/twda_real.json"); s = Process.clock_gettime(Process::CLOCK_MONOTONIC) - t; a = rss.call; puts format("C2 success=%s decks=%s read=%.2fs VmRSS before=%.0fMiB after=%.0fMiB delta=%.0fMiB", r.success?, r.dataset&.decks&.size, s, b, a, a - b); exit(r.success? ? 0 : 1)'`
(precisa de `tmp/twda_real.json`, o twda.json público de https://static.krcg.org/data/twda.json, não versionado; sai 1 se a fonte não for aceita)

## Handoff

**Settled mid-build:** none
**Measured (C2, 2026-12-16):** `Twda::Source.read` do twda.json real (30.760.358 bytes, 4.736 decks), RAILS_ENV=test, 2 execuções independentes: 1,39 s e 1,32 s; VmRSS 107 MiB -> 395 MiB (+288) e 107 -> 387 MiB (+281). Medição do design: 3,08 s e +266 MiB; o RSS fica no mesmo patamar e o tempo foi menor. Decisão de aceitar o custo na requisição web continua do usuário.
**Dispatched:** none
**Walked:** none
