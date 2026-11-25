# Player Style Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implemente estas tarefas com a skill `tlc-spec-driven`: **ative-a pelo nome e siga o fluxo Execute e as Critical Rules.** Não procure os arquivos da skill pelo caminho no sistema de arquivos. A skill é a fonte da verdade do fluxo completo (ciclo por tarefa, delegação a subagentes, revisão de adequação, Verifier, sensor de discriminação).

**Se a skill não puder ser ativada, PARE e avise o usuário - não prossiga sem ela.**

---

**Spec**: `.specs/features/player-style/spec.md`
**Context**: `.specs/features/player-style/context.md`
**Design**: `.specs/features/player-style/design.md`
**Status**: Implementada (T1–T5), aguardando validação independente.

- [x] Validação independente da F6 (Verifier ≠ autor; `validation.md` com veredito e N3 `bin/ci` na HEAD) antes do merge local ff-only em `main` Q1–Q4 = A (adotadas). Nenhuma AD nova: fórmula, ponto de cálculo e ponto de entrada estão em "Tech Decisions" do design.

Convenções (AD-007): código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem de `config/locales/pt-BR.yml` (`raise_on_missing_translations` ativo em teste). Nenhuma migração nesta feature (STY-05). Gaps G-01..G-07 da F5 estão fora de escopo.

Ambiente (nunca versionado): `PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root` exportados no shell; Ruby 4.0.10 via asdf (AD-008). Toda bateria roda sob `flock /tmp/vtes-test-db.lock`, com `RAILS_ENV=test` e `PARALLEL_WORKERS` explícito. Ninguém edita a árvore enquanto uma bateria roda.

Dimensionamento (skill `dimensionar-gate-de-testes`): **N2** em toda tarefa antes do commit (testes da tarefa + fronteira nomeada em `Gate`); **N3** (`bin/ci`) na última tarefa de cada fase de código e antes do merge. Rota, locale ou layout sobem o N2 até a suíte inteira. Gate verde abaixo do nível exigido é PARTIAL.

Dados de teste: cartas com `Card.create!` e clãs, tipos e disciplinas associados no próprio teste (padrão de `test/models/deck/statistics_test.rb` e `test/models/deck/suggestions_test.rb`); decks TWDA com o helper local já existente em `suggestions_test.rb`. Sem fixture nova.

**Testes da F5 e ponderação padrão (R2 do design)**: com `style` ligado por padrão, os testes da F5 que assertam ordem, evidência ou número de consultas passam `"style" => "0"` (no helper `suggestions(deck, params)` e nos parâmetros dos testes de controller). Pela STY-09, `style=0` **é** a ordem e a evidência da F5. Nenhuma asserção é removida ou afrouxada, e a contagem de testes não cai.

---

## Test Coverage Matrix

