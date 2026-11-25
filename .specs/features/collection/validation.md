# Collection Validation Report

**Feature:** F2 `collection` — coleção por impressão (quantidade, condição, idioma); importação/exportação CSV (AD-005)
**Branch / base:** `feature/collection` @ `a948110` × `main` (código 3cba4a5..a948110; docs 5c271f3, 57ba702)
**Validador:** col-Validador (independente dos implementadores; não editou código, testes nem spec)
**Data:** 2026-11-22

**Veredito:** PARTIAL

---

## Summary

As 13 exigências (COL-01..COL-13) estão implementadas e corretas por inspeção, e o gate N3 (`bin/ci`) passou no nível exigido: **432 runs, 2531 assertions, 0 failures, 0 errors, 0 skips, brakeman 0 warnings, EXIT=0**. O sensor de discriminação matou 22 de 26 mutantes válidos, mas **4 sobreviveram à suíte inteira**:

1. `CollectionImport#apply!` sem transação (M08b): nenhum teste prova a atomicidade nem a serialização por `user.lock!` (G1).
2. `CollectionImport.stage!` sem transação (M08c): o mesmo vale para a substituição da prévia (G2).
3. `confirm` e `destroy` com busca global de importação em vez de `Current.user.collection_import` (M24, M25): nenhum teste prova o isolamento por usuário dessas duas ações (G3).

Nenhum dos quatro é defeito do código atual: `app/models/collection_import.rb:15` e `:36` abrem `transaction do`, e `app/controllers/collection_imports_controller.rb:41` e `:54` leem `Current.user.collection_import`. Mesmo assim, faltam testes para afirmações explícitas do design e das tarefas: “collection unchanged on every failure path” (`tasks.md:32`), “one transaction” (`design.md:75`), o título da T9 (“atomic apply”) e o isolamento por usuário (COL-05). Pela regra evidência-ou-zero, seguindo o precedente de `card-catalog/validation.md`, COL-13 e COL-05 ficam **Partial** e T9/T11 também, até existirem testes de fixação. Não há achado Crítico nem Alto. Há 1 achado Baixo de segurança (S1) e 3 lacunas de documentação (G4–G6).

---

## Gate N3

```text
Gate: fim de feature | base a948110 | nível exigido N3 | executado N3 (bin/ci) | modos: único (sem chave dual)
Seleção: manual (projeto sem bin/testes-afetados/skill de projeto) → N3 por fim de feature
Comando: flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci > tmp/test.log 2>&1
  (PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root; Ruby 4.0.10 via asdf/.tool-versions;
   terminal Orca "col-Validador-tests", fechado ao fim)
Setup ✅ | rubocop: 139 files inspected, no offenses ✅ | bundler-audit: No vulnerabilities found ✅
importmap audit: No vulnerable packages found ✅ | brakeman: Security Warnings: 0 ✅
bin/rails test: 432 runs, 2531 assertions, 0 failures, 0 errors, 0 skips (seed 35260) ✅ | db:seed:replant ✅
Continuous Integration passed in 15.00s | EXIT=0
Não coberto: navegador, build Docker | Veredito do gate: verde (o veredito final é PARTIAL pelo sensor)
```

| Verificação | Antes | Depois (bateria + mutantes) |
|---|---|---|
| `git rev-parse --short HEAD` | a948110 | a948110 |
| `git status --short` | limpo | limpo (exceto este `validation.md`) |
| `md5sum db/schema.rb` | 74c64adff1f311f2c01c2148ccb5066c | 74c64adff1f311f2c01c2148ccb5066c |
| Edição da árvore durante a N3 | nenhuma (mutantes só depois do `EXIT=0`) | — |

Repetição: não foi necessária (nenhuma falha). Não rodei nada no `vtes_development`.

**Integridade dos testes:** nenhum arquivo de teste foi removido em `main...HEAD` e não há `skip` nem `pending` em `test/**`. Só uma linha de teste foi alterada: `test/controllers/cards_controller_test.rb:443`, onde o helper `printing_rows` passou a usar `first(3)` células. Isso acompanha a nova 4ª coluna (formulário de coleção) e não enfraquece nenhuma asserção. O comentário em `:441` documenta a mudança.

---

## Requirement → Evidence Matrix

### P1: Manter a coleção pessoal

