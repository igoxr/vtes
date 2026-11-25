# Player Style Design

**Spec**: `.specs/features/player-style/spec.md` (STY-01..13)
**Context**: `.specs/features/player-style/context.md` (Q1–Q4 = A, adotadas)
**Status**: Draft. Segue Q1–Q4 A, AD-003, AD-007, AD-010 e o D6-A da F5 (cálculo sob demanda, sem tabela derivada). Nenhuma AD nova: todas as escolhas abaixo são aditivas e baratas de reverter.

Convenções (AD-007): código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem de `config/locales/pt-BR.yml`. Nomes de clã, tipo e disciplina aparecem como no catálogo.

---

## Architecture Overview

Dois recursos sob demanda, exclusivos do usuário autenticado, carregados por Turbo Frames preguiçosos na página do deck (padrão da F5):

- **Perfil** (`GET /style_profile`, recurso singular): calcula o perfil a partir de todas as linhas dos decks de `Current.user`. Não recebe id de usuário, então não existe URL para o perfil de outra pessoa (STY-06).
- **Sugestões** (`GET /decks/:deck_id/suggestions`, F5): ganha o filtro `style` (`"1"` por padrão). Ligado e com perfil não vazio, a consulta paginada da F5 recebe o fator de afinidade como coluna e ordena por `support × factor` **antes** do `LIMIT/OFFSET`.

```mermaid
graph TD
    O[Proprietário em decks#show] -->|frame lazy, só @owner| P[StyleProfilesController#show]
    O -->|frame lazy, só @owner| C[DeckSuggestionsController#show]
    I[decks#index] -->|link 'Meu estilo'| P
    P --> SP[User::StyleProfile]
    SP -->|linhas de todos os decks do dono| DC[(deck_cards ⋈ decks.user_id)]
    SP --> ST[Deck::Statistics]
    C --> S[Deck::Suggestions]
    S -->|style=1 e perfil não vazio| SP
    S -->|fator em SQL: VALUES do perfil ⋈ card_clans / card_card_types / card_discipline_requirements| K[(cards)]
    S -->|corpus F5| T[(twda_deck_cards)]
```

Por que não no `load_deck_page`: `decks#show` é público e `DeckCardsController#update` o re-renderiza a cada edição de linha. O perfil abrange todos os decks do dono, então calculá-lo ali custaria em toda edição e exigiria guardar a visibilidade em cada ponto de renderização. O frame isola o custo e herda a fronteira do dono (R3 da F5).

**Leitura de STY-01 ("área de decks") × Q4-A ("página do deck")**: o perfil aparece como frame na página do deck do dono (Q4-A) e é alcançável pelo link "Meu estilo" em `decks#index`, onde o endpoint renderiza a página completa. Os dois pontos atendem as duas leituras sem mudar a spec.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Deck::Statistics` | `app/models/deck/statistics.rb` | Recebe as linhas de **todos** os decks do dono, já que `tally` soma `quantity` por linha. Totais, média de capacidade (2 casas, só cartas com capacidade) e baldes de clã, tipo e disciplina (`:none` = sem requisito), com dupla contagem multiatributo (STY-02, STY-03) |
| `Deck#lines` includes | `app/models/deck.rb` | Mesmo `includes(card: [:clans, :card_types, { card_discipline_requirements: :discipline }])`, aplicado a `DeckCard.where(deck_id: user.decks.select(:id))` |
| `Deck::Suggestions` (`criteria`, `FLAGS`, `relation`, `Row`) | `app/models/deck/suggestions.rb` | Nova flag `style`; a coluna do fator entra em `relation`; `Row` ganha `affinity` |
| Frame lazy só `@owner` | `app/views/decks/show.html.erb` | Mesmo padrão para o frame `style_profile` |
| Formulário GET com `hidden "0"` + checkbox | `app/views/deck_suggestions/show.html.erb` | Checkbox "Priorizar meu estilo"; os links de paginação já propagam `criteria` |
| `_statistics.html.erb` | `app/views/decks/_statistics.html.erb` | Markup e chaves de referência para listas de baldes e nota de sobreposição |
| `assert_queries_count`, helper `suggestions(deck, params)` | `test/models/deck/suggestions_test.rb` | Provas de número constante de consultas e fixtures TWDA locais |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| F3 deck-builder | Só leitura de `decks`/`deck_cards` do próprio usuário; frame em `decks/show`, link em `decks/index` |
| F5 suggestions | Flag `style` em `criteria`, fator na consulta paginada, `Row#affinity`, coluna e explicação no painel. Com `style=0`, consultas, ordem e evidência da F5 ficam idênticas (STY-09). Reverte a nota "`Deck::Suggestions` não recebe pesos" da F5 (ver Tech Decisions) |
| F1 catalog | Leitura de `clans`, `card_types`, `disciplines` (nomes únicos por índice) e das tabelas associativas |

