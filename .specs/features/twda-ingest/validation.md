# TWDA Ingest Validation Report

**Feature:** F4 `twda-ingest`: importação da TWDA (JSON KRCG) ligada ao catálogo por `Card.id` + `kind`, navegação/busca públicas somente leitura, arquétipo determinístico e cópia autenticada para deck privado
**Branch / base:** `feature/twda-ingest` @ `2ccd966` × base `20a46aa` (16 commits: `5690d3e..6feb123` código/testes, `2ccd966` docs)
**Validador:** twd-Validador (independente dos implementadores; não editou código, testes nem spec)
**Data:** 2026-11-25

**Veredito final (reverificação do ciclo 1, HEAD `7f6e700`):** PASS. Não resta gap Crítico, Alto nem Médio. G-03 (Baixo) segue parcialmente aberto como risco residual; ver "Reverificação (ciclo 1)" ao fim.

**Veredito da rodada 1 (`2ccd966`):** PARTIAL (histórico abaixo)

---

## Summary

Os 24 requisitos (TWDA-01..TWDA-24) estão implementados. Por inspeção, o comportamento está correto. O gate N3 (`bin/ci`) rodou no nível exigido e ficou verde: **776 runs, 4603 assertions, 0 failures, 0 errors, 0 skips**, `EXIT=0`. Rubocop deu 0 ofensas em 201 arquivos, brakeman deu 0 warnings e bundler-audit/importmap não acharam vulnerabilidades.

Também provei o comportamento com a fonte real (4.709 decks, 30,6 MB):
- `Twda::Source` aceita o arquivo inteiro sem erro, com 1 aviso `event_conflict`.
- A importação dentro de uma transação revertida grava 4.709 decks, 4.708 eventos, 38 países e 174.112 linhas. A carga leva 28,5 s e a reimportação 31,5 s, com as contagens idênticas.
- No catálogo de desenvolvimento (4.212 cartas), **100 % das 174.112 linhas resolvem** por `(id, kind)`: 0 `card_missing` e 0 `kind_mismatch`. Isso confirma o pressuposto Q2.
- O fixture `test/fixtures/files/twda_sample.json` tem 8 registros, todos **idênticos** (igualdade dos objetos JSON) aos de mesma chave na amostra real.

O sensor de discriminação matou 22 de 25 mutantes. Restam **3 sobreviventes reais**, e em todos o código atual está correto:
1. **M01:** remover a checagem de esquema `http(s)` da URL do evento (`app/views/twda_decks/show.html.erb:8`) não quebra nenhum teste. Uma URL `javascript:` viraria link clicável. Não há teste que fixe esse controle de segurança (G-01, **Médio**).
2. **M16:** inverter o desempate por `external_id` do `sort=event` não quebra nenhum teste (G-02, Baixo).
3. **M21:** ampliar o limite superior do filtro de ano (`year + 2`) não quebra nenhum teste (G-03, Baixo).

Pela regra evidência-ou-zero, e seguindo o precedente de `deck-builder/validation.md`, o veredito é **PARTIAL**: o código está correto, mas há um mutante sobrevivente sem teste de fixação num controle de segurança. Não há achado Crítico nem Alto.

| Severidade | Nº | IDs |
|---|---|---|
| Crítico | 0 | — |
| Alto | 0 | — |
| Médio | 1 | G-01 |
| Baixo | 3 | G-02, G-03, G-04 |

---

## Gate N3

```text
Gate: fim de fase F4 (antes do merge) | base 20a46aa | nível exigido N3 | executado N3 (bin/ci) | modos: único (sem chave dual)
Seleção: manual (projeto sem bin/testes-afetados nem skill de projeto de testes) → N3 por fim de fase
Comando (terminal Orca "twd-Validador-tests", fechado ao fim):
  (export PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2;
   flock /tmp/vtes-test-db.lock bin/ci) > tmp/validador-ci.log 2>&1; echo "EXIT=$?" >> tmp/validador-ci.log
Setup ✅ | Style: rubocop 201 files, no offenses ✅ | bundler-audit: No vulnerabilities found ✅
importmap audit ✅ | brakeman: Security Warnings: 0 ✅
Tests: Rails: 776 runs, 4603 assertions, 0 failures, 0 errors, 0 skips ✅ | Tests: Seeds (db:seed:replant) ✅
Continuous Integration passed in 51.95s | EXIT=0
Não coberto: navegador (projeto sem system tests); concorrência real de duas importações simultâneas
  (coberta só pelo teste de lock com segunda conexão, importer_test.rb:214)
Veredito do gate: PASS no nível exigido; o veredito final é PARTIAL pelo sensor (G-01)
```

