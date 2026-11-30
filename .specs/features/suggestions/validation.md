# Suggestions Validation Report

**Feature:** F5 `suggestions`: sugestões por coocorrência/sinergia na TWDA para o deck em edição (somente leitura, somente o proprietário)
**Branch / base:** `feature/suggestions` @ `6c1fbac` × base `main` `386d249` (código/testes até `09b7f27`, `6c1fbac` docs)
**Validador:** sgg-Validador (independente dos implementadores; não editou código, testes nem spec; único arquivo escrito: este)
**Data:** 2026-11-25

**Veredito:** PARTIAL. Os 16 requisitos (SUG-01..SUG-16) estão implementados e corretos por inspeção e por teste. O gate N3 (`bin/ci`) ficou verde. Não há gap Crítico, Alto nem Médio. Ficam 7 gaps Baixos (G-01..G-07):

- G-01..G-04 são fixações de teste ausentes, comprovadas por mutantes sobreviventes não equivalentes.
- G-05 é o link "Anterior" fora do intervalo.
- G-06 é a concordância de número no texto pt-BR do par.
- G-07 são citações de linha defasadas em `tasks.md`. O sensor contradiz o Arquiteto num ponto: o mutante "sem `unaccent` no desempate do par" **não** é equivalente (G-01).

---

## Summary

| Item | Resultado |
| ---- | --------- |
| Requisitos | 16/16 atendidos (matriz abaixo) |
| Gate | N3 exigido × N3 executado: `bin/ci` EXIT=0, 823 runs, 4803 assertions, 0 failures, 0 errors, 0 skips |
| Estilo/segurança estática | rubocop: 205 arquivos, 0 ofensas; brakeman: 0 warnings; bundler-audit e importmap audit: nenhuma vulnerabilidade |
| Sensor de mutação | 28 mutantes: 1 equivalente (M01), 21 mortos, 6 sobreviventes não equivalentes. Escore 21/27 = 77,8% |
| Segurança | dono via `Current.user.decks.find`, 404 para deck alheio (público ou privado), corpus só TWDA, parâmetros em lista fechada, saída escapada |
| N+1 | número de consultas fixo, testado para 2×50 candidatas e com/sem coleção |
| i18n (AD-007) | código, rotas e chaves em inglês; toda a UI vem de `pt-BR.yml` |
| Gaps | G-01..G-07, todos Baixos |

## Gate N3

```text
Gate: fim de fase F5 (antes do merge) | base 386d249 | nível exigido N3 | executado N3 (bin/ci) | modos: único (sem chave dual)
Seleção: manual (projeto sem bin/testes-afetados nem skill de projeto de testes) → N3 por fim de fase
Pré-voo: HEAD 6c1fbac, git status --short vazio; pós: idem
Comando (terminal Orca "sgg-Validador-tests", fechado ao fim):
  (export PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2;
   flock /tmp/vtes-test-db.lock bin/ci) > tmp/ci.log 2>&1; echo "EXIT=$?" >> tmp/ci.log
Setup ✅ | Style: rubocop 205 files, no offenses ✅ | bundler-audit: No vulnerabilities found ✅
importmap audit ✅ | brakeman: Security Warnings: 0 ✅
Tests: Rails (seed 37990): 823 runs, 4803 assertions, 0 failures, 0 errors, 0 skips ✅ | Tests: Seeds (db:seed:replant) ✅
EXIT=0 (CI em 23,94 s)
```

Ruby 4.0.10 (asdf, `.tool-versions`). **Cobertura:** o projeto não mede cobertura (nem `simplecov` no `Gemfile` nem gancho `COVERAGE` em `test/test_helper.rb`), então o piso é N/A. **Não coberto:** testes de sistema/navegador (o `config/ci.rb` não os roda) e a carga do frame lazy do Turbo num navegador real. A medição de desempenho (T8, `tasks.md:331-337`: ~0,4–0,5 s por requisição sobre 4.709 decks e 174.112 linhas TWDA) não foi refeita por este Validador.

## Requirement → Evidence Matrix

Código em `app/models/deck/suggestions.rb` (abreviado `S`), testes em `test/models/deck/suggestions_test.rb` (`ST`) e `test/controllers/deck_suggestions_controller_test.rb` (`CT`).

