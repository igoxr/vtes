# Card Catalog Validation Report

**Papel:** cat-Validador (Verifier independente; não implementou nada da F1; substituto aprovado do Validador opencode, Q28=A)  
**Feature:** card-catalog (F1)  
**Branch:** feature/card-catalog  
**HEAD:** d1c6c50 (diff range `main...d1c6c50`, 46 commits). Rodada 1 em a2bb744; reteste (GOV-05) em d1c6c50  
**Data:** 2026-11-22  
**Veredito:** PASS  
**Result:** PASS

---

## Reteste (GOV-05), base d1c6c50

O Arquiteto corrigiu G1–G4 em `e702cff` (só testes) e `d1c6c50` (só docs). `git diff --stat a2bb744 d1c6c50` mostra apenas `test/models/catalog/archive_test.rb`, `test/models/catalog/search/printing_filters_test.rb`, `context.md`, `design.md` e `tasks.md`. Nenhum código de produção mudou.

```text
Gate: fim de feature (reteste) | base d1c6c50 | nível exigido N3 | executado N3 (bin/ci) | modos: único
Comando: flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci (terminal Orca "cat-Validador-tests", fechado)
Setup ✅ | rubocop: 117 files, no offenses ✅ | bundler-audit: No vulnerabilities ✅
importmap audit: No vulnerable packages ✅ | brakeman: Security Warnings: 0 ✅
bin/rails test: 299 runs, 1840 assertions, 0 failures, 0 errors, 0 skips ✅ | db:seed:replant ✅
Continuous Integration passed in 27.20s | EXIT=0
db/schema.rb md5 d6e01e539770f7227f7fc4294c89009d antes e depois | HEAD d1c6c50 antes e depois | árvore sem edição durante a bateria
```

Sensor repetido em clone descartável fora da worktree (checkout d1c6c50, removido pelo caminho exato). Linha de base: 30 runs, 314 assertions, 0 failures.

| # | Mutante | Rodada 1 (a2bb744) | Reteste (d1c6c50) |
|---|---|---|---|
| M1 | `io.read(MAX_ENTRY_BYTES + 1)` → `io.read` (app/models/catalog/archive.rb:44) | Sobrevive | ✅ **Morto**: 8 runs, 1 falha em test/models/catalog/archive_test.rb:57 ("an entry stream was read without a length limit") |
| M9 | `..dates.max` → `...dates.max` (app/models/catalog/search/printing_filters.rb:62) | Sobrevive | ✅ **Morto**: 22 runs, 1 falha em test/models/catalog/search/printing_filters_test.rb:77 ("Gehenna Echo" ausente de `older` que `EOG`) |

| Gap | Status | Evidência |
|---|---|---|
| G1 | ✅ Resolvido | test/models/catalog/search/printing_filters_test.rb:69-81 (`newer` que SOB e `older` que EOG incluem o próprio set e o set de mesma data, mais um caso negativo cada); M9 morto |
| G2 | ✅ Resolvido | test/models/catalog/archive_test.rb:39-44 (espião em `Zip::InputStream#read`), :46-63 (entrada de 3× o cap; `assert_not_empty reads` garante que o espião atuou; todo `read` tem limite ≤ cap+1 e entrega ≤ cap+1 bytes); M1 morto |
| G3 | ✅ Resolvido | .specs/features/card-catalog/context.md:133-139 (Q22–Q28). Q24=A (:135), fiel a `printing_filters.rb:47-49` e `printing_filters_test.rb:153`. Q25=A (:136): `newer`/`older` inclusivos, `not_newer`/`not_older`/`first`/`reprint` estritos, fiel a `printing_filters.rb:61-68`, :79 |
| G4 | ✅ Resolvido | .specs/features/card-catalog/design.md:52, :377 e tasks.md:631 agora dizem que o empate entra em `newer`/`older` (Q25=A) e é estrito nos demais modos, coerente com design.md:370-375 e o código |

Observação (sem severidade): o espião `ReadSpy` é aplicado com `prepend` em `Zip::InputStream` para todo o processo de teste. Ele não faz nada fora do teste porque só grava quando `Thread.current[:archive_reads]` está definido, e o `ensure` em archive_test.rb:61-62 limpa esse valor.

`python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_state.py card-catalog` → `validate_state: 0 error(s) across [card-catalog]` (saída 0).

As seções abaixo são o registro da rodada 1 (a2bb744). Os status de rastreabilidade e o veredito final no fim deste relatório refletem o reteste.

---

## Summary (rodada 1, a2bb744)