| Verificação | Antes | Depois (bateria + sondas + mutantes) |
|---|---|---|
| `git rev-parse --short HEAD` | 2ccd966 | 2ccd966 |
| `git status --short` | limpo | limpo, exceto este `validation.md` (`tmp/` é ignorado) |
| `md5sum db/schema.rb` | = HEAD (medido só ao fim; `git status` limpo antes e depois) | 5068ffe9fa7b012e908aa109a94f4fac |
| Edição da árvore durante a N3 | nenhuma (sondas e mutantes só depois do `EXIT=`; mutantes numa cópia `git archive` no scratchpad) | n/a |

**Repetição:** não foi necessária, porque nenhum teste falhou.

**Sondas adicionais:**
- **Banco de teste, sob o mesmo `flock`:** `bin/rails runner` com `RAILS_ENV=test`. `Twda::Importer` rodou duas vezes com `/tmp/claude-1831212669/twda/twda.json` dentro de `ActiveRecord::Base.transaction { …; raise ActiveRecord::Rollback }`, e as contagens TWDA ficaram iguais às de antes. As sequências de ID avançam, o que é inócuo.
- **Banco de desenvolvimento:** uma leitura `psql -Atc "select id, kind from cards"` (SELECT apenas) para medir a resolução da fonte real. Nenhuma migration, seed ou escrita.
- **Validadores determinísticos:** `validate_spec.py spec.md --strict` e `validate_tasks.py tasks.md --strict` deram 0 erros e 0 avisos. `validate_state.py twda-ingest`, rodado depois deste relatório, deu 0 erros.

**Integridade dos testes:**
- Em `git log -p 20a46aa..HEAD -- test/` não há nenhuma linha removida, nem `skip`/`pending` adicionados.
- Os arquivos de teste preexistentes só ganharam casos: `test/models/catalog/importer_test.rb:190,204,217` e `test/controllers/cards_controller_test.rb:533`.
- A contagem de testes subiu: 721 (gate T8), 746 (T11), 776 (este gate).

---

## Requirement → Evidence Matrix

### P1: Importar arquivo TWDA

