# Deck Simulator Tasks

**Approved**: 2026-12-29 - user: "Spec aprovada. (...) siga: DESIGN se couber (ADs a partir de AD-068), TASKS (validate_tasks --strict), EXECUTE por slice (N2, N3 no fim, bin/ci)" (instrução da task_765ea5f9aea6, repassada pelo coordenador; execução pedida sem parada própria para as tasks)
**Slice gate**: `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-test-db.lock bin/rails test test/models/deck/simulation_settings_test.rb test/models/deck/hypergeometric_test.rb test/models/deck/simulator_test.rb test/controllers/deck_simulations_controller_test.rb`
**Run all**: `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-test-db.lock bin/rails test -v test/models/deck/simulation_settings_test.rb test/models/deck/hypergeometric_test.rb test/models/deck/simulator_test.rb test/controllers/deck_simulations_controller_test.rb | sed -E 's/#test_/# /; s/(SIM-[0-9]+)_/\1 /'`
**Build**: `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 flock /tmp/vtes-test-db.lock bin/ci`

## Slices

- [x] **S1** Probabilidade do deck salvo, da página do deck ao resultado - SIM-02, SIM-05, SIM-08, SIM-11, SIM-14, SIM-15, SIM-07
  Where: rota, controller, form, simulator, hypergeometric, view, `_header`, `pt-BR.yml`
- [x] **S2** Reprodutibilidade, limites e configuração por ambiente - SIM-01, SIM-04, SIM-09, SIM-10, SIM-12, SIM-13, SIM-20..24
  Where: `simulation_settings.rb`, form, view, `README.md`
- [x] **S3** Comparação com variante - SIM-03, SIM-16, SIM-17
- [x] **S4** Capacidade da cripta - SIM-06, SIM-18, SIM-19, SIM-25

- [x] **S5** Fechamento: limites por variável de ambiente, seção vazia e deploy - SIM-26..30

## Handoff

**Settled mid-build:** fechamento (2026-12-29): "confirma as 3 decisões (limite de 200 cartas, aviso de tolerância, cripta com mínimo de 4), \"mas mantenha em variáveis\"; corrigir as duas ressalvas; merge, push e tag v0.3.0 aprovados."
**Dispatched:** plan review (returned: 0 Blockers, 5 Majors, todos corrigidos); Verifier em 0593c56, returned (PASS); Verifier do fechamento em 7200163 (pedido do dono)
**Walked:** pelos testes de integração (sem navegador, AD-014): P1 - logado, "Simular" no deck, marcar cartas, ver estimativa, exato e aviso; P2 variante - quantidades e "2x Nome", duas colunas, deck intacto; P2 cripta - "Simular cripta", linhas por capacidade

Depois da S4: commit de versão 0.3.0 (`VERSION`, `CHANGELOG.md`), antes do `check_proofs.py`.