O comportamento das 33 exigências (CAT-01..CAT-33) está implementado e o gate N3 (`bin/ci`) passou no nível exigido: **298 runs, 1801 assertions, 0 failures, 0 errors, 0 skips, EXIT=0**. Os dados reais do `vtes_development` (leitura somente) batem com o registro da T29. O veredito é PARTIAL, e não PASS, porque o sensor de discriminação deixou **2 mutantes sobreviventes** contra a suíte inteira:

1. `older` exclusivo (quebra de Q25, inclusividade) não é detectado (G1).
2. Leitura sem limite do ZIP (`io.read` sem cap) não é detectada; o teste `test/models/catalog/archive_test.rb:38` só confere o erro (G2).

Nenhum dos dois é defeito do código atual (o código está correto por inspeção, `app/models/catalog/search/printing_filters.rb:62` e `app/models/catalog/archive.rb:44`), mas o Done-when correspondente (T7, T19) não tem teste que prove o que afirma. Pela regra evidência-ou-zero, CAT-25 fica Partial e T7/T19 ficam Partial até os testes de fixação existirem. CAT-05 (rejeitar e manter o catálogo publicado) está provado; G2 afeta só a sub-afirmação de limite de memória da T7 e do risco R1 do design. Há ainda 2 lacunas de documentação (G3, G4).

---

## Gate N3

```text
Gate: fim de feature | base a2bb744 | nível exigido N3 | executado N3 (bin/ci) | modos: único (sem chave dual)
Comando: flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci
  (PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root; terminal Orca "cat-Validador-tests", fechado ao fim)
Setup ✅ | rubocop: 117 files, no offenses ✅ | bundler-audit: No vulnerabilities ✅
importmap audit: No vulnerable packages ✅ | brakeman: Security Warnings: 0 ✅
bin/rails test: 298 runs, 1801 assertions, 0 failures, 0 errors, 0 skips ✅ | db:seed:replant ✅
Continuous Integration passed in 27.14s | EXIT=0
N3: exigido por fim de feature/antes de merge | Não coberto: navegador, build Docker | Veredito do gate: verde
```

| Verificação | Antes | Depois |
|---|---|---|
| `git rev-parse --short HEAD` | a2bb744 | a2bb744 |
| `git status --short` | limpo | limpo (exceto este `validation.md`) |
| `md5sum db/schema.rb` | d6e01e539770f7227f7fc4294c89009d | d6e01e539770f7227f7fc4294c89009d |
| Edição da árvore durante a bateria | nenhuma | — |

Log: `tmp/validator-gate.log` (ignorado pelo git). Repetição: não necessária (sem falha).

Integridade dos testes: nenhum arquivo de teste removido em `main...HEAD`; nenhuma linha removida em `test/` (`git diff --numstat` sem deleções); nenhum `skip`/`pending` em `test/**`.

---

## Dados reais (`vtes_development`, transação READ ONLY)

| Métrica | Esperado (T29) | Observado | Status |
|---|---|---|---|
| cards | 4212 | 4212 | ✅ |
| crypt / library | 1822 / 2390 | 1822 / 2390 | ✅ |
| card_sets (derivados) | 132 (12) | 132 (12) | ✅ |
| printings / printing_segments | 9721 / 11063 | 9721 / 11063 | ✅ |
| IDs VEKN | 100001..201823 | min 100001, max 201823 | ✅ |
| printing (card, set) duplicada | 0 | 0 | ✅ |
| carta sem impressão | — | 0 | ✅ |
| colunas json/jsonb (schema public) | 0 | 0 | ✅ |
| extensão `unaccent` | presente | presente | ✅ |
| `name_search <> unaccent(name)` | 0 | 0 (ex.: 200290 "Corine Marcón" → "Corine Marcon") | ✅ |

Buscas reais pelo `Catalog::CardSearch` em `bin/rails runner` com `default_transaction_read_only = on` (escrita confirmada como bloqueada): crypt 1822 e library 2390 sem critérios; `CELESTE` → 2; `marcon` (nome) → 2; seita crypt `not_required` → 0 (toda cripta real tem seita reconhecida: 109+625+20+379+83+606 = 1822), library `not_required` → 2178; `imbued` crypt 20 / library 5; BCP library 1040; POD library 521; `NB26` → 0 (Q17); regex `^aabbt` → 1; `(abc` → `:invalid_regex`; padrão aninhado `^(a+)+(b+)+(c+)+\1\2\3$` → 0,02 s; 55 opções de expansão; `/cards/200001` → `200001-aabbt-kindred`. Traits reais vêm só de `Adv`, `Banned`, `Burn Option` e itens de `Requirement` (crypt: `advanced` 65, `banned` 2; nenhuma trait de texto).

---

## Requirement → Evidence Matrix