| ID | Código | Testes | Status |
|---|---|---|---|
| COL-01 | `app/models/collection_item.rb:4-14` (tokens, faixa, unicidade), `:25-36` (`add` cria/soma); `app/controllers/collection_items_controller.rb:2-13`; `app/views/cards/_printings.html.erb` (form por impressão); migração `db/migrate/20261122120000_create_collection_items.rb:13-22` (índice único + checks) | `test/models/collection_item_test.rb:21,34,40,110,116,124`; `test/controllers/collection_items_controller_test.rb:16,30,67`; `test/controllers/cards_controller_test.rb:454` | ✅ |
| COL-02 | `collection_item.rb:11`, `:27-33` (soma só com quantidade válida); check `quantity BETWEEN 1 AND 9999` (migração:16) | `collection_item_test.rb:26,65,130,137,144,153`; `collection_items_controller_test.rb:44,57,172`; mutantes M01, M19 mortos | ✅ |
| COL-03 | `app/controllers/collections_controller.rb:5` (`Current.user.collection_items.listing`); `collection_item.rb:17-21` (includes + ordem); `app/views/collections/show.html.erb:25-36` | `test/controllers/collections_controller_test.rb:21,40,64,77,87,100`; M05 morto | ✅ |
| COL-04 | `collection_items_controller.rb:19-32`, `:36-38` (`owned_item` escopado) | `collection_items_controller_test.rb:134,148,157,186`; M04 morto | ✅ |
| COL-05 | `app/controllers/concerns/authentication.rb:5` (`before_action :require_authentication`); nenhum dos 4 controllers de coleção chama `allow_unauthenticated_access` (grep: só cards, home, sessions, registrations, passwords, confirmations); `collection_items_controller.rb:36-38` (outro id → 404); `collection_imports_controller.rb:23,41,54` (rota singular via `Current.user`) | `collections_controller_test.rb:16`; `collection_items_controller_test.rb:86,200,222`; `collection_imports_controller_test.rb:26,152,296`; M04, M05, M06, M15, M26 mortos; **M24/M25 sobreviveram** (G3) | ⚠️ Partial |
| COL-06 | `collection_item.rb:9`; FK `printing` `on_delete: :restrict` (migração:8); `app/models/catalog/importer.rb:47-52` (recusa `printing_in_collection`); locale `config/locales/pt-BR.yml:100` | `collection_item_test.rb:46,90`; `test/models/catalog/importer_test.rb:122,144`; M07 morto | ✅ |

### P1: Importar e exportar coleção em CSV

| ID | Código | Testes | Status |
|---|---|---|---|
| COL-07 | `app/models/collection/csv_import.rb:22-31` (estrutura), `:58-71` (campos), `:75-81` (referência), `:83-91` (resolução); `app/models/collection/printing_reference.rb:11-27` (card_id+sigla; sigla+nome; ambíguo) | `test/models/collection/csv_import_test.rb:103,111,122,130,137,144,148,154,158,162,166,170,177,184,190`; `test/models/collection/printing_reference_test.rb:27-87`; M11, M12, M21 mortos | ✅ |
| COL-08 | `csv_import.rb:23` (nil), `:24` (tamanho **antes** do `read`), `:26-27` (UTF-8/cabeçalho/estrutura via `Catalog::CsvTable`), `:28` (10.000 linhas); `app/controllers/collection_imports_controller.rb:13-19` (422 sem staging) | `csv_import_test.rb:51,55,59,71,81,85,89,93,97`; `collection_imports_controller_test.rb:49,60,72`; M09, M10, M20 mortos | ✅ |
| COL-09 | `app/models/collection/csv_export.rb:6-20` (`card_id` sempre preenchido); `app/controllers/collection_exports_controller.rb:2-5` | `test/models/collection/csv_export_test.rb:30,47,53,59`; `test/controllers/collection_exports_controller_test.rb:16,28,36`; `test/integration/collection_csv_round_trip_test.rb:4`; M06, M16 mortos | ✅ |
| COL-10 | `csv_import.rb:93-103` (chave com `downcase`; soma > 9.999 rejeita todas as linhas da chave, D2:A); `app/models/collection_import.rb:45-47` (soma no apply) | `csv_import_test.rb:199,203,207,213`; `test/models/collection_import_test.rb:98`; `collection_imports_controller_test.rb:181`; M02, M03 mortos | ✅ |
| COL-11 | `authentication.rb:5` (como COL-05) | `collection_exports_controller_test.rb:44`; `collection_imports_controller_test.rb:26,296`; M15 morto | ✅ |
| COL-12 | `collection_import.rb:14-26` (`stage!` não toca a coleção); `collection_imports_controller.rb:22-36` (prévia com filtro e paginação), `:53-59` (cancelar) | `collection_import_test.rb:54,77,156`; `collection_imports_controller_test.rb:85,104,118,132,144,253,277,287`; M17, M18 mortos | ✅ |
| COL-13 | `collection_import.rb:35-52` (transação, lock, recheck `pending`, stale, delete + insert somado), `:54-59` (`rejected_csv`); `collection_imports_controller.rb:28-34,40-51` | `collection_import_test.rb:98,110,123,132,145`; `collection_imports_controller_test.rb:181,200,216,228,240`; M02, M13, M14, M23 mortos; **M08b sobreviveu** (G1) | ⚠️ Partial |