> Generated from codebase, project guidelines, and spec - confirm before Execute. Guidelines: `config/ci.rb` (rubocop, bundler-audit, importmap audit, brakeman, `bin/rails test`, seeds), `test/test_helper.rb` (Minitest, `parallelize`, `fixtures :all`), `~/.claude/skills/dimensionar-gate-de-testes/SKILL.md`. Amostras: `test/models/deck/statistics_test.rb`, `test/models/deck/suggestions_test.rb` (`assert_queries_count`), `test/controllers/deck_suggestions_controller_test.rb`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| POROs de domínio (`User::StyleProfile`, `Deck::Suggestions`) | unit | 1:1 com os STY-NN da tarefa; todo edge case da spec que toca a classe; consultas limitadas por `assert_queries_count`; nenhuma escrita | `test/models/user/*_test.rb`, `test/models/deck/*_test.rb` | `bin/rails test test/models` |
| Controllers + rotas + views | integration | Dono × terceiro × visitante; frame só `@owner`; textos pt-BR; nenhuma escrita | `test/controllers/style_profiles_controller_test.rb`, `test/controllers/deck_suggestions_controller_test.rb`, `test/controllers/decks_controller_test.rb` | `bin/rails test test/controllers` |
| Locale / config | Coberto pelo teste da tarefa que usa | Chave ausente quebra o teste (`raise_on_missing_translations`); gate N3 | - | `bin/ci` |
| Documentação e medição (`STATE.md`, rastreabilidade) | doc-checks | `validate_spec.py --strict` e `validate_tasks.py --strict` sem erros | `.specs/**` | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/player-style/spec.md --strict` |

## Gate Check Commands

> Generated from codebase - confirm before Execute. Variáveis de ambiente exportadas no shell, nunca no repositório.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick (N2) | Tarefa só com testes unitários de PORO | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/models` |
| Full (N2) | Tarefa com controller, rota, view, locale ou efeito visível no controller | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` |
| Build (N3) | Última tarefa de cada fase de código; antes do merge | `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` |
| Docs | Tarefa só de documentação | `python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_spec.py .specs/features/player-style/spec.md --strict && python3 ~/.claude/skills/tlc-spec-driven/scripts/validate_tasks.py .specs/features/player-style/tasks.md --strict` (sem bateria de testes: mudança só de documentação) |

Relato: `Gate: T<n> | base <sha> | required N2|N3 | executed N2|N3`, mais `runs/failures/errors/skips` e `EXIT=`.

---

## Execution Plan

Fases em sequência; tarefas de uma fase em ordem. As 5 tarefas cabem num lote, mas os papéis mudam por fase, então cada fase é despachada ao seu papel: B1 = [Phase 1] Arquiteto (2 tarefas), B2 = [Phase 2] Desenvolvedor (2 tarefas), B3 = [Phase 3] Arquiteto (1 tarefa).

### Phase 1: Domínio do perfil e da ponderação

**Role**: Arquiteto

```
T1 → T2
```

### Phase 2: Perfil e ponderação na interface

**Role**: Desenvolvedor

```
T3 → T4
```

### Phase 3: Medição, handoff e rastreabilidade

**Role**: Arquiteto

```
T5
```

---

## Task Breakdown

### T1: Perfil de estilo do dono

**What**: `User::StyleProfile` conforme o design. Lê `DeckCard.where(deck_id: user.decks.select(:id))` com os includes de `Deck#lines`, delega a `Deck::Statistics` e expõe `empty?`, `crypt_total`, `library_total`, `capacity_average`, `dimensions` (`"clan"`, `"type"`, `"discipline"`; só dimensões com balde) e `share(dimension, bucket)` como `Rational` sobre o total da seção.
**Where**: `app/models/user/style_profile.rb`
**Also**: `test/models/user/style_profile_test.rb`
**Depends on**: None
**Reuses**: `Deck::Statistics`, includes de `Deck#lines`
**Requirement**: STY-01, STY-02, STY-03, STY-04, STY-05, STY-13

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: dois decks do dono com quantidades e atributos conhecidos somam cópias entre decks; um deck de outro usuário com as mesmas cartas não altera nada (STY-01, Q2-A)
- [x] Tests: `share` de clã sobre o total da cripta, de tipo e disciplina sobre o total da biblioteca; carta multiclã e multitipo conta em cada balde e a soma passa de 100%; carta de biblioteca sem requisito cai em `:none` (STY-02)
- [x] Tests: totais de cripta e biblioteca; média de capacidade ponderada por cópia, 2 casas, ignorando carta sem capacidade; `nil` quando nenhuma qualifica (STY-03)
- [x] Tests: dono sem decks, ou só com decks vazios → `empty?` verdadeiro e `dimensions` vazio; deck vazio ao lado de um cheio não muda os denominadores (STY-04, edge case)
- [x] Tests: linha alterada entre duas instâncias aparece na segunda (sem cache, STY-05); `assert_no_changes` sobre `DeckCard.pluck(:id, :quantity, :updated_at)` e `Deck.pluck(:updated_at)` (STY-13); número de consultas não cresce com o número de decks (`assert_queries_count` com 1 e 3 decks)
- [x] Gate check passes (Quick N2 `test/models`)

**Tests**: unit
**Gate**: quick

**Commit**: `feat(player-style): calcular o perfil de estilo a partir dos decks do dono`

**Evidence**: leitura das linhas de todos os decks do dono em `app/models/user/style_profile.rb:10`, `empty?` `:16`, totais `:20`/`:24`, média `:28`, `dimensions` `:34`, `share` `:44`. Testes em `test/models/user/style_profile_test.rb`: STY-01 `:52`–`:56` (deck de `users(:two)` com 10 cópias ignorado); STY-02 `:65`–`:75` (soma dos clãs `Rational(5, 4)` `:67`, `:none` `:73`); STY-03 `:83`–`:85` (`5.33`) e `nil` `:91`; STY-04 `:96`–`:103` e denominadores `:112`–`:115`; STY-05 `:123`–`:125` e consultas constantes 1 × 3 decks `:145`; STY-13 `:131`. Gate N2 (base `7c5d25f`): `test/models`, 559 runs, 2828 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0.

---

### T2: Ponderação das sugestões pelo perfil

