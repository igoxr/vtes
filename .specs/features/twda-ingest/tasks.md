# TWDA Ingest Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implemente estas tarefas com a skill `tlc-spec-driven`: **ative-a pelo nome e siga o fluxo Execute e as Critical Rules.** Não procure os arquivos da skill pelo caminho no sistema de arquivos. A skill é a fonte da verdade do fluxo completo (ciclo por tarefa, delegação a subagentes, revisão de adequação, Verifier, sensor de discriminação).

**Se a skill não puder ser ativada, PARE e avise o usuário - não prossiga sem ela.**

---

**Spec**: `.specs/features/twda-ingest/spec.md`
**Context**: `.specs/features/twda-ingest/context.md`
**Design**: `.specs/features/twda-ingest/design.md`
**Status**: Draft. Q1–Q7 = A (modo autônomo, 2026-11-24). D1 (nome vazio válido) e D2/AD-013 (identidade do evento por chave composta com URL) do design aguardam confirmação do usuário; as tarefas já os seguem. AD-012 (`twda_deck_cards.card_id` SET NULL) em `.specs/STATE.md`.

Convenções (AD-007): código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem de `config/locales/pt-BR.yml` (`raise_on_missing_translations` ativo em teste). Nomes, comentários e locais da KRCG aparecem como recebidos. Dentro de `module Twda`, o deck F3 é sempre `::Deck`.

Ambiente (nunca versionado): `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` exportados no shell; Ruby 4.0.10 via asdf (AD-008). Toda bateria roda sob `flock /tmp/vtes-test-db.lock`, com `RAILS_ENV=test` e `PARALLEL_WORKERS` explícito. Ninguém edita a árvore enquanto uma bateria roda.

Dimensionamento (skill `dimensionar-gate-de-testes`): **N2** em toda tarefa antes do commit (testes da tarefa + fronteira nomeada em `Gate`); **N3** (`bin/ci`) na última tarefa de cada fase e antes do merge. Migração, rota, locale ou layout sobem o N2 até a fronteira indicada. Gate verde abaixo do nível exigido é PARTIAL.