| ID | Código | Testes (`file:line`) | Status |
|---|---|---|---|
| TWDA-01 | `app/models/twda/source.rb:61-77,101-118,154-190`; `app/models/twda/importer.rb:36-39`; migrations `db/migrate/20261124130000_create_twda_countries_and_events.rb:3-31`, `20261124131000_create_twda_decks.rb:6-24` | `test/models/twda/source_test.rb:43,56,70`; `test/models/twda/importer_test.rb:43,62` (M24 morto); fonte real: 4.709 decks sem erro | ✅ |
| TWDA-02 | `source.rb:40-53` (arquivo/tamanho/encoding/JSON/objeto), `:79-88` (erro rejeita tudo), `:121-130`, `:192-218`; `importer.rb:17-22` (nada é escrito sem `success?`), `:27` (transação) | `source_test.rb:91,95,102,106,110,118,122,128,134,140,151,159,171,180,267,277,287`; `importer_test.rb:179,193`; `test/integration/twda_import_task_test.rb:54`; M09, M10, M18, M19 mortos | ✅ |
| TWDA-03 | `importer.rb:80-104` (upsert por `code`/`identity_key`/`external_id`, poda de decks), `:106-122` (linhas substituídas e órfãos podados); `app/models/twda/event.rb:13-17` (AD-013); índices únicos `20261124131000_create_twda_decks.rb:21`, `20261124132000_create_twda_deck_cards.rb:18` | `importer_test.rb:92,105,122`; `event_test.rb:12,21,26,51`; `deck_test.rb:16`; `deck_card_test.rb:32`; M07, M08 mortos | ✅ |
| TWDA-04 | `importer.rb:42-47`; `app/models/twda/import_result.rb`; `config/locales/pt-BR.yml:171` (`twda.import`) | `import_result_test.rb:18,26,31,56,64,77`; `importer_test.rb:80`; `twda_import_task_test.rb:28` | ✅ |
| TWDA-05 | `source.rb:132-145` (placar ausente = nulo), `:178-190`, `:235-244` (ausente → `nil`); `show.html.erb:9-26` (só metadados presentes) | `source_test.rb:198,220`; `event_test.rb:36`; `twda_decks_controller_test.rb:259` | ✅ |
| TWDA-06 | `importer.rb:63-73` (liga só se o ID existe com o mesmo `kind`); `source.rb:202-218` (preserva ID, rótulo, sufixos, quantidade, tipos, comentário) | `importer_test.rb:62,142` (M05 morto); fonte real × catálogo de desenvolvimento: 174.112/174.112 resolvidas | ✅ |
| TWDA-07 | `importer.rb:69` (`card_missing`/`kind_mismatch`), `:124-133` (aviso por ID, sem abortar) | `importer_test.rb:142,164`; `import_result_test.rb:64`; `deck_card_test.rb:51` | ✅ |
| TWDA-08 | `20261124132000_create_twda_deck_cards.rb:7` (`on_delete: :nullify`, AD-012); arquétipo é snapshot textual sem FK (`20261124131000_create_twda_decks.rb:3-5,18-19,33`); `app/models/twda/deck_card.rb:9` | `deck_card_test.rb:60`; `test/models/catalog/importer_test.rb:190,204,217` | ✅ |
| TWDA-09 | 3 migrations relacionais com FKs (`RESTRICT` evento/país, `CASCADE` linhas/tags, `SET NULL` carta), `CHECK`s e índices; sem `jsonb`/array | `event_test.rb:77` (sem `jsonb`/array nas tabelas `twda_*`); `deck_test.rb:22,46,53,62`; `deck_card_test.rb:20,27,45` | ✅ |
| TWDA-10 | `lib/tasks/twda.rake:3-13`; `config/routes.rb:8-9` (só `index`/`show` e cópia autenticada; sem endpoint de importação) | `twda_import_task_test.rb:28,45,54` (M19 morto) | ✅ |

### P1: Navegar e buscar decks vencedores

| ID | Código | Testes (`file:line`) | Status |
|---|---|---|---|
| TWDA-11 | `app/models/twda/deck_search.rb:7,18-23,42-54`; `app/views/twda_decks/index.html.erb`; `app/controllers/twda_decks_controller.rb:4,10-14` | `deck_search_test.rb:35,44` (M14 morto); `twda_decks_controller_test.rb:29,40,50` | ✅ |
| TWDA-12 | `deck_search.rb:12-16,85-90` (`unaccent ILIKE` com `sanitize_sql_like` e bind) | `deck_search_test.rb:62,74,84` (M13 morto); `twda_decks_controller_test.rb:71` | ✅ |
| TWDA-13 | `deck_search.rb:67-83,92-97` | `deck_search_test.rb:94,106,116`; `twda_decks_controller_test.rb:71` | ✅ (limite superior do ano sem fixação: G-03) |
| TWDA-14 | `deck_search.rb:18-23` (lista fechada), `:49` (`SORTS.fetch`), `:132` (só chaves conhecidas) | `deck_search_test.rb:126,137` (M15, M17 mortos; tentativa de injeção em `:142`) | ✅ (desempate de `sort=event` sem fixação: G-02) |
| TWDA-15 | `deck_search.rb:122-134` (`criteria` normalizado); `index.html.erb:5-6,44-52` | `deck_search_test.rb:201`; `twda_decks_controller_test.rb:113,128,149,159,171` | ✅ |
| TWDA-16 | `twda_decks_controller.rb:16-19`; `show.html.erb:44-68` | `twda_decks_controller_test.rb:222,241,302` (M20 morto) | ✅ |
| TWDA-17 | `config/locales/pt-BR.yml:171,199,220`; `config/environments/test.rb:46` (`raise_on_missing_translations`); views sem texto literal (só `x` de quantidade e separadores) | `twda_decks_controller_test.rb:58,149,287`; `import_result_test.rb:18` | ✅ |
| TWDA-18 | `deck_search.rb:105-120` (filtro só por `card_id` resolvido; nome exato sem caixa/acento, conforme `design.md:153`); `app/views/cards/show.html.erb:3`; `show.html.erb:58-62` | `deck_search_test.rb:150,160`; `test/controllers/cards_controller_test.rb:533`; `twda_decks_controller_test.rb:95,222` (M25 morto) | ✅ |