---

## Components

### `User::StyleProfile` (PORO) — `app/models/user/style_profile.rb`

- **Purpose**: perfil de estilo do dono, sob demanda e somente leitura (STY-01..05, STY-13).
- **Interfaces**:
  - `User::StyleProfile.new(user)`; lê `DeckCard.where(deck_id: user.decks.select(:id))` com os includes de `Deck#lines` e delega a `Deck::Statistics`.
  - `#empty? → Boolean`: nenhuma cópia em cripta nem em biblioteca (STY-04). Decks vazios não entram em denominador nenhum.
  - `#crypt_total`, `#library_total → Integer`; `#capacity_average → Float | nil` (de `Statistics#crypt`, STY-03).
  - `#dimensions → { "clan" => {nome => cópias}, "type" => {...}, "discipline" => {nome | :none => cópias} }`. Só entram dimensões com ao menos um balde; a ordem é a de `Statistics#tally` (cópias desc, nome).
  - `#share(dimension, bucket) → Rational`: cópias do balde sobre o total da seção (clã → cripta; tipo e disciplina → biblioteca). É a porcentagem exibida (STY-02). A soma pode passar de 100%.
- **Dependencies**: `DeckCard`, `Deck::Statistics`. Nenhuma escrita.

### `Deck::Suggestions` (modificado) — `app/models/deck/suggestions.rb`

- **Interfaces novas**:
  - `FLAGS += ["style"]`, `DEFAULTS["style"] = "1"` (Q4-A, marcada por padrão); valor fora de `"0"|"1"` vira o padrão.
  - `Row = Data.define(:card, :support, :frequency, :pair, :owned, :affinity)`; `affinity` é `nil` com `style=0`.
  - `Affinity = Data.define(:factor, :comparable, :matches)`: `factor` é o `BigDecimal` lido da coluna SQL, o mesmo valor que ordenou. `comparable` lista as dimensões comparáveis da candidata (`[]` = nenhuma, fator 1). `matches` é `[Match]`.
  - `Match = Data.define(:dimension, :bucket, :share)`: baldes da candidata com cópias no perfil, cada um com a fatia absoluta do perfil.
  - A explicação distingue os três casos: dimensão comparável com baldes casados ("clã Tremere: 60% da sua cripta"), dimensão comparável sem balde casado ("clã: nenhum no seu perfil", o que puxa para 0,75) e nenhuma dimensão comparável ("sem dimensão comparável", fator 1).
- **Caminhos**:
  - `style=0`: exatamente a F5, sem consultar o perfil (STY-09).
  - `style=1` e `profile.empty?`: ordem e consultas da F5, mais a consulta do perfil; `Affinity(factor: 1, comparable: [], matches: [])` em toda linha (STY-04, STY-11).
  - `style=1` e perfil com dados: caminho ponderado, descrito abaixo.

#### Fórmula do fator (Q3-A, normalização fixada aqui)