### P1: Importar catálogo oficial

| Req | Evidência de código | Evidência de teste | Status |
|---|---|---|---|
| CAT-01 | app/models/catalog/archive.rb:5, :36-56; app/models/catalog/csv_table.rb:5, :23; app/models/catalog/dataset_builder.rb:25; app/models/catalog/importer.rb:12-26 | test/models/catalog/archive_test.rb:4; test/models/catalog/csv_table_test.rb:10, :20; test/models/catalog/dataset_builder_test.rb:17; test/models/catalog/importer_test.rb:18, :30; dados reais (tabela acima) | ✅ Done |
| CAT-02 | app/models/catalog/dataset_builder.rb:166 (`apply_meta`); app/models/catalog/attribute_classifier.rb:29-43 | test/models/catalog/dataset_builder_test.rb:50; test/models/catalog/importer_test.rb:30 | ✅ Done |
| CAT-03 | app/models/catalog/set_field.rb:13-26; app/models/catalog/dataset_builder.rb:156; app/models/card.rb:8-9 (artistas na carta) | test/models/catalog/set_field_test.rb:10-58; test/models/catalog/dataset_builder_test.rb:60; test/models/catalog/importer_test.rb:30 | ✅ Done |
| CAT-04 | app/models/catalog/importer.rb:50-60, :86-99 (upsert por chave natural, IDs VEKN como PK) | test/models/catalog/importer_test.rb:60, :75; T29: duas importações reais com md5 de IDs idênticos (tasks.md:917-918); mutante M8 morto | ✅ Done |
| CAT-05 | app/models/catalog/importer.rb:14-23 (nada escrito antes da validação), :31 (uma transação), :32 (advisory lock); app/models/catalog/archive.rb:44 (cap) | test/models/catalog/importer_test.rb:94, :109, :124; test/models/catalog/csv_table_test.rb:33-89; test/models/catalog/archive_test.rb:13, :21, :46 | ✅ Done (G2 afeta só o limite de memória da T7/R1, não a rejeição atômica) |
| CAT-06 | app/models/catalog/dataset_builder.rb:57, :166; app/models/catalog/import_result.rb:12-21; lib/tasks/catalog.rake:10-12 | test/models/catalog/dataset_builder_test.rb:74; test/integration/catalog_import_task_test.rb:38 | ✅ Done |
| CAT-07 | db/schema.rb (tabelas relacionais, FKs, checks); db/migrate/20261121120000..120500 | test/models/card_test.rb:69 (sem json/jsonb); consulta real: 0 colunas json | ✅ Done |
| CAT-21 | app/models/printing.rb:4; app/models/catalog/set_field.rb:13 (set repetido soma segmentos) | test/models/printing_test.rb:14; test/models/catalog/set_field_test.rb:18, :58; test/controllers/cards_controller_test.rb:453 | ✅ Done |

### P1: Buscar e filtrar cartas