Edge case do estado vazio em pt-BR com ações de adicionar e importar: `collections_controller_test.rb:52` ✅.

---

## Discrimination Sensor

Cada mutante foi aplicado num arquivo de produção, testado sob `flock /tmp/vtes-test-db.lock` com `RAILS_ENV=test PARALLEL_WORKERS=2` e revertido com `git checkout -- <arquivo>`. Os mutantes rodaram por script no shell do Validador, depois do fim da N3 e sem nenhuma bateria concorrente. A árvore terminou limpa (`git status` vazio). Na rodada 1, os mutantes rodaram contra o recorte de 180 testes da fronteira de coleção (modelos e controllers de coleção, round-trip, `importer_test`, `cards_controller_test`). Os sobreviventes e os mutantes de isolamento foram repetidos contra a **suíte inteira (432 runs)**.

| ID | Mutação | Resultado | Morto por (exemplo) |
|---|---|---|---|
| M01 | `QUANTITY_RANGE = 1..10_000` | morto (3F 4E) | `csv_import_test` / `collection_item_test` limites |
| M02 | `apply!` usa só a 1ª linha da chave (sem soma) | morto (2F) | `collection_import_test.rb:98` |
| M03 | teto de total excedido dobrado | morto (2F) | `csv_import_test.rb:207,213` |
| M04 | `owned_item` sem escopo de usuário | morto (1F) | `collection_items_controller_test.rb:200` |
| M05 | listagem sem escopo de usuário | morto (2F) | `collections_controller_test.rb:21,40` |
| M06 | exportação sem escopo de usuário | morto (7F) | `csv_export_test.rb:47,53` |
| M07 | importador do catálogo não reconhece a FK de coleção | morto (1E) | `importer_test.rb:122` |
| M08 | `transaction do` → `begin` em `apply!` | **inválido** (SyntaxError: `next` fora de bloco; NO SUMMARY), não contado; substituído por M08b | — |
| M08b | `apply!`: `transaction do` → `self.then do` | **sobreviveu** (432 runs, 0F 0E) | — (G1) |
| M08c | `stage!`: `transaction do` → `self.then do` | **sobreviveu** (432 runs, 0F 0E) | — (G2) |
| M09 | remove o limite de tamanho antes do `read` | morto (1E) | `csv_import_test.rb:55` (`Unreadable`) |
| M10 | limite de linhas +1 | morto (2F) | `csv_import_test.rb:71` |
| M11 | homônimo por nome não vira `:ambiguous` | morto (10F) | `csv_import_test.rb:177`, `printing_reference_test.rb:49` |
| M12 | `card_id` ignorado na resolução | morto (14F) | `csv_import_test.rb:130,144` |
| M13 | sem detecção de prévia obsoleta | morto (2E) | `collection_import_test.rb:145` |
| M14 | segunda confirmação reaplica | morto (1F) | `collection_import_test.rb:132` |
| M15 | `allow_unauthenticated_access` em `CollectionsController` | morto (12E) | `collections_controller_test.rb:16` e outros |
| M16 | exportação sem `card_id` | morto (5F) | `csv_export_test.rb:59` |
| M17 | cancelar aplica a prévia | morto (1F) | `collection_imports_controller_test.rb:253` |
| M18 | `stage!` apaga a coleção antes da confirmação | morto (6F) | `collection_import_test.rb:54` |
| M19 | `add` substitui em vez de somar | morto (5F) | `collection_item_test.rb:116,137` |
| M20 | limite de 5 MiB → 10 MiB | morto (1E) | `csv_import_test.rb:55` |
| M21 | condição case-sensitive no CSV | morto (10F) | `csv_import_test.rb:158,213` |
| M22 | `apply!` sem `delete_all` (não substitui) | morto (3F 1E) | `collection_import_test.rb:132` e outros |
| M23 | `apply!` apaga as coleções de todos os usuários (suíte inteira) | morto (3F) | `collection_import_test.rb:98,123` |
| M24 | `confirm` usa importação global em vez de `Current.user` (suíte inteira) | **sobreviveu** (432 runs, 0F 0E) | — (G3) |
| M25 | `destroy` usa importação global em vez de `Current.user` (suíte inteira) | **sobreviveu** (432 runs, 0F 0E) | — (G3) |
| M26 | `show` usa importação global (suíte inteira) | morto (1F) | `collection_imports_controller_test.rb:152` |