### P1: Classificar e reutilizar decks

| ID | Código | Testes (`file:line`) | Status |
|---|---|---|---|
| TWDA-19 | `app/models/twda/archetype.rb:12-26`; `importer.rb:51-61,75-78` | `archetype_test.rb:13,20,27,35,46,60,68,77,89,100,124`; `importer_test.rb:231,244` (M11, M12 mortos) | ✅ |
| TWDA-20 | `archetype.rb:8,15`; `show.html.erb:38-40`; `pt-BR.yml` `twda.archetype.none` | `archetype_test.rb:109,113,118`; `twda_decks_controller_test.rb:58,274` | ✅ |
| TWDA-21 | `deck_search.rb:10,72-78,99-103` | `deck_search_test.rb:177` (M22 morto); `twda_decks_controller_test.rb:71` | ✅ |
| TWDA-22 | `app/models/twda/deck_copy.rb:18,23-31` (`public: false`, transação, só leitura da TWDA); `app/controllers/twda_deck_copies_controller.rb:12-20` (`Current.user`, sem ID de dono vindo do usuário) | `deck_copy_test.rb:26,73,82,94`; `twda_deck_copies_controller_test.rb:72` (outro usuário → 404), `:94,102` (M04 morto) | ✅ |
| TWDA-23 | `deck_copy.rb:11-13,20,24`; `app/views/twda_deck_copies/new.html.erb:5-37` | `deck_copy_test.rb:46,59`; `twda_deck_copies_controller_test.rb:41,58,111` (M23 morto) | ✅ |
| TWDA-24 | `twda_deck_copies_controller.rb` sem `allow_unauthenticated_access` → `require_authentication` (`app/controllers/concerns/authentication.rb:5`) | `twda_deck_copies_controller_test.rb:30` (M03 morto) | ✅ |

### Edge cases do spec

| Edge case | Evidência | Status |
|---|---|---|
| Placar/país/data final/URL/comentário nulos → só o que existe | `show.html.erb:9-26`; `twda_decks_controller_test.rb:259`; `source_test.rb:198` | ✅ |
| Mesmo texto de evento/jogador em registros distintos não colapsa | `deck_search_test.rb:116`; `source_test.rb:237` (D2) | ✅ |
| Poda de carta referenciada retém linha + snapshot | `deck_card_test.rb:60`; `catalog/importer_test.rb:190` | ✅ |
| Empate de clã/disciplina é determinístico | `archetype_test.rb:20,27,124` | ✅ |
| Cópia sem linhas resolvidas não cria deck vazio | `deck_copy_test.rb:59`; `twda_deck_copies_controller_test.rb:58,111` | ✅ |

---

## Done when (T1–T16)

Todas as caixas de `tasks.md` estão marcadas. Conferi cada uma contra o código e os testes:

| Tarefa | Evidência principal | Status |
|---|---|---|
| T1 Países/eventos | `event_test.rb:12,21,26,31,36,44,51,58,64,69,77` | ✅ |
| T2 Decks/tags | `deck_test.rb:16,22,29,38,46,53,62,71,78,84,90` | ✅ |
| T3 Linhas | `deck_card_test.rb:20,27,32,38,45,51,60,73,81` | ✅ |
| T4 Poda do catálogo | `catalog/importer_test.rb:190,204,217` | ✅ |
| T5 ImportResult | `import_result_test.rb:8,18,26,31,56,64,77,85`; regressão F1 verde na N3 | ✅ |
| T6 Source | amostra `source_test.rb:43,56`; rejeições `:91,95,102,106,110,118,122,128,134,140,151,159,171,180`; D1 `:191`; TWDA-05 `:198,220`; D2 `:237,247,255`; limite de erros `:267`; fonte real aceita | ✅ |
| T7 Arquétipo | dominante/empate/multiclã `archetype_test.rb:13,20,27,35`; limites `:46,60,68,77,89,100`; TWDA-20 `:109,113,118`; determinismo `:124` | ✅ |
| T8 Importador | TWDA-01 `importer_test.rb:43,62`; TWDA-03 `:92,105,122`; TWDA-06/07 `:142,164`; TWDA-02 `:179,193`; lock `:214`; TWDA-19 `:231,244`; TWDA-04 `:80`; SQL constante `:260` | ✅ |
| T9 Tarefa rake + medição | `twda_import_task_test.rb:28,45,54`; medição registrada em `tasks.md:368`; reproduzida aqui (28,5 s, catálogo de teste) | ✅ |
| T10 Busca | TWDA-11 `deck_search_test.rb:35,44`; TWDA-12 `:62,74,84`; TWDA-13 `:94,106,116`; TWDA-14 `:126,137`; TWDA-18 `:150,160`; TWDA-21 `:177`; TWDA-15 `:201`; consultas `:214` | ✅ (G-02, G-03) |
| T11 Cópia (domínio) | `deck_copy_test.rb:26,46,59,73,82,94` | ✅ |
| T12 Listagem | TWDA-11 `twda_decks_controller_test.rb:29,40,50`; TWDA-12/13/21 `:71,95`; TWDA-14/15 `:113,128,149,159`; TWDA-17 `:58`; parâmetros inválidos `:171`; layout autenticado `:184`; consultas `:195` | ✅ |
| T13 Página do deck | TWDA-16/18 `twda_decks_controller_test.rb:222`; TWDA-05 `:241,259`; TWDA-20 `:274`; 404 `:287`; `<script>` escapado `:242,255-256`; nome vazio `:294`; sem N+1 `:302` | ✅ (URL `javascript:` sem teste: G-01) |
| T14 Página da carta | `cards_controller_test.rb:533` | ✅ |
| T15 Fluxo de cópia | TWDA-24 `twda_deck_copies_controller_test.rb:30`; TWDA-23 `:41`; TWDA-22 `:72` (outro usuário → 404 em `:88-90`); edge `:58,111`; 404 `:123`; extras `:94,102,136` | ✅ |
| T16 Handoff | `.specs/STATE.md:52,56,64`; tabela de rastreabilidade em `spec.md:125-152`; `validate_spec --strict` sem erros | ✅ (G-04) |

---

## Discrimination Sensor

Cópia descartável: `git archive HEAD` em scratchpad, com `git init` próprio e `git checkout -- .` entre mutantes. Comando: `PARALLEL_WORKERS=1`, sob `flock /tmp/vtes-test-db.lock`, só nos arquivos de teste alvo. Linha de base na cópia: 191 runs, 0 failures.

| # | Mutação | Resultado | Teste que matou |
|---|---|---|---|
| M01 | `show.html.erb:8` `safe_url = true` (aceita `javascript:`) | **SOBREVIVEU** | — (G-01) |
| M02 | `multiline` → `join("<br>").html_safe` | morto | `twda_decks_controller_test.rb:241` |
| M03 | `allow_unauthenticated_access` na cópia | morto | `twda_deck_copies_controller_test.rb:30` (+3) |
| M04 | `DeckCopy` `public: true` | morto | `deck_copy_test.rb:26`, `twda_deck_copies_controller_test.rb:72` |
| M05 | resolução ignora `kind` | morto | `importer_test.rb:142` |
| M06 | lock consultivo removido | morto | `importer_test.rb:214` |
| M07 | poda de decks fora da fonte removida | morto | `importer_test.rb:122` |
| M08 | `prune_orphans` removido | morto | `importer_test.rb:122,193` |
| M09 | `id != key` desativado | morto | `source_test.rb:122` |
| M10 | `duplicate_card` desativado | morto | `source_test.rb:159` |
| M11 | `2*count >= total` → `>` | morto | `archetype_test.rb:46,68,77` |
| M12 | desempate de clã sem transliteração | morto | `archetype_test.rb:27` |
| M13 | sem `sanitize_sql_like` | morto | `deck_search_test.rb:74` |
| M14 | `sort=date` desempate DESC | morto | `deck_search_test.rb:35` (+3) |
| M15 | `sort=name` desempate DESC | morto | `deck_search_test.rb:126` |
| M16 | `sort=event` desempate DESC | **SOBREVIVEU** | — (G-02) |
| M17 | `sort=player` desempate DESC | morto | `deck_search_test.rb:126` |
| M18 | importador sem transação | morto | `importer_test.rb:193` |
| M19 | rake sem `exit 1` em falha | morto | `twda_import_task_test.rb:54` |
| M20 | selo "não resolvida" removido | morto | `twda_decks_controller_test.rb:222` |
| M21 | filtro de ano até `year + 2` | **SOBREVIVEU** | — (G-03) |
| M22 | `clan=none` deixa de virar `NULL` | morto | `deck_search_test.rb:177`, `twda_decks_controller_test.rb:71` |
| M23 | `omitted_lines = []` | morto | `deck_copy_test.rb:46,59` (+3) |
| M24 | comentário de linha descartado na carga | morto | `importer_test.rb:62` |
| M25 | filtro de carta por `external_card_id` (casaria não resolvidas) | morto | `deck_search_test.rb:150`, `cards_controller_test.rb:533` |