Para cada dimensão `d` do perfil, `top_d` = maior número de cópias de um balde de `d`, e `w_d(b) = cópias_d(b) / top_d` ∈ [0, 1]. O balde mais jogado vale 1. A normalização pelo topo evita que a biblioteca, mais dispersa que a cripta, seja sistematicamente rebaixada no modo `section=all`.

Dimensões **comparáveis** para uma candidata:

| Candidata | Dimensão | Comparável quando | Baldes da candidata |
| --------- | -------- | ----------------- | ------------------- |
| cripta | `clan` | perfil tem `clan` e a carta tem ≥ 1 clã | seus clãs |
| biblioteca | `type` | perfil tem `type` e a carta tem ≥ 1 tipo | seus tipos |
| biblioteca | `discipline` | perfil tem `discipline` (sempre que `library_total > 0`) | suas disciplinas exigidas, ou o balde `:none` se não exigir nenhuma |

- `match_d` = maior `w_d(b)` entre os baldes da candidata, ou 0 se nenhum aparece no perfil.
- `a` = média de `match_d` sobre as dimensões comparáveis.
- `factor = ROUND(0.75 + 0.5 × a, 4)`, ou exatamente `1` sem dimensão comparável (STY-11). Logo 0,75 ≤ `factor` ≤ 1,25 (STY-10). Nenhuma afinidade dá 0,75, o balde topo em todas as dimensões dá 1,25.
- A capacidade média só é exibida e não entra no fator. Grupo e disciplinas de cripta ficam fora do perfil e do fator (ideias adiadas no `context.md`).

Pontos de teste: carta só com baldes ausentes do perfil → 0,75; carta no balde topo de cada dimensão comparável → 1,25; biblioteca com tipo a metade do topo e disciplina topo → `a = 3/4`, fator 1,125 (discrimina um fator neutro fixo); cripta sem perfil de cripta, ou perfil vazio → 1. Perfil vazio (STY-04) e sem dimensão comparável (STY-11) saem da mesma regra.

#### Consulta ponderada (uma instrução, antes do `LIMIT`)

O perfil vira um fragmento `(VALUES …) AS p(dimension, bucket, copies, top)`, montado uma vez em Ruby com `sanitize_sql_array` a partir de `profile.dimensions`. `bucket` é o nome (`''` para `:none`), e `copies` e `top` são inteiros. Sem CTE: o mesmo fragmento é repetido dentro de cada subconsulta correlacionada, porque um alias de tabela derivada não é visível em outra subconsulta e isso evita depender de como o Rails anexa um CTE em SQL bruto (`relation.count` segue intacto). Só o `SELECT` da página ganha o `LEFT JOIN LATERAL`:

```sql
LEFT JOIN LATERAL (
  SELECT CASE WHEN n = 0 THEN 1::numeric
              ELSE ROUND(0.75 + 0.5 * total / n, 4) END AS affinity_factor
  FROM (
    SELECT COALESCE(clan_match, 0) + COALESCE(type_match, 0) + COALESCE(discipline_match, 0) AS total,
           (clan_match IS NOT NULL)::int + (type_match IS NOT NULL)::int + (discipline_match IS NOT NULL)::int AS n
    FROM (
      SELECT
        -- emitido só se o perfil tiver "clan"; NULL = não comparável (carta sem clã ou de biblioteca)
        CASE WHEN cards.kind = 'crypt' THEN (
          SELECT MAX(COALESCE(p.copies::numeric / p.top, 0))
          FROM card_clans cc JOIN clans c ON c.id = cc.clan_id
          LEFT JOIN (VALUES …) AS p(dimension, bucket, copies, top) ON p.dimension = 'clan' AND p.bucket = c.name
          WHERE cc.card_id = cards.id) END AS clan_match,
        -- type_match: análogo, card_card_types ⋈ card_types, só biblioteca e só se o perfil tiver "type"
        -- discipline_match: biblioteca; MAX sobre card_discipline_requirements ⋈ disciplines;
        --   sem requisito → COALESCE com o peso do balde '' (ou 0 se ausente)
        ...
    ) matches
  ) agg
) m ON true
SELECT cards.*, candidates.support, m.affinity_factor
ORDER BY candidates.support * m.affinity_factor DESC, candidates.support DESC, lower(unaccent(cards.name)), cards.id
LIMIT 50 OFFSET :offset
```

