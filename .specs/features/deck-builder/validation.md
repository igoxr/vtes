# Deck Builder Validation Report

**Feature:** F3 `deck-builder`: decks pessoais (cripta/biblioteca por carta lógica, AD-010), legalidade estrutural, estatísticas, importação/exportação em texto (AD-011), decks públicos e comparação com a coleção por impressão
**Branch / base:** `feature/deck-builder` @ `e7494a7` × `main` @ `28f62b3` (21 commits: docs `e85abc7`, `3803a79`; código `651e170..e7494a7`)
**Validador:** dkb-Validador (independente dos implementadores; não editou código, testes nem spec)
**Data:** 2026-11-24

**Veredito:** PARTIAL

---

## Summary

Os 23 requisitos (DECK-01..DECK-23) estão implementados. Por inspeção, o comportamento está correto. O gate N3 (`bin/ci`) rodou no nível exigido: **618 runs, 3653 assertions, 0 failures, 0 errors, 0 skips**, rubocop com 0 ofensas e brakeman com 0 warnings. O `EXIT=1` vem só de `bin/bundler-audit`: os 72 advisories são os mesmos em `main` e o `Gemfile.lock` é idêntico ao de `main` (Baixo, residual, não bloqueia).

O sensor de discriminação matou 27 de 31 mutantes. Um deles (M29) é equivalente. Restam **3 sobreviventes reais**:

1. **M24:** `update` passando a aceitar `user_id` não quebra nenhum teste. Nenhum teste prova que a edição ignora a troca de dono por mass assignment (G-01, Médio). O código atual está correto (`app/controllers/decks_controller.rb:36`).
2. **M30 e M31:** trocar `with_lock` por `transaction` em `Deck#replace_lines!` e em `DeckCard.add` não quebra nenhum teste. A serialização por lock do deck, prometida em `design.md:297` e `:334`, não tem teste de fixação (G-02, Baixo). O código atual está correto (`app/models/deck.rb:23`, `app/models/deck_card.rb:29`).

Pela regra evidência-ou-zero, e seguindo o precedente de `collection/validation.md`, o veredito é **PARTIAL**: código correto, mas mutante sobrevivente sem teste de fixação. DECK-06 fica **Partial** no aspecto de mass assignment. Não há achado Crítico nem Alto.

Há ainda:
- 1 lacuna Média de interoperabilidade com TWDA (G-03);
- 4 achados Baixos: comentário inline TWDA (G-04), decimal sem localização pt-BR (G-05), bundler-audit (G-06) e inconsistências de documentação (G-07).

---

## Gate N3

```text
Gate: fim de feature (antes de merge) | base main 28f62b3 | nível exigido N3 | executado N3 (bin/ci) | modos: único (sem chave dual)
Seleção: manual (projeto sem bin/testes-afetados nem skill de projeto) → N3 por fim de feature
Comando: (PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2
          flock /tmp/vtes-test-db.lock bin/ci) > tmp/dkb-val-ci.log 2>&1; echo "EXIT=$?"
  Ruby 4.0.10 (asdf/.tool-versions, conferido no log); terminal Orca "dkb-Validador-tests", fechado ao fim
Setup ✅ | Style: rubocop 170 files, no offenses ✅ | Security: bundler-audit ❌ (pré-existente, ver G-06)
importmap audit: No vulnerable packages found ✅ | brakeman: Security Warnings: 0 ✅
Tests: Rails: 618 runs, 3653 assertions, 0 failures, 0 errors, 0 skips (2 processos, seed 15438) ✅ | Tests: Seeds (db:seed:replant) ✅
Continuous Integration failed in 29.40s | EXIT=1 (único passo vermelho: bundler-audit)
Não coberto: navegador (sem system tests no projeto), concorrência real entre conexões (ver G-02)
Veredito do gate: verde exceto bundler-audit pré-existente; o veredito final é PARTIAL pelo sensor
```

| Verificação | Antes | Depois (bateria + mutantes) |
|---|---|---|
| `git rev-parse --short HEAD` | e7494a7 | e7494a7 |
| `git status --short` | limpo | limpo (exceto este `validation.md`) |
| `md5sum db/schema.rb` | ee2f4b93779ddf1bcd81be646e4a69c0 | ee2f4b93779ddf1bcd81be646e4a69c0 |
| Edição da árvore durante a N3 | nenhuma (mutantes só depois do `EXIT=`, em worktree descartável) | n/a |

**bundler-audit pré-existente:** rodei `bin/bundler-audit` no checkout de `main` (`28f62b3`): `EXIT=1`, com os mesmos 72 blocos `Name:` (actionpack 7, actionview 4, activestorage 7, activesupport 2, actionmailbox 1, addressable 7, crass 1, loofah 6, msgpack 1, net-ssh 3, nokogiri 18, puma 9, rack 4, rails-html-sanitizer 2). `git diff --quiet main..HEAD -- Gemfile Gemfile.lock` confirma que os dois arquivos são idênticos.

**Repetição:** não foi necessária (nenhuma falha de teste).

**Banco de desenvolvimento:** fiz duas leituras em `vtes_development`, ambas somente leitura e sem escrita:
- `psql -Atc "select crypt_group, count(*) from cards ... group by 1"`, para confirmar que o catálogo real usa `ANY` em maiúsculas;
- `bin/rails runner` com `Deck::TextImport.call(texto)`, que só faz SELECT, para a sonda TWDA de G-03 e G-04.

