# player-style Validation — PASS

**Data**: 2026-11-25
**Spec**: `.specs/features/player-style/spec.md` (STY-01..13), `design.md`, `tasks.md`, `context.md`
**Diff range**: `main` `fd8da76` → `feature/player-style` `a68c495` (commits `3da8e00`, `3b0fbfd`, `2bfabae`, `0070ea9`, docs `a68c495`)
**Verifier**: Validador independente (autor ≠ verificador; nenhum código desta feature foi escrito por mim). Somente leitura: nenhum código corrigido, nenhum commit.

**Veredito**: PASS — 13/13 STY com evidência `file:line`, gate N3 exigido = executado e verde, sensor 7/7 mutantes mortos. Restam só gaps Baixos e riscos residuais já conhecidos (abaixo).

---

## Conclusão das tarefas

| Task | Status | Notas |
| ---- | ------ | ----- |
| T1 Perfil de estilo do dono | ✅ | `3da8e00`; Done when marcados em `tasks.md:88-114` |
| T2 Ponderação das sugestões | ✅ | `3b0fbfd`; `tasks.md:120-150` |
| T3 Página e frame do perfil | ✅ | `2bfabae`; `tasks.md:156-181` |
| T4 Controle e explicação no painel | ✅ | `0070ea9`; `tasks.md:187-211` |
| T5 Medição, handoff, rastreabilidade | ✅ | `a68c495`; `tasks.md:217-240` |
| Validação independente | ⏳ → este documento | `tasks.md:16` (único item aberto; fecha com este relatório) |

Os títulos de commit batem com o `Commit:` planejado de cada tarefa.

---

## Critérios de aceite ancorados na spec