**What**: Em `Deck::Suggestions`, adicionar a flag `style` (padrão `"1"`, inválido → padrão), `Row#affinity` (`Affinity(factor, comparable, matches)`, `nil` com `style=0`), `Match(dimension, bucket, share)` e o caminho ponderado: perfil como fragmento `(VALUES …) AS p(dimension, bucket, copies, top)` repetido em cada subconsulta (sem CTE), fator como coluna nomeada `m.affinity_factor` de um `LEFT JOIN LATERAL`, e `ORDER BY support * factor DESC` com a ordem da F5 como desempate, tudo antes do `LIMIT/OFFSET`. `comparable` e `matches` só para as linhas da página. Fórmula exata em "Fórmula do fator" do design. Os testes da F5 que dependem de ordem, evidência ou contagem de consultas passam `style: "0"` (R2).
**Where**: `app/models/deck/suggestions.rb`
**Also**: `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` (só `style: "0"` onde a F5 assertar ordem ou consultas)
**Depends on**: T1
**Reuses**: `relation`, `criteria`/`normalize`, `Catalog::ResultPage`, `User::StyleProfile#dimensions`
**Requirement**: STY-04, STY-07, STY-08, STY-09, STY-10, STY-11, STY-13

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: com perfil Tremere, uma candidata Tremere de suporte menor ultrapassa uma Ventrue de suporte maior quando `support × factor` inverte a ordem; com `style=0` a ordem volta a ser a da F5 (STY-07, STY-09)
- [x] Tests: escores ponderados iguais caem no desempate F5 (suporte desc, nome sem acento, id) (STY-07)
- [x] Tests: fator 0,75 para carta só com baldes ausentes do perfil; 1,25 para carta no balde topo de toda dimensão comparável; 1,125 exato para biblioteca com tipo a metade do topo e disciplina topo (`a = 3/4`, discrimina um fator neutro fixo) (STY-10)
- [x] Tests: fator 1 para cripta quando o perfil não tem cripta, e para toda candidata com perfil vazio, sendo a ordem igual à da F5 (STY-04, STY-11)
- [x] Tests: ordem ponderada coerente entre a página 1 e a 2 (candidata promovida da página 2 aparece na 1); `total_count` igual ao da F5 (R4)
- [x] Tests: suporte, frequência e par de cada linha iguais com `style=1` e `style=0`; `matches` lista os baldes casados com a fatia absoluta do perfil; carta comparável sem balde casado tem `comparable` não vazio e `matches` vazio (0,75), e carta sem dimensão comparável tem `comparable` vazio (1) (STY-08)
- [x] Tests: `style=0` não consulta o perfil e mantém a contagem de consultas da F5; `style=1` tem contagem constante entre 2 e muitas candidatas (`assert_queries_count`); `style=x` normaliza para `"1"`
- [x] Tests: `assert_no_changes` sobre linhas e decks com `style=1` (STY-13)
- [x] Testes da F5 só ganham `style: "0"`; nenhuma asserção removida; contagem de testes da F5 igual
- [x] Gate check passes (Build N3 `bin/ci`, última tarefa da fase; inclui o Full N2)

**Tests**: unit
**Gate**: build

**Commit**: `feat(suggestions): ponderar a ordem das sugestões pelo perfil de estilo`

**Evidence**: flag `style` padrão `"1"` em `app/models/deck/suggestions.rb:10`–`:11`; `Row#affinity`, `Affinity`, `Match` `:14`–`:25`; ordem `support * m.affinity_factor` antes do `LIMIT` `:61`; `affinity` só com `style=1` `:71`; caminho ponderado só com dimensão no perfil `:152`; `comparable`/`matches` em Ruby para a página `:158`/`:175`; perfil em `VALUES` sanitizado `:193`; `LEFT JOIN LATERAL` com o fator `:210` (fórmula `:230`). Testes em `test/models/deck/suggestions_test.rb`: STY-07/09 `:410`–`:411`; desempate F5 `:423`; STY-10 0,75 `:434`–`:435`, 1,25 `:436`–`:437`, 1,125 `:438`; STY-04/11 `:443`–`:448` e perfil sem cripta `:517`–`:519`; páginas e `total_count` (R4) `:459`–`:464`; STY-08 `:474`–`:482`; `style=0` sem perfil e 7 consultas da F5 `:487`–`:490`, `style=x` `:492`–`:493`; consultas constantes com `style=1` `:502`; STY-13 `:507`. Testes da F5 recebem `style=0` pelo helper `:40`–`:44` e em `test/controllers/deck_suggestions_controller_test.rb:78`, `:112`, `:169`, `:171`; 29 testes F5 do modelo intactos (39 com os 10 novos). Gate N3 (base `3da8e00`): `bin/ci` todos os passos verdes, 842 runs, 4884 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0.