Nenhuma migration, seed ou escrita.

**Integridade dos testes:**
- Nenhum arquivo de teste foi removido e não há `skip` nem `pending` em `git diff main..HEAD -- test/`.
- Em todo o `git log -p main..HEAD -- test/`, só o commit `4a1da3d` (T18) removeu linhas, em `test/controllers/decks_controller_test.rb`. Foram dois testes que esperavam redirecionamento para sign-in de visitante ou outro usuário no `show` de deck privado: "without a session it redirects to sign-in (DECK-05)" e "another user and a visitor cannot read the deck page until public read exists (DECK-03)".
- A remoção é legítima. A T18 abriu a leitura pública, e DECK-20 exige 404 para deck privado ou inexistente.
- Os substitutos são mais fortes: `test/controllers/decks_controller_test.rb:170` (outro usuário → 404, sem as linhas do deck), `:245` (visitante → mesmo corpo 404 para privado e inexistente, sem o nome do deck) e `test/controllers/deck_exports_controller_test.rb:84`.
- A contagem de testes subiu ao longo da feature: 475 (gate T3), 618 (este gate).
- A única alteração de teste preexistente é `test/models/catalog/importer_test.rb`, que só ganhou casos (`:157`, `:178`, `:189`). Os casos `printing_in_collection` (`:122`, `:144`) seguem sem edição nas asserções.

---

## Requirement → Evidence Matrix

### P1: Manter decks pessoais

| ID | Código | Testes (`file:line`) | Status |
|---|---|---|---|
| DECK-01 | `app/controllers/decks_controller.rb:20` (`Current.user.decks.build`), `:55-57` (`deck_params` só `name`); `db/migrate/20261124120000_create_decks.rb:9` (`public default: false`) | `test/controllers/decks_controller_test.rb:26` (POST com `public: "1", user_id: @two.id` → `[name, public] == ["My Deck", false]` em `:36`; mutante M28 morto), `:366` (form sem campo de visibilidade); `test/models/deck_test.rb:38` | ✅ |
| DECK-02 | `app/models/deck_card.rb:3` (1..999), `:8-9`, `:27-40` (`add` soma sob lock e mantém o valor salvo se passar de 999); `app/controllers/deck_cards_controller.rb:7`, `:21`; check `quantity BETWEEN 1 AND 999` e índice único (`db/migrate/20261124121000_create_deck_cards.rb:10,13`) | `test/models/deck_card_test.rb:25,31,123,131,140,146,154,167`; `test/controllers/deck_cards_controller_test.rb:30,47,60,160,171,198`; M23 morto | ✅ |
| DECK-03 | `app/controllers/decks_controller.rb:7` (index pelo dono), `:51-53`; `app/models/deck.rb:13` (`visible_to`) | `test/controllers/decks_controller_test.rb:63,147,170`; `test/models/deck_test.rb:73,80,89`; M05, M06, M07 mortos | ✅ |
| DECK-04 | `app/models/deck.rb:6` (`has_many :deck_cards, dependent: :delete_all`); FK `on_delete: :cascade` (migrações); `app/models/catalog/importer.rb:8,49-56` (`card_in_deck`, AD-010) | `test/controllers/decks_controller_test.rb:402` (remove deck e linhas; outro deck e itens da coleção intactos); `test/models/deck_card_test.rb:100,114`; `test/models/catalog/importer_test.rb:157,178,189`; M25 morto | ✅ |
| DECK-05 | `ApplicationController` (autenticação padrão); `allow_unauthenticated_access only: :show` só em `decks_controller.rb:4` e `deck_exports_controller.rb:2` | `test/controllers/decks_controller_test.rb:13,444`; `test/controllers/deck_cards_controller_test.rb:102,248`; `test/controllers/deck_imports_controller_test.rb:140,228` | ✅ |
| DECK-06 | Escopo por dono em todas as escritas: `decks_controller.rb:51-53`; `deck_cards_controller.rb:5,19,32,37-39`; `deck_imports_controller.rb:37-39`. Mass assignment: `decks_controller.rb:36` (`%i[name public]`) | `test/controllers/decks_controller_test.rb:422` (privado **e** público → 404); `test/controllers/deck_cards_controller_test.rb:81,215,233`; `test/controllers/deck_imports_controller_test.rb:126,217`; `test/controllers/deck_exports_controller_test.rb:41`; M07..M12 mortos. **M24 sobreviveu**: nenhum teste envia `user_id` no `PATCH` | ⚠️ Partial (G-01) |

### P1: Validar legalidade e consultar estatísticas