| ID | Veredito | Código | Testes |
| -- | -------- | ------ | ------ |
| SUG-01 sementes = cartas do deck; só decks TWDA com ≥1 semente resolvida | PASS | `S:64-66` (`seed_ids`), `S:69-74` (subconsulta `twda_deck_id IN (… card_id IN seeds)`), `S:34-36` | `ST:60` |
| SUG-02 deck de suporte contado uma vez por candidata | PASS | `S:73` `COUNT(DISTINCT twda_deck_id)` | `ST:66` (4 cópias, 2 sementes, segunda linha resolvida para a mesma carta); M03 morto |
| SUG-03 suporte, frequência sobre a base, ordem suporte↓, frequência↓, nome normalizado | PASS | `S:35`, `S:48`, `S:56` (`Rational(support, base_total)`); `show.html.erb:54-55`. Frequência tem o mesmo denominador, então ordenar por suporte equivale a ordenar por frequência | `ST:76`, `ST:81`, `ST:85`, `CT:75`; M04, M05 mortos |
| SUG-04 par semente-candidata de maior suporte, nome da semente, decks com ambas | PASS | `S:79-97`, `show.html.erb:57-59` | `ST:146`, `ST:181`, `CT:75`, `CT:87`; M07, M08, M09, M12 mortos. Fixação incompleta: G-01, G-03 |
| SUG-05 filtro de seção cripta/biblioteca/ambas | PASS | `S:9`, `S:110`, `S:131`; `show.html.erb:13` | `ST:101`, `CT:96`, `CT:109`; M20 morto |
| SUG-06 excluir cartas presentes | PASS | `S:111` (padrão `"1"`, `S:11`) | `ST:109`; M13 morto |
| SUG-07 grupos legais via `Deck::Legality`, `ANY` neutro | PASS | `S:112-115`, `S:121-127`; `app/models/deck/legality.rb:13-16` (`self.groups_legal?`) e `:70-72` | `ST:269`, `:277`, `:283`, `:291`, `:300`, `:306`; `test/models/deck/legality_test.rb:63`; M14, M15, M16 mortos |
| SUG-08 destaque de coleção somando impressões, sem alterar resultados | PASS | `S:54`, `S:57`, `S:101-106`; `show.html.erb:44-46`, `:61-63` | `ST:321`, `:331`, `:338`, `CT:119`; M17, M18, M19, M27 mortos |
| SUG-09 estado vazio pt-BR sem sementes / sem suporte | PASS | `S:28-31`, `S:42`; `show.html.erb:7-8`, `:27-28` | `ST:116`, `ST:128`, `CT:133`, `CT:145`; M26 morto |
| SUG-10 UI em pt-BR, sem escrita automática | PASS | `config/locales/pt-BR.yml` (`deck_suggestions.show.*`, `decks.show.suggestions*`); controller só lê (`deck_suggestions_controller.rb:3-7`) | `CT:179` (GET não muda cartas nem `updated_at`), `CT:156`, `test/controllers/decks_controller_test.rb:245`; M23 morto. Texto: G-06 |
| SUG-11 `Current.user.decks`, 404 para alheio/inexistente | PASS | `deck_suggestions_controller.rb:4`; frame só para o dono em `app/views/decks/show.html.erb:32-37` | `CT:46`, `CT:55` (privado e público de outro usuário, id 0, visitante → login), `decks_controller_test.rb:262`; M22, M24 mortos |
| SUG-12 SQL relacional, sem consulta por candidata/deck | PASS | `S:40-60` (count + página + 3 do par + 1 da coleção), `S:79-97`, `S:101-106` | `ST:138`, `ST:193` (2 × 50 candidatas, mesmo número de consultas), `ST:348` |
| SUG-13 corpus só TWDA | PASS | só `Twda::DeckCard` em `S:35`, `S:70-71`, `S:82-95`; `decks`/`deck_cards` usados apenas para o deck do próprio usuário | `ST:205` |
| SUG-14 reprodutível, desempate determinístico | PASS (código) | `S:48` (`support DESC, lower(unaccent(name)), id`), `S:89` | `ST:81`, `:85`, `:93`, `:157`, `:214`. Fixação incompleta: G-01, G-02 |
| SUG-15 `card_id` nulo ignorado sem descartar as outras linhas | PASS | `S:70`; o `JOIN cards` em `S:109` e o `IN seeds` em `S:35` também excluem nulos | `ST:226` |
| SUG-16 sem tabela materializada | PASS | nenhuma migration no diff; cálculo sob demanda em `S:40-60` | `ST:242` |

### Edge cases do spec

| Caso (`spec.md:85-90`) | Evidência |
| ---------------------- | --------- |
| deck sem cartas | `ST:116`, `CT:133` |
| nenhum deck TWDA com semente | `ST:128`, `CT:145` |
| candidata em várias linhas ou com várias sementes | `ST:66` |
| linha TWDA com `card_id` nulo | `ST:226` |
| deck sem grupo concreto / já ilegal | `ST:283`, `ST:300` (sem erro; já ilegal só mantém `ANY` e biblioteca) |
| candidata sem posse | `ST:321` (0), `CT:119` (sem indicador) |

## Done when (T1–T8)

Todos os itens estão marcados `[x]` em `tasks.md` e foram conferidos contra a HEAD `6c1fbac`.

| Tarefa | Itens | Evidência (conferida) |
| ------ | ----- | --------------------- |
| T1 predicado de grupos | 3/3 | `app/models/deck/legality.rb:13-16`, `:70-72`; `test/models/deck/legality_test.rb:63`; testes antigos de legality verdes no N3 |
| T2 coocorrência, filtros, vazio | 12/12 | `S:34-74`, `S:108-111`, `S:130-134`; `ST:60`, `:66`, `:76`, `:81`, `:85`, `:93`, `:101`, `:109`, `:116`, `:128`, `:138`, `:205`, `:214` (53 candidatas: 50 + 3 + vazia, mais forte que o 51 pedido), `:226`, `:242`; `git diff --stat main..HEAD -- db/` vazio |
| T3 par | 5/5 | `S:79-97`; `ST:146`, `:157`, `:181`, `:193` (o desempate do `:157` não discrimina o `unaccent`: G-01) |
| T4 grupos legais | 6/6 | `S:112-115`, `S:121-127`; `ST:269`, `:277`, `:283`, `:291`, `:300`, `:306` |
| T5 coleção | 4/4 | `S:54`, `S:57`, `S:101-106`; `ST:321`, `:331`, `:338`, `:348` |
| T6 recurso do dono | 6/6 | `config/routes.rb:15`; `deck_suggestions_controller.rb:4`; `show.html.erb:4`, `:10`, `:36`, `:69-74`; `CT:46`, `:55`, `:75`, `:87`, `:96`, `:109`, `:119`, `:133`, `:145`, `:156`, `:164`, `:179` |
| T7 painel na página do deck | 3/3 | `app/views/decks/show.html.erb:32-37`; `test/controllers/decks_controller_test.rb:245` (frame `[src][loading=lazy]` em `:255`), `:262` |
| T8 medição e handoff | 4/4 | `tasks.md:331-337` (EXPLAIN ANALYZE em banco descartável); handoff em `.specs/STATE.md:63-67`; rastreabilidade em `spec.md:106-127`; `validate_spec.py --strict` 0 erros (rodado de novo por este Validador) |