Dados de teste: cartas criadas com `Card.create!` (mais `clans`/`card_clans`, `disciplines`/`card_disciplines`), usando os IDs reais de `test/fixtures/files/twda_sample.json` quando o caso precisa de carta resolvida; variações da amostra são feitas em memória (`JSON.parse` → alterar → `Tempfile`), nunca editando a fixture. Arquivo real (~30 MB) só em `/tmp/claude-1831212669/twda/twda.json`, nunca versionado.

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines found: `config/ci.rb` (rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds), `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md` (N1/N2/N3); sem limiar de cobertura configurado, então valem os padrões fortes. Amostras: `test/models/catalog/importer_test.rb`, `test/integration/catalog_import_task_test.rb`, `test/models/deck_test.rb`, `test/models/deck/legality_test.rb`, `test/controllers/cards_controller_test.rb`, `test/controllers/deck_imports_controller_test.rb`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Modelos AR `Twda::*` + migrações | unit | Cada restrição de banco (NOT NULL, CHECK, UNIQUE, FK CASCADE/RESTRICT/SET NULL) e validação 1:1 com o TWDA-* da tarefa; limites 0/1/999/1000 em `count` | `test/models/twda/*_test.rb` | `bin/rails test test/models/twda` |
| POROs de domínio (`Twda::Source`, `Archetype`, `DeckSearch`, `DeckCopy`, `ImportResult`) | unit | Todos os ramos; 1:1 com os ACs; toda chave de erro/aviso do design tem caso; todo edge case da spec que toca a classe; consultas limitadas onde o design diz | `test/models/twda/*_test.rb` | `bin/rails test test/models` |
| Importador (transação, lock, banco) | integration | Carga da amostra, reimportação idempotente, rejeição atômica, não resolvidas, poda, lock concorrente, rollback por exceção | `test/models/twda/importer_test.rb` | `bin/rails test test/models/twda` |
| Fronteira com F1 | integration | Poda de carta/clã/disciplina usados pela TWDA conclui e anula/mantém snapshot | `test/models/catalog/importer_test.rb` | `bin/rails test test/models/catalog` |
| Tarefa rake | integration | Sucesso, uso sem `FILE`, falha com `exit 1`, mensagens pt-BR | `test/integration/twda_import_task_test.rb` | `bin/rails test test/integration` |
| Controllers + rotas + views | integration | Toda rota: feliz + borda + erro; visitante × autenticado; 404; textos pt-BR; consultas limitadas | `test/controllers/twda_*_controller_test.rb`, `test/controllers/cards_controller_test.rb` | `bin/rails test test/controllers` |
| Locale / layout / config | none na própria camada | Coberto pelo teste da tarefa que usa; gate N3 | - | `bin/ci` |
| Documentação (`STATE.md`, rastreabilidade) | doc-checks | `validate_spec.py --strict` sem erros (`validate_state.py` é o gate de conclusão e só roda depois do `validation.md` do Verifier) | `.specs/**` | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/twda-ingest/spec.md --strict` |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Variáveis de ambiente exportadas no shell, nunca no repositório.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Tarefa só com testes unitários de modelo/PORO | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models` |
| Full (N2) | Tarefa com integração (importador, rake, controller, rota, locale, layout) | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Build (N3) | Última tarefa de cada fase; antes do merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Tarefa só de documentação | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/twda-ingest/spec.md --strict` (sem bateria de testes: mudança só de documentação) |

Relato: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, mais `runs/failures/errors/skips` e `EXIT=`.

---

## Execution Plan

Fases em sequência; tarefas de uma fase em ordem. Lotes planejados (fases inteiras de mesmo papel, ~7 tarefas): B1 = [Phase 1 + Phase 2] Desenvolvedor (6 tarefas), B2 = [Phase 3] Arquiteto (5 tarefas), B3 = [Phase 4 + Phase 5] Desenvolvedor (5 tarefas).

### Phase 1: Esquema TWDA e fronteira com o catálogo

**Role**: Desenvolvedor

```
T1 → T2 → T3 → T4
```

### Phase 2: Contrato e leitura do arquivo

**Role**: Desenvolvedor

```
T5 → T6
```

### Phase 3: Domínio de importação, arquétipo, busca e cópia

**Role**: Arquiteto

```
T7 → T8 → T9 → T10 → T11
```

### Phase 4: Telas públicas e cópia

**Role**: Desenvolvedor

```
T12 → T13 → T14 → T15
```

### Phase 5: Handoff e rastreabilidade

**Role**: Desenvolvedor

```
T16
```

---

## Task Breakdown

### T1: Países e eventos TWDA

**What**: `app/models/twda.rb` (`table_name_prefix "twda_"`); migração de `twda_countries` e `twda_events` conforme design "Data Models" (`identity_key` text NOT NULL UNIQUE, `name`/`date` NOT NULL, opcionais anuláveis, CHECKs `>= 0`, FK país RESTRICT, índices `date`/`country_id`); modelos `Twda::Country` e `Twda::Event` (associações com `foreign_key` explícito, pois as colunas levam o prefixo `twda_`) com `Twda::Event.identity_key_for(url:, name:, date:, place:, country_code:)` (D2/AD-013: URL vazia → ausente; textos `I18n.transliterate.downcase.squish`; separador `\u001F`).
**Where**: `app/models/twda/event.rb`
**Also**: `app/models/twda.rb`, `app/models/twda/country.rb`, `db/migrate/*_create_twda_countries_and_events.rb`, `db/schema.rb`, `config/locales/pt-BR.yml` (`activerecord.models/attributes.twda/*`), `test/models/twda/event_test.rb`
**Depends on**: None
**Reuses**: estilo de CHECK de `collection_items`/`deck_cards` em `db/schema.rb`
**Requirement**: TWDA-01, TWDA-03, TWDA-05, TWDA-09

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (identity_key): mesma URL com nomes/datas diferentes (caso `almadrava.net/damnans`) gera chaves diferentes; URL `""` e `nil` geram a mesma chave; diferença só de caixa/acentos/espaços gera a mesma chave; país `nil` aceito (TWDA-03, D2)
- [x] Tests (DB): `identity_key` duplicada via `insert_all` viola UNIQUE; `players_count`/`rounds` negativos violam CHECK; evento com `end_date`, `url`, `country` nulos é salvo (TWDA-05); apagar país referenciado falha (RESTRICT)
- [x] Nenhuma coluna `jsonb`/array em `db/schema.rb` para `twda_*` (TWDA-09)
- [x] Gate check passes (Quick N2 + `test/models`; migração → carga do schema)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(twda-ingest): criar países e eventos da TWDA`

**Evidence**: commit `5690d3e`; Quick N2 `test/models`: 409 runs, 0 falhas, 0 erros, 0 skips; testes em `test/models/twda/event_test.rb`.

---

### T2: Decks TWDA e tags de arquétipo

**What**: Migração de `twda_decks` (`external_id` UNIQUE, FK evento RESTRICT, `name` NOT NULL aceitando `""`, opcionais anuláveis, 4 colunas de placar com CHECK "todas nulas ou todas preenchidas", `archetype_clan`/`archetype_label` com índices) e `twda_archetype_disciplines` (FK deck CASCADE, UNIQUE `(twda_deck_id, discipline_abbrev)`, índice `discipline_abbrev`, sem FK para `disciplines`); modelos `Twda::Deck` (`to_param = external_id`, `display_name` com `twda.decks.untitled` para nome vazio — D1, `score?`) e `Twda::ArchetypeDiscipline`; `Twda::Event has_many :decks, foreign_key: :twda_event_id` e `Twda::Deck belongs_to :event, foreign_key: :twda_event_id` (idem `:twda_deck_id` nas tags).
**Where**: `app/models/twda/deck.rb`
**Also**: `app/models/twda/archetype_discipline.rb`, `app/models/twda/event.rb`, `db/migrate/*_create_twda_decks.rb`, `db/schema.rb`, `config/locales/pt-BR.yml` (`twda.decks.untitled`, atributos), `test/models/twda/deck_test.rb`
**Depends on**: T1
**Reuses**: `Twda::Event`
**Requirement**: TWDA-01, TWDA-03, TWDA-05, TWDA-09

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (DB): `external_id` duplicado viola UNIQUE; placar parcial (3 de 4 colunas) viola CHECK; placar todo nulo e todo preenchido aceitos; apagar evento com deck falha (RESTRICT); apagar deck apaga suas tags (CASCADE); tag duplicada viola UNIQUE (TWDA-03, TWDA-09)
- [x] Tests (modelo): `to_param == external_id` (UUID e `"10008"`); `display_name` de nome `""` usa o texto pt-BR com o jogador; nome preenchido aparece como recebido (D1, TWDA-05)
- [x] Gate check passes (Quick N2 + `test/models`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(twda-ingest): criar decks TWDA com placar e arquétipo`

**Evidence**: commit `1416461`; Quick N2 `test/models`: 420 runs, 0 falhas, 0 erros, 0 skips; testes em `test/models/twda/deck_test.rb`.

---

### T3: Linhas de deck TWDA ligadas ao catálogo

**What**: Migração de `twda_deck_cards` (FK deck CASCADE; `card_id` anulável FK `cards` **ON DELETE SET NULL** — AD-012; `external_card_id` NOT NULL; `kind` CHECK crypt/library; `count` CHECK 1..999; `position` NOT NULL; `printed_name` NOT NULL; `suffix`, `unicity_suffix`, `card_types`, `comment` anuláveis; UNIQUE `(twda_deck_id, external_card_id)`; índice `(card_id, twda_deck_id)`); modelo `Twda::DeckCard` (`belongs_to :deck, foreign_key: :twda_deck_id`, `belongs_to :card, optional: true`, `resolved?` derivado de `card_id`); `Twda::Deck has_many :deck_cards, -> { order(:position) }, foreign_key: :twda_deck_id`.
**Where**: `app/models/twda/deck_card.rb`
**Also**: `app/models/twda/deck.rb`, `db/migrate/*_create_twda_deck_cards.rb`, `db/schema.rb`, `config/locales/pt-BR.yml`, `test/models/twda/deck_card_test.rb`
**Depends on**: T2
**Reuses**: `Card`
**Requirement**: TWDA-03, TWDA-06, TWDA-07, TWDA-08, TWDA-09

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (DB): `count` 0 e 1000 violam CHECK, 1 e 999 aceitos; `kind` fora de crypt/library viola CHECK; mesma `external_card_id` duas vezes no deck viola UNIQUE (TWDA-03); linha com `card_id` nulo é salva e `resolved?` é falso (TWDA-07)
- [x] Tests (FK): `Card#delete` de carta referenciada deixa a linha com `card_id` nulo e mantém `external_card_id`, `printed_name`, sufixos e comentário (TWDA-08); apagar o deck apaga as linhas
- [x] Tests: `deck.deck_cards` sai na ordem de `position`
- [x] Gate check passes (Quick N2 + `test/models`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(twda-ingest): guardar linhas TWDA com vínculo anulável ao catálogo`

**Evidence**: commit `0d9f107`; Quick N2 `test/models`: 429 runs, 0 falhas, 0 erros, 0 skips; testes em `test/models/twda/deck_card_test.rb`.

---

### T4: Reimportação do catálogo não é bloqueada pela TWDA

**What**: Somente testes na fronteira F1: uma reimportação de catálogo que poda carta, clã ou disciplina usados por deck TWDA conclui com sucesso; a linha fica com `card_id` nulo e snapshot intacto; arquétipo textual e tags permanecem. Nenhuma mudança em `Catalog::Importer` é esperada (FK SET NULL e ausência de FK para clã/disciplina); se o teste revelar bloqueio, corrigir o esquema, não o importador.
**Where**: `test/models/catalog/importer_test.rb`
**Also**: none
**Depends on**: T3
**Reuses**: helpers de ZIP de `test/models/catalog/importer_test.rb`
**Requirement**: TWDA-08

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-08): reimportação sem a carta X, usada só por uma linha TWDA, retorna `success?`; a linha existe com `card_id` nulo, `external_card_id == X` e `printed_name` original
- [x] Tests: carta X também num `deck_cards` continua falhando com `card_in_deck` (AD-010 preservada) e a linha TWDA não muda
- [x] Tests: poda de clã e de disciplina referenciados por `archetype_clan`/tag conclui; deck TWDA mantém `archetype_label`
- [x] Gate check passes (Build N3, última tarefa da fase: `bin/ci`)

**Tests**: integration
**Gate**: build

**Commit**: `test(twda-ingest): garantir que a poda do catálogo preserva linhas TWDA`

**Evidence**: commit `351d7cc`; Build N3 `bin/ci`: 657 runs, 0 falhas, 0 erros, 0 skips, EXIT=0; testes em `test/models/catalog/importer_test.rb`.

---

### T5: Resultado e erros da importação TWDA

**What**: Em `Catalog::ImportResult`, extrair o literal `"catalog.import"` para `private def i18n_scope` (sem mudar mensagens da F1); `Twda::ImportResult < Catalog::ImportResult` com `i18n_scope = "twda.import"` e `messages` que imprime no máximo 50 avisos `card_missing`/`kind_mismatch` seguidos de `more_unresolved` ("e mais N"), mantendo todos em `warnings`; `Twda::ImportError = Data.define(:key, :deck_id, :card_id, :field, :value, :count)` com opcionais; locale `twda.import.*` (`usage`, `success` com `decks/events/countries/lines/resolved/unresolved/removed`, `failure`, `error`, `warning` e `problems.*` de todas as chaves do design: `file_not_found`, `file_too_large`, `invalid_encoding`, `invalid_json`, `not_a_deck_object`, `missing_field`, `invalid_field`, `id_mismatch`, `duplicate_card`, `too_many_errors`, `import_in_progress`, `card_missing`, `kind_mismatch`, `more_unresolved`, `event_conflict`).
**Where**: `app/models/twda/import_result.rb`
**Also**: `app/models/catalog/import_result.rb`, `app/models/twda/import_error.rb`, `config/locales/pt-BR.yml`, `test/models/twda/import_result_test.rb`
**Depends on**: None (Phase 1 complete)
**Reuses**: `Catalog::ImportResult`
**Requirement**: TWDA-04, TWDA-07, TWDA-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: `Twda::ImportResult.failure([...])` devolve instância da subclasse com `success? == false`; `messages` de sucesso traz o resumo pt-BR com todas as contagens; cada chave de problema renderiza com seus campos (deck, carta, campo, valor, contagem) (TWDA-04)
- [x] Tests (TWDA-04/07): 60 avisos `card_missing` distintos → `warnings.size == 60`; `messages` mostra 50 deles + a linha "e mais 10"; outros avisos (`event_conflict`) não entram no limite
- [x] Tests (regressão F1): `test/models/catalog/importer_test.rb` e `test/integration/catalog_import_task_test.rb` continuam verdes; mensagens do catálogo idênticas
- [x] Gate check passes (Quick N2 + `test/models`; locale → `raise_on_missing_translations`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(twda-ingest): definir o resultado operacional da importação TWDA`

**Evidence**: commit `cd0b50b`; N2 `test/models` + `catalog_import_task_test`: 443 runs, 0 falhas, 0 erros, 0 skips; testes em `test/models/twda/import_result_test.rb`.

---

### T6: Leitura e validação estrutural do JSON KRCG

**What**: `Twda::Source.read(path)` → resultado com `dataset` ou erros, conforme design ("Fluxo de importação" passo 2 e "Validação estrutural"): `MAX_BYTES = 64 MiB` checado antes de ler; UTF-8; `JSON.parse`; topo objeto não vazio; validação por deck/evento/placar/país/linha acumulando até 50 erros + `too_many_errors`; normalização (strings verbatim, ausente/`null` → `nil`, `kind` → `crypt`/`library`, `types` unidos por `/`, `position` pela ordem); `Dataset` com `countries`, `events` por `identity_key` (primeiro deck em ordem de `external_id` vence; aviso `event_conflict`), `decks` e `lines`. Sem acesso ao banco.
**Where**: `app/models/twda/source.rb`
**Also**: `test/models/twda/source_test.rb`
**Depends on**: T5
**Reuses**: `Twda::Event.identity_key_for`, `Twda::ImportError`, `test/fixtures/files/twda_sample.json`
**Requirement**: TWDA-01, TWDA-02, TWDA-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-01): a amostra produz 8 decks, 312 linhas, eventos/países esperados e preserva comentário de deck, comentário de linha, nome com diacrítico, evento online
- [x] Tests (TWDA-02): arquivo inexistente, > `MAX_BYTES` (stub de tamanho), bytes não UTF-8, JSON inválido, array no topo, objeto vazio, `id` ausente/divergente da chave, `name` não string, `cards` vazio/não array, linha com `count` 0/1000/`"2"`, `kind` desconhecido, `id` não inteiro, carta duplicada no deck, evento sem `date` ou data inválida → erro identificado por deck/campo
- [x] Tests (D1): `name: ""` é válido e preservado
- [x] Tests (TWDA-05): país, placar, `end_date` nulos e chaves opcionais ausentes viram `nil` sem erro; placar com subchave ausente → `invalid_field`
- [x] Tests (D2): dois decks com a mesma URL e eventos diferentes geram 2 eventos; dois decks sem URL e mesma chave composta geram 1; metadados divergentes na mesma chave → aviso `event_conflict` e vence o primeiro `external_id`
- [x] Tests: 60 registros inválidos → 50 erros + `too_many_errors`
- [x] Gate check passes (Build N3, última tarefa da fase: `bin/ci`)

**Tests**: unit
**Gate**: build

**Commit**: `feat(twda-ingest): ler e validar o JSON da TWDA antes de gravar`

**Evidence**: commit `95c8429`; Build N3 `bin/ci`: 693 runs, 0 falhas, 0 erros, 0 skips, EXIT=0; testes em `test/models/twda/source_test.rb`.

---

### T7: Classificação de arquétipo

**What**: `Twda::Archetype.call(crypt_lines, clans_by_card:, disciplines_by_card:)` → `{ clan:, tags:, label: }`, função pura com a regra exata do design (cópias por clã, multiclã conta em todos, empate por `[transliterate.downcase, nome]`, tag quando `2 * cópias_com_d >= total` do clã dominante, nível indiferente, tags por `abbrev.downcase`, `label = "Clã (t1 t2)"`, sem clã → tudo nulo/vazio); `twda.archetype.none` ("Sem clã") no locale.
**Where**: `app/models/twda/archetype.rb`
**Also**: `config/locales/pt-BR.yml`, `test/models/twda/archetype_test.rb`
**Depends on**: None (Phase 2 complete)
**Reuses**: nenhum (PORO puro)
**Requirement**: TWDA-19, TWDA-20

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-19): clã dominante por cópias (não por cartas distintas); empate 6×6 resolvido pelo nome normalizado (ex.: `Ventrue` × `Tremere`, e nome acentuado/caixa diferente); carta multiclã soma nos dois
- [x] Tests (TWDA-19, limite): disciplina em exatamente metade das cópias vira tag; abaixo de metade não; total ímpar (7 cópias: 3 não, 4 sim); disciplina superior e inferior contam igual; cartas de outro clã não contam no numerador nem no total
- [x] Tests (TWDA-20): cripta sem clã resolvido, cripta vazia e só linhas não resolvidas → `clan: nil, tags: [], label: nil`
- [x] Tests: entrada embaralhada produz o mesmo resultado (determinismo)
- [x] Gate check passes (Quick N2 + `test/models`) -- base 95c8429, test/models: 482 runs, 0 failures/errors/skips, EXIT=0

**Tests**: unit
**Gate**: quick

**Commit**: `feat(twda-ingest): classificar arquétipo por clã dominante e disciplinas`

---

### T8: Importador TWDA atômico e idempotente

**What**: `Twda::Importer.new(path).call` conforme design (passo 3): `Source.read`; transação `requires_new` com `pg_try_advisory_xact_lock(Catalog::Importer::LOCK_KEY)`; mapas do catálogo em 3 consultas; resolução por `Card.id` + `kind`; `Archetype` por deck; `upsert_all` de países/eventos/decks em fatias de 1.000 (`unique_by` `code`/`identity_key`/`external_id`); substituição integral de linhas e tags com `insert_all!` em fatias de 5.000; poda de decks/eventos/países ausentes; contagens e avisos agregados por ID não resolvido (máx. 50 + `more_unresolved`).
**Where**: `app/models/twda/importer.rb`
**Also**: `test/models/twda/importer_test.rb`
**Depends on**: T7
**Reuses**: `Twda::Source`, `Twda::Archetype`, `Twda::ImportResult`, `Catalog::Importer::LOCK_KEY`, padrão `upsert`/`insert` de `Catalog::Importer`
**Requirement**: TWDA-01, TWDA-02, TWDA-03, TWDA-04, TWDA-06, TWDA-07, TWDA-19

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-01): amostra importada — metadados de deck, evento, país e placar iguais à fonte; comentários preservados
- [x] Tests (TWDA-03): segunda carga idêntica mantém contagens e IDs de eventos/decks; valor alterado na fonte (nome do deck, placar) é atualizado; deck removido da fonte é podado com suas linhas; evento/país órfãos são podados
- [x] Tests (TWDA-06/07): linha com ID existente e `kind` igual liga `card_id`; ID inexistente e ID de biblioteca marcado `Crypt` ficam com `card_id` nulo; aviso agregado por ID com contagem de linhas; 60 IDs distintos não resolvidos → 60 avisos no resultado (a impressão limitada é da T5)
- [x] Tests (TWDA-02): arquivo inválido com dados já publicados → `failure` e banco idêntico; exceção forçada após os upserts (stub) → rollback total
- [x] Tests: outra conexão segurando `Catalog::Importer::LOCK_KEY` → `import_in_progress`, nada alterado (padrão do teste de lock F1)
- [x] Tests (TWDA-19): arquétipo gravado reflete as cartas do catálogo; nova carga após mudar o clã de uma carta recalcula
- [x] Tests (TWDA-04): `counts` com decks, eventos, países, linhas, resolvidas, não resolvidas, removidos
- [x] Número de consultas SQL da carga da amostra limitado e independente do nº de decks (assert de contagem com 8 e 16 decks)
- [x] Gate check passes (Full N2) -- base a54b3d3, bin/rails test: 721 runs, 0 failures/errors/skips, EXIT=0

**Tests**: integration
**Gate**: full

**Commit**: `feat(twda-ingest): importar a TWDA em lote, atômica e idempotente`

---

### T9: Tarefa `twda:import` e medição com o arquivo real

**What**: `bin/rails twda:import FILE=/caminho/twda.json` no padrão de `lib/tasks/catalog.rake` (sem `FILE` → `twda.import.usage` em stderr e `exit 1`; sucesso → mensagens em stdout; falha → stderr e `exit 1`). `usage` avisa que o arquivo substitui toda a base TWDA e que a carga deve ser refeita após `catalog:import` (R2, R3). Medição manual com o catálogo VEKN completo em desenvolvimento e o arquivo real.
**Where**: `lib/tasks/twda.rake`
**Also**: `config/locales/pt-BR.yml`, `test/integration/twda_import_task_test.rb`
**Depends on**: T8
**Reuses**: `test/integration/catalog_import_task_test.rb`
**Requirement**: TWDA-02, TWDA-04, TWDA-10, TWDA-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-10): amostra → primeira linha de stdout é o resumo pt-BR exato com as contagens; stderr vazio; sem `exit`
- [x] Tests: sem `FILE` → uso em stderr, `exit 1`; JSON inválido → mensagem de erro pt-BR identificando o problema, `exit 1`, base intacta (TWDA-02, TWDA-04)
- [x] Antes da medição, carregar o catálogo VEKN completo no banco de desenvolvimento (`bin/rails catalog:import FILE=...`) se ainda não estiver carregado; sem isso a taxa de não resolvidas não tem significado
- [x] Medição registrada no relatório da tarefa (não versionada em teste): tempo de `twda:import` com `/tmp/claude-1831212669/twda/twda.json` em desenvolvimento (meta < 60 s), contagens finais, nº de linhas e IDs distintos não resolvidos com o catálogo completo, tempo da reimportação idêntica (R4)
- [x] Gate check passes (Full N2) -- base 004b5c1, bin/rails test: 724 runs, 0 failures/errors/skips, EXIT=0. Medição (banco isolado vtes_twda_measure, catálogo VEKN completo 1822+2390 cartas): 1ª carga 37,6 s / RSS 589 MiB; reimportação 33,5 s / 594 MiB; 4709 decks, 4708 eventos, 38 países, 174112 linhas, 0 não resolvidas; 1 aviso event_conflict (2012mosieb)

**Tests**: integration
**Gate**: full

**Commit**: `feat(twda-ingest): expor a importação da TWDA por tarefa rake`

---

### T10: Busca, filtros e ordenação de decks TWDA

**What**: `Twda::DeckSearch` conforme design (tabela de parâmetros): normalização (desconhecidos descartados, inválidos → padrão, termo ≤ 200, `page` ≥ 1), `q`/`event`/`player` com `unaccent ILIKE` e `sanitize_sql_like`, `year` por intervalo de datas, `clan` (incl. `none`), `discipline`, `archetype`, `card_id` e `card` (nome → IDs; `card_error: :card_not_found`) por `EXISTS`, `sort` por lista branca com desempate `external_id`, `results(page:)` → `Catalog::ResultPage` com `includes(event: :country)`, `options` (anos, clãs, disciplinas).
**Where**: `app/models/twda/deck_search.rb`
**Also**: `test/models/twda/deck_search_test.rb`
**Depends on**: T9
**Reuses**: `Catalog::ResultPage`, paginação/normalização de `Catalog::CardSearch`
**Requirement**: TWDA-11, TWDA-12, TWDA-13, TWDA-14, TWDA-15, TWDA-18, TWDA-21

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-11): ordem padrão por data desc e, na mesma data, `external_id` asc; 51 decks → 2 páginas de 50/1; página além da última → vazia sem consulta de registros
- [x] Tests (TWDA-12): `q` casa trecho sem caixa/acento no nome do deck, no evento e no jogador; `%`/`_` no termo são literais; `q` + filtro combinam por AND
- [x] Tests (TWDA-13): cada filtro isolado e todos combinados; `year=abc`/`year=1800` ignorados; dois decks com mesmo jogador/evento textual em eventos distintos aparecem ambos
- [x] Tests (TWDA-14): cada `sort` com desempate estável; `sort=x` → padrão; nenhum valor de `sort` chega ao SQL fora da lista branca
- [x] Tests (TWDA-18): `card_id` retorna decks com linha resolvida da carta e nunca decks onde a mesma ID externa está não resolvida; `card` por nome sem acento resolve homônimos; nome inexistente → `card_not_found` e página vazia
- [x] Tests (TWDA-21): `clan=Ventrue`, `clan=none`, `discipline=dom`, `archetype=<label>`
- [x] Tests (TWDA-15): `criteria` normalizado contém só os critérios válidos informados
- [x] Número de consultas de `results` + `options` constante para 1 e 60 decks
- [x] Gate check passes (Quick N2 + `test/models`) -- base 66d5b88, test/models: 512 runs, 0 failures/errors/skips, EXIT=0; base real (4709 decks): consulta mais cara 19,6 ms (clã+disciplina), options 16,9 ms

**Tests**: unit
**Gate**: quick

**Commit**: `feat(twda-ingest): buscar e filtrar decks vencedores`

---

### T11: Cópia de deck TWDA para deck pessoal

**What**: `Twda::DeckCopy.new(twda_deck)` conforme design: `resolved_lines`, `omitted_lines`, `quantities`, `name` (`display_name.squish` truncado a `::Deck::NAME_LENGTH.max`), `copyable?`, `create!(user)` → `::Deck` privado criado em transação com `user.decks.create!` + `replace_lines!`, ou `nil` quando não há linha resolvida.
**Where**: `app/models/twda/deck_copy.rb`
**Also**: `test/models/twda/deck_copy_test.rb`
**Depends on**: T10
**Reuses**: `Deck`, `Deck#replace_lines!`, `Deck::NAME_LENGTH`
**Requirement**: TWDA-22, TWDA-23

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-22): cria `::Deck` (não `Twda::Deck`) do usuário, `public: false`, com uma linha por carta resolvida e as quantidades da fonte; deck TWDA, suas linhas e outros decks do usuário ficam inalterados (comparação antes/depois)
- [x] Tests (TWDA-23): linhas não resolvidas ficam fora de `quantities` e aparecem em `omitted_lines` com rótulo, ID externo e quantidade; nenhuma linha resolvida → `copyable?` falso, `create!` devolve `nil` e nenhum deck é criado
- [x] Tests (nome): nome vazio (D1) usa `display_name`; nome com 120 caracteres é truncado a 100; resultado passa nas validações de `Deck`
- [x] Tests: falha no `replace_lines!` (stub) não deixa deck vazio criado
- [x] Gate check passes (Build N3, última tarefa da fase: `bin/ci`) -- base c3498ad, bin/ci EXIT=0: rubocop, bundler-audit, importmap audit, brakeman, 746 runs 0 failures/errors/skips, seeds

**Tests**: unit
**Gate**: build

**Commit**: `feat(twda-ingest): copiar lista vencedora para um deck privado`

---

### T12: Listagem pública com busca e filtros

**What**: Rota `resources :twda_decks, path: "twda", only: %i[index show]`; `TwdaDecksController#index` (`allow_unauthenticated_access`, `authenticated?` no `before_action`, parâmetros sem `\0`) com formulário GET (texto, evento, jogador, ano, clã, disciplina, carta por nome, ordenação) preenchido com os critérios, tabela nome exibido/evento/data/jogador/arquétipo (rótulo com link para filtro `archetype`), links de ordenação e paginação que preservam critérios, estado vazio e `card_not_found` em pt-BR; item "Decks vencedores" no `<nav>` do layout.
**Where**: `app/controllers/twda_decks_controller.rb`
**Also**: `config/routes.rb`, `app/views/twda_decks/index.html.erb`, `app/views/layouts/application.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/twda_decks_controller_test.rb`
**Depends on**: None (Phase 3 complete)
**Reuses**: `Twda::DeckSearch`, `CardsController#search_params`, `app/views/cards/index.html.erb` (paginação/formulário)
**Requirement**: TWDA-11, TWDA-12, TWDA-13, TWDA-14, TWDA-15, TWDA-17, TWDA-21

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-11): visitante recebe 200 com nome, torneio, data, jogador e arquétipo; deck de nome vazio mostra o texto pt-BR; ordem padrão
- [x] Tests (TWDA-12/13/21): texto + filtros pela URL retornam só os decks esperados
- [x] Tests (TWDA-14/15): links de página e de ordenação mantêm todos os critérios; campos do formulário voltam preenchidos; sem resultados → mensagem de estado vazio pt-BR
- [x] Tests (TWDA-17): rótulos, cabeçalhos e mensagens vêm do locale (`raise_on_missing_translations`); arquétipo nulo exibe "Sem clã"
- [x] Tests: `page=-1`, `sort=x`, `year=abc`, `q` com `\0` → 200; usuário autenticado vê o layout autenticado; número de consultas limitado
- [x] Gate check passes (Full N2)

**Tests**: integration
**Gate**: full

**Commit**: `feat(twda-ingest): listar decks vencedores com busca e filtros`

**Evidence**: commit `aaf306b`; Full N2 `bin/rails test`: 759 runs, 0 falhas, 0 erros, 0 skips; testes em `test/controllers/twda_decks_controller_test.rb`.

---

### T13: Página somente leitura do deck TWDA

**What**: `TwdaDecksController#show` (`find_by!(external_id:)`, 404 pt-BR) com metadados presentes do deck/evento/país/placar (nulos/vazios omitidos, sem placeholder), seções Cripta e Biblioteca em ordem da fonte com quantidade, `printed_name` + sufixos, tipos, comentário da linha, link para a carta quando resolvida e selo "não resolvida" quando não; arquétipo com links de filtro; comentário do deck como texto simples (escapado, quebras preservadas); botão "Copiar para meus decks" (visitante é levado ao login).
**Where**: `app/views/twda_decks/show.html.erb`
**Also**: `app/controllers/twda_decks_controller.rb`, `config/locales/pt-BR.yml`, `test/controllers/twda_decks_controller_test.rb`
**Depends on**: T12
**Reuses**: `Twda::Deck#deck_cards` com `includes(:card)`
**Requirement**: TWDA-05, TWDA-16, TWDA-17, TWDA-18, TWDA-20

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-16): página mostra cada linha com quantidade, rótulo da fonte, comentário e status; linha resolvida tem link para `card_path`; não resolvida tem o selo pt-BR e nenhum link (TWDA-18)
- [x] Tests (TWDA-05): deck com país, placar, `end_date`, URL, autor e comentário nulos/vazios renderiza 200 sem esses rótulos; deck completo mostra todos
- [x] Tests (TWDA-20): arquétipo nulo mostra "Sem clã"; arquétipo com tags tem links para os filtros
- [x] Tests: `external_id` inexistente → 404; comentário com `<script>` sai escapado
- [x] Número de consultas limitado (sem N+1 por linha)
- [x] Gate check passes (Full N2)

**Tests**: integration
**Gate**: full

**Commit**: `feat(twda-ingest): exibir deck vencedor somente leitura`

**Evidence**: commit `22b6605`; Full N2 `bin/rails test`: 766 runs, 0 falhas, 0 erros, 0 skips; testes em `test/controllers/twda_decks_controller_test.rb (seção show)`.

---

### T14: Decks vencedores a partir da página da carta

**What**: Link "Decks vencedores com esta carta" em `cards/show` apontando para `twda_decks_path(card_id: @card.id)`; texto no locale.
**Where**: `app/views/cards/show.html.erb`
**Also**: `config/locales/pt-BR.yml`, `test/controllers/cards_controller_test.rb`
**Depends on**: T13
**Reuses**: filtro `card_id` de `Twda::DeckSearch`
**Requirement**: TWDA-18, TWDA-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-18): a página da carta contém o link com `card_id`; seguir o link lista o deck que tem a carta resolvida e não lista o deck em que a mesma ID externa está não resolvida
- [x] Gate check passes (Full N2; fronteira `test/controllers`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(twda-ingest): ligar a página da carta aos decks vencedores`

**Evidence**: commit `d27c9d6`; Full N2 `bin/rails test`: 767 runs, 0 falhas, 0 erros, 0 skips; testes em `test/controllers/cards_controller_test.rb`.

---

### T15: Fluxo de cópia com prévia e confirmação

**What**: `resource :copy, only: %i[new create], controller: "twda_deck_copies"` aninhado em `twda_decks`; `TwdaDeckCopiesController` (autenticação obrigatória padrão): `new` mostra nome derivado, nº de linhas/cópias a copiar e a lista das omitidas; `create` recalcula com `Twda::DeckCopy`, cria e redireciona para `deck_path` com aviso que cita as omitidas, ou 422 com `nothing_to_copy`.
**Where**: `app/controllers/twda_deck_copies_controller.rb`
**Also**: `config/routes.rb`, `app/views/twda_deck_copies/new.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/twda_deck_copies_controller_test.rb`
**Depends on**: T14
**Reuses**: `Twda::DeckCopy`, padrão sem estado de `DeckImportsController`
**Requirement**: TWDA-22, TWDA-23, TWDA-24, TWDA-17

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests (TWDA-24): visitante em `new` e em `create` → redireciona ao login; contagem de `Deck` e `DeckCard` inalterada
- [x] Tests (TWDA-23): `new` lista as linhas omitidas (rótulo, ID externo, quantidade) antes de qualquer criação; nada é criado por `new`
- [x] Tests (TWDA-22): `create` cria um deck privado do usuário atual com as linhas resolvidas, redireciona para ele e mostra o aviso com o nº de omitidas; deck TWDA inalterado; outro usuário não vê o deck criado
- [x] Tests (edge TWDA-23): deck sem linhas resolvidas → `new` sem botão de confirmar e com a mensagem; `create` → 422, nenhum deck criado
- [x] Tests: `external_id` inexistente → 404
- [x] Gate check passes (Build N3, última tarefa da fase: `bin/ci`)

**Tests**: integration
**Gate**: build

**Commit**: `feat(twda-ingest): copiar deck TWDA com prévia das linhas omitidas`

**Evidence**: commit `6feb123`; Build N3 `bin/ci`: 776 runs, 0 falhas, 0 erros, 0 skips, EXIT=0; testes em `test/controllers/twda_deck_copies_controller_test.rb`.

---

### T16: Handoff do STATE e rastreabilidade da F4

**What**: Atualizar `.specs/STATE.md`: registrar AD-013 (identidade do evento por chave composta com URL, D2) e a decisão D1 conforme a resposta do usuário; Handoff com fase atual, commits da F4, medição da T9 (tempo, não resolvidas), procedimento "rodar `twda:import` após `catalog:import`" (R3) e riscos residuais. Atualizar a tabela de rastreabilidade da spec (status por TWDA-NN com tarefa) e a seção "Requirement Traceability" deste arquivo; marcar as caixas `Done when` com evidência `arquivo:linha`.
**Where**: `.specs/STATE.md`
**Also**: `.specs/features/twda-ingest/spec.md`, `.specs/features/twda-ingest/tasks.md`
**Depends on**: None (Phase 4 complete)
**Reuses**: formato do Handoff da F3 em `.specs/STATE.md`
**Requirement**: TWDA-01..TWDA-24 (somente rastreabilidade; nenhum comportamento novo)

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`

**Done when**:

- [x] AD-013 presente em `STATE.md` com decisão, motivo e custo de reverter (ou registro de que o usuário escolheu outra opção e a tarefa que a aplicou)
- [x] Handoff cita branch, commits T1–T15, resultado do último `bin/ci`, medição da T9 e riscos R2–R6 que restarem
- [x] Tabela de rastreabilidade da spec com 24/24 requisitos e suas tarefas
- [x] `validate_spec.py .specs/features/twda-ingest/spec.md --strict` sem erros (`validate_state.py` fica para depois do `validation.md` do Verifier)

**Tests**: doc-checks (validate_spec.py --strict)
**Gate**: docs

**Commit**: `docs(twda-ingest): atualizar handoff e rastreabilidade da F4`

**Evidence**: AD-013 e Handoff em `.specs/STATE.md`; spec com 24/24 requisitos `Implemented` com tarefas; `validate_spec.py --strict`: 0 erros, 0 avisos.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1:  T1 → T2 → T3 → T4
Phase 2:  T5 → T6
Phase 3:  T7 → T8 → T9 → T10 → T11
Phase 4:  T12 → T13 → T14 → T15
Phase 5:  T16
```

Lotes: B1 = Phases 1 + 2 (6, Desenvolvedor), B2 = Phase 3 (5, Arquiteto), B3 = Phases 4 + 5 (5, Desenvolvedor). Lotes em sequência. 16 tarefas > 8, então a delegação segue a skill de orquestração do ambiente (`orca-orchestrator`). Cada lote tem um só papel.

---

## Task Granularity Check

| Task | Scope | Status |
| ---- | ----- | ------ |
| T1 | 2 tabelas + 2 modelos pequenos (país só existe para o evento) | ⚠️ Coeso: uma migração |
| T2 | 2 tabelas + 2 modelos (tag só existe para o deck) | ⚠️ Coeso: uma migração |
| T3 | 1 tabela + 1 modelo | ✅ Granular |
| T4 | testes de fronteira F1 | ✅ Granular |
| T5 | 1 subclasse + 1 Data + extração de 1 método F1 | ✅ Coeso |
| T6 | 1 PORO | ✅ Granular |
| T7 | 1 PORO | ✅ Granular |
| T8 | 1 PORO | ✅ Granular |
| T9 | 1 tarefa rake + medição | ✅ Granular |
| T10 | 1 PORO | ✅ Granular |
| T11 | 1 PORO | ✅ Granular |
| T12 | 1 ação + rota + view + item de nav | ⚠️ Coeso: uma página |
| T13 | 1 ação + view | ✅ Granular |
| T14 | 1 link | ✅ Granular |
| T15 | 2 ações (prévia → confirmação) | ✅ Coeso |
| T16 | documentação | ✅ Granular |

## Diagram-Definition Cross-Check

| Task | Depends On (task body) | Diagram Shows | Status |
| ---- | ---------------------- | ------------- | ------ |
| T1 | None | start | ✅ Match |
| T2 | T1 | T1 → T2 | ✅ Match |
| T3 | T2 | T2 → T3 | ✅ Match |
| T4 | T3 | T3 → T4 | ✅ Match |
| T5 | None (Phase 1 complete) | phase start | ✅ Match |
| T6 | T5 | T5 → T6 | ✅ Match |
| T7 | None (Phase 2 complete) | phase start | ✅ Match |
| T8 | T7 | T7 → T8 | ✅ Match |
| T9 | T8 | T8 → T9 | ✅ Match |
| T10 | T9 | T9 → T10 | ✅ Match |
| T11 | T10 | T10 → T11 | ✅ Match |
| T12 | None (Phase 3 complete) | phase start | ✅ Match |
| T13 | T12 | T12 → T13 | ✅ Match |
| T14 | T13 | T13 → T14 | ✅ Match |
| T15 | T14 | T14 → T15 | ✅ Match |
| T16 | None (Phase 4 complete) | phase start | ✅ Match |

## Test Co-location Validation

| Task | Code Layer Created/Modified | Matrix Requires | Task Says | Status |
| ---- | --------------------------- | --------------- | --------- | ------ |
| T1: Eventos | Modelos AR + migração | unit | unit | ✅ OK |
| T2: Decks | Modelos AR + migração | unit | unit | ✅ OK |
| T3: Linhas | Modelo AR + migração | unit | unit | ✅ OK |
| T4: Fronteira F1 | Fronteira com F1 | integration | integration | ✅ OK |
| T5: ImportResult | PORO de domínio | unit | unit | ✅ OK |
| T6: Source | PORO de domínio | unit | unit | ✅ OK |
| T7: Archetype | PORO de domínio | unit | unit | ✅ OK |
| T8: Importer | Importador (transação, banco) | integration | integration | ✅ OK |
| T9: Rake | Tarefa rake | integration | integration | ✅ OK |
| T10: DeckSearch | PORO de domínio | unit | unit | ✅ OK |
| T11: DeckCopy | PORO de domínio | unit | unit | ✅ OK |
| T12: Listagem | Controller + rota + view | integration | integration | ✅ OK |
| T13: Detalhe | Controller + view | integration | integration | ✅ OK |
| T14: Link da carta | View + controller existente | integration | integration | ✅ OK |
| T15: Cópia | Controller + rota + view | integration | integration | ✅ OK |
| T16: Handoff | Documentação | doc-checks | doc-checks | ✅ OK |

## Requirement Traceability

| Requirement | Tasks | Status |
| ----------- | ----- | ------ |
| TWDA-01 | T1, T2, T6, T8 | Implemented |
| TWDA-02 | T6, T8, T9 | Implemented |
| TWDA-03 | T1, T2, T3, T6, T8 | Implemented |
| TWDA-04 | T5, T8, T9 | Implemented |
| TWDA-05 | T1, T2, T6, T13 | Implemented |
| TWDA-06 | T3, T8 | Implemented |
| TWDA-07 | T3, T5, T8 | Implemented |
| TWDA-08 | T3, T4 | Implemented |
| TWDA-09 | T1, T2, T3 | Implemented |
| TWDA-10 | T9 | Implemented |
| TWDA-11 | T10, T12 | Implemented |
| TWDA-12 | T10, T12 | Implemented |
| TWDA-13 | T10, T12 | Implemented |
| TWDA-14 | T10, T12 | Implemented |
| TWDA-15 | T10, T12 | Implemented |
| TWDA-16 | T13 | Implemented |
| TWDA-17 | T5, T9, T12, T13, T14, T15 | Implemented |
| TWDA-18 | T10, T13, T14 | Implemented |
| TWDA-19 | T7, T8 | Implemented |
| TWDA-20 | T7, T13 | Implemented |
| TWDA-21 | T10, T12 | Implemented |
| TWDA-22 | T11, T15 | Implemented |
| TWDA-23 | T11, T15 | Implemented |
| TWDA-24 | T15 | Implemented |

Coverage: 24 de 24 requisitos mapeados. A tabela de rastreabilidade da spec foi consolidada na T16 (24 de 24 `Implemented`, com as tarefas).