| ID | Código | Testes | Status |
|---|---|---|---|
| DECK-07 | `app/models/deck/legality.rb:7`, `:18`, `:41-43` | `test/models/deck/legality_test.rb:23` (11 → violação; 12 e 40 → ok), `:30`, `:44`; `test/controllers/decks_controller_test.rb:285`; M04 morto | ✅ |
| DECK-08 | `legality.rb:8`, `:19-20`, `:45-47` | `test/models/deck/legality_test.rb:36` (59/60/90/91), `:44`; M03 morto | ✅ |
| DECK-09 | `legality.rb:9`, `:21`, `:31-34` (concretos, ordenados, sem `ANY`, comparados como número), `:63-66` | `test/models/deck/legality_test.rb:51,63,70,75`; `test/controllers/decks_controller_test.rb:297`; M01, M02 mortos. `ANY` confere com o catálogo real (`vtes_development`: `ANY\|2`) | ✅ |
| DECK-10 | `legality.rb:16-23`, `:37-39` (pt-BR com contagens); `app/views/decks/_legality.html.erb`; `decks/index.html.erb:18-23` (badge) | `test/models/deck/legality_test.rb:80,87`; `test/controllers/decks_controller_test.rb:93,272`; `test/controllers/deck_cards_controller_test.rb:16,186` | ✅ |
| DECK-11 | `app/models/deck/statistics.rb:14-29` (total, min/max, média ponderada por cópias com 2 casas, clãs, grupos) | `test/models/deck/statistics_test.rb:34,46,53,60,67`; `test/controllers/decks_controller_test.rb:310`; M19 morto | ✅ (formato decimal: G-05) |
| DECK-12 | `statistics.rb:31-40` (tipos e disciplinas exigidas; sem exigência → `:none`, rotulado em `_statistics.html.erb:56`) | `test/models/deck/statistics_test.rb:79,89,97,106,115`; `test/controllers/decks_controller_test.rb:310` | ✅ |

### P1: Importar e exportar deck em texto

| ID | Código | Testes | Status |
|---|---|---|---|
| DECK-13 | `app/models/deck/text_import.rb:60-73`, `:102-135`; `app/models/catalog/card_reference.rb` (resolução por nome completo na seção, 1 query); `app/controllers/deck_imports_controller.rb:10-19` (prévia sem escrita) | `test/models/deck/text_import_test.rb:37,70,203`; `test/models/catalog/card_reference_test.rb:41,49,66,109`; `test/controllers/deck_imports_controller_test.rb:41` (prévia e deck inalterado) | ✅ (interop TWDA: G-03, G-04) |
| DECK-14 | `text_import.rb:137-152` (`card_not_found`, `card_ambiguous` com candidatas; resolução só entre as candidatas), `:44-48` (número, seção e texto da linha) | `test/models/deck/text_import_test.rb:77,88,94,106,114`; `test/controllers/deck_imports_controller_test.rb:60,76,85,172,181,207`; M13, M21 mortos | ✅ |
| DECK-15 | `text_import.rb:14-15,62-70` (64 KiB, UTF-8/NUL, vazio, 2.000 linhas), `:122` (`section_missing`), `:133` (quantidade); `deck_imports_controller.rb:16-17,30-31` (422); `app/models/deck.rb:23-32` (`replace_lines!` atômico) | `test/models/deck/text_import_test.rb:125,142,153,158,166,176`; `test/controllers/deck_imports_controller_test.rb:103,181,196`; `test/models/deck_test.rb:128`; M14 (sem transação) morto, M22 morto | ✅ |
| DECK-16 | `app/models/deck/text_export.rb:13-28`; `app/controllers/deck_exports_controller.rb:5-9` (`text/plain; charset=utf-8`, anexo, nome via `parameterize`) | `test/models/deck/text_export_test.rb:24,43,47,59`; `test/controllers/deck_exports_controller_test.rb:14,26`; M26 morto | ✅ |
| DECK-17 | `text_import.rb:35-41` (consolidação), `:156-162` (soma > 999 rejeitada); `catalog/card_reference.rb` (rótulos canônicos que voltam à mesma carta); `deck.rb:23-32` | `test/integration/deck_text_round_trip_test.rb:34`; `test/models/deck/text_import_test.rb:186,194,221`; `test/models/catalog/card_reference_test.rb:88,99`; `test/controllers/deck_imports_controller_test.rb:159`; `test/models/deck_test.rb:104`; M20 morto | ✅ |

### P1: Compartilhar decks públicos e conferir coleção

| ID | Código | Testes | Status |
|---|---|---|---|
| DECK-18 | `app/models/deck.rb:13`; `decks_controller.rb:4,10-13`; `deck_exports_controller.rb:2-6`; `app/controllers/concerns/deck_page.rb:7` (`@owner` esconde os controles) | `test/controllers/decks_controller_test.rb:200,208,374`; `test/controllers/deck_exports_controller_test.rb:48,61`; M27 morto | ✅ |
| DECK-19 | idem (o escopo é avaliado a cada requisição) | `test/controllers/decks_controller_test.rb:217,233,374`; `test/controllers/deck_exports_controller_test.rb:70` | ✅ |
| DECK-20 | `Deck.visible_to(...).find` → `RecordNotFound` → 404 idêntico (`decks_controller.rb:12`, `deck_exports_controller.rb:7`, `deck_comparisons_controller.rb:6`) | `test/controllers/decks_controller_test.rb:245` (corpo idêntico com páginas de erro de produção, sem o nome); `test/controllers/deck_exports_controller_test.rb:84`; `test/controllers/deck_comparisons_controller_test.rb:86`; M05, M15, M16 mortos | ✅ |
| DECK-21 | `app/models/deck/collection_comparison.rb:19-31` (faltante `max(0)`), `:35-41` (totais com possuído limitado ao requerido), `:51` (apenas `@user.id`) | `test/models/deck/collection_comparison_test.rb:28,41,49,70`; `test/controllers/deck_comparisons_controller_test.rb:35,50,73`; M17, M18 mortos | ✅ |
| DECK-22 | `collection_comparison.rb:47-58` (soma por impressão, ordenada por data de lançamento) | `test/models/deck/collection_comparison_test.rb:57`; `test/controllers/deck_comparisons_controller_test.rb:62` | ✅ |
| DECK-23 | `DeckComparisonsController` sem `allow_unauthenticated_access` | `test/controllers/deck_comparisons_controller_test.rb:101` (público e privado → sign-in, sem dados); `test/controllers/decks_controller_test.rb:260` | ✅ |