Verificações determinísticas, rodadas por este Validador:

- `validate_spec.py spec.md --strict`: 0 erros, 0 avisos.
- `validate_tasks.py tasks.md --strict`: 0 erros, 0 avisos.
- `validate_state.py suggestions`: 0 erros (depois de escrito este relatório).

Ressalva: as citações `arquivo:linha` das linhas **Evidence** de T2, T3 e T4 em `tasks.md` ficaram defasadas, porque o arquivo cresceu nas tarefas seguintes. Ver G-07.

## Discrimination Sensor

Cópia descartável: `git archive HEAD` num diretório do scratchpad, com `git init` próprio e `git checkout -- .` depois de cada mutante. Ao fim de cada mutante, `git status --porcelain` vazio (o script aborta se não estiver). A worktree nunca foi editada. Comando: `PARALLEL_WORKERS=1 RAILS_ENV=test`, sob `flock /tmp/vtes-test-db.lock`, com os 4 arquivos de teste da feature (`suggestions_test`, `deck_suggestions_controller_test`, `legality_test`, `decks_controller_test`). Linha de base na cópia: 84 runs, 478 assertions, 0 failures.

| # | Mutante | Resultado |
| - | ------- | --------- |
| M01 | `candidates` sem `where.not(card_id: nil)` (`S:70`) | sobreviveu: **equivalente** (ver abaixo) |
| M02 | desempate do par `lower(unaccent(seed_card.name))` → `lower(seed_card.name)` (`S:89`) | **sobreviveu, não equivalente** → G-01 |
| M03 | suporte `COUNT(*)` | morto (1) |
| M04 | `base_total` sem `distinct` | morto (5) |
| M05 | ordem principal sem `unaccent` | morto (1) |
| M06 | ordem principal sem `cards.id` (`S:48`) | **sobreviveu, não equivalente** → G-02 |
| M07 | par sem `s.card_id <> c.card_id` | morto (2) |
| M08 | par `together ASC` | morto (1) |
| M09 | par sem filtro de sementes | morto (40 erros) |
| M10 | par `COUNT(c.twda_deck_id)` sem `DISTINCT` (`S:88`) | **sobreviveu, não equivalente** → G-03 |
| M11 | `seed_totals` sem `distinct` (`S:95`) | **sobreviveu, não equivalente** → G-03 |
| M12 | desempate do par `s.card_id DESC` | morto (1) |
| M13 | `exclude_present` ignorado | morto (15) |
| M14 | filtro legal sem `ANY` | morto (4) |
| M15 | filtro legal sem biblioteca | morto (5) |
| M16 | `Legality.groups_legal?` aceita distância ≤ 2 | morto (7) |
| M17 | coleção de qualquer usuário | morto (1) |
| M18 | coleção `count` em vez de `sum(:quantity)` | morto (2) |
| M19 | posse calculada mesmo com `owned=0` | morto (2) |
| M20 | `section` sem lista fechada | morto (2) |
| M21 | `PER_PAGE = 51` | morto (2) |
| M22 | controller `Deck.find` (sem escopo do dono) | morto (1) |
| M23 | link da carta sem `turbo_frame: "_top"` | morto (1) |
| M24 | `decks/show` mostra o frame sem `if @owner` | morto (1) |
| M25 | `link_to raw(row.card.name)` (`show.html.erb:52`) | **sobreviveu, não equivalente** → G-04 |
| M26 | `seeds?` sempre verdadeiro | morto (2) |
| M27 | célula de posse sem o gate `owned == "1"` | morto (2) |
| M28 | link "Anterior" sem `@page.page <= total_pages` (`show.html.erb:71`) | **sobreviveu, não equivalente** → G-05 |

**Escore:** 21 mortos / 27 não equivalentes = **77,8%**.

**Conferência dos 2 equivalentes que o Arquiteto declarou:**

- **M01 (filtro `card_id` nulo): equivalente, confirmado.** As linhas nulas formam um grupo `card_id IS NULL` na subconsulta. O `JOIN … ON candidates.card_id = cards.id` (`S:109`) descarta esse grupo, e tanto `relation.count` quanto a página partem desse join. A base (`S:35`) e o filtro de decks (`S:71`) usam `card_id IN (sementes)`, que nunca casa com nulo. O par parte de `c.card_id IN (ids da página)`, que também não é nulo. Nenhuma saída muda.
- **M02 (acentos no desempate do par): não equivalente.** O banco de teste usa `en_US.UTF-8`. Nessa collation, `lower('Álfa') < lower('Alfa')` dá `f`, enquanto `lower(unaccent('Álfa')) = lower(unaccent('Alfa'))` dá `t` (consulta direta em `vtes_test`). Com duas sementes empatadas no suporte cujos nomes só diferem por acento, o original desempata pelo id da semente e o mutante pela collation. Sonda na cópia (sementes `Álfa` id 100501 e `Alfa` id 100502, uma candidata com 1 deck para cada): o original escolhe `Álfa`, que está correto, e o mutante escolhe `Alfa`, e a sonda falha. O teste `ST:157` usa `Zeta` × `Álfa`, que a collation já ordena como o `unaccent`, por isso não discrimina.