| STY | Resultado definido na spec | Implementação | Evidência (teste:linha — asserção) | Resultado |
| --- | --- | --- | --- | --- |
| STY-01 | Perfil só das linhas persistidas atuais do dono + relações do catálogo | `app/models/user/style_profile.rb:10-12` (`DeckCard.where(deck_id: user.decks.select(:id))`); link em `app/views/decks/index.html.erb:2`; frame lazy em `app/views/decks/show.html.erb:33-36` | `test/models/user/style_profile_test.rb:43-57` — totais 4/5 e baldes exatos com deck de `users(:two)` de 10 cópias ignorado; `test/controllers/decks_controller_test.rb:287` — link "Meu estilo"; `test/controllers/style_profiles_controller_test.rb:29-52` | ✅ |
| STY-02 | Cópias agregadas entre decks; clã/tipo/requisito de disciplina como % do total da seção; multi-balde conta em cada | `style_profile.rb:34-49`; `app/models/deck/statistics.rb:25,34-38,45-48` | `style_profile_test.rb:59-76` — `share("clan","Ventrue") == 1/4`, soma dos clãs `5/4`, `share("discipline", :none) == 1/2`; `style_profiles_controller_test.rb:45-50` — "Tremere: 3 cópias (75,0%)", "Sem disciplina: 2 cópias (66,7%)"; nota de sobreposição `:51` | ✅ |
| STY-03 | Totais de cripta/biblioteca; média de capacidade ponderada por cópias, 2 casas, sem média se nenhuma qualifica | `statistics.rb:16-24`; `style_profile.rb:20-30`; view `app/views/style_profiles/show.html.erb:13` | `style_profile_test.rb:78-86` — `5.33` com carta sem capacidade fora do denominador; `:88-92` — `assert_nil capacity_average`; `style_profiles_controller_test.rb:44` — "Capacidade média: 4,75" | ✅ |
| STY-04 | Sem cartas: estado vazio pt-BR e afinidade neutra | `style_profile.rb:16-18`; `show.html.erb:5-6`; `app/models/deck/suggestions.rb:152-154,159` | `style_profile_test.rb:94-116` (sem decks, decks vazios, deck vazio ao lado de um cheio não muda denominadores); `style_profiles_controller_test.rb:54-63` — "Você ainda não tem cartas em decks", `ul` = 0; `test/models/deck/suggestions_test.rb:441-449` — perfil vazio ⇒ fator 1 em todas e ordem igual a `style=0` | ✅ |
| STY-05 | Sob demanda, sem tabela/cache/job | Nenhuma migration/tabela/job no diff (`git diff --stat fd8da76..HEAD`); `style_profile.rb:9-13` lê a cada instância | `style_profile_test.rb:118-126` — segunda instância vê a quantidade nova; `:139-146` — nº de consultas constante com 1 ou 3 decks | ✅ |
| STY-06 | Outro usuário: negar pela fronteira do dono, sem revelar dados | `config/routes.rb:6` (`resource` singular, sem id); `app/controllers/style_profiles_controller.rb:5` (`Current.user`); `show.html.erb` de deck só renderiza o frame com `@owner` (`decks/show.html.erb:32-36`); painel usa `Current.user.decks.find` (`app/controllers/deck_suggestions_controller.rb:4-5`) | `style_profiles_controller_test.rb:65-76` — B vê só "Brujah: 2 cópias (100,0%)" e `assert_no_match(/Gangrel|Secreto|Segredo/)`, sem "7 cópias"; `:78-82` — visitante → login; `decks_controller_test.rb:276` — visitante e outro usuário em deck público não recebem o frame | ✅ (ver G-01) |
| STY-07 | Ordem por `support × fator` desc, desempate pela ordem F5 completa | `suggestions.rb:59-61` (`candidates.support * m.affinity_factor DESC, F5_ORDER`), `F5_ORDER` em `:12` termina em `cards.id` | `suggestions_test.rb:404-412` — Tremere suporte 2 (2,5) passa Ventrue suporte 3 (2,25); `:414-424` — empates resolvidos por suporte, nome sem acento ("Ebon" < "Élan"), id ("Twin" 210_024 < 210_025); `:451-465` — ordem ponderada coerente entre páginas 1 e 2, sem repetição e com o mesmo total da F5 | ✅ |
| STY-08 | Evidência F5 inalterada + fator + explicação pt-BR das dimensões | `suggestions.rb:69-75,158-190`; `app/views/deck_suggestions/show.html.erb:26-28,47-49,67-83`; locale `config/locales/pt-BR.yml:602,623-630` | `suggestions_test.rb:467-483` — `evidence.call("0") == evidence.call("1")` (suporte, frequência, par) e `Match` com fatias exatas (4/5, 1/4, 1/2); `test/controllers/deck_suggestions_controller_test.rb:198-208` — linha completa "1,25 disciplina sem disciplina: 100,0% da sua biblioteca"; `:210-217` "0,75 nenhum no seu perfil"; `:219-229` "1,25 clã Tremere: 100,0% da sua cripta" | ✅ |
| STY-09 | `style=0` ⇒ ordem e evidência da F5 sem fatores | `suggestions.rb:62-63,71,152-154`; coluna/explicação condicionadas em `deck_suggestions/show.html.erb:26,47,67` | `suggestions_test.rb:404-412` (`style=0` devolve a ordem F5); `:485-494` — `affinity` nil, sem consulta a `decks`/`card_clans`/…, exatamente as 7 consultas da F5, valor inválido ⇒ `"1"`; `deck_suggestions_controller_test.rb:231-240` — sem coluna "Afinidade", sem explicação, ordem `[Abactor, Ezra]`; `:183-196` — checkbox marcado por padrão, desmarcado com `style=0`, paginação carrega `style`; todos os testes F5 do modelo e do controller rodam com `style=0` e mantêm as asserções originais (ver Integridade) | ✅ |
| STY-10 | Fator limitado a 0,75..1,25, 1,0 neutro | `suggestions.rb:230` (`ROUND(0.75 + 0.5 * total / n, 4)`, peso `copies/top` ∈ [0,1] em `:212`) | `suggestions_test.rb:426-439` — 0,75 sem balde, 1,25 no topo de todas as dimensões, 1,125 no meio (discrimina neutro fixo) | ✅ |
| STY-11 | Sem dimensão comparável ⇒ 1,0 | `suggestions.rb:230` (`CASE WHEN n = 0 THEN 1`), `:175-190` | `suggestions_test.rb:441-449` (Ezra sem clã ⇒ 1, `comparable == []`); `:512-520` — cripta neutra com perfil só de biblioteca | ✅ |
| STY-12 | Texto novo via pt-BR; código/rotas/chaves em inglês | Chaves `style_profiles.*`, `deck_suggestions.show.affinity.*`, `decks.*.style_profile*` em `pt-BR.yml:602-696`; `:none` traduzido em `style_profiles/_buckets.html.erb:8` e `deck_suggestions/show.html.erb:78` | `deck_suggestions_controller_test.rb:207` — `assert_no_match(/\bnone\b/)`; `style_profiles_controller_test.rb:50` — "Sem disciplina"; `decks_controller_test.rb:262` — "Carregando seu estilo..." | ✅ |
| STY-13 | Perfil e sugestões ponderadas não alteram linhas | Só leitura (`style_profile.rb`, `suggestions.rb` sem escrita) | `style_profile_test.rb:128-137`; `style_profiles_controller_test.rb:84-92`; `suggestions_test.rb:505-510` — `assert_no_changes` sobre `id/quantity/updated_at` de `DeckCard` e `updated_at` de `Deck` | ✅ |