Placar: 26 mutantes válidos, 22 mortos e 4 sobreviventes; mais 1 inválido (M08), descartado.

---

## Task Done-when Verification (T1–T12)

Sobre os itens “Gate check passes” de cada tarefa: as execuções históricas não podem ser reprovadas agora. A evidência é o commit da tarefa somado à N3 verde em HEAD `a948110` (seção Gate N3). Os demais itens:

| Task | Commit | Evidência dos itens | Status |
|---|---|---|---|
| T1 Itens + modelo | 3cba4a5 | `collection_item_test.rb:21-153` (limites, tokens, printing, checks do banco `:65`, `RecordNotUnique` `:77`, dois usuários `:83`, FK `:90`, delete do usuário `:96,:104`, `add` `:110-153`) | ✅ |
| T2 Catálogo recusa prune | ab51900 | `importer_test.rb:122` (carta e impressão removidas → `printing_in_collection`, tudo intacto), `:144` (prune sem coleção segue funcionando); demais casos sem alteração de asserção | ✅ |
| T3 PrintingReference | 4438d6f | `printing_reference_test.rb:27-87` (inclui consultas limitadas em `:87`) | ✅ |
| T4 Página da coleção | 2579e84 | `collections_controller_test.rb:16,21,40,52,64,77,100,129` | ✅ |
| T5 Adicionar pela carta | 23fbbef | `collection_items_controller_test.rb:16,30,44,57,77,86`; `cards_controller_test.rb:454,469` | ✅ |
| T6 Editar/remover | 572296c | `collection_items_controller_test.rb:134,157,172,186,200,222` | ✅ |
| T7 Export builder | 00a5e4e | `csv_export_test.rb:30,47,53,59` | ✅ |
| T8 Classificação | c20c755 | `csv_import_test.rb:51-219` (cada item do Done-when tem teste; ver matriz COL-07/08/10) | ✅ |
| T9 Staging + apply | a6453ca | `collection_import_test.rb:54,77,98,110,123,132,145,156`. Sem teste de rollback do apply nem do stage (M08b/M08c); o título “atomic apply” e a matriz “unchanged on every failure path” ficam sem prova | ⚠️ Partial |
| T10 Upload + prévia | 0d532c7 | `collection_imports_controller_test.rb:26,49,60,72,85,104,132,144,152` | ✅ |
| T11 Confirmar/cancelar/relatório | e4e7281 | `collection_imports_controller_test.rb:181,200,216,228,253,265,296`. Isolamento por usuário de `confirm`/`destroy` sem prova (M24/M25) | ⚠️ Partial |
| T12 Export + round-trip | a948110 | `collection_exports_controller_test.rb:16,44`; `collection_csv_round_trip_test.rb:4` | ✅ |

---

## Findings (defeitos)

Não há defeito Crítico, Alto nem Médio no código.

| ID | Sev. | Achado | Evidência | Reprodução | Esperado |
|---|---|---|---|---|---|
| S1 | Baixo | O relatório de rejeitadas devolve, sem neutralizar, valores brutos enviados pelo usuário. Uma célula começando com `=`, `+`, `-` ou `@` volta como fórmula (CSV injection). O alcance é só o próprio usuário (ele reflete a própria entrada), porque o relatório é privado. | `app/models/collection_import.rb:54-59` | Enviar uma linha com `card_name` `=HYPERLINK("http://x","y")` e sem `card_id` → rejeitada `printing_not_found` → `GET /collection/import.csv` traz a célula intacta | Prefixar `'` (ou equivalente) em células que começam com `= + - @ \t \r` no `rejected_csv`. A **exportação** não é afetada: condição e idioma são vocabulário fechado, quantidade e `card_id` são numéricos e nome e sigla vêm do catálogo oficial. |
| R1 | Baixo | Corrida em `CollectionItem.add` (duas abas adicionando a mesma chave nova ao mesmo tempo) ou em `update` para chave já existente: a validação de unicidade passa nas duas, o índice único barra a segunda, e `ActiveRecord::RecordNotUnique` vira 500 em vez de 422. Os dados ficam íntegros. | `collection_item.rb:14,25-35`; índice `index_collection_items_on_key` (migração:13) | Concorrência real entre 2 requisições; não reproduzida em teste | Resgatar `RecordNotUnique` e responder como erro de validação. Risco de produto baixo. |