| Req | Evidência de código | Evidência de teste | Status |
|---|---|---|---|
| CAT-08 | app/models/catalog/card_search.rb:6, :16, :45 (`Card.where(kind:)`); app/views/cards/index.html.erb:4-11 | test/models/catalog/card_search_test.rb:21, :31; test/controllers/cards_controller_test.rb:85, :91, :97 | ✅ Done |
| CAT-09 | app/models/catalog/search/text_term.rb:12-14 (`ILIKE unaccent`); app/models/catalog/importer.rb:110-111 | test/models/catalog/card_search_test.rb:38, :58; test/models/card_set_test.rb:35; test/models/catalog/importer_test.rb:53 | ✅ Done |
| CAT-10 | app/models/catalog/search/crypt_filters.rb:6-17; app/models/catalog/search/library_filters.rb:6-8; app/models/catalog/filter_options.rb:14-31; app/views/cards/_search_form.html.erb:24-46 | test/models/catalog/search/crypt_filters_test.rb:13-72; test/models/catalog/search/library_filters_test.rb:32-92; test/controllers/cards_controller_test.rb:133, :143 | ✅ Done |
| CAT-11 | app/models/catalog/search/crypt_filters.rb:9-15 (filtros encadeados = AND); app/models/catalog/card_search.rb:45-46 | test/models/catalog/search/crypt_filters_test.rb:80; test/models/catalog/search/library_filters_test.rb:100; test/models/catalog/search/printing_filters_test.rb:37 | ✅ Done |
| CAT-12 | app/models/catalog/search/card_conditions.rb:10-16 (`IN` = OR) | test/models/catalog/search/crypt_filters_test.rb:13; test/models/catalog/search/library_filters_test.rb:32; test/models/catalog/search/printing_filters_test.rb:37, :195 | ✅ Done |
| CAT-13 | app/models/catalog/card_search.rb:8, :53-62, :89-91; app/views/cards/_results.html.erb:3, :28-31 | test/models/catalog/card_search_test.rb:75, :90, :99; test/controllers/cards_controller_test.rb:263, :281, :312, :325 | ✅ Done |
| CAT-14 | app/views/cards/_results.html.erb:7-8; config/locales/pt-BR.yml:225 | test/controllers/cards_controller_test.rb:300 | ✅ Done |
| CAT-15 | app/controllers/cards_controller.rb:2 (`allow_unauthenticated_access`); config/routes.rb:7 | test/controllers/cards_controller_test.rb:79, :391 | ✅ Done |
| CAT-20 | app/helpers/cards_helper.rb:25-49; app/views/cards/show.html.erb:8; app/models/catalog/search/card_conditions.rb:5-6 | test/models/card_test.rb:64; test/models/catalog/dataset_builder_test.rb:152; test/models/catalog/search/crypt_filters_test.rb:50; test/models/catalog/search/library_filters_test.rb:55; test/controllers/cards_controller_test.rb:401 | ✅ Done |
| CAT-22 | app/models/catalog/search/text_term.rb:6; app/models/catalog/card_search.rb:74 | test/models/catalog/card_search_test.rb:43, :51 | ✅ Done |
| CAT-23 | app/models/catalog/search/regex_term.rb:24-27 (`~* unaccent`) | test/models/catalog/search/regex_term_test.rb:16, :21, :26 | ✅ Done |
| CAT-24 | app/models/catalog/search/regex_term.rb:11-22 (validação no PostgreSQL, sem tocar cartas), :12 (200 chars), :33-41 (`SET LOCAL statement_timeout = '2s'` em savepoint revertido); app/models/catalog/card_search.rb:29-35; app/views/cards/_search_form.html.erb:6-8; config/locales/pt-BR.yml:213-214 | test/models/catalog/search/regex_term_test.rb:32, :45, :54, :73, :82; test/controllers/cards_controller_test.rb:200, :212, :228; mutantes M3 e M6 mortos | ✅ Done |
| CAT-25 | app/models/catalog/search/printing_filters.rb:11-12, :44-84 (modos de set, first/reprint por `release_date`, Q20), :88-96 (precon), :99-101 (artista da carta); app/views/cards/_search_form.html.erb:48-63 | test/models/catalog/search/printing_filters_test.rb:37-117, :182-204; test/controllers/cards_controller_test.rb:133, :143; test/models/catalog/search/printing_filters_test.rb:69-81 (reteste); mutantes M4 e M9 mortos | ✅ Done (reteste; na rodada 1 era Partial por G1) |
| CAT-26 | app/models/catalog/attribute_classifier.rb:2-3, :13-43 (só `Adv`, `Banned`, `Title`, `Burn Option`, `Requirement`) | test/models/catalog/attribute_classifier_test.rb:55; test/models/catalog/search/crypt_filters_test.rb:72; test/models/catalog/filter_options_test.rb:42; dados reais sem trait de texto | ✅ Done |
| CAT-27 | app/models/catalog/expansions.rb:6-10 (55 chaves); config/locales/pt-BR.yml:101 (`catalog.expansions`); app/views/cards/_search_form.html.erb:52 (`ANY` padrão) | test/models/catalog/expansions_test.rb:80; test/models/catalog/filter_options_test.rb:62; test/controllers/cards_controller_test.rb:153, :168. Conferência independente: script comparou a linha CAT-27 da spec com `OPTIONS` e `pt-BR.yml` → 55 pares, mesma ordem, 0 rótulos divergentes | ✅ Done |
| CAT-28 | app/models/catalog/filter_options.rb:24; app/models/catalog/search/card_conditions.rb:20-27 (`any` = sem filtro); config/locales/pt-BR.yml:157 | test/models/catalog/filter_options_test.rb:73; test/models/catalog/search/crypt_filters_test.rb:41, :60; test/models/catalog/search/library_filters_test.rb:65, :80; test/controllers/cards_controller_test.rb:161 | ✅ Done |
| CAT-29 | app/models/catalog/attribute_classifier.rb:13-20 (Imbued pelo `Type`; prefixo `Advanced, `; lista fechada de 5) | test/models/catalog/attribute_classifier_test.rb:15, :19, :29, :37, :44, :51; test/models/catalog/dataset_builder_test.rb:144, :148; mutante M10 morto | ✅ Done |
| CAT-30 | app/models/catalog/expansions.rb:50-120 (tabela de aliases com guarda por `Full Name`/ano e segmento V5, Q18), :132-145 | test/models/catalog/expansions_test.rb:96, :103, :110, :118, :135, :143, :148, :157, :162, :194, :207, :214; test/models/catalog/search/printing_filters_test.rb:119, :127, :146, :159, :165; T14: 0 avisos no ZIP real (tasks.md:495); mutante M7 (POD em BCP) morto | ✅ Done |
| CAT-31 | app/models/catalog/search/card_conditions.rb:20-27 (`not_required` = sem atributo de seita, OR com as nomeadas) | test/models/catalog/search/crypt_filters_test.rb:55; test/models/catalog/search/library_filters_test.rb:73; mutante M2 morto | ✅ Done |
| CAT-32 | app/models/catalog/expansions.rb:4, :6-10 (chaves literais) | test/models/catalog/expansions_test.rb:80, :85; test/models/catalog/filter_options_test.rb:62 | ✅ Done |
| CAT-33 | app/models/catalog/expansions.rb:66-71 (SoNY/NBr/nome base → `5TH26`; SV5/Sabbat Paths/Fifth Edition (Sabbat) 2025 → `5TH25-SAB`) | test/models/catalog/expansions_test.rb:168, :174; test/models/catalog/search/printing_filters_test.rb:165 | ✅ Done |