---

### T3: Página e frame do perfil de estilo

**What**: `StyleProfilesController#show` (`User::StyleProfile.new(Current.user)`), rota `resource :style_profile, only: :show`, view `style_profiles/show` dentro de `turbo_frame_tag "style_profile"` (estado vazio, totais, média, três listas com cópias e `%`, nota de sobreposição), frame lazy só `@owner` em `decks/show` antes do frame de sugestões, link "Meu estilo" em `decks/index` e chaves pt-BR.
**Where**: `app/controllers/style_profiles_controller.rb`
**Also**: `config/routes.rb`, `app/views/style_profiles/show.html.erb`, `app/views/decks/show.html.erb`, `app/views/decks/index.html.erb`, `config/locales/pt-BR.yml`, `test/controllers/style_profiles_controller_test.rb`, `test/controllers/decks_controller_test.rb`
**Depends on**: None (Phase 1 complete)
**Reuses**: padrão do frame de sugestões em `decks/show`, markup de `decks/_statistics.html.erb`
**Requirement**: STY-01, STY-02, STY-03, STY-04, STY-06, STY-12, STY-13

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: dono vê totais, média com 2 casas e baldes com `%` dos próprios decks (STY-01..03); dono sem cartas vê o estado vazio pt-BR (STY-04)
- [x] Tests: usuário B em `/style_profile` vê só o próprio perfil, sem nomes nem números dos decks de A; visitante é redirecionado ao login; deck público de A visto por B ou por visitante não tem o frame `style_profile` (STY-06)
- [x] Tests: `decks#show` do dono tem o frame lazy com `src` de `style_profile_path`; `decks#index` tem o link "Meu estilo"
- [x] Tests: textos pt-BR esperados na resposta (STY-12); `assert_no_changes` sobre linhas e decks na requisição (STY-13)
- [x] Gate check passes (Full N2 `bin/rails test`)

**Tests**: integration
**Gate**: full

**Commit**: `feat(player-style): exibir o perfil de estilo ao dono`

**Evidence**: controller `app/controllers/style_profiles_controller.rb:5`; rota `config/routes.rb:6`; view `app/views/style_profiles/show.html.erb:2` (frame, estado vazio `:6`, totais e média `:12`–`:13`, `:20`, listas via `_buckets.html.erb:8`, nota `:27`); frame lazy só `@owner` `app/views/decks/show.html.erb:33`; link `app/views/decks/index.html.erb:2`; chaves `config/locales/pt-BR.yml` `style_profiles.*`, `decks.index.style_profile`, `decks.show.style_profile*`. Testes: STY-01..03 `test/controllers/style_profiles_controller_test.rb:29`–`:51`; STY-04 `:54`; STY-06 terceiro `:65` e visitante `:78`; STY-13 `:84`; frame lazy do dono `test/controllers/decks_controller_test.rb:262`, ausente para visitante e terceiro `:276`, link em `decks#index` `:287`; textos pt-BR (STY-12) nas mesmas asserções. Gate N2 Full (base `3b0fbfd`): `bin/rails test`, 850 runs, 4935 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0; rubocop e brakeman sem ofensas.

---

### T4: Controle e explicação da ponderação no painel