**Status**: ✅ 13/13 cobertos com asserção no valor definido pela spec. A spec não fixa a fórmula do fator (só o intervalo, STY-10); a fórmula está no `design.md:90-105` e os testes miram exatamente seus valores (0,75 / 1,125 / 1,25 / 1). Não classifico como spec-precision gap porque o design é a fonte aprovada da fórmula.

---

## Pontos verificados a pedido

- **STY-06 (perfil só do dono)**: não há rota com id (`config/routes.rb:6`), o controller ignora params e usa `Current.user`; autenticação é a padrão (`Authentication` com `require_authentication`, sem `allow_unauthenticated_access` no controller). Nas sugestões, o perfil é o de `Current.user` sobre um deck de `Current.user.decks` (`deck_suggestions_controller.rb:4-5`). Mutante M2 (perfil de todos os usuários) morto.
- **STY-09 (`style=0` ≡ F5)**: com `style=0`, `weighted?` é falso, a ordem é `F5_ORDER` puro (`suggestions.rb:63`), `affinities_for` não roda (`:71`), o número de consultas é o da F5 (7) e nenhuma tabela do perfil é lida (`suggestions_test.rb:485-494`). Mutante M6 morto.
- **Ordem estável entre páginas**: fator e ordem estão na mesma consulta paginada antes do `LIMIT/OFFSET` (`suggestions.rb:58-65`), e a ordem é total (termina em `cards.id`). Teste `suggestions_test.rb:451-465`. Mutante M5 morto.
- **Escape/XSS**: nomes de clã/tipo/disciplina/carta entram por `<%= %>` ou por interpolação de `t()` com chaves sem sufixo `_html` (strings não seguras ⇒ escapadas); `safe_join` escapa cada item (`deck_suggestions/show.html.erb:77-80`). No SQL, os nomes de balde passam por `sanitize_sql_array` (`suggestions.rb:198-199`) e `dimension` é literal fixo do código (`:213`). Sem teste de regressão de escape (G-02).
- **`:none` em pt-BR**: perfil "Sem disciplina" (`_buckets.html.erb:8`, teste `style_profiles_controller_test.rb:50`); painel "sem disciplina" e ausência de `none` no HTML (`deck_suggestions_controller_test.rb:205,207`). Mutante M7 (balde `:none` nunca casa no SQL) morto.
- **Perfil vazio**: estado vazio pt-BR e fator neutro em todas as candidatas (STY-04 acima).
- **Testes da F5 não enfraquecidos**: `git diff fd8da76..HEAD -- test/` remove só 6 linhas, todas em testes F5: 4 chamadas `get` ganharam `style: "0"`, a URL esperada da paginação ganhou `style: "0"` e o helper `suggestions` do modelo passou a mesclar `{"style" => "0"}` por padrão (`test/models/deck/suggestions_test.rb:41-44`). Nenhuma asserção removida ou afrouxada; os valores esperados (ordens, linhas, contagens de consultas) seguem iguais. Efeito colateral: os testes F5 passam a validar o modo `style=0`, e o modo padrão (`style=1`) só é coberto pelos testes novos da F6 (ver G-03).

---

## Sensor de discriminação