**Sondas (cópia, apagadas depois):** cada sobrevivente M02, M06, M10 e M11 foi morto por uma sonda dedicada. A mesma sonda passa contra o código original (3 runs, 0 failures):

- M06: 5 cartas homônimas de mesmo suporte, inseridas na TWDA em ordem decrescente de id, devem sair em id crescente.
- M10/M11: no deck `d1`, uma segunda linha resolvida para `Écrin` e outra para `Seed One` (outros `external_card_id`). O original dá `together = 1` e `seed_total = 2`; os mutantes inflam esses valores.

## Revisão de segurança e qualidade

| Tema | Resultado | Evidência |
| ---- | --------- | --------- |
| Autorização do dono | OK | `deck_suggestions_controller.rb:4` `Current.user.decks.find`; autenticação global (`app/controllers/concerns/authentication.rb:5`); `CT:55`, M22 morto |
| 404 para deck alheio, público ou privado | OK | `CT:55` com `with_production_error_pages`, `public: false/true` |
| Vazamento de deck privado | OK | o corpus é só `Twda::DeckCard`; `ST:205` mostra que o deck privado de outro usuário com as mesmas cartas não muda a base nem o suporte; o frame de `decks/show` só aparece para o dono (`decks_controller_test.rb:262`) |
| SQL injection | OK | `section` e flags passam por lista fechada (`S:130-134`, M20 morto); `page` passa por `Integer(…, exception: false)` (`S:41`); `seed_ids.to_sql` (`S:86`, `S:109`) deriva de `deck.id` inteiro; `allowed_groups` entra por bind nomeado (`S:113-114`); `kind` vem de enum. Brakeman: 0 |
| XSS | OK no código, sem teste (G-04) | nomes por `<%= %>`/`link_to` (escapados); `t(".pair", seed: …)` sem sufixo `_html`, então a saída é escapada; nenhum `raw`/`html_safe` no diff |
| Página enorme | OK | `offset >= total_count` não consulta registros (`S:46-52`) |
| N+1 | OK | `ST:138`, `ST:193`, `ST:348`; a view só lê colunas de `Card` e o `Pair` pré-carregado |
| Escrita | nenhuma | `CT:179` |
| i18n / AD-007 | OK | sem texto literal na view além de parênteses; chaves em inglês; `raise_on_missing_translations` ativo em teste (`tasks.md:16`) |
| rubocop / brakeman | 0 / 0 | gate N3 |

Observação fora do escopo: há bancos `vtes_test_0`..`vtes_test_13` no PostgreSQL local, de execuções paralelas (meu gate usou 2 workers). Não removi nada porque não confirmei quem os usa.

## Gaps

### G-01: Baixo. O desempate do par por nome sem acento não tem fixação

- **Evidência:** `S:89` `lower(unaccent(seed_card.name))`; o mutante M02 sobrevive à suíte. O teste `ST:157` usa nomes (`Zeta` × `Álfa`) que a collation `en_US` já ordena do mesmo jeito.
- **Reprodução:** na cópia, troque `lower(unaccent(seed_card.name))` por `lower(seed_card.name)` em `S:89` e rode `bin/rails test test/models/deck/suggestions_test.rb`. Resultado: 0 failures.
- **Correção esperada:** em `ST:157`, acrescentar sementes `Álfa` (id menor) e `Alfa` (id maior) empatadas no suporte e afirmar que vence `Álfa`, o caso em que só o `unaccent` + id decide.

### G-02: Baixo. O desempate final por `cards.id` da lista principal não discrimina

- **Evidência:** `S:48`; o mutante M06 sobrevive. Em `ST:85` e `ST:93`, com dois homônimos, a ordem física coincide com a esperada.
- **Reprodução:** remova `, cards.id` de `S:48` e rode o arquivo de teste. Resultado: 0 failures.
- **Correção esperada:** um teste com 3 ou mais homônimos de mesmo suporte, inseridos (cartas e linhas TWDA) em ordem diferente da dos ids, afirmando a ordem crescente de id.

### G-03: Baixo. A contagem distinta de `together` e `seed_total` do par não tem fixação

- **Evidência:** `S:88` (`COUNT(DISTINCT c.twda_deck_id)`) e `S:95` (`.distinct.count`); os mutantes M10 e M11 sobrevivem. `ST:66` cria a linha duplicada de `Écrin`, mas não verifica o par.
- **Reprodução:** remova o `DISTINCT` de `S:88` ou o `.distinct` de `S:95` e rode o arquivo. Resultado: 0 failures.
- **Correção esperada:** em `ST:66` (ou num teste novo), com segunda linha resolvida para a candidata e para a semente no mesmo deck TWDA, afirmar `row(@ecrin).pair.together == 1` e `seed_total == 2`.

### G-04: Baixo. O escape do nome da carta não tem teste de regressão