- O fator é uma coluna nomeada do `LATERAL` (`m.affinity_factor`), usada no `SELECT` e no `ORDER BY` sem duplicar a expressão.
- Aritmética em `numeric` com fator arredondado a 4 casas. Escores matematicamente iguais comparam iguais, e o desempate cai na ordem completa da F5 (STY-07), que é a mesma cláusula do código atual.
- A contagem da página (`relation.count`) não precisa do fator e continua igual. Os filtros (`section`, `exclude_present`, `legal_groups`) seguem no `WHERE`, antes da ordenação.
- `comparable` e `matches` são calculados em Ruby só para as linhas da página, carregando clãs, tipos e requisitos das cartas da página em consultas fixas (`preload`), comparados com `profile.dimensions` pela mesma regra de comparabilidade. A explicação nunca recalcula o fator.
- Suporte, frequência, par e posse são lidos e exibidos como na F5 (STY-08).

### `StyleProfilesController` — `app/controllers/style_profiles_controller.rb`

- `show`: `@profile = User::StyleProfile.new(Current.user)`. Exige autenticação (padrão `ApplicationController`).
- **Rota**: `resource :style_profile, only: :show` → `style_profile_path`.

### Views

- `app/views/style_profiles/show.html.erb`: tudo dentro de `turbo_frame_tag "style_profile"`, para servir de frame e de página completa. Estado vazio pt-BR (STY-04). Totais de cripta e biblioteca, média de capacidade (`number_with_precision`, 2 casas, ou "não informada") e três listas de baldes com cópias e `%` (`number_to_percentage`, 1 casa). Nota de sobreposição reaproveitando o texto de `_statistics`.
- `app/views/decks/show.html.erb`: frame `style_profile` lazy, só `@owner`, antes do frame de sugestões.
- `app/views/decks/index.html.erb`: link "Meu estilo" para `style_profile_path`.
- `app/views/deck_suggestions/show.html.erb`: checkbox `style` ("Priorizar meu estilo") no laço de flags; explicação curta da ponderação quando ligada; coluna "Afinidade" com o fator (2 casas) e os baldes casados ("clã Tremere: 60% da sua cripta").
- Locale: `style_profiles.show.*`, `deck_suggestions.show.{style, style_explanation, columns.affinity, matches.*}`, `decks.index.style_profile`, `decks.show.style_profile_loading` (`raise_on_missing_translations` ativo em teste).

---

## Data Models

Nenhuma tabela, coluna, índice ou migração (STY-05). Leitura de:

| Tabela | Colunas | Papel |
| ------ | ------- | ----- |
| `decks` | `id`, `user_id` | Escopo do dono |
| `deck_cards` | `deck_id`, `card_id`, `quantity` | Cópias do perfil |
| `cards` | `kind`, `capacity`, `name` | Seção, média, desempate |
| `card_clans`/`clans`, `card_card_types`/`card_types`, `card_discipline_requirements`/`disciplines` | ids, `name` | Baldes do perfil e da candidata |

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Visitante sem sessão em `/style_profile` | `require_authentication` | Redireciona ao login |
| Terceiro vendo deck público alheio | Frames não renderizados (`@owner` falso) | Nenhum dado de perfil revelado (STY-06) |
| Dono sem cartas | `empty?` | Estado vazio pt-BR; fator 1 nas sugestões (STY-04) |
| `style` inválido | Normalizado para `"1"` | Lista ponderada padrão |
| F5 sem candidatas | Estado vazio da F5 | Sem erro do perfil |

---

## Risks & Concerns