Resultado: 22/25 mortos e 3 sobreviventes reais, nenhum equivalente. Não fiz mutantes de schema: as FKs são exercitadas de verdade por `deck_card_test.rb:60`, `deck_test.rb:46,53`, `event_test.rb:69` e `catalog/importer_test.rb:190`.

---

## Revisão de segurança e qualidade

| Item | Achado |
|---|---|
| Injeção SQL | Busca com bind (`:pattern`, `:ids`, `:abbrev`) e `sanitize_sql_like` (`deck_search.rb:88-89,106-109`). `ORDER BY` só da lista fechada `SORTS` (`:18-23,49,132`). Ano e `card_id` passam por `Integer(..., exception: false)` e faixa (`:124-131`). Termo limitado a 200 caracteres. NUL removido no controller (`twda_decks_controller.rb:28-30`). A interpolação de `LOCK_KEY` em `importer.rb:28` é uma constante inteira, não entrada do usuário. |
| Paginação | Página inválida/negativa vira 1. Página além da última não consulta registros (`deck_search.rb:43-52`), sem estouro de `OFFSET`. |
| XSS | ERB escapa por padrão. Comentários do deck saem por `multiline`/`safe_join` (escapado, `cards_helper.rb:21-23`), testado com `<script>`. O comentário de linha sai em `tag.span` (escapado). URL do evento só vira link se for `http(s)` (`show.html.erb:8,19`): correto, mas sem teste (G-01). |
| Autorização / IDOR | `twda_decks` é público e só tem `index`/`show` (`routes.rb:8`). A cópia exige sessão (default `require_authentication`). O deck criado pertence a `Current.user` (`deck_copy.rb:27`), sem `user_id`/`deck_id` vindo de parâmetro. A fonte é buscada por `external_id` público. Não há endpoint de escrita na TWDA. CSRF: `button_to` com token padrão. |
| Integridade / FKs | `card_id` `ON DELETE SET NULL` (AD-012). Evento→deck e país→evento `RESTRICT`. Linhas/tags `CASCADE`. `CHECK`s de placar, contagem e `kind`. Nenhuma FK do catálogo bloqueia a poda F1. |
| Importador | Validação completa antes de abrir transação (`importer.rb:18-19`). Uma transação com `pg_try_advisory_xact_lock` compartilhado com o catálogo (`:27-30`). Idempotente por upsert, sem duplicar na reimportação real. Lotes de 1.000/5.000. |
| N+1 | Contagem de consultas constante: `importer_test.rb:260`, `deck_search_test.rb:214`, `twda_decks_controller_test.rb:195,302`. |
| AD-003 | Sem `jsonb`/array (`event_test.rb:77`). |
| AD-007 | Código em inglês e textos de interface/mensagens no `pt-BR.yml`, com `raise_on_missing_translations` ativo em teste. |
| Brakeman | 0 warnings. |

---

## Gaps

### G-01: Médio. A proteção contra URL `javascript:` na página do deck não tem teste
- **Evidência:** `app/views/twda_decks/show.html.erb:8,19` só cria link para `\Ahttps?://`. `grep -n javascript test/controllers/twda_decks_controller_test.rb` não retorna nada. O mutante M01 (`safe_url = true`) sobrevive aos 20 testes do controller.
- **Reprodução:** na cópia descartável, trocar a linha 8 por `<% safe_url = true %>` e rodar `bin/rails test test/controllers/twda_decks_controller_test.rb`: 0 failures.
- **Esperado:** um teste em que `event.url = "javascript:alert(1)"` (e variações de caixa/espaço) renderiza o texto escapado, sem `<a href="javascript:`. Outro em que `https://…` vira link com `rel="noopener noreferrer"`.
- **Impacto atual:** nenhum, porque o código está correto e a fonte KRCG é confiável. O risco é de regressão silenciosa de um controle de XSS.