- **Evidência:** `show.html.erb:52` (escapado pelo `link_to`); o mutante M25 (`raw(row.card.name)`) sobrevive. Não é vulnerabilidade: os nomes vêm do catálogo VEKN e a saída é escapada por padrão.
- **Reprodução:** troque por `raw(row.card.name)` e rode `bin/rails test test/controllers/deck_suggestions_controller_test.rb`. Resultado: 0 failures.
- **Correção esperada:** um teste de controller com uma candidata de nome `<b>x</b>` que afirme o texto escapado e a ausência do elemento `b` (o mesmo vale para o nome da semente no par).

### G-05: Baixo. O link "Anterior" fora do intervalo não tem fixação

- **Evidência:** `show.html.erb:71`; o mutante M28 sobrevive. O teste `CT:164` verifica a ausência de "Anterior" na página 1 e o link "Ir para a última página" na página 9, mas não a ausência de "Anterior" na página 9 (além da última).
- **Reprodução:** remova `&& @page.page <= @page.total_pages` e rode o controller test. Resultado: 0 failures.
- **Correção esperada:** no teste de paginação, afirmar que a página além da última não mostra o link "Anterior" (ou decidir que ele deve aparecer e ajustar o código).

### G-06: Baixo (texto pt-BR). O par com um único deck mostra "1 de 1 decks"

- **Evidência:** `config/locales/pt-BR.yml`, chave `deck_suggestions.show.pair: "%{seed}: %{together} de %{total} decks"`, sem pluralização por `total`.
- **Reprodução:** uma semente presente em 1 deck TWDA gera "Seed: 1 de 1 decks".
- **Correção esperada:** pluralizar por `count: total` (`one`/`other`) ou reformular o texto (ex.: "%{together}/%{total} decks"); confirmar com o Designer.

### G-07: Baixo (docs). Citações de linha defasadas nas Evidence de T2–T4 em `tasks.md`

- **Evidência:**
  - `tasks.md:147` cita `suggestions.rb` candidatas `:61`, `COUNT(DISTINCT …)` `:65`, ordem `:45`, filtros `:68` e normalização `:76`. Na HEAD são `:69`, `:73`, `:48`, `:108` e `:130`.
  - `tasks.md:178` cita `pairs_for` `:77`, `<>` `:81` e `DISTINCT ON` `:86`. Na HEAD são `:79`, `:83` e `:88`.
  - `tasks.md:210` cita o filtro `:102` e `allowed_groups` `:110`. Na HEAD são `:112` e `:121`.
  - As citações de T5 (`:101`, `:57`), T6 (`routes.rb:15`) e T7 (`decks/show.html.erb:32-37`) conferem.
- **Reprodução:** `grep -n "def candidates\|def pairs_for\|def allowed_groups\|def normalize" app/models/deck/suggestions.rb`.
- **Correção esperada:** atualizar as citações em `tasks.md`, ou apontar para a matriz deste relatório. O código não muda.

## Tarefas de correção sugeridas

1. `test(suggestions): fixar desempates e contagens distintas do par` (G-01, G-02, G-03): só testes, sem mudar o código.
2. `test(suggestions): fixar escape e navegação da paginação` (G-04, G-05).
3. `fix(suggestions): pluralizar o total de decks do par` (G-06): opcional, depende de decisão de texto.
4. `docs(suggestions): atualizar citações de linha das tarefas` (G-07).

## Riscos residuais

- Não houve verificação em navegador do frame lazy (`loading: :lazy`) nem do formulário GET dentro do frame. Cobertura: só testes de integração.
- O custo por requisição (~0,4–0,5 s medido na T8) é aceitável, mas cresce com o corpus TWDA. Não há cache, por decisão (SUG-16/D6).
- Uma carta de cripta com `crypt_group` nulo some quando `legal_groups=1` (`IN` não casa com nulo). Hoje o catálogo de desenvolvimento tem 0 casos em 1.822 criptas; não é gap.

## Endurecimento (chore/test-hardening)

Só testes; nenhum código de produção alterado. Mutantes aplicados à mão e revertidos com `git checkout --`. Commit `a6db9c5`.

| Gap | Teste | Status |
|---|---|---|
| G-01 (M02, `unaccent` no desempate do par) | `suggestions_test.rb` "pair ties on the unaccented seed name, so only the id splits Álfa from Alfa" | M02 **morto** |
| G-02 (M06, `cards.id`) | já coberto pelos testes de homônimos existentes | M06 **morto** (2F) sem teste novo |
| G-03 (M10, M11, `DISTINCT`) | `suggestions_test.rb` "pair counts decks once even with several lines..." | M10 e M11 **mortos** |
| G-04 (M25, escape) | `deck_suggestions_controller_test.rb` "card and seed names are escaped, never rendered as markup" | `raw` no nome da candidata **morto**; `raw` no nome da semente é equivalente (a interpolação do `t` sem `_html` escapa de qualquer jeito) |
| G-05 (M28, "Anterior" além da última) | asserção acrescentada ao teste de paginação | M28 **morto** |
| G-06 (plural "1 de 1 decks") | `pair` com `one`/`other` em `pt-BR.yml` e `t(".pair", count: …)` na view; teste "the pair says '1 de 1 deck' in the singular (G-06)" em `deck_suggestions_controller_test.rb` | feito |
| G-07 (citações em `tasks.md`) | não tratado | aberto (doc) |

Riscos residuais: G-07 (citações de linha em `tasks.md`, só docs, mantido aberto por custo × valor); frame lazy e formulário GET sem navegador; custo por requisição cresce com a TWDA.

## Validação independente de `2ae94a0` (fix/residual-gaps)

Validador: rsg-Validador (não implementou). Base `7580009`, HEAD `2ae94a0`. Escopo: F5 G-06 (plural do par) e F6 G-04 (fator com até 4 casas).