## Gaps (evidência faltante; o código está correto por inspeção)

| ID | Sev. | Lacuna | Evidência | Fixação sugerida |
|---|---|---|---|---|
| G1 | Médio | Nenhum teste prova a atomicidade de `apply!`. Sem transação, uma falha depois do `delete_all` deixaria a coleção vazia ou parcial. Sem transação, o `user.lock!` (FOR UPDATE) também se libera no autocommit, então a serialização de confirmações duplas (`design.md:238,265`) fica sem prova: `collection_imports_controller_test.rb:216` só passa porque roda em sequência. | M08b sobreviveu à suíte inteira; código em `collection_import.rb:36` | No estilo de `importer_test.rb:109`: stub de `CollectionItem.insert_all!` lançando erro; afirmar o raise, a coleção idêntica e a importação ainda `pending`. Isso é testável porque o `transaction` do modelo abre savepoint dentro da transação de fixture, que não é juntável. |
| G2 | Baixo | Nenhum teste prova a atomicidade de `stage!`. Uma falha no meio (por exemplo, no `insert_all!` das linhas) perderia a prévia ou o relatório anterior sem criar o novo. A coleção nunca é afetada. | M08c sobreviveu; `collection_import.rb:15` | Stub de `CollectionImportRow.insert_all!` lançando erro; afirmar que a importação anterior continua. |
| G3 | Médio | Nenhum teste prova que `confirm` e `destroy` agem só sobre a importação do usuário autenticado: trocar por busca global passa na suíte. Na fronteira de autorização (COL-05), o código correto (`collection_imports_controller.rb:41,54`) é a única proteção. | M24 e M25 sobreviveram à suíte inteira | Usuário um com prévia pendente; usuário dois faz `POST confirm` e `DELETE` → coleção e importação do usuário um intactas (e o mesmo com o usuário dois tendo a própria prévia). |
| G4 | Baixo (doc) | Em `spec.md:107`, a linha de cobertura está desatualizada (“0 mapped to tasks, 13 unmapped (design not started)”). | `spec.md:107` | Atualizar para 13 mapeados. |
| G5 | Baixo (doc) | Na rastreabilidade do `spec.md`, a coluna Phase ainda diz “Design” nas 13 linhas. | `spec.md:93-105` | Usar a fase/tarefa real (T1–T12). |
| G6 | Baixo (doc) | Os checkboxes de Goals e Success Criteria do `spec.md` continuam desmarcados. | `spec.md:11-13,111-113` | Marcar ao encerrar, conforme este veredito. |

## Revisão transversal

- **Autorização:** todas as ações de coleção herdam `require_authentication` (`authentication.rb:5`; nenhum `allow_unauthenticated_access` nos 4 controllers). Itens são lidos por `Current.user.collection_items` (`collection_items_controller.rb:37`), e um id alheio dá 404 sem vazar dados (`collection_items_controller_test.rb:200`). Importação e exportação usam rota singular sobre `Current.user`. Lacuna de teste em G3.
- **Upload:** o tamanho é conferido antes do `read` (`csv_import.rb:24`, provado por `csv_import_test.rb:55` com `Unreadable`); o limite de 10.000 linhas vale depois do parse (`:28`). Encoding, aspas e cabeçalho reusam `Catalog::CsvTable` (F1). O `original_filename` é guardado e renderizado escapado. Residual: o Rack já gravou o corpo multipart em disco antes do controller, então o disco não fica limitado pelos 5 MiB. Isso depende de limite de corpo no proxy/servidor, fora do escopo da F2.
- **CSV injection:** ver S1. A exportação não se aplica.
- **Brakeman:** 0 warnings. **bundler-audit/importmap:** limpos.
- **N+1:** a listagem e a exportação usam `includes(printing: [:card, :card_set])` (`collection_item.rb:18`). A prévia não toca associações (`_rows.html.erb:19-34`). `PrintingReference.resolve` faz no máximo 2 consultas (`printing_reference_test.rb:87`). A página da carta usa `Card.detailed` (`app/models/card.rb`) sem consulta por impressão.
- **i18n pt-BR (AD-007):** `config.i18n.raise_on_missing_translations = true` (`config/environments/test.rb:46`). Views, mensagens de erro de linha (`collection_imports.row_errors.*`) e problemas de arquivo (`collection_imports.problems.*` com fallback para `catalog.import.problems.*`) estão em `config/locales/pt-BR.yml`. Não encontrei texto literal nas views novas. Detalhe cosmético: `_printings.html.erb` usa `style="color:red"` inline na lista de erros.
- **Aderência ao design:** o modelo `user × printing × condition × language` tem checks e índice único. A FK RESTRICT com recusa no importador segue AD-009. A FK NULLIFY nas linhas de staging, com `:stale` no apply, segue o design. O lock de linha do usuário, o recheck de `pending` e a substituição integral seguem Q5/Q9. D1:B (`card_id` opcional, sempre exportado) e D2:A (`quantity_total_exceeded` na chave inteira) também estão implementados conforme o design.