### G-02: Baixo. Desempate estável do `sort=event` sem fixação
- **Evidência:** `deck_search.rb:21`. O teste `deck_search_test.rb:126` não tem dois decks com o mesmo evento normalizado **e** a mesma data. M16 sobrevive.
- **Esperado:** caso com dois decks no mesmo evento/data, em ordem `external_id` ascendente.

### G-03: Baixo. Limite superior do filtro de ano sem fixação
- **Evidência:** `deck_search.rb:96`. Em `deck_search_test.rb:94,106` nenhum deck cai no ano `Y+1` ao filtrar `Y` (o filtro de 2021 não tem decks de 2022 que casem com os demais critérios). M21 sobrevive.
- **Esperado:** filtrar `year=2021` com um deck em `2022-01-01` e asserir que ele fica de fora.

### G-04: Baixo (docs). Texto da spec diverge de AD-013
- **Evidência:** `spec.md:31` ("Evento reconcilia por URL quando presente e, sem URL, por chave composta") e `spec.md:54` ("eventos por URL ou chave composta") contradizem `event.rb:10-17`, `design.md:18` (D2) e `STATE.md:56` (AD-013: sempre a chave composta incluindo a URL). O código segue AD-013, que é o correto para as 9 URLs compartilhadas da fonte real.
- **Esperado:** reescrever as duas passagens da spec citando AD-013.

---

## Tarefas de correção sugeridas

1. Para G-01: adicionar a `test/controllers/twda_decks_controller_test.rb` um caso com URL `javascript:` (texto, sem link) e `https:` (link). Só teste, sem mudar código.
2. Para G-02 e G-03: adicionar a `test/models/twda/deck_search_test.rb` os dois casos descritos.
3. Para G-04: ajustar `spec.md:31,54`.

Com 1 entregue (e 2 opcional), uma reverificação N2 dos dois arquivos de teste mais a reexecução de M01/M16/M21 basta para PASS.

## Riscos residuais

- **G-02, G-03 e G-04 (Baixos):** não bloqueiam e ficam como risco residual até a correção sugerida acima. G-02 e G-03 são fixação de teste; G-04 é documentação.

- **D1 e D2/AD-013:** foram adotadas em modo autônomo e aguardam confirmação do usuário (`STATE.md:64`). D1 é nome vazio com fallback pt-BR. D2 é a identidade do evento por chave composta com URL. Reverter D2 exige nova migration/reimportação.
- **Arquétipo e vínculos são snapshot da carga:** é preciso rodar `twda:import` depois de cada `catalog:import`. Importar antes do catálogo "conclui" com 0 resolvidas, como aconteceu na sonda no banco de teste.
- **Filtro de carta por nome exato** (`design.md:153`), sem autocompletar: um nome parcial dá `card_not_found`. Está conforme o design, mas a usabilidade é limitada.
- **Saída da tarefa rake com muitas não resolvidas:** imprime 50 avisos e "e mais N", mas guarda todos em `warnings` (`import_result_test.rb:64`).
- **Sem system tests:** layout, foco e teclado das novas páginas não foram verificados no navegador.
- **Memória/tempo da carga real:** T9 mediu 37,6 s e RSS 589 MiB em desenvolvimento (`tasks.md:368`). Não há teste de limite. `MAX_BYTES` = 64 MB (`source.rb:6`).

---

## Reverificação (ciclo 1)

**Base:** `2ccd966` → HEAD `7f6e700` (4 commits: `1319e7b` G-03, `92c0ebe` G-02, `d24e9da` G-01, `7f6e700` G-04). `git diff --stat 2ccd966..HEAD` mostra só `test/controllers/twda_decks_controller_test.rb` (+17), `test/models/twda/deck_search_test.rb` (+21) e `spec.md` (2 linhas). Nenhum arquivo de `app/`, `lib/`, `db/` ou `config/` mudou, e nenhuma linha de teste foi removida.

**Veredito final:** PASS. Não resta gap Médio nem Alto. G-03 (Baixo) fica como risco residual documentado.

### Gate N3