### P1: Consultar carta e impressões

| Req | Evidência de código | Evidência de teste | Status |
|---|---|---|---|
| CAT-16 | app/controllers/cards_controller.rb:13-17; app/views/cards/show.html.erb; app/helpers/cards_helper.rb:27-61; app/models/card.rb:21-23 (`<id>-<slug>`) | test/controllers/cards_controller_test.rb:349, :369, :391, :420 | ✅ Done |
| CAT-17 | app/views/cards/_printings.html.erb:4-40 | test/controllers/cards_controller_test.rb:445, :460, :466, :472 | ✅ Done |
| CAT-18 | app/controllers/cards_controller.rb:4, :16, :20-22; app/views/cards/not_found.html.erb; config/locales/pt-BR.yml:263-265 | test/controllers/cards_controller_test.rb:482, :493 | ✅ Done |
| CAT-19 | todas as views de `app/views/cards/*` usam `t()`; app/models/catalog/import_result.rb:12-21; lib/tasks/catalog.rake:7; config/environments/test.rb:46 (`raise_on_missing_translations`) | test/controllers/cards_controller_test.rb:104, :175, :434, :500, :510; test/integration/catalog_import_task_test.rb:26, :50 | ✅ Done |

---

## Pontos de atenção do Orquestrador

| Ponto | Achado | Evidência |
|---|---|---|
| (a) teste que não prova o que diz | Confirmado. `archive_test.rb:38` ("is not read past the cap") passa com `io.read` sem limite (M1 sobrevive à suíte inteira). | G2 |
| (b) Regex/ReDoS | 200 chars rejeitados antes de executar (`regex_term.rb:12`; teste :45 com fronteira 200/201; M6 morto). Validação pelo motor ARE do PostgreSQL (`regex_term.rb:14`, `PG::InvalidRegularExpression`). `statement_timeout` 2 s em savepoint sempre revertido; não vaza (teste :73) e envolve count + registros (teste :82); remoção do `SET LOCAL` mata 3 testes (M3). | ✅ |
| (c) NUL em `q` | `cards_controller.rb:26-28` remove `\0` de todos os valores, inclusive arrays; testes `cards_controller_test.rb:114`, :228; M5 morto (1 erro). | ✅ |
| (d) seita | 8 opções em ordem (`filter_options.rb:24`, `pt-BR.yml:157`); `any` sem filtro; `not_required` conforme Q12=B; Imbued por `Type` (crypt) e por `Requirement` (library, Q21(1)). | ✅ |
| (d) expansão | 55 opções = CAT-27 (conferência por script); aliases CAT-30/32/33 e Q18; `ANY` sem filtro e inclui o set não mapeado (Q17=A, `printing_filters_test.rb:119`); `BCP` = 5TH26..ANT17 + PROMO, sem POD (Q19=A, `expansions.rb:14`; M7 morto). | ✅ |
| (d) impressão | Q6 (artista por carta, precon, first/reprint, 6 modos); Q20 compara `release_date`; Q24 `only` por impressão (`printing_filters.rb:47-49`, `printing_filters_test.rb:153`); Q25 `newer`/`older` inclusivos (`printing_filters.rb:61-62`): `newer` discriminado (M4 morto), `older` não (M9 sobrevive). | ⚠️ G1 |
| (e) importação | Validação total antes da escrita; transação única com `pg_try_advisory_xact_lock`; upsert por ID VEKN/chave natural; poda do que saiu da fonte (M8 morto); reimportação real com IDs estáveis (T29). | ✅ |
| (f) AD-007 | Código, rotas (`resources :cards`), tabelas e colunas em inglês (db/schema.rb); views/helpers/rake/ImportResult sem texto literal de interface (só pontuação `(`, `:`, ` | `); conteúdo da carta exibido como na fonte, escapado (`cards_helper.rb:21-23`). `config/locales/en.yml` não foi alterado pela feature. | ✅ |
| (g) catálogo público | Público (`cards_controller.rb:2`), ordenado por `lower(name_search), id` (`card_search.rb:57`), 50 por página (`card_search.rb:8`), detalhe por ID VEKN (`cards_controller.rb:16`, `card.rb:21-23`). | ✅ |
| (h) traits Q7 | Só dados estruturados (`attribute_classifier.rb:2-3`); `"Sabbat. Black Hand: …"` não gera trait (`attribute_classifier_test.rb:55`). | ✅ |