## Melhorias / usabilidade (não são bugs)

- O relatório de rejeitadas fica disponível só para a última importação aplicada. Uma nova prévia o substitui, como no design.
- Na busca por nome, a sigla da expansão e o nome são comparados exatamente (caixa e acentos importam), como na spec. Uma mensagem de ajuda na prévia, sugerindo o uso de `card_id`, reduziria rejeições.

## Lacunas residuais

- **Navegador não exercitado:** fluxos de formulário, `turbo_confirm` na remoção, upload real e download não foram conferidos em navegador. Não havia banco descartável nem servidor de teste dedicado.
- **Build Docker não exercitado.**
- **Concorrência real** (duas confirmações simultâneas, R1) não foi exercitada; G1 cobre a parte testável.
- **Dados reais:** não validei contra `vtes_development` (o mandato o proíbe); a contagem de homônimos (26 pares, 52 impressões) vem da spec.

## Requirement Traceability (para o Orquestrador atualizar o `spec.md`)

| ID | Status validado |
|---|---|
| COL-01, COL-02, COL-03, COL-04, COL-06, COL-07, COL-08, COL-09, COL-10, COL-11, COL-12 | Verified |
| COL-05 | Partial (G3: isolamento de `confirm`/`destroy` sem teste) |
| COL-13 | Partial (G1: atomicidade do apply sem teste) |

## Final Verdict

**Veredito:** PARTIAL

Gate exigido N3, executado N3, verde (432/0/0/0, EXIT=0). O código atende COL-01..13 por inspeção, sem defeito Crítico, Alto ou Médio. O veredito não é PASS porque 4 mutantes sobreviveram à suíte inteira (G1, G2, G3). Para chegar a PASS: acrescentar os testes de fixação de G1 e G3 (G2 recomendado), rodar a N3 de novo e repetir M08b, M24 e M25, que devem morrer. S1, R1 e G4–G6 podem ser tratados no mesmo ciclo ou registrados como dívida.

## Endurecimento (chore/test-hardening)

Só testes e docs; nenhum código de produção alterado. Cada mutante foi aplicado à mão, a suíte-alvo rodou e o arquivo foi revertido com `git checkout --`.

| Gap | Teste / commit | Status |
|---|---|---|
| G1 (atomicidade de `apply!`; M08b) | `collection_import_test.rb` "an insert failure after the delete rolls the whole apply back" e "apply locks the user row inside the transaction" (commit `8a6871a`, anterior a este ciclo) | M08b **morto** (2 falhas) |
| G2 (atomicidade de `stage!`; M08c) | `collection_import_test.rb` "a failure while staging keeps the user's previous import and its rows" (`8a6871a`) | M08c **morto** (1 falha) |
| G3 (isolamento de `confirm`/`destroy`; M24, M25) | `collection_imports_controller_test.rb`: "another user without an import cannot confirm or cancel...", "with two pending imports, confirm and cancel only act on the signed-in user's own" (commit `3130733`); já existia "confirm and cancel act only on the signed-in user's import" (COL-05) | M24 **morto** (3 falhas), M25 **morto** (2F 1E) |
| G4, G5, G6 (docs do `spec.md`) | tratados em `28f62b3` (cobertura 13 mapeados, fase T1–T12, checkboxes marcados); conferido em `spec.md:11-13,93-111` | feito |

Riscos residuais: S1 já corrigido em `81e0ec9`; R1 (corrida em `CollectionItem.add`) e a concorrência real seguem sem teste; navegador não exercitado.