Mutantes manuais aplicados no próprio worktree (autorizado pelo orquestrador), um por vez, após a bateria N3; cada um revertido com `git checkout -- <arquivo>`. Bateria por mutante: `test/models/user/style_profile_test.rb`, `test/models/deck/suggestions_test.rb`, `test/controllers/style_profiles_controller_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` (70 runs), sob `flock /tmp/vtes-test-db.lock`, `RAILS_ENV=test`, `PARALLEL_WORKERS=2`, Ruby 4.0.10.

| # | Arquivo:linha | Mutação | Falhas | Morto? |
| - | ------------- | ------- | ------ | ------ |
| M1 | `app/models/user/style_profile.rb:45` | denominador do `share` trocado (cripta ↔ biblioteca) | 6 | ✅ |
| M2 | `app/models/user/style_profile.rb:10` | `DeckCard.all` (linhas de todos os usuários) | 3 | ✅ |
| M3 | `app/models/deck/suggestions.rb:230` | `0.75 + 0.25 × a` (teto 1,0) | 5 | ✅ |
| M4 | `app/models/deck/suggestions.rb:230` | fator 0,75 quando `n = 0` (neutro quebrado) | 5 | ✅ |
| M5 | `app/models/deck/suggestions.rb:61` | ordem ignora o fator (`support DESC`) | 2 | ✅ |
| M6 | `app/models/deck/suggestions.rb:153` | `weighted?` ignora `style` | 3 | ✅ |
| M7 | `app/models/deck/suggestions.rb:225` | balde `:none` nunca casa no SQL | 2 | ✅ |

**Profundidade**: leve ampliada (7 mutantes; feature não é P0). Sensor: 7/7 mortos. `git status --short` vazio depois da reversão (registrado pelo script: `STATUS_AFTER=[]`).

---

## Gate

Skill `dimensionar-gate-de-testes` carregada antes da escolha. Entrega = fim de feature/antes de merge ⇒ **N3** (suíte completa). O projeto não tem modo dual nem script de seleção; `bin/ci` é a bateria completa (`config/ci.rb`).

```text
Gate: fim da F6 | base main fd8da76 → HEAD a68c495 | nível exigido N3 | executado N3 (bin/ci completo; sem modo dual)
Ambiente: Ruby 4.0.10 (asdf), PGHOST=/var/run/postgresql, RAILS_ENV=test, PARALLEL_WORKERS=2, flock /tmp/vtes-test-db.lock
Setup ✅ | RuboCop: 209 arquivos, 0 ofensas ✅ | bundler-audit: sem vulnerabilidades ✅ | importmap audit ✅
Brakeman: 0 erros, 0 warnings ✅
Tests: Rails — 855 runs, 4960 assertions, 0 failures, 0 errors, 0 skips ✅
Tests: Seeds (db:seed:replant) ✅
EXIT=0 | sha antes: a68c495, git status vazio antes e depois
N3: motivo = fim de feature | Não coberto: navegador (frame lazy, checkbox, links _top), desempenho | Veredito do gate: PASS
```

- **Contagem antes da feature**: 823 runs (F5, `.specs/features/suggestions/validation.md:22`). **Depois**: 855. **Delta**: +32 testes novos (32 `test "` adicionados no diff), nenhum removido.
- **Skips**: nenhum. **Falhas**: nenhuma.

---

## Qualidade de código

| Princípio | Status |
| --------- | ------ |
| Código mínimo / sem escopo extra | ✅ — perfil reaproveita `Deck::Statistics`; controller de 3 linhas; sem tabela derivada |
| Mudanças cirúrgicas | ✅ — F5 só ganhou o caminho ponderado e a coluna condicional; nada não relacionado tocado |
| Segue padrões | ✅ — `Data.define`, critérios normalizados como os flags da F5, frame lazy como o das sugestões |
| Asserções miram o resultado da spec | ✅ |
| Cobertura por camada | ✅ modelo 1:1 com STY; integração cobre caminho feliz, vazio, outro usuário, visitante, `style=0` |
| Todo teste mapeia a STY/edge case | ✅ (títulos citam STY/SUG/R4) |
| Diretrizes do projeto | AD-007 (código em inglês, texto pt-BR) seguida |

---

## Edge cases da spec