**Cobertura:** 22/23 ✅ e 1/23 ⚠️ Partial (DECK-06, por falta do teste de fixação contra mass assignment de `user_id` no `update`).

### Edge cases do spec

| Edge case | Evidência | Status |
|---|---|---|
| Lista vazia ou abaixo do mínimo mantém o rascunho e mostra a regra | `test/models/deck/legality_test.rb:44`; `test/controllers/decks_controller_test.rb:272` | ✅ |
| Linhas repetidas consolidam sem trocar a identidade | `test/models/deck/text_import_test.rb:186`; `test/models/deck_card_test.rb:131` | ✅ |
| Homônimos na seção exigem resolução | `test/models/deck/text_import_test.rb:94,106,114`; `test/models/catalog/card_reference_test.rb:82,88` | ✅ |
| Deck despublicado nega acesso público | `test/controllers/decks_controller_test.rb:217`; `test/controllers/deck_exports_controller_test.rb:70` | ✅ |
| Carta não possuída mostra 0 e falta total | `test/models/deck/collection_comparison_test.rb:41` | ✅ |

---

## Done when (T1–T19)

Todos os itens de teste das tarefas têm evidência nos arquivos citados. Os itens marcados `[ ]` são apenas o gate N3 PARTIAL por bundler-audit (G-06, G-07).

| Task | Evidência principal | Status |
|---|---|---|
| T1 decks | `test/models/deck_test.rb:18,24,38,43,54,64,73,80,89` | ✅ |
| T2 deck_cards | `test/models/deck_card_test.rb:25-185` (validações, DB, `add`, `lines` sem N+1 em `:185`) | ✅ |
| T3 importer `card_in_deck` | `test/models/catalog/importer_test.rb:157,178,189`; `printing_in_collection` intacto em `:122,:144` | ✅ (gate: G-06) |
| T4 legalidade | `test/models/deck/legality_test.rb:23-103` | ✅ |
| T5 estatísticas | `test/models/deck/statistics_test.rb:34-115` (a média 6.0 corrige um deslize aritmético do plano, registrado em tasks.md) | ✅ |
| T6 comparação | `test/models/deck/collection_comparison_test.rb:28-96` (contagem de queries limitada em `:96`) | ✅ (gate: G-06) |
| T7 lista/criação | `test/controllers/decks_controller_test.rb:13,26,40,53,63,81,93,116` | ✅ |
| T8 página | `test/controllers/decks_controller_test.rb:147,170,272,285,297,310,335` | ✅ |
| T9 editar/publicar/remover | `test/controllers/decks_controller_test.rb:350,374,389,402,422,444` | ✅ |
| T10 adicionar pela carta | `test/controllers/deck_cards_controller_test.rb:16,30,47,60,70,81,92,102,110,128,138` | ✅ |
| T11 alterar/remover linha | `test/controllers/deck_cards_controller_test.rb:150,160,171,186,198,215,233,248` | ✅ (gate: G-06) |
| T12 CardReference | `test/models/catalog/card_reference_test.rb:41-109` | ✅ |
| T13 exportação | `test/models/deck/text_export_test.rb:24,43,47,59` | ✅ |
| T14 parser | `test/models/deck/text_import_test.rb:37-221` (desvio registrado: `text_invalid` e BOM, `:70,:153`) | ✅ |
| T15 rota de exportação | `test/controllers/deck_exports_controller_test.rb:14,26,34,41` | ✅ |
| T16 prévia | `test/controllers/deck_imports_controller_test.rb:28,41,60,76,85,94,103,126,140` | ✅ |
| T17 confirmação | `test/models/deck_test.rb:104,128`; `test/controllers/deck_imports_controller_test.rb:152-228`; `test/integration/deck_text_round_trip_test.rb:34` | ✅ (lock: G-02) |
| T18 leitura pública | `test/controllers/decks_controller_test.rb:200,208,217,233,245,260`; `test/controllers/deck_exports_controller_test.rb:48,61,70,84` | ✅ |
| T19 comparação (página) | `test/controllers/deck_comparisons_controller_test.rb:35-133` | ✅ |

---

## Discrimination Sensor

Usei uma worktree descartável (`git worktree add --detach <scratchpad>/mut HEAD`) e um mutante por vez, rodando os arquivos de teste da fronteira com `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test` e `PARALLEL_WORKERS=1`, em terminais Orca próprios, fechados ao fim. Ao final, a worktree foi removida e a árvore real ficou inalterada. Para a feature, autorização e integridade contam como caminho crítico, por isso foram 31 mutantes.