**Veredito: PASS.** Nível exigido N2 (tarefa) + N3 (antes do merge); executado N2 + N3 completo (`bin/ci`). Todos os 7 mutantes morreram. Nenhum gap Crítico, Alto ou Médio.

### Gate

O projeto não tem `bin/testes-afetados` nem skill de testes; a seleção do N2 foi manual. Ambiente nas duas baterias: `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test`, `PARALLEL_WORKERS=2`, `PGHOST=/var/run/postgresql`. Sem modo dual. Logs: `tmp/rsg-gate.log` e `tmp/rsg-bin-ci.log` (EXIT=0 nos dois).

| Bateria | Escopo | Resultado |
|---|---|---|
| N2 | `deck_suggestions_controller_test.rb`, `decks_controller_test.rb` (frame lazy), `deck/suggestions_test.rb`, `style_profiles_controller_test.rb` | 105 runs, 587 assertions, 0 failures, 0 errors, 0 skips |
| N3 | `bin/ci`: setup, rubocop (209 arquivos, 0 ofensas), bundler-audit, importmap audit, brakeman (0 warnings), `bin/rails test`, seeds | 867 runs, 5025 assertions, 0 failures, 0 errors, 0 skips; EXIT=0 |

A árvore ficou parada no sha `2ae94a0`, com `git status --short` vazio antes, no meio e no fim. Navegador: não exercitado.

### Evidência

| Item | Código | Teste |
|---|---|---|
| G-06: plural do par | `app/views/deck_suggestions/show.html.erb:64` (`count: row.pair.seed_total`); `config/locales/pt-BR.yml:632-634` (`one`/`other`) | `test/controllers/deck_suggestions_controller_test.rb:229` ("1 de 1 deck"); plural em `:225` e nos testes de `:75` |
| G-04: fator com 4 casas | `show.html.erb:70` (`precision: 4, strip_insignificant_zeros: true`), alinhado a `ROUND(…, 4)` (`design.md:102,114`) | `deck_suggestions_controller_test.rb:241` (1,125); `:225` ("1 sem dimensão comparável") |
| Chamadores da chave `pair` | só `show.html.erb:64`, que passa `count:`. `en.yml` não tem as chaves de sugestões. `raise_on_missing_translations` está ligado (`config/environments/test.rb:46`) | grep sem outros chamadores; N3 verde |

### Mutantes

Cada mutante foi aplicado um por vez, depois do N3, e rodado contra o controller test com 1 worker. Depois de cada um, os arquivos foram restaurados com `git checkout` e o status conferido vazio.

| Mutante | Resultado |
|---|---|
| A: plural revertido (`total:` na view + chave string) | **morto**, 1 falha (`:229`) |
| B: `precision: 2` (original) | **morto**, 2 falhas (`:241`, `:225`) |
| C: `precision: 2, strip_insignificant_zeros: true` | **morto**, 1 falha (`:241`) |
| D: sem `strip_insignificant_zeros` | **morto**, 4 falhas |
| E: `one` com "decks" | **morto**, 1 falha (`:229`) |
| F: `other` com "deck" | **morto**, 4 falhas |
| G: `count: row.pair.together` | **morto**, 4 falhas. É equivalente no teste singular (together = total = 1); morre por "1 de 3 decks" (`:225`) |

### Escopo frente aos critérios de aceite

- **4 casas:** no escopo. STY-08 (`.specs/features/player-style/spec.md:69`) pede só para "show its affinity factor", sem precisão. O design fixa `ROUND(…, 4)` como o valor que ordena (`design.md:102`). Exibir 4 casas alinha a tela com a ordenação.
- **Plural:** no escopo. É correção de texto pt-BR de SUG-04 e SUG-10 (`.specs/features/suggestions/spec.md:56`).
- **`strip_insignificant_zeros`:** mudança de UX não pedida. Nem o spec, nem o design, nem o G-04 pediram. Ver V-01.
- A asserção existente `"1,00 …"` virou `"1 …"` (`deck_suggestions_controller_test.rb:225`). É consequência direta da mudança de exibição, não um enfraquecimento: o novo valor está fixado, e o mutante D morre nela.

### Gaps desta validação

| ID | Severidade | Descrição | Evidência |
|---|---|---|---|
| V-01 | Baixo (UX) | `strip_insignificant_zeros` não foi pedido. O fator perde o formato uniforme: "1", "1,1", "1,25", "1,125" na mesma coluna. Neutro mostra "1", não "1,00" nem "1,0". Não contraria nenhum critério de aceite (STY-08 e STY-11 não fixam formato). Decisão de texto do Designer, se for o caso. | `show.html.erb:70` |
| V-02 | Baixo (doc) | `.specs/STATE.md:69`, item (5) dos riscos, ainda lista G-06 como aberto e diz que G-07 "foi corrigido em `fd8da76`". A linha `:70`, editada neste commit, diz o contrário: G-06 fechado, G-07 aberto. Fora do ownership deste Validador; não editado. | `.specs/STATE.md:69-70` |
| V-03 | Baixo (doc) = G-07 | G-07 foi corrigido em `fd8da76`, mas ficou defasado de novo depois da F6. `tasks.md:147,178,210` citam `suggestions.rb:69,73,79,83,88,112,121,130`; na HEAD essas linhas são `:86,90,96,100,105,138,244`. A afirmação "G-07 aberto" do commit procede. | `.specs/features/suggestions/tasks.md:147,178,210`; `app/models/deck/suggestions.rb:86-244` |