- [x] Deck vazio/sem linhas fora dos denominadores — `style_profile_test.rb:94-116`.
- [x] Multi-clã/tipo/disciplina conta em cada balde, soma > 100% documentada — `style_profile_test.rb:59-76`, nota na view `show.html.erb:27`.
- [x] Carta sem capacidade fora da média — `style_profile_test.rb:78-92`.
- [x] F5 sem candidatas: estado vazio da F5 sem erro de perfil — o caminho `base_total.zero?` sai antes do perfil (`suggestions.rb:53`) e `page.total_count.zero?` mostra `.empty` (`deck_suggestions/show.html.erb:30-31`); coberto pelos testes F5 de estado vazio (rodando com `style=0`), sem teste dedicado com `style=1` (parte de G-03).
- [x] Empate no score ponderado ⇒ ordem F5 completa — `suggestions_test.rb:414-424`.
- [x] Edição concorrente: próxima requisição vê as linhas novas — `style_profile_test.rb:118-126`.

---

## Gaps (por severidade)

Nenhum Crítico, Alto ou Médio.

| ID | Severidade | Descrição | Onde | Sugestão |
| -- | ---------- | --------- | ---- | -------- |
| G-01 | Baixo | STY-06 não tem teste negativo com parâmetro forjado (ex.: `get style_profile_path(user_id: @one.id)` logado como B). Hoje é seguro por construção (rota singular, `Current.user`), mas nada trava uma regressão que passe a ler `params[:user_id]`. | `test/controllers/style_profiles_controller_test.rb:65-76` | Acrescentar a variação com `user_id`/`id` na mesma asserção de ausência. |
| G-02 | Baixo | Sem teste de regressão de escape para nomes de balde/carta nas views novas (`_buckets`, coluna de afinidade). Mesmo padrão do G-04 da F5. | `app/views/style_profiles/_buckets.html.erb:8`, `app/views/deck_suggestions/show.html.erb:77-80` | Teste com clã/tipo `<script>` conferindo `&lt;script&gt;` no corpo. |
| G-03 | Baixo | Os testes F5 passaram a rodar com `style=0`; o modo padrão (`style=1`) com perfil não vazio não é exercitado pelos cenários F5 (filtros `section`, `legal_groups`, `owned`, página fora do intervalo, sem candidatas). A combinação é simples (`relation` é a mesma), mas sem prova direta. | `test/models/deck/suggestions_test.rb:41-44`; `test/controllers/deck_suggestions_controller_test.rb:76-170` | Um teste com `style=1` + perfil + `legal_groups=1`/`owned=1` e um com página além da última. |
| G-04 | Baixo | Fator exibido com 2 casas (`number_with_precision(..., precision: 2)`) e ordenação com 4 (`ROUND(..., 4)`): 1,125 aparece como "1,13"; duas linhas podem mostrar o mesmo fator e scores iguais aparentes em ordem diferente. Inconsistência só de exibição. | `app/views/deck_suggestions/show.html.erb:70` × `app/models/deck/suggestions.rb:230` | Exibir 3–4 casas ou aceitar e documentar. |

**Bugs com repro**: nenhum encontrado.

**Inconsistências spec × código**: nenhuma funcional. Observações: (a) o cabeçalho da spec ainda diz "Specify + discuss draft … pending user review" e a tabela de suposições tem Q1–Q4 com `Confirmed? n` (`spec.md:3,31-37`) — os defaults foram implementados sem confirmação nominal do usuário; (b) STY-01 fala em "área de decks": o perfil aparece no deck do dono (frame lazy) e por link na lista, não dentro da própria lista — coerente com Q4-A.

---

## Riscos residuais

1. **Desempenho (R4)**: o fator é calculado para toda candidata antes do `LIMIT`; a página ponderada medida pelo implementador sobe de ~230 ms para ~440–640 ms (STATE.md, Handoff F6). Não medi de novo.
2. **Mudança da ordem padrão**: `style` padrão `"1"` (`suggestions.rb:11`) altera a ordem da F5 para quem tem perfil; a ordem F5 só volta com `style=0`.
3. **Sem teste em navegador**: frame lazy do perfil, checkbox e links `_top` só têm testes de integração.
4. **Defaults de produto Q1–Q4 sem confirmação do usuário** (`spec.md:31-37`).
5. Gaps Baixos da F5 (G-01..G-06) e pendências da F4 seguem abertos, fora do escopo da F6.