| ID | Mutação | Resultado |
|---|---|---|
| M01 | grupos: diferença `== 1` → `<= 2` | morto (3 falhas) |
| M02 | `ANY` deixa de ser neutro | morto |
| M03 | biblioteca `> 90` → `>= 90` | morto |
| M04 | cripta `< 12` → `<= 12` | morto |
| M05 | `visible_to(nil)` → `all` | morto |
| M06 | `visible_to(user)` → `all` | morto |
| M07 | `DecksController#owned_deck` → `Deck.find` | morto |
| M08 | `DeckCardsController#create` sem escopo de dono | morto |
| M09 | `DeckCardsController#owned_deck` → `Deck.find` | morto |
| M10 | destroy de linha com `DeckCard.find` global | morto |
| M11 | update de linha com `DeckCard.find` global | morto |
| M12 | `DeckImportsController#owned_deck` → `Deck.find` | morto |
| M13 | confirm com `success?` em vez de `applicable?` | morto |
| M14 | `replace_lines!` sem transação (`with_lock` → `begin`) | morto (erro `PG::InFailedSqlTransaction` em `deck_test.rb:138`: prova rollback/savepoint, **não** o lock) |
| M15 | exportação sem `visible_to` | morto |
| M16 | comparação sem `visible_to` | morto |
| M17 | comparação sem filtro `user_id` | morto |
| M18 | faltante pode ficar negativo | morto |
| M19 | média de capacidade sem peso por cópias | morto |
| M20 | sem rejeição de soma > 999 | morto |
| M21 | resolução aceita carta fora das candidatas | morto |
| M22 | limite de bytes deslocado em +1 | morto |
| M23 | `add` substitui em vez de somar | morto |
| **M24** | `update` permite `user_id` | **sobreviveu** (G-01) |
| M25 | importer não reconhece `deck_cards` | morto (erro `InvalidForeignKey` não tratado) |
| M26 | total da seção exportada por número de linhas | morto |
| M27 | controles do dono sempre visíveis | morto |
| M28 | `create` permite `public` | morto (`decks_controller_test.rb:36`) |
| M29 | `create` permite `user_id` | sobreviveu: **equivalente**. `Current.user.decks.build` reaplica o `user_id` do dono depois dos atributos, e o teste `:26` envia `user_id: @two.id` e confirma o dono |
| **M30** | `replace_lines!`: `with_lock` → `transaction` | **sobreviveu** (G-02) |
| **M31** | `DeckCard.add`: `with_lock` → `transaction` | **sobreviveu** (G-02) |

Resultado: 27 mortos, 1 equivalente e 3 sobreviventes reais, que viram as tarefas de correção F-1 e F-2.

---

## Revisão de segurança e qualidade

| Tema | Achado |
|---|---|
| 404 idêntico privado × inexistente | ✅ Mesmo `find` em escopo, com corpo idêntico (`decks_controller_test.rb:245`). Visitante na comparação vai para sign-in tanto para deck privado quanto para inexistente, sem distinguir os dois |
| IDOR, escopo por usuário | ✅ Editar, importar, adicionar, alterar e remover linha usam `Current.user.decks.find`. Uma linha de outro deck sob o id do dono → 404 (`deck_cards_controller.rb:19,32`). Exportar e comparar leem `visible_to`. A comparação sempre usa a coleção de `Current.user` (`collection_comparison.rb:51`) |
| Mass assignment | ✅ no código (`create`: só `name`; `update`: `name`, `public`; linhas: `quantity`; `resolutions` só aceita escalares). ⚠️ Sem teste de fixação no `update` (G-01) |
| XSS | ✅ Nenhum `html_safe`, `raw` ou `<%==` nas views novas. Texto colado escapado na prévia (`deck_imports_controller_test.rb:94`). A exportação é `send_data` `text/plain` em anexo, com nome via `parameterize`. O nome do deck não aceita quebra de linha (`deck.rb:9` + check no banco) |
| Limites de importação | ✅ 64 KiB, 2.000 linhas, UTF-8 válido sem NUL, 1..999 por linha e por carta consolidada, resolução numa única query (`card_reference_test.rb:109`) |
| Atomicidade da importação | ✅ `replace_lines!` em transação: falha → linhas antigas preservadas (`deck_test.rb:128`, M14). `insert_all!` pula as validações, mas a entrada já vem validada e há check constraint no banco |
| N+1 | ✅ `Deck#lines` com includes. Contagem de queries limitada em `decks_controller_test.rb:335`, `deck_card_test.rb:185`, `statistics_test.rb:115`, `collection_comparison_test.rb:96` e `deck_comparisons_controller_test.rb:133`. O index usa `deck.deck_cards` pré-carregado (`decks/index.html.erb:18`) |
| i18n pt-BR | ✅ `raise_on_missing_translations = true` em teste (`config/environments/test.rb:46`). Todas as chaves de erro e aviso cobertas (`text_import_test.rb:211`, `legality_test.rb:87`). Nenhum texto fixo em inglês nas views. ⚠️ Decimal "6.0" (G-05) |

---

## Gaps

### G-01: Médio. Falta teste contra mass assignment de `user_id` no `update` (DECK-06)

