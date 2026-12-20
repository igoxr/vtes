# Strategy User Decks Tasks (C: decks do usuário)

**Approved**: 2026-12-19 - user: "Aprovo e executar"

**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos do "Gate" da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models/deck/strategy_classification_test.rb test/models/strategy/correction_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_imports_controller_test.rb test/controllers/twda_deck_copies_controller_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/models/deck_card_test.rb test/models/deck_test.rb test/models/twda/deck_copy_test.rb -v | sed -E 's/#test_/# /'`
**Build**: `env RAILS_ENV=test bin/rails zeitwerk:check; flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

Pré-condição da worktree (antes de `validate_tasks.py --execute`): `bundle config set --local path vendor/bundle && bundle install && bin/rails dartsass:build`. Nenhuma gem nova. Bateria sempre sob o `flock`, sem editar a árvore enquanto roda. Cada teste começa pelo ID (`test "STRAT-03 ..."`). Testes que dependem da configuração chamam `reset_strategy_config!` no `setup` (design, Tech Decisions). Cartas de Combo são criadas no teste com IDs explícitos; os CSV de `test/fixtures/files/vekn/` não mudam. Rota nova atualiza `test/fixtures/files/routes_snapshot.txt` (gate inclui `test/integration/bootstrap_integration_test.rb`). Design comum: `.specs/features/strategy-categories/design.md`. Executor sugerido entre colchetes.

Pré-requisito: features A e B concluídas na mesma branch.

## Slices

- [x] **S1** Deck do usuário classificado em toda escrita de linhas, na mesma transação, só quando elegível (legal e sem carta banida); inelegível limpa a automática e suspende a correção - STRAT-25, STRAT-27, STRAT-31 **[Desenvolvedor]**
  Where: migração (colunas em `decks`); `app/models/deck/strategy_classification.rb`; `Deck#reclassify_strategy!`; `DeckCard` `after_save`/`after_destroy`; `Deck#replace_lines!`. Um teste STRAT-27 por caminho: `deck_cards#create` (`DeckCard.add`), `deck_cards#update`, `deck_cards#destroy`, `deck_imports#confirm`, `twda_deck_copies#create`. STRAT-31 com classificador forçado a falhar em `DeckCard.add` e em `replace_lines!`: linhas e categoria intactas. STRAT-25: qualquer `banned` não vazio, cripta ou biblioteca, torna inelegível. Os testes STRAT-31 ficam em `test/models/deck/strategy_classification_test.rb` (caminhos de modelo) e nos testes de controller acima.
  Gate: `test/models/deck/strategy_classification_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_imports_controller_test.rb test/controllers/twda_deck_copies_controller_test.rb test/models/deck_card_test.rb test/models/deck_test.rb test/models/twda/deck_copy_test.rb`
- [ ] **S2** Detalhe do deck do usuário: categoria separada só no detalhe, visível a quem pode ler o deck, botão "Identificar estratégia" do dono com violações e "Cartas banidas: <nomes>" quando inelegível, correção do dono com auditoria só em deck elegível (422 se inelegível), suspensa e oculta enquanto inelegível - STRAT-28, STRAT-30, STRAT-32 **[Desenvolvedor]**
  Where: `app/controllers/deck_strategies_controller.rb` (`update`, `destroy`, `classify`), rotas + snapshot; `Strategy::Correction` para `::Deck`; `app/views/decks/show.html.erb`; `config/locales/pt-BR.yml`. Teste STRAT-30 com dono (deck privado), visitante e outro usuário (deck público) e 404 para deck privado alheio; STRAT-30 também confere que `GET /decks` não tem filtro de categoria.
  Gate: `test/controllers/deck_strategies_controller_test.rb test/controllers/decks_controller_test.rb test/models/strategy/correction_test.rb test/models/deck/strategy_classification_test.rb test/integration/bootstrap_integration_test.rb`

## Handoff

The feature's live state, written as it happens - a compaction gives no warning.

**Settled mid-build:** none
**Dispatched:** none
**Walked:** none