Afirmação do commit sobre a F2 conferida: G4–G6 foram tratados em `28f62b3` (ancestral de `7580009`). `collection/spec.md:11-13` e o Success Criteria estão marcados; a linha `:107` diz "13 mapped"; a rastreabilidade em `:93-105` usa T1–T12. O registro em `collection/validation.md:206` está correto, sem alteração.

Lacunas residuais: navegador não exercitado; V-01..V-03 (Baixos, sem bloqueio do merge).

## Validação independente de `36e327a` (fix/pending-adjustments)

Validador: pnd-Validador-2 (não implementou). Base `ae22a64` (= `main`), HEAD `36e327a` (`955966c` código + teste, `7e56e2a` e `36e327a` só docs). Escopo: V-01 (fator com no mínimo 2 e no máximo 4 casas, sem regredir F6 G-04), F5 G-07 = V-03 (citações de linha de T2–T4) e o Handoff/AD-014 do `STATE.md`.

**Veredito: PASS.** Nível exigido N2 (tarefa) + N3 (antes do merge); executado N2 + N3 completo (`bin/ci`). Sensor: 7/7 mutantes mortos. Nenhum gap Crítico, Alto ou Médio.

### Gate

O projeto não tem `bin/testes-afetados`, skill de testes em `.claude/skills`, nem `CLAUDE.md`/`AGENTS.md`; a seleção do N2 foi manual (helper novo, consumidor `show.html.erb`, frame em `decks#show`, PORO e perfil de estilo). Ambiente nas três execuções: `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test`, `PARALLEL_WORKERS=2`, `PGHOST=/var/run/postgresql`. Sem modo dual. Logs: `tmp/pnd2-mutants.log`, `tmp/pnd2-n2.log`, `tmp/pnd2-bin-ci.log` (EXIT=0 nos três).

| Bateria | Escopo | Resultado |
|---|---|---|
| N2 | `helpers/deck_suggestions_helper_test.rb`, `deck_suggestions_controller_test.rb`, `decks_controller_test.rb`, `deck/suggestions_test.rb`, `style_profiles_controller_test.rb` | 107 runs, 595 assertions, 0 failures, 0 errors, 0 skips; EXIT=0 |
| N3 | `bin/ci`: setup, rubocop (211 arquivos, 0 ofensas), bundler-audit, importmap audit, brakeman (0 warnings), `bin/rails test`, seeds | 869 runs, 5033 assertions, 0 failures, 0 errors, 0 skips; EXIT=0 |

O sensor rodou antes das baterias finais. A árvore ficou no sha `36e327a`, com `git status --short` vazio antes, entre as baterias e no fim. Navegador: não exercitado (AD-014).

### Evidência

| Item | Código / documento | Teste |
|---|---|---|
| V-01: mínimo 2 casas | `app/helpers/deck_suggestions_helper.rb:3-6` (casas significativas após `round(4)`, `clamp(2, 4)`); `app/views/deck_suggestions/show.html.erb:70` chama o helper | `test/helpers/deck_suggestions_helper_test.rb:4` (1 → "1,00", inteiro e `BigDecimal`; 1,50; 1,10; 0,75); `test/controllers/deck_suggestions_controller_test.rb:225` ("1,00 sem dimensão comparável") |
| G-04 da F6 sem regressão: máximo 4 casas | mesmo helper; `ROUND(…, 4)` em `app/models/deck/suggestions.rb:230` | `deck_suggestions_helper_test.rb:12` (1,125; 1,2345; 1,23456 → 1,2346); `deck_suggestions_controller_test.rb:241` (1,125 de ponta a ponta) |
| Asserção alterada `:225` | "1 …" → "1,00 …": volta ao formato anterior a `2ae94a0`, exigido pelo V-01; não é enfraquecimento (mutantes A, B e G morrem nela) | — |
| G-07: citações de T2–T4 | `tasks.md:147,178,210` conferidas uma a uma contra a HEAD: `suggestions.rb` `:12` `F5_ORDER`, `:63` aplicação, `:86` `candidates`, `:90` `COUNT(DISTINCT`, `:96` `pairs_for`, `:100` `<>`, `:105` `DISTINCT ON`, `:125` `relation`, `:129` `legal_groups`, `:138` `allowed_groups`, `:244` `normalize`; `suggestions_test.rb` `:62,68,78,83,87,95,103,111,118,130,140,148,159,208,220,232,241,253,269,296,304,310,318,327,333` são todos o `test` com o requisito citado | 25/25 testes e 11/11 linhas de código conferem |
| AD-014 | `.specs/STATE.md:61-63` (sem testes de sistema em navegador, risco aceito pelo usuário em 2026-11-29); risco (3) em `:73` aponta para a AD-014 | `test/system` e `application_system_test_case.rb` não existem; `git diff --name-only ae22a64 HEAD` sem arquivo de sistema; `config/ci.rb:15` mantém o passo de sistema comentado |
| Handoff contra o git | `.specs/STATE.md:67-69,74`: `4733022`, `7580009`, `ae22a64`, `fd8da76`, `a68c495`, `2ae94a0`, `7000291` são ancestrais de `main`; `git reflog main` mostra ff-only de `feature/player-style` (`4733022`), `chore/test-hardening` (`7580009`) e `fix/residual-gaps` (`ae22a64`); `main` = `ae22a64`; `git rev-list --count origin/main..main` = 168; nenhum commit de merge | — |