- **Evidência:** o mutante M24 (`params.expect(deck: %i[name public user_id])` em `app/controllers/decks_controller.rb:36`) passa os 28 testes de `test/controllers/decks_controller_test.rb`.
- **Reprodução:** aplicar M24 e rodar `bin/rails test test/controllers/decks_controller_test.rb`: 0 falhas. Com o mutante, um `PATCH /decks/:id` com `deck[user_id]=<outro>` transferiria o deck.
- **Esperado:** um teste em que o dono envia `PATCH` com `deck: { name:, user_id: @two.id }` e confirma que `deck.reload.user == @one`. O código atual já está correto, então a correção é só o teste.

### G-02: Baixo. A serialização por lock do deck não tem teste (design.md:297, :334)

- **Evidência:** M30 (`Deck#replace_lines!`: `with_lock(requires_new: true)` → `transaction(requires_new: true)`, `app/models/deck.rb:23`) e M31 (`DeckCard.add`: `deck.with_lock` → `deck.transaction`, `app/models/deck_card.rb:29`) sobrevivem. O teste `deck_card_test.rb:62` cobre só o resgate do índice único.
- **Reprodução:** aplicar M30 ou M31 e rodar `test/models/deck_test.rb`, `test/models/deck_card_test.rb`, `test/controllers/deck_cards_controller_test.rb` e `test/controllers/deck_imports_controller_test.rb`: 0 falhas.
- **Esperado:** um teste que prove o `SELECT ... FOR UPDATE` no deck, por exemplo `assert_queries_match(/FOR UPDATE/)` ou duas conexões, como no precedente de COL G1. O código atual está correto. A integridade final (uma linha por carta) já é garantida pelo índice único e pelo check.

### G-03: Médio. A linha separadora `-----` da TWDA bloqueia a importação

- **Evidência:** sonda somente leitura com `Deck::TextImport.call` no catálogo de desenvolvimento. A linha `------------------------------------` logo abaixo de `Crypt (3 cards, ...)` volta como `line_unparseable` (linha 7) e torna `applicable?` falso. `app/models/deck/text_import.rb:117-118` só tolera sub-headers `Tipo (N)`.
- **Reprodução:** importar um texto com `Crypt (12 cards, ...)`, a linha `---...` e depois as linhas de cripta.
- **Esperado:** o spec adota "tolerando cabeçalhos/metadados de TWDA conhecidos" (`spec.md:33`). No formato público da TWDA (twd.htm), o cabeçalho da cripta costuma ser sublinhado com hífens. Não há amostra real da TWDA no repositório para confirmar: confirmar com uma amostra da F4 antes de corrigir.
- **Impacto e correção:** o deck é preservado e o erro aparece em pt-BR. O usuário só precisa apagar a linha. Correção sugerida: ignorar linhas formadas só por `-`/`=` dentro da seção, com teste.
- Não viola o texto do DECK-13, por isso não bloqueia.

### G-04: Baixo. Comentário inline em linha de carta vira `card_not_found`

- **Evidência:** na mesma sonda, `3x Govern the Unaligned  -- great` → `card_not_found`. Na biblioteca o nome não é cortado em duas ou mais espaços (`text_import.rb:132`).
- **Esperado:** limite aceito no design (`design.md:314`, texto livre gera erro de linha), mas não documentado para comentário na mesma linha. Registrar como limite conhecido ou cortar ` -- ` no fim da linha.
- **Risco residual relacionado, por design (DKB-04):** um nome de cripta TWDA sem `(ADV)` ou grupo, quando há homônimos, sempre pede resolução manual, porque a coluna `Clã:grupo` não é usada para desambiguar. Exemplo: `Gilbert Duane` → 2 candidatas.

### G-05: Baixo. Média de capacidade sem formato decimal pt-BR

- **Evidência:** `app/views/decks/_statistics.html.erb:13` interpola o `Float`, e `test/controllers/decks_controller_test.rb:324` fixa `"Capacidade média: 6.0"`.
- **Esperado em pt-BR:** `6,0` ou `6,00`, por exemplo com `number_with_precision`. Não há precedente de decimal formatado na F1/F2. É ajuste de apresentação.

### G-06: Baixo (residual, não bloqueia). `bin/bundler-audit` falha por advisories do Rails 8.1.4 e de gems transitivas

- **Evidência:** é pré-existente: os mesmos 72 advisories em `main` `28f62b3`, e `Gemfile`/`Gemfile.lock` são idênticos. A atualização de dependências fica fora do escopo da F3. Deve ser tratada numa demanda própria antes do deploy.

### G-07: Baixo. Inconsistências de documentação

- Em `tasks.md`, o mesmo gate N3 PARTIAL por bundler-audit aparece como `[x]` em T17 e T19 e como `[ ]` em T3, T6 e T11.
- A tabela de rastreabilidade de `spec.md:135-161` ainda marca os 23 requisitos como "Pending".
- A `context.md` mantém DKB-01..06 como padrões não confirmados pelo usuário (modo autônomo).

---

## Tarefas de correção sugeridas

- **F-1 (G-01):** teste de controller para o `PATCH` com `user_id` estranho ao dono. Matar M24.
- **F-2 (G-02):** testes de lock em `replace_lines!` e em `DeckCard.add`. Matar M30 e M31.
- **F-3 (G-03, opcional, após confirmar com amostra TWDA):** tolerar linhas separadoras e cobrir com teste.
- **Opcionais (G-04, G-05, G-07):** limite de comentário inline, formato decimal pt-BR e sincronizar `tasks.md` e `spec.md`.