---

## Discrimination Sensor

Executado numa cópia descartável fora da worktree (`git clone` local em `<scratchpad>/sensor-clone`, checkout a2bb744), cada mutante aplicado com `sed`, rodado sob `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test PARALLEL_WORKERS=1`, e revertido com `git checkout -- .` antes do próximo. Linha de base na cópia: 100 runs, 780 assertions, 0 failures.

| # | Mutante (comportamento quebrado) | Arquivo | Testes rodados | Resultado |
|---|---|---|---|---|
| M1 | `io.read(MAX_ENTRY_BYTES + 1)` → `io.read` (leitura sem limite) | app/models/catalog/archive.rb:44 | archive_test (8 runs) e **suíte inteira (298 runs)** | ❌ **Sobrevive** (0 falhas nos dois) |
| M2 | `not_required` ignorado | app/models/catalog/search/card_conditions.rb:24 | crypt/library filters | ✅ Morto (2 falhas) |
| M3 | sem `SET LOCAL statement_timeout` | app/models/catalog/search/regex_term.rb:36 | regex_term_test | ✅ Morto (2 falhas, 1 erro) |
| M4 | `newer` exclusivo (`dates.min + 1..`) | app/models/catalog/search/printing_filters.rb:61 | printing_filters_test | ✅ Morto (1 falha) |
| M5 | NUL não removido | app/controllers/cards_controller.rb:27 | cards_controller_test | ✅ Morto (1 erro) |
| M6 | limite de 200 chars do regex removido | app/models/catalog/search/regex_term.rb:12 | regex_term_test | ✅ Morto (1 falha) |
| M7 | `POD` incluído em `BCP_KEYS` | app/models/catalog/expansions.rb:14 | expansions + printing_filters | ✅ Morto (2 falhas) |
| M8 | reimportação não remove cartas que saíram da fonte | app/models/catalog/importer.rb:60 | importer_test | ✅ Morto (1 falha) |
| M9 | `older` exclusivo (`...dates.max`) | app/models/catalog/search/printing_filters.rb:62 | printing_filters_test (21 runs) e **suíte inteira (298 runs)** | ❌ **Sobrevive** (0 falhas nos dois) |
| M10 | prefixo `Advanced, ` não removido ao derivar seita | app/models/catalog/attribute_classifier.rb:18 | attribute_classifier_test | ✅ Morto (1 falha) |

Resultado: 8 de 10 mortos. Os sobreviventes viram tarefas de correção (G1, G2). A cópia foi removida pelo caminho exato ao fim, e a worktree real ficou com `git status --short` idêntico ao da linha de base.

---

## Task Done-when Verification (T1–T30)

Os 30 commits planejados existem com a mensagem exata do `tasks.md`, e todos os itens Done-when estão marcados `[x]`.