### Mutantes

Aplicados um por vez em `app/helpers/deck_suggestions_helper.rb` (A–F) ou na view (G), contra o helper test e o controller test; restaurados com `git checkout` após cada um (script em `trap EXIT`); status final vazio.

| Mutante | Resultado |
|---|---|
| A: `clamp(0, 4)` (o "1" do V-01) | **morto**, 2 falhas (helper `:4`, controller `:217`) |
| B: `clamp(1, 4)` | **morto**, 2 falhas (helper `:4`, controller `:217`) |
| C: `clamp(2, 3)` | **morto**, 1 falha (helper `:12`, 1,2345) |
| D: `clamp(2, 2)` (regressão do G-04) | **morto**, 2 falhas (helper `:12`, controller `:241`) |
| E: `precision: 4` fixo | **morto**, 6 falhas |
| F: `round(2)` | **morto**, 2 falhas (helper `:12`, controller `:241`) |
| G: view de volta a `precision: 4, strip_insignificant_zeros: true` | **morto**, 1 falha (controller `:217`, "1,00") |

### Status dos gaps anteriores

- **V-01:** fechado em `955966c`.
- **V-03 = G-07:** fechado em `7e56e2a` para T2–T4. As citações voltam a defasar a cada mudança em `suggestions.rb` ou `suggestions_test.rb`.
- **V-02:** já fechado antes (o item (5) dos riscos, `.specs/STATE.md:73`, está coerente).

### Gaps desta validação

| ID | Severidade | Descrição | Evidência |
|---|---|---|---|
| P-01 | Baixo (doc) | Evidence de T5 e T6 em `tasks.md` também defasadas, fora do escopo: T5 cita `owned_by_card` em `suggestions.rb:101` e `Row` em `:57` (na HEAD, `:118` e `:14`) e testes `:321,331,338,348` (na HEAD, `:318` e `:327` são testes de SUG-07); T6 cita a tabela em `show.html.erb:36` (na HEAD, `:39`). | `.specs/features/suggestions/tasks.md:240,272` |
| P-02 | Baixo (doc) | O Handoff fica parcialmente desatualizado com esta validação: `.specs/STATE.md:68` diz que o N3 "não foi rodado nesta branch" e `:74` que os `validation.md` "ainda registram o estado anterior". Agora há N3 verde e registro aqui. Fora do ownership deste Validador; não editado. | `.specs/STATE.md:68,74` |

Lacunas residuais: navegador não exercitado (risco aceito, AD-014); P-01 e P-02 (Baixos, sem bloqueio do merge).

## Fechamento de P-01 e P-02 (branch `chore/p01-evidence-lines`)

Mudança só de documentação; nenhuma bateria de testes foi rodada. Não é uma validação independente: o registro é de quem fez a correção.

- **P-01:** corrigido, junto com a nova defasagem de T2–T4. A correção está em `a0a864e`; `c486b87` retirou temporariamente a parte de T2–T4 e `f0d55ad` a reaplicou, por mudanças de escopo decididas pelo usuário. As citações de linha das Evidence de T2–T7 em `tasks.md` foram conferidas contra o código de `ed50ef4`. Os números citados no próprio achado P-01 também tinham defasado, e T2–T4 haviam voltado a defasar depois de `usability-adjustments`. Onde o construto ou o comportamento mudou, a Evidence traz uma anotação "no HEAD `ed50ef4`". T1 e T8 foram reconferidas e não mudaram.
- **P-02:** já resolvido no HEAD antes desta branch, sem edição para isso. `.specs/STATE.md` não contém mais "não foi rodado" nem "ainda registram o estado anterior"; `.specs/STATE.md:76` registra a validação de `36e327a` com N3 `bin/ci` (869 runs) e `.specs/STATE.md:86` registra o fechamento nos `validation.md` (commit `504520d`).

As citações de linha podem defasar de novo a cada mudança nos arquivos citados, inclusive as de `.specs/STATE.md` acima.

## Validação independente do fechamento de P-01 e P-02 (`bbf84b6`)

Verificador independente (não implementou). Entrega só de documentação: nível exigido nenhum, executado nenhum. Base `main` `4531983`; código do HEAD idêntico ao de `ed50ef4` (`git diff ed50ef4 HEAD -- . ':!.specs'` vazio).

- **P-01:** 83 citações arquivo:linha das Evidence de T1–T8 em `tasks.md` conferidas uma a uma contra o HEAD; todas corretas. As anotações "no HEAD `ed50ef4`" são verdadeiras, e nenhuma afirmação sem anotação deixou de valer. Só mudaram as linhas de Evidence de T2–T7; What, Done when e os números de gate estão intactos.
- **P-02:** resolvido antes desta branch (`154209b`, em `main`); `.specs/STATE.md:76` e `:86` registram a validação de `36e327a` e o commit `504520d`.
- **Escopo e commits:** o diff toca só `.specs/`; `validation.md` só recebe acréscimos; árvore limpa; os 6 commits de `main..HEAD` passam em `check_commit.py`.

| ID | Severidade | Descrição | Evidência |
|---|---|---|---|
| V-01 | Baixo (doc) | O item (7) do Handoff mantém "não corrigidas" ao lado de "P-01 corrigido". | `.specs/STATE.md:85` |

**Veredito: PASS.** Lacunas residuais: V-01; as citações podem defasar a cada mudança nos arquivos citados.

V-01 corrigido em `7dce91c`.