## Riscos residuais

- Concorrência real entre conexões não exercitada (G-02). A integridade é garantida pelo índice único e pelos checks do banco.
- Navegador não verificado (projeto sem system tests): `turbo_confirm`, download da exportação e usabilidade da prévia.
- Interoperabilidade TWDA real não confirmada com amostra (G-03, G-04). A F4 deve reaproveitar `Catalog::CardReference` com dados reais.
- Advisories de dependências pendentes (G-06).
- A confirmação da importação substitui o deck inteiro (decisão de design, avisada na prévia em `deck_imports/preview.html.erb:4`). Uma adição feita em outra aba entre a prévia e a confirmação é sobrescrita.

---

## Ciclo 1 de correções

Aplicado pelo Desenvolvedor sobre `875bb3a`; o Validador reverifica. Gate N2 por item e N3 ao final (`bin/ci` exigido; executado: rubocop 170 arquivos sem ofensas, importmap audit, brakeman 0 avisos, 623 testes / 3672 asserts / 0 falhas, seeds; `bin/bundler-audit` falha, preexistente).

| Gap | Ação | Commit | Evidência |
|---|---|---|---|
| G-01 | Teste `update ignores user_id` em `test/controllers/decks_controller_test.rb`. Código inalterado. | `af5dea2` | M24 reaplicado: 1 falha (morto) |
| G-02 | Testes de `lock!` dentro de uma transação em `Deck#replace_lines!` (`test/models/deck_test.rb`) e `DeckCard.add` (`test/models/deck_card_test.rb`), no padrão de `collection_import_test.rb:188`. | `1eaefd4` | M30 e M31 reaplicados: 1 falha cada (mortos) |
| G-03 | `SEPARATOR = /\A-{2,}(?:\s+-{2,})*\z/` em `app/models/deck/text_import.rb`: linhas só de hífens (2+, com espaços) são ignoradas em qualquer seção. Testes de aceite e de que `-`, `- -`, `-- x`, `=====`, `-----1` seguem `line_unparseable`. | `951d93f` | sem o `SEPARATOR`, o teste de aceite falha |
| G-04 | Não alterado (limite conhecido). Registrado como risco residual no `STATE.md`. | `73ba50c` e commit de estado | n/a |
| G-05 | `number_with_precision(..., precision: 2)` em `app/views/decks/_statistics.html.erb`; teste passa a esperar `6,00`. | `d17e6c4` | `decks_controller_test.rb` verde |
| G-06 | Não alterado (preexistente, fora do escopo). Risco residual. | n/a | `bin/bundler-audit` ainda falha |
| G-07 | `tasks.md`: gate N3 PARTIAL em `[x]` com nota única "PARTIAL (bundler-audit preexistente)" (T3, T6, T11, T17, T19 e fases). `spec.md`: rastreabilidade em Implemented/Validated (DECK-06, 11 e 13 ficam Implemented até a reverificação). `context.md` DKB-01..06 inalterado (decisão do usuário). | `73ba50c` | n/a |

---

## Reverificação (ciclo 1)

**Validador:** dkb-Validador-2 (independente do Desenvolvedor do ciclo 1 e do dkb-Validador; não editou código, testes nem spec)
**Base / alvo:** `875bb3a..d6ec58a` (`af5dea2`, `1eaefd4`, `951d93f`, `d17e6c4`, `73ba50c`, `d6ec58a`) | **Data:** 2026-11-24

**Veredito final:** PASS da feature. O gate N3 rodou no nível exigido. O `EXIT=1` do `bin/ci` vem apenas de G-06 (`bundler-audit`, preexistente em `main`), classificado como não bloqueante no despacho. O veredito PARTIAL da rodada anterior se devia ao sensor (M24, M30 e M31), não ao `bundler-audit` (ver `:21` e `:42`). Os precedentes `card-catalog` e `collection` tiveram `EXIT=0` e não cobrem este caso. Este veredito substitui o PARTIAL do cabeçalho (`:8`). A nota "PARTIAL (bundler-audit preexistente)" de `tasks.md` e do `STATE.md` qualifica apenas o passo de auditoria de gems do gate. Riscos residuais: G-04 e G-06, ambos Baixos.

### Gate N3

```text
Gate: reverificação antes de merge | base main 28f62b3 (merge-base; feature inteira) | nível exigido N3 | executado N3 (bin/ci) | modos: único
Seleção: manual (projeto sem bin/testes-afetados nem skill de projeto) → N3 por fim de feature
Comando: (PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2
          flock /tmp/vtes-test-db.lock bin/ci) > tmp/dkb-val2-ci.log 2>&1; echo "EXIT=$?"
  Ruby 4.0.10 (conferido no log); terminal Orca "dkb-Validador-tests", fechado ao fim; árvore d6ec58a limpa antes e depois
Setup ✅ | Style: rubocop 170 files, no offenses ✅ | Security: bundler-audit ❌ (72 advisories, mesmos de G-06)
importmap audit: No vulnerable packages found ✅ | brakeman: Security Warnings: 0 ✅
Tests: Rails: 623 runs, 3672 assertions, 0 failures, 0 errors, 0 skips (2 processos, seed 10203) ✅ | Tests: Seeds ✅
Continuous Integration failed in 44.17s | EXIT=1 (único passo vermelho: bundler-audit, preexistente)
Artefatos: validate_spec.py --strict e validate_tasks.py --strict: 0 erros, 0 avisos
Não coberto: navegador; concorrência real entre conexões (os testes de G-02 provam o lock dentro da transação, não a disputa)
```