**What**: Em `deck_suggestions/show`, adicionar a checkbox `style` ("Priorizar meu estilo", marcada por padrão) ao laço de flags; explicação curta da ponderação quando ligada; coluna "Afinidade" com o fator em 2 casas e a explicação dos três casos do design (baldes casados, "nenhum no seu perfil", "sem dimensão comparável"); com `style=0`, sem coluna nem explicação. Chaves pt-BR.
**Where**: `app/views/deck_suggestions/show.html.erb`
**Also**: `config/locales/pt-BR.yml`, `test/controllers/deck_suggestions_controller_test.rb`
**Depends on**: T3
**Reuses**: formulário de flags e paginação com `criteria` da F5
**Requirement**: STY-08, STY-09, STY-12

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`, `dimensionar-gate-de-testes`

**Done when**:

- [x] Tests: checkbox `style` marcada sem parâmetro; desmarcada com `style=0`; links de paginação carregam `style` (STY-09)
- [x] Tests: com `style=1`, a linha mostra suporte, frequência e par inalterados, o fator formatado e a explicação dos baldes casados em pt-BR; carta comparável sem balde casado mostra "nenhum no seu perfil" e carta sem dimensão comparável mostra "sem dimensão comparável" (STY-08, STY-12)
- [x] Tests: com `style=0`, sem coluna de afinidade e mesma ordem da F5 (STY-09); F5 sem candidatas mostra o estado vazio da F5 sem erro do perfil (edge case)
- [x] Gate check passes (Build N3 `bin/ci`, última tarefa da fase; inclui o Full N2)

**Tests**: integration
**Gate**: build

**Commit**: `feat(suggestions): exibir controle e fator de estilo no painel`

**Evidence**: checkbox `style` no laço de flags `app/views/deck_suggestions/show.html.erb:15` (marcada por padrão via `criteria`, paginação propaga `criteria` `:2`); explicação da ponderação só com `style=1` `:26`; coluna `th` `:47` e célula com fator em 2 casas e os três casos (`not_comparable` `:73`, `no_match` `:75`, baldes casados `:77`; `:none` exibido por `affinity.no_discipline`, não `.to_s`) `:67`–`:84`; chaves `deck_suggestions.show.{style,style_explanation,columns.affinity,affinity.*}` em `config/locales/pt-BR.yml`. Testes em `test/controllers/deck_suggestions_controller_test.rb`: checkbox, `style=0` e links de paginação com `style` `:183`; linha com suporte, frequência e par inalterados, fator e explicação, sem `none` na resposta `:198`; "nenhum no seu perfil" (0,75) `:210`; casamento de clã sobre a cripta `:219`; `style=0` sem coluna nem explicação e ordem da F5 `:231`; estado vazio da F5 com `style=1` padrão em `:145` (já existente, sem erro do perfil). Testes da F5 que assertam a linha ganham `style: "0"` em `:90`. Gate N3 (base `2bfabae`): `bin/ci` todos os passos verdes, 855 runs, 4960 assertions, 0 falhas, 0 erros, 0 skips, EXIT=0.

---

### T5: Medição da consulta ponderada, handoff e rastreabilidade

**What**: Medir, no banco descartável clonado do desenvolvimento com a TWDA real (mesmo cenário do T8 da F5: deck 12+89, perfil do dono com esse deck e mais um), o tempo e o `EXPLAIN ANALYZE` da página padrão com `style=1` e `style=0`, e o tempo de `/style_profile`. Até 1 s não há índice novo. Acima disso, registrar uma proposta `needs_input` sem implementar. Atualizar o Handoff de `.specs/STATE.md` com a medição e os riscos residuais, e a rastreabilidade de `spec.md` (Status por STY).
**Where**: `.specs/STATE.md`
**Also**: `.specs/features/player-style/spec.md` (só a tabela de rastreabilidade), `.specs/features/player-style/tasks.md`
**Depends on**: None (Phase 2 complete)
**Reuses**: procedimento de medição do T8 da F5 (Handoff de `STATE.md`)
**Requirement**: STY-05

**Tools**:

- MCP: NONE
- Skill: `tlc-spec-driven`

**Done when**:

- [x] Medição registrada no Handoff: tempos `style=1` × `style=0`, consultas e plano dominante; banco descartável removido depois
- [x] Rastreabilidade de `spec.md` com os 13 STY mapeados para T1–T4
- [x] Gate check passes (Docs: `validate_spec.py --strict` e `validate_tasks.py --strict` EXIT=0; sem bateria de testes, mudança só de documentação)

**Tests**: doc-checks
**Gate**: docs

**Commit**: `docs(player-style): registrar medição, handoff e rastreabilidade da F6`

**Evidence**: medição no Handoff de `.specs/STATE.md:68`, no banco descartável `vtes_pst_measure` (TWDA real, 4.709 decks, 174.112 linhas; removido com `dropdb`): página padrão `style=1` 427–639 ms e 20 consultas no modelo (437–449 ms e 23 consultas por HTTP); `style=0` 221–236 ms e 7 consultas (226–229 ms e 10 por HTTP); `/style_profile` 17–28 ms e 10 consultas; plano dominante da consulta ponderada (243–288 ms): `Index Scan` em `cards` com o fator por candidata (~152 ms) e `GroupAggregate` das candidatas (~79 ms). Pior caso abaixo de 1 s: sem índice nem tabela derivada. Fase, próximo passo, git, ambiente e operação em `.specs/STATE.md:63`–`:67`; riscos residuais `:69`. Rastreabilidade em `.specs/features/player-style/spec.md:105`–`:117` (13 STY, Execute, Implemented com as tarefas) e cobertura `:119`. Gate Docs: `validate_spec.py --strict` e `validate_tasks.py --strict` EXIT=0; `validate_state.py` (verificação cruzada) EXIT=0, com a F6 em andamento até o `validation.md` do Verifier (item pendente no cabeçalho); sem bateria de testes (mudança só de documentação).