---

## Atualização de rastreabilidade (recomendada; não editei `spec.md`)

| Requisito | Status anterior | Novo status |
| --------- | --------------- | ----------- |
| STY-01..STY-13 | Implemented | ✅ Verified |

---

## Resumo

**Overall**: ✅ Pronto para o merge local ff-only (sujeito à aprovação do usuário).
**Spec-anchored**: 13/13. **Sensor**: 7/7 mortos. **Gate**: N3 `bin/ci` EXIT=0, 855 runs, 0 falhas/erros/skips.
**Próximos passos**: decidir se G-01..G-04 viram tarefas de reforço antes ou depois do merge; confirmar Q1–Q4 com o usuário.

## Endurecimento (chore/test-hardening)

Só testes; nenhum código de produção alterado. Commit `583893e`.

| Gap | Teste | Status |
|---|---|---|
| G-01 (STY-06 com parâmetro forjado) | `style_profiles_controller_test.rb` "forged user_id and id parameters never reveal another user's profile" | feito (guarda de regressão; seguro por construção) |
| G-02 (escape) | `style_profiles_controller_test.rb` "clan, type and discipline names are escaped..." e `deck_suggestions_controller_test.rb` "the affinity explanation escapes the profile bucket names"; `raw` em `_buckets.html.erb:8` aplicado e **morto** | feito |
| G-03 (`style=1` com filtros e página fora do intervalo) | `deck_suggestions_controller_test.rb` "style=1 with a non-empty profile still honors legal_groups and owned", "style=1 past the last page..." | feito |
| G-04 (fator com 2 casas × ordenação com 4) | view exibe `precision: 4, strip_insignificant_zeros: true` (1,125 → "1,125", 1,25 → "1,25", 1 → "1"); teste "the factor shows the four ordering decimals…" em `deck_suggestions_controller_test.rb`, mutante com `precision: 2` morto | feito |

Riscos residuais: F5 G-07 (ver validação da F5); R4 (custo da ponderação).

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
| V-01 | Baixo (UX) | `strip_insignificant_zeros` não foi pedido. O fator perde o formato uniforme: "1", "1,1", "1,25", "1,125" na mesma coluna. Neutro mostra "1", não "1,00" nem "1,0". Não contraria nenhum critério de aceite (STY-08 e STY-11 não fixam formato). Decisão de texto do Designer, se for o caso. **Status: fechado em `955966c`** (mínimo 2, máximo 4 casas; validado PASS por pnd-Validador-2, ver `suggestions/validation.md`, seção de `36e327a`). | `show.html.erb:70` |
| V-02 | Baixo (doc) | `.specs/STATE.md:69`, item (5) dos riscos, ainda lista G-06 como aberto e diz que G-07 "foi corrigido em `fd8da76`". A linha `:70`, editada neste commit, diz o contrário: G-06 fechado, G-07 aberto. Fora do ownership deste Validador; não editado. | `.specs/STATE.md:69-70` |
| V-03 | Baixo (doc) = G-07 | G-07 foi corrigido em `fd8da76`, mas ficou defasado de novo depois da F6. `tasks.md:147,178,210` citam `suggestions.rb:69,73,79,83,88,112,121,130`; na HEAD essas linhas são `:86,90,96,100,105,138,244`. A afirmação "G-07 aberto" do commit procede. **Status: fechado em `7e56e2a`** para T2–T4 (citações conferidas por pnd-Validador-2). | `.specs/features/suggestions/tasks.md:147,178,210`; `app/models/deck/suggestions.rb:86-244` |

Afirmação do commit sobre a F2 conferida: G4–G6 foram tratados em `28f62b3` (ancestral de `7580009`). `collection/spec.md:11-13` e o Success Criteria estão marcados; a linha `:107` diz "13 mapped"; a rastreabilidade em `:93-105` usa T1–T12. O registro em `collection/validation.md:206` está correto, sem alteração.

Lacunas residuais: navegador não exercitado; V-01..V-03 (Baixos, sem bloqueio do merge).