### Sensor de discriminação (cópia descartável)

`git worktree add --detach` no scratchpad, em `d6ec58a`. Um mutante por vez e `git checkout -- .` entre eles. Rodou sob `flock`, com `RAILS_ENV=test` e `PARALLEL_WORKERS=1`. A worktree foi removida ao fim e nada foi commitado.

| Mutante | Testes rodados | Resultado |
|---|---|---|
| M24: `update` aceita `user_id` | `decks_controller_test.rb` (29 runs) | **morto**: 1 falha em `decks_controller_test.rb:396` |
| M30: `replace_lines!` `with_lock` → `transaction` | deck, deck_card, deck_cards_controller e deck_imports_controller (71 runs) | **morto**: 1 falha em `deck_test.rb:149` |
| M31: `DeckCard.add` `with_lock` → `transaction` | idem (71 runs) | **morto**: 1 falha em `deck_card_test.rb:138` |
| G-03: sem o `SEPARATOR` | `text_import_test.rb` (20 runs) | **morto**: 1 falha em `:83` |
| G-03: `SEPARATOR` frouxo `/\A-+(?:\s+-+)*\z/`, `/\A-{2,}/` ou `/\A[-\s]{2,}\z/` | `text_import_test.rb` | **3 mortos**: 1 falha cada no teste DECK-14 de `:87` |
| G-05: sem `number_with_precision` | `decks_controller_test.rb` | **morto**: 1 falha em `:324` |

### Correções

| Gap | Evidência | Situação |
|---|---|---|
| G-01 (Médio) | `test/controllers/decks_controller_test.rb:389`. O teste prova que o `PATCH` com `user_id` de outro usuário mantém o dono. O código `decks_controller.rb:36` não mudou. | **Fechado** (M24 morto) |
| G-02 (Baixo) | `test/models/deck_test.rb:141` e `test/models/deck_card_test.rb:131`: `lock!` chamado uma vez, com profundidade de transação igual à base + 1. | **Fechado** (M30 e M31 mortos). Concorrência real segue como risco residual. |
| G-03 (Médio) | `app/models/deck/text_import.rb:23` e `:112`; testes em `text_import_test.rb:77` (aceite) e `:87` (`-`, `- -`, `-- x`, `=====` e `-----1` seguem como `line_unparseable`). | **Fechado.** Sem bypass, conferido com 4 provas. (1) A regex é ancorada e só aceita hífens, ao menos 2 por bloco, com blocos separados por espaço. Uma linha de carta começa com dígito, então nunca casa. (2) A sonda descartável com `-----`, `--  --`, ` -- -- ` e `--` entre cartas, nas duas seções, deu `errors == []`, 4 linhas e `quantities` iguais às do texto sem separadores ({Gustaphe 2, Corine 1, Blood Doll 4, Abactor 1}). (3) `- 1x Abactor`, `-- 1x Abactor`, `1x Abactor --`, `---x`, `——` e `- - -` deixam o import não aplicável. (4) Os 3 mutantes frouxos morrem. |
| G-05 (Baixo) | `app/views/decks/_statistics.html.erb:13` (`number_with_precision`, precision 2, separador do locale pt-BR) e `decks_controller_test.rb:324`, que espera `6,00`. O valor `nil` continua mostrando "não informado". | **Fechado** |
| G-07 (Baixo) | `tasks.md`: nenhum `- [ ]` restante, e as 5 notas de gate usam a forma única "PARTIAL (bundler-audit preexistente)". `spec.md:135-161`: 20 requisitos Validated e DECK-06, 11 e 13 Implemented, "até a reverificação". `context.md` DKB-01..06 não mudou, por decisão do usuário. | **Fechado.** Com esta reverificação, DECK-06, DECK-11 e DECK-13 podem passar a **Validated** (ação do Orquestrador). |
| Handoff `STATE.md` | Está coerente com o código e com os commits: fase F3, hashes do ciclo 1, números do `bin/ci` (623/3672, iguais aos desta rodada), ambiente e riscos (1)–(5). | **OK.** Depois desta reverificação, o Orquestrador deve atualizar o "Próximo passo", que hoje diz "reverificação do Validador". |

### Gaps restantes

- **G-04 (Baixo, não bloqueia):** um comentário inline em linha de carta vira `card_not_found`. É um limite conhecido, registrado no `STATE.md`.
- **G-06 (Baixo, preexistente, não bloqueia):** `bin/bundler-audit` aponta 72 advisories (Rails 8.1.4 e gems transitivas). Precisa de uma demanda própria antes do deploy.
- **Riscos residuais:** a interoperabilidade com a TWDA real ainda não tem amostra (F4), e o navegador e a concorrência real entre conexões não foram exercitados.

Nenhum achado Crítico, Alto ou Médio em aberto. O nível exigido (N3) foi o executado.