| Task | Commit | Done-when → evidência | Status |
|---|---|---|---|
| T1 | f34fb17 | db/schema.rb:16, :95; test/models/card_set_test.rb:4, :10, :19, :31, :35 | ✅ |
| T2 | f0134eb | test/models/card_test.rb:18, :26, :37, :42, :47, :59, :64, :69 | ✅ |
| T3 | 9aab8a3 | test/models/card_lookups_test.rb:8, :19, :37, :48 | ✅ |
| T4 | 15e2d3a | test/models/discipline_test.rb:26, :38, :46, :56 | ✅ |
| T5 | dbe9065 | test/models/card_attribute_test.rb:8, :16, :23 | ✅ |
| T6 | 8a2f941 | test/models/printing_test.rb:9, :14, :33, :43, :49 | ✅ |
| T7 | 21a981e | test/fixtures/files/vekn/*.csv; test/models/catalog/archive_test.rb:4, :13, :21, :46, :56, :65. "oversized entry → error **without reading everything**": na rodada 1, :38 só provava o erro (M1); no reteste, :46-63 prova a leitura limitada (M1 morto) | ✅ Done (reteste) |
| T8 | 92f11c6 | test/models/catalog/csv_table_test.rb:20, :33, :40, :47, :54, :60, :68 | ✅ |
| T9 | 9a39fda | test/models/catalog/set_field_test.rb:10-58 | ✅ |
| T10 | fdb357e | test/models/catalog/disciplines_test.rb:15-55 | ✅ |
| T11 | bf181fe | test/models/catalog/attribute_classifier_test.rb:15-83 | ✅ |
| T30 | c89df3f | test/models/catalog/expansions_test.rb:80-214 | ✅ |
| T12 | 6744d11 | test/models/catalog/dataset_builder_test.rb:17-174 | ✅ |
| T13 | 004b730 | test/models/catalog/importer_test.rb:18, :53, :60, :75, :94, :109, :124 | ✅ |
| T14 | 8a57380 | test/integration/catalog_import_task_test.rb:26, :38, :50; contagem real tasks.md:495-497 | ✅ |
| T15 | e865c61 | test/models/catalog/card_search_test.rb:21-108 | ✅ |
| T16 | b033878 | test/models/catalog/search/regex_term_test.rb:16-82 | ✅ |
| T17 | e50582e | test/models/catalog/search/crypt_filters_test.rb:13-87 | ✅ |
| T18 | 75968da | test/models/catalog/search/library_filters_test.rb:32-100 | ✅ |
| T19 | d884ed5 | test/models/catalog/search/printing_filters_test.rb:37-174. Modos com caso positivo e negativo: `older` sem caso de fronteira (carta só no set selecionado) (M9). O texto "same date (SoB/EoG) is neither newer nor older" contradizia Q25 (G4). No reteste, :69-81 cobre a fronteira (M9 morto) e tasks.md:631 foi corrigido | ✅ Done (reteste) |
| T20 | db316e8 | test/models/catalog/search/printing_filters_test.rb:182, :189, :195 | ✅ |
| T21 | 2fed88d | test/models/catalog/filter_options_test.rb:15-73 | ✅ |
| T22 | bfd19cb | test/controllers/cards_controller_test.rb:79, :85, :91, :104, :114 | ✅ |
| T23 | 9551b7a | test/controllers/cards_controller_test.rb:133-240 | ✅ |
| T24 | 4659fe2 | test/controllers/cards_controller_test.rb:263-337 | ✅ |
| T25 | 87de79d | test/controllers/cards_controller_test.rb:349-434 | ✅ |
| T26 | 77fb68d | test/controllers/cards_controller_test.rb:445-472 | ✅ |
| T27 | bb172d6 | test/controllers/cards_controller_test.rb:482, :493 | ✅ |
| T28 | c051531 | config/environments/test.rb:46; test/controllers/cards_controller_test.rb:500, :510 | ✅ |
| T29 | f084741 (+ 8352fdd, a2bb744) | README.md:30-72 (tasks.md:913); importação real e contagens conferidas acima | ✅ |

---

## Gaps

| ID | Severidade | Evidência | Reprodução | Comportamento esperado |
|---|---|---|---|---|
| G1 | Média | app/models/catalog/search/printing_filters.rb:62 (`release_date: ..dates.max`, inclusivo, correto); test/models/catalog/search/printing_filters_test.rb:59-67 não tem carta impressa só no set selecionado nem no mesmo dia dele | Trocar `..dates.max` por `...dates.max` (M9): 298 runs, 0 falhas | Um teste de `older` que inclua uma carta impressa só no próprio set selecionado (ex.: `older` que `EOG` retorna "Berlin Ally"/"Gehenna Echo", ou `older` que `5TH21` retorna uma carta só de `V5A`), fixando `older` = `release_date <= s.release_date` (design.md:371; Q25 na brief) como já ocorre com `newer` |
| G2 | Média | app/models/catalog/archive.rb:44 (cap correto); test/models/catalog/archive_test.rb:38-44 só confere `entry_too_large` e `entries` vazio | Trocar `io.read(MAX_ENTRY_BYTES + 1)` por `io.read` (M1): 298 runs, 0 falhas | Um teste que prove que o stream não é lido além de `MAX_ENTRY_BYTES + 1` (ex.: espionar `read` do stream e conferir o argumento, ou contar os bytes entregues por um stream falso), conforme o Done-when da T7 e o risco R1 do design |
| G3 | Baixa | `grep -rn "Q2[2-5]" .specs/` → nada; a brief do Orquestrador cita Q24 (only por impressão) e Q25 (newer/older inclusivos) | Procurar Q22–Q25 em `context.md`/`spec.md`/`design.md` | Registrar Q22–Q25 em `context.md` (a interpretação de `only` só consta como nota de gate em tasks.md:635), para que a rastreabilidade das decisões não dependa da conversa |
| G4 | Baixa | design.md:377 e tasks.md:631 dizem que sets com a mesma data "count as neither newer nor older"; design.md:370-371 e o código fazem `newer` (`>=`) e `older` (`<=`) inclusivos, então um set de mesma data entra em `newer` e em `older` | Ler design.md:370-377 | Ajustar o texto: o empate não conta como "mais novo" em `not_newer` nem como "mais antigo" em `not_older`/`first`/`reprint`, mas entra em `newer`/`older` (Q25) |

Sem gaps Críticos ou Altos. Nenhum defeito de comportamento encontrado no código. **Status no reteste (d1c6c50): G1, G2, G3 e G4 resolvidos** (ver "Reteste (GOV-05)" no topo).

---

## Lacunas residuais

| Lacuna | Impacto | Mitigação |
|---|---|---|
| Sem teste de navegador / system test (`bin/ci` não roda `test:system`) | Layout, foco e teclado dos filtros (selects múltiplos, checkboxes) não verificados | Conferência manual ou system test em banco descartável numa fase de UI |
| Build Docker não executado | `BUNDLE_DEPLOYMENT=1` só verificado por `bundle check` congelado (tasks.md:923) | Rodar `docker build` antes do deploy |
| `unaccent` exige dono do banco/superusuário para `CREATE EXTENSION` em produção | Migração pode falhar num PostgreSQL gerenciado sem privilégio | README.md:60-72 documenta; confirmar no ambiente de produção |
| `pt-BR.yml` é a única fonte de texto, mas `raise_on_missing_translations` só vale em test | Chave ausente em produção mostraria o fallback do Rails | Coberto pela suíte com a flag ligada |
| Seita crypt `anarch` não tem carta no fixture (`crypt_filters_test.rb:46` só prova vazio) | Filtro `anarch` de cripta provado só pelo classificador (`attribute_classifier_test.rb:37`) e pelos dados reais (109 cartas) | Aceitável; opcional acrescentar uma carta Anarch ao fixture |
| Erro inesperado (não `ImportError`) na tarefa rake sai com stack trace em inglês | Só operador; transação revertida | Aceitável na F1 |
| Sensor executado com 1 worker; gate N3 com 2 workers | Nenhum | — |

---

## Requirement Traceability (para o Orquestrador atualizar o spec.md)

| Requirement ID | Status |
|---|---|
| CAT-01 | Done |
| CAT-02 | Done |
| CAT-03 | Done |
| CAT-04 | Done |
| CAT-05 | Done |
| CAT-06 | Done |
| CAT-07 | Done |
| CAT-08 | Done |
| CAT-09 | Done |
| CAT-10 | Done |
| CAT-11 | Done |
| CAT-12 | Done |
| CAT-13 | Done |
| CAT-14 | Done |
| CAT-15 | Done |
| CAT-16 | Done |
| CAT-17 | Done |
| CAT-18 | Done |
| CAT-19 | Done |
| CAT-20 | Done |
| CAT-21 | Done |
| CAT-22 | Done |
| CAT-23 | Done |
| CAT-24 | Done |
| CAT-25 | Done |
| CAT-26 | Done |
| CAT-27 | Done |
| CAT-28 | Done |
| CAT-29 | Done |
| CAT-30 | Done |
| CAT-31 | Done |
| CAT-32 | Done |
| CAT-33 | Done |

Coverage (final, reteste d1c6c50): 33 total; 33 Done, 0 Partial. Tarefas T1–T30 todas Done; T7 e T19 passaram a Done depois do reteste (G2, G1 resolvidos).

---

## Final Verdict

Rodada 1 (a2bb744): PARTIAL, com G1 e G2 (mutantes M1 e M9 sobreviventes) e G3 e G4 (documentação).

Reteste (d1c6c50): **PASS**.
- O gate N3 está verde no nível exigido: 299 runs, 1840 assertions, 0 failures, 0 errors, 0 skips, EXIT=0.
- Os 10 mutantes estão mortos (M1 e M9 no reteste).
- G1–G4 estão resolvidos com evidência file:line.
- CAT-01..CAT-33 estão Done.
- Nenhum código de produção mudou entre as rodadas.

Lacunas residuais, sem bloquear: navegador, build Docker e privilégio de `unaccent` em produção.

**Veredito:** PASS