| # | Concern | Location | Impact | Mitigation |
| - | ------- | -------- | ------ | ---------- |
| R1 | O fator roda para **todas** as candidatas antes do `LIMIT` (3.660 na medição da F5, página padrão em 480 ms contra o limite de 1 s) | Consulta ponderada | Painel lento | Subconsultas laterais por índice (`card_clans(card_id, clan_id)`, `card_card_types(card_id, …)`, `card_discipline_requirements(card_id, …)`); medição `EXPLAIN ANALYZE` no banco descartável da F5 (T5). Acima de 1 s → proposta needs_input, sem índice novo nesta fase |
| R2 | Ponderação ligada por padrão muda a ordem que os testes da F5 assertam | `test/models/deck/suggestions_test.rb`, `test/controllers/deck_suggestions_controller_test.rb` | Falsos vermelhos, ou testes enfraquecidos | Testes da F5 passam `style: "0"`, que pela STY-09 **é** a ordem e a evidência da F5. Nenhuma asserção é removida. Teste novo prova que `style=0` não consulta o perfil e mantém a contagem de consultas da F5 |
| R3 | Fator exibido divergir do usado na ordem | `Row#affinity` | Explicação incoerente | Um só cálculo (SQL); Ruby só lista os baldes |
| R4 | Ordenar fora do SQL quebraria a ordem entre páginas (R4 da F5) | `Deck::Suggestions` | Páginas incoerentes | Fator e ordem na mesma consulta paginada |
| R5 | Vazamento do perfil em deck público alheio | `decks/show` | Exposição de dados privados | Recurso singular sobre `Current.user`; frame só `@owner`; testes de terceiro e de visitante |
| R6 | Cartas de mais de um clã ou tipo e a dupla contagem | Perfil e fator | Percentuais somam mais de 100% | Comportamento especificado (STY-02); nota na view; o fator usa o maior peso, sem somar |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Onde calcular o fator | SQL, como coluna da consulta paginada | Ordem correta entre páginas, `numeric` exato, número de consultas constante. Reverte a nota da F5 "`Deck::Suggestions` não recebe pesos": reverter é remover a coluna e a flag, sem dado persistido, por isso não vira AD |
| Normalização | Peso relativo ao balde topo, média entre dimensões comparáveis, `0,75 + 0,5 × a`, arredondado a 4 casas | Fixa o Q3-A de forma auditável; extremos e neutro testáveis |
| `:none` em disciplina | É balde comparável | Espelha `Deck::Statistics`; quem joga muita carta sem disciplina vê essas cartas favorecidas |
| Perfil na página | Frame lazy próprio (`/style_profile`), não `load_deck_page` | Custo isolado das edições de linha; fronteira do dono sem id na URL |
| Padrão `style` | `"1"` | Q4-A; desligar devolve a F5 (STY-09) |

---

## Requirement Traceability

| Requirement | Components | Tasks |
| ----------- | ---------- | ----- |
| STY-01 | `User::StyleProfile` (escopo do dono), frame e link | T1, T3 |
| STY-02 | `dimensions`, `share`, view | T1, T3 |
| STY-03 | `crypt_total`, `library_total`, `capacity_average` | T1, T3 |
| STY-04 | `empty?`, estado vazio, fator 1 | T1, T2, T3 |
| STY-05 | Sem migração; cálculo por requisição; medição | T1, T5 |
| STY-06 | Recurso singular, frame só `@owner` | T3 |
| STY-07 | Ordem `support × factor`, desempate F5 | T2 |
| STY-08 | `Row#affinity`, coluna e explicação | T2, T4 |
| STY-09 | `style=0` = F5 | T2, T4 |
| STY-10 | Fórmula limitada | T2 |
| STY-11 | Fator 1 sem dimensão comparável | T2 |
| STY-12 | Locale pt-BR | T3, T4 |
| STY-13 | Somente leitura | T1, T2, T3 |

Coverage: 13 de 13 requisitos mapeados.
