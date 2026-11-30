# Usability Adjustments - Test Coverage Matrix

> Insumo do Validador para o Arquiteto (2026-11-30). Gerado do código, de `config/ci.rb`, `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), das matrizes de `.specs/features/{suggestions,twda-ingest}/tasks.md` e de `dimensionar-gate-de-testes`. Não há skill de teste de projeto nem `bin/testes-afetados`, então a seleção é manual (seção 6 da skill). Sem testes de sistema em navegador (AD-014). Nomes de arquivo novos marcados *(prov.)* ficam a cargo do Arquiteto.

## Por camada

| Camada | Tipo exigido | Expectativa | Local |
| ------ | ------------ | ----------- | ----- |
| Migration (`users` + preferência, default true; tabela de origem) | integration + unit | Linha existente e nova nascem com `true` (USA-02); FK de origem `on_delete: :nullify` para o deck TWDA e `:cascade` para o deck; `schema.rb` coerente | `test/models/user_test.rb`, teste do modelo de origem *(prov.)* |
| Modelos/POROs (`Deck::Suggestions`, `Twda::DeckCopy`, `Deck::TextImport`, origem) | unit | Todos os ramos; 1:1 com os USA-NN; consultas limitadas por `assert_queries_count` (padrão `test/models/deck/collection_comparison_test.rb:99`) | `test/models/deck/*_test.rb`, `test/models/twda/*_test.rb` |
| Controllers + rotas + views + helpers | integration | Feliz + borda + erro; dono × terceiro (404) × visitante; textos pt-BR exatos; nenhuma escrita em GET | `test/controllers/*_controller_test.rb`, `test/helpers/*_test.rb` |
| Locale pt-BR (tooltip com singular/plural, aviso USA-07, ajuda USA-45/55) | none na camada | Coberto pela asserção de texto exato no controller/helper | - |
| JS Stimulus (envio automático do estilo) | none | Não coberto (AD-014); a integração cobre o botão de reserva sem JS | - |
| Documentação (`.specs/**`) | doc-checks | `validate_spec.py`/`validate_tasks.py --strict` sem erros | `.specs/features/usability-adjustments/` |

## Por grupo de requisitos

| Grupo | IDs | Tipo | Arquivos | Prova exigida |
| ----- | --- | ---- | -------- | ------------- |
| P1 Preferência de estilo | USA-01..04, 48, 50..52 | unit + integration | `test/models/user_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`, controller da preferência *(prov.)* | Gravar e abrir outro deck; `style=1` na URL ignorado; filtros/página preservados; paginação sem `style`. **CSRF (USA-04):** `config/environments/test.rb:29` desliga a proteção, então um POST comum não prova nada. Ligar `ActionController::Base.allow_forgery_protection = true` no teste, restaurar em `ensure` e afirmar que POST sem token é rejeitado sem gravar. Afirmar também que nenhuma rota GET grava |
| P1 Filtros grupos/"só as que tenho" | USA-05..11, 49, 53 | unit + integration | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Default ligado sem parâmetro; `legal_groups=0` desliga; aviso exato USA-07 só em Todas/Cripta; `base_total` inalterado (USA-10); coluna "Coleção" com destaque desligado; `ANY` passa (SUG-07) |
| P1 Cópia TWDA + origem | USA-12..15, 20, 46 | unit + integration | `test/models/twda/deck_copy_test.rb`, `test/controllers/twda_deck_copies_controller_test.rb`, teste do modelo de origem *(prov.)* | 2 linhas `card_id` NULL e 3 cópias → contagens 2/3. **USA-15:** mudar catálogo/TWDA depois da cópia e afirmar contagens iguais. **USA-20:** forçar falha ao gravar a origem (o projeto ainda não usa `minitest/mock`; só `stub_const` em `test/models/twda/source_test.rb:97`, então o Arquiteto escolhe o mecanismo, ex. `minitest/mock` ou violação de constraint) e afirmar `Deck.count` e o total de origens inalterados. USA-46: nenhum deck e nenhuma origem |
| P1 Selo em "Meus decks" | USA-16..18, 21, 56 | integration (+ helper) | `test/controllers/decks_controller_test.rb`, helper do selo *(prov.)* | `title` = `aria-label` = texto exato no singular e no plural; `tabindex="0"`; sem selo com 0 ou sem origem; link só com a origem existente; sem "Copiado de"; terceiro não vê |
| P1 Ciclo de vida da origem | USA-19, 47 | integration | `test/models/twda/importer_test.rb`, `test/integration/twda_import_task_test.rb`, `test/controllers/decks_controller_test.rb` | **USA-19:** pelo reimport real de `Twda::Importer`. `app/models/twda/importer.rb:103` usa `delete_all`, então só um FK `on_delete: :nullify` no banco segura; não vale `destroy` de modelo. **USA-47:** pelo `DELETE` de decks, afirmando que a origem sumiu |
| P2 Pares | USA-38..42, 54 | unit + integration | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`, `test/helpers/deck_suggestions_helper_test.rb` | Principal em `<strong>`, link fora do frame (`data-turbo-frame="_top"`); `<details>` "Ver outros pares (2)" fechado, na ordem USA-41; nenhum `<details>` com 1 par. **USA-42:** `assert_queries_count` igual em dois tamanhos de página |
| P3 Comentário inline | USA-43..45, 55 | unit + integration | `test/models/deck/text_import_test.rb`, `test/controllers/deck_imports_controller_test.rb`, `test/integration/deck_text_round_trip_test.rb` | As 3 linhas de `context.md` resolvidas nas duas seções; regressão com `Khazar's Diary (Endless Night)` e `(G<n> ADV)`; `//` continua erro; textos de ajuda exatos |

**Testes existentes a atualizar sem enfraquecer** (USA-05/50 invertem a semântica). Hoje dependem de `style=` na URL ou do filtro desligado:

- `test/controllers/deck_suggestions_controller_test.rb`: linhas 78, 90, 99-104, 112, 169-171, 188, 202-214, 217, 236, 292-321.
- `test/models/deck/suggestions_test.rb`: `:40-43`, `:292-339` e `STYLE` em `:391`.

Passam a usar a preferência salva ou um `legal_groups=0` explícito, com asserções tão fortes quanto hoje. Nenhum é apagado ou pulado. Proteger STY-08/09/12, SUG-07/08/14, G-03, TWDA-22..24.

## Gate Check Commands

Ambiente (nunca versionado):

- Exportar no shell `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root`.
- Ruby 4.0.10 via asdf (`.tool-versions`; conferir `ruby -v` no pré-voo).
- Toda bateria roda sob `flock /tmp/vtes-test-db.lock` com `RAILS_ENV=test PARALLEL_WORKERS=2`.
- Registrar sha e `git status --short` antes e depois. Ninguém edita a árvore enquanto a bateria roda.

| Nível | Quando | Comando |
| ----- | ------ | ------- |
| Quick (N2) | Tarefa só de PORO/modelo sem migration, rota ou view (ex.: `Deck::TextImport`) | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models` |
| Full (N2) | Tarefa com controller, rota, view, helper ou locale | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Migration (N2) | Tarefa com migration/`schema.rb` | `flock /tmp/vtes-test-db.lock sh -c 'env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test && env RAILS_ENV=test bin/rails db:seed:replant'` |
| Build (N3) | Última tarefa de cada fase; antes do merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Só documentação (sem bateria) | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/usability-adjustments/spec.md --strict` (e `validate_tasks.py` no `tasks.md`) |

Relato: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, mais `runs/failures/errors/skips` e `EXIT=`. Um gate verde abaixo do nível exigido é PARTIAL.

**Não coberto (residual, AD-014):**

- Envio automático do Stimulus ao mudar o estilo.
- Tooltip no toque (risco Q6 aceito).
- Foco visível e contraste do ícone, que pedem conferência manual em navegador sobre banco descartável.
