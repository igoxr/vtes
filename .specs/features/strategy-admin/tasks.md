# Strategy Admin Tasks (B: CRUD administrativo)

**Approved**: 2026-12-19 - user: "Aprovo e executar"

**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos do "Gate" da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models/strategy_test.rb test/models/strategy/seed_test.rb test/controllers/admin/strategies_controller_test.rb test/controllers/admin/strategy_settings_controller_test.rb test/controllers/admin/combo_signatures_controller_test.rb test/integration/account_nav_test.rb -v | sed -E 's/#test_/# /'`
**Build**: `env RAILS_ENV=test bin/rails zeitwerk:check; flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

Pré-condição da worktree (antes de `validate_tasks.py --execute`): `bundle config set --local path vendor/bundle && bundle install && bin/rails dartsass:build`. Nenhuma gem nova. Bateria sempre sob o `flock`, sem editar a árvore enquanto roda. Cada teste começa pelo ID (`test "STRAT-03 ..."`). Testes que dependem da configuração chamam `reset_strategy_config!` no `setup` (design, Tech Decisions). Cartas de Combo são criadas no teste com IDs explícitos; os CSV de `test/fixtures/files/vekn/` não mudam. Rota nova atualiza `test/fixtures/files/routes_snapshot.txt` (gate inclui `test/integration/bootstrap_integration_test.rb`). Design comum: `.specs/features/strategy-categories/design.md`. Executor sugerido entre colchetes.

Pré-requisito: feature A (`strategy-categories`) concluída na mesma branch.

## Slices

- [x] **S1** CRUD admin de estratégias com sinais e da configuração global (cobertura, margem do Toolbox): validações com erros por campo, desativar sempre, nunca excluir, auditoria por campo, mudança de parâmetro sem reprocessar decks, link "Estratégias" na sidebar só para admin - STRAT-24 **[Desenvolvedor]** (UI: **[Designer]** opcional)
  Where: migração (`strategy_config_audits`, `strategy_config_audit_changes`); `app/models/strategy/config_audit.rb`; validações `:admin` em `Strategy`/`Strategy::Signal`/`Strategy::Setting`; `app/controllers/admin/strategies_controller.rb`, `admin/strategy_settings_controller.rb`; views em `app/views/admin/strategies/`, `app/views/admin/strategy_settings/`; `app/shared/partials/_sidebar.html.erb` + `strategy_admin_access?`; rotas + snapshot. Validação do sinal executa o padrão com timeout sobre o catálogo (STRAT-26). Os testes de estratégias, sinais e configuração desta fatia também levam os IDs STRAT-23 e STRAT-26; esses dois só fecham na S2, com as assinaturas.
  Gate: `test/models/strategy_test.rb test/controllers/admin/strategies_controller_test.rb test/controllers/admin/strategy_settings_controller_test.rb test/integration/bootstrap_integration_test.rb test/integration/design_system_markup_test.rb test/integration/account_nav_test.rb`
- [x] **S2** CRUD admin das assinaturas Combo (cartas por grupo de alternativa, quantidade mínima >= 1, ao menos uma carta por assinatura ativa, requisitos de cripta), validação de ID de carta resolvível do tipo exigido, seed idempotente que não sobrescreve edições do admin - STRAT-23, STRAT-26 **[Desenvolvedor]**
  Where: `app/controllers/admin/combo_signatures_controller.rb`, `app/views/admin/combo_signatures/`; validações `:admin` em `ComboSignature`/`SignatureCard`/`CryptRequirement`; teste STRAT-23 edita sinais/assinaturas, desativa estratégias e assinaturas, roda `Strategy::Seed.call` de novo e confere que nada foi recriado nem revertido.
  Gate: `test/models/strategy_test.rb test/models/strategy/seed_test.rb test/controllers/admin/combo_signatures_controller_test.rb test/controllers/admin/strategies_controller_test.rb test/integration/bootstrap_integration_test.rb`

## Handoff

The feature's live state, written as it happens - a compaction gives no warning.

**Settled mid-build:** none
**Dispatched:** Verifier (scg-Validador, claude-opus-5-5) sobre HEAD 58ed36c, 2026-12-19
**Walked:** 2026-12-19, sem navegador (AD-014): `bin/rails server` real (development, porta 3987) sobre o banco descartável `vtes_scg_walk_strategy_admin` criado com `db:prepare` (esquema + `Strategy::Seed`), um admin `walk-admin@example.test` e três cartas de ID explícito (900301 biblioteca, 900303 cripta, 900304 texto `a×40!`) criados por `bin/rails runner`; percorrido por HTTP com sessão e token CSRF reais, enviando os formulários renderizados; servidor parado e banco removido ao fim; `vtes_development` intacto. P1 (admin): sidebar "Administração" mostra "Estratégias"; `/admin/strategies` lista Bleed, Vote, Wall, Toolbox, Rush e Combo; editar o limiar de Bleed para 0.3 e desmarcar "Ativa" de Rush redirecionam (302) e a lista mostra "Bleed … 0.3" e "Rush … Inativa", com "Alterações recentes" exibindo `ratio_threshold: "0.2" → "0.3"` e a "Desativação" `active: "true" → "false"`; sinal `(?=(a+)+$)x` em Bleed → 422 "passa do tempo limite do classificador sobre os textos do catálogo"; chave `none` → 422 "Chave não está disponível"; nova assinatura "Walk Combo" (carta 900301, requisito `card 900303`) → 302 e linha "Walk Combo Combo Ativa 1 card 900303"; assinatura ativa sem carta → 422 "ao menos uma carta"; margem do Toolbox 0.3 → 302 e "Margem do Toolbox 0.3". Para reproduzir: criar o banco, o admin e as cartas como acima, entrar em `/session/new` e abrir `/admin/strategies`.