```text
Gate: reverificação antes do merge | base 20a46aa (fase) / 2ccd966 (ciclo) | nível exigido N3 | executado N3 (bin/ci) | modos: único
Comando: o mesmo da rodada 1, no terminal Orca "twd-Validador-tests" (fechado ao fim), flock /tmp/vtes-test-db.lock, PARALLEL_WORKERS=2
Setup ✅ | rubocop 201 files, no offenses ✅ | bundler-audit: No vulnerabilities found ✅ | importmap audit ✅ | brakeman: Security Warnings: 0 ✅
Tests: Rails: 779 runs, 4641 assertions, 0 failures, 0 errors, 0 skips ✅ | Tests: Seeds ✅
Continuous Integration passed in 23.80s | EXIT=0
Não coberto: navegador (sem system tests); importações realmente simultâneas
```

| Verificação | Antes | Depois |
|---|---|---|
| `git rev-parse --short HEAD` | 7f6e700 | 7f6e700 |
| `git status --short` | só `?? validation.md` | só `?? validation.md` (não editado durante a N3) |
| `md5sum db/schema.rb` | 5068ffe9fa7b012e908aa109a94f4fac | 5068ffe9fa7b012e908aa109a94f4fac |

Os testes passaram de 776 para 779 (+3 casos novos). Não foi preciso repetir nada.

### Sensor (cópia descartável nova de `7f6e700`, fora da worktree, `git archive`)

Mesmo driver e mesmas mutações da rodada 1, com `PARALLEL_WORKERS=1` e sob o `flock`:

| # | Mutação | Rodada 1 | Ciclo 1 | Teste que matou |
|---|---|---|---|---|
| M01 | `show.html.erb:8` `safe_url = true` | sobreviveu | **morto** | `twda_decks_controller_test.rb:274` |
| M16 | `sort=event` com desempate DESC | sobreviveu | **morto** | `deck_search_test.rb:139` |
| M21 | filtro de ano até `Date.new(year + 2)` | sobreviveu | **sobreviveu** | — |

### Situação dos gaps

| Gap | Evidência | Situação |
|---|---|---|
| G-01 (Médio) | `twda_decks_controller_test.rb:274` cobre `javascript:`, `JAVASCRIPT:`, `data:` e `ftp:`: nenhum vira link, nenhum `<a href="javascript:…">` na página e a URL continua visível como texto. `http(s)` vira link. M01 morto. | **Fechado** |
| G-02 (Baixo) | `deck_search_test.rb:139`: três decks no mesmo evento e data, criados em ordem 9/1/5, saem como `1 5 9` em `sort=event` e `sort=date`. M16 morto. | **Fechado** |
| G-03 (Baixo) | `deck_search_test.rb:116` fixa a faixa `YEARS` (1990 e 2100 aceitos; 1989 e 2101 ignorados, com `criteria` vazio). Mas não fixa o **limite superior do intervalo de datas** de um ano válido, que era o que M21 mostrava: nenhum deck cai em `Y+1` ao filtrar `Y` (`low` 1990 × nada em 1991; `high` 2100 × nada em 2101; `mid` 2021 não é filtrado por ano). M21 continua vivo. O código (`deck_search.rb:96`) está correto. | **Parcial: segue Baixo, residual** |
| G-04 (Baixo, docs) | `spec.md:31` e `:54` agora descrevem a chave composta normalizada (URL vazia = ausente, nome, data, local, país; "nunca pela URL sozinha") citando AD-013, coerente com `event.rb:10-17`. | **Fechado** |

**Reprodução de G-03:** na cópia descartável, trocar `Date.new(year + 1)` por `Date.new(year + 2)` em `app/models/twda/deck_search.rb:96` e rodar `bin/rails test test/models/twda/deck_search_test.rb test/controllers/twda_decks_controller_test.rb`: 39 runs, 0 failures.
**Esperado:** um caso com decks em `2021-12-31` e `2022-01-01` em que `year=2021` retorna só o primeiro.

### Gaps restantes

| Severidade | Nº | IDs |
|---|---|---|
| Crítico / Alto / Médio | 0 | — |
| Baixo | 1 | G-03 (parcial; residual, não bloqueia) |

Os demais riscos residuais da rodada 1 continuam valendo: D1 e D2/AD-013 aguardam confirmação do usuário; rodar `twda:import` depois de `catalog:import`; filtro de carta por nome exato; sem system tests.
