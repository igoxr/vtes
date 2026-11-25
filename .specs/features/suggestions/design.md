# Suggestions Design

**Spec**: `.specs/features/suggestions/spec.md` (SUG-01..16)
**Context**: `.specs/features/suggestions/context.md` (D1–D6 = A, modo autônomo)
**Status**: Draft. Segue D1–D6 A, AD-003, AD-005, AD-007, AD-010 e AD-012. Nenhuma AD nova: a escolha "SQL sob demanda, sem tabela derivada" (D6) é barata de reverter e fica em Tech Decisions.

Convenções (AD-007): código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem de `config/locales/pt-BR.yml`. Nomes de cartas aparecem como no catálogo.

---

## Architecture Overview

O painel de sugestões é uma seção da página do deck (D5-A) carregada por um Turbo Frame preguiçoso que aponta para um recurso próprio, `GET /decks/:deck_id/suggestions`. O recurso é exclusivo do proprietário (SUG-11): `decks#show` é aberto a visitantes para decks públicos e não pode responder 404, então a página só renderiza o frame quando `@owner`, e o endpoint carrega o deck por `Current.user.decks.find`. O frame também evita recalcular sugestões nas outras ações que renderizam `decks/show` (`DeckCardsController#update`).

```mermaid
graph TD
    O[Proprietário em decks#show] -->|turbo-frame lazy, só @owner| C[DeckSuggestionsController#show]
    C -->|Current.user.decks.find → 404| D[(decks)]
    C --> S[Deck::Suggestions]
    S -->|sementes| DC[(deck_cards deste deck)]
    S -->|corpus| T[(twda_deck_cards / twda_decks)]
    S -->|nomes, grupos| K[(cards)]
    S -->|grupos permitidos| L[Deck::Legality.groups_legal?]
    S -->|posse por carta lógica| CI[(collection_items → printings do usuário)]
    C --> V[deck_suggestions/show.html.erb<br/>filtros GET no frame, paginação]
    V -->|link _top| CARD[cards#show → formulário existente de adicionar ao deck]
```

Fluxo de uma requisição (SUG-01..16):

1. `Current.user.decks.find(params[:deck_id])` (SUG-11). Visitante sem sessão cai no `require_authentication` padrão.
2. `Deck::Suggestions.new(deck, Current.user, params)` normaliza os filtros (inválido → padrão).
3. Sem sementes resolvidas → estado vazio SUG-09, sem consultar a TWDA.
4. Uma consulta agregada (CTEs) conta suporte por candidata sobre os decks TWDA de suporte, aplica filtros e ordena; outra conta o total para paginação; outra traz o par de maior suporte só para as candidatas da página; com destaque de coleção ativo, mais uma soma a posse das candidatas da página. Número de consultas constante (SUG-12).
5. A view mostra suporte, frequência, par e posse; cada nome leva à página da carta (`data-turbo-frame="_top"`), onde o formulário existente adiciona ao deck. Nada é gravado (SUG-10).

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Current.user.decks.find` | `app/controllers/decks_controller.rb` (`owned_deck`) | Escopo do proprietário e 404 para deck alheio (SUG-11) |
| `DeckPage#load_deck_page` / `@owner` | `app/controllers/concerns/deck_page.rb` | Decide se `show` renderiza o frame |
| `Deck::Legality` (`crypt_groups`, regra "um grupo ou dois consecutivos", `ANY` neutro) | `app/models/deck/legality.rb` | Extrair a regra privada `groups_legal?` para um predicado de classe público reutilizado pelo filtro SUG-07 |
| `Deck::CollectionComparison#owned_by_card` | `app/models/deck/collection_comparison.rb` | Padrão da soma de `collection_items.quantity` por `printings.card_id` do usuário (SUG-08) |
| `Catalog::ResultPage` | `app/models/catalog/result_page.rb` | Página de resultados (`records`, `page`, `per_page`, `total_count`) |
| `Twda::DeckSearch#normalize` / `#results` | `app/models/twda/deck_search.rb` | Padrão de normalização de parâmetros e de página além da última sem consulta de registros |
| Paginação inline | `app/views/twda_decks/index.html.erb` | Mesmo markup de navegação entre páginas |
| Formulário "adicionar ao deck" | `app/views/cards/_deck_form.html.erb`, `DeckCardsController#create` | Ação explícita e separada de adicionar a carta sugerida (SUG-10, D5-A) |
| Índice `twda_deck_cards(card_id, twda_deck_id)` e UNIQUE `(twda_deck_id, external_card_id)` | `db/schema.rb` | Sementes → decks de suporte; decks → linhas. Sem índice novo até a medição (D6) |
| `assert_queries_count` | `test/models/deck/collection_comparison_test.rb` | Prova de consultas limitadas (SUG-12) |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| F3 deck-builder | Rota aninhada em `resources :decks`; frame em `decks/show.html.erb`; predicado extraído de `Deck::Legality` (comportamento de `violations` inalterado) |
| F4 twda-ingest | Leitura de `twda_deck_cards` (`card_id` anulável, AD-012). Nenhuma escrita; reimportação da TWDA reflete na próxima consulta |
| F2 collection | Leitura de `collection_items`/`printings` do próprio usuário, agregada por carta lógica (AD-005, AD-010) |
| F6 player-style | Fora de escopo; `Deck::Suggestions` não recebe pesos |

---

## Components

### `Deck::Legality.groups_legal?(groups)` — `app/models/deck/legality.rb`

- **Purpose**: regra de grupos da cripta (DECK-09) exposta como predicado puro: `groups` é uma lista de grupos concretos inteiros; verdadeiro para 0 ou 1 grupo distinto, ou 2 consecutivos.
- **Interfaces**: `Deck::Legality.groups_legal?(groups) → Boolean`. O método de instância privado passa a delegar a ele; `violations`/`messages` não mudam.
- **Reuses**: o corpo atual de `groups_legal?`.

### `Deck::Suggestions` (PORO) — `app/models/deck/suggestions.rb`

- **Purpose**: coocorrência e sinergia na TWDA condicionadas às cartas do deck (SUG-01..08, 12..16).
- **Interfaces**:
  - `Deck::Suggestions.new(deck, user, params = {})`; `params` aceita `ActionController::Parameters` ou Hash, como `Twda::DeckSearch`.
  - `#criteria → Hash` normalizado: `"section"` ∈ `all|crypt|library` (padrão `all`); `"exclude_present"`, `"legal_groups"`, `"owned"` ∈ `"1"|"0"`. Padrões: `exclude_present = "1"`, `legal_groups = "0"` (D3-A), `owned = "0"`. Qualquer outro valor vira o padrão.
  - `#seeds? → Boolean`: o deck tem ao menos uma linha (todas têm `card_id`, AD-010).
  - `#base_total → Integer`: decks TWDA distintos com ao menos uma semente resolvida (denominador da frequência, D1-A).
  - `#results(page: 1) → Catalog::ResultPage` com `PER_PAGE = 50` e `records` = `[Row]`.
  - `Row = Data.define(:card, :support, :frequency, :pair, :owned)`; `frequency` = `support / base_total` (Rational, a view formata em %); `pair` = `Pair` ou `nil`; `owned` = quantidade agregada ou `nil` quando o destaque está desligado.
  - `Pair = Data.define(:seed, :together, :seed_total)`: carta-semente, decks com ambas, decks com a semente.
- **Dependencies**: `Card`, `Twda::DeckCard`, `DeckCard`, `CollectionItem`/`Printing`, `Deck::Legality`.
- **Reuses**: `Catalog::ResultPage`; normalização e página vazia além da última de `Twda::DeckSearch`; agregação de posse de `CollectionComparison`.

#### Consulta de candidatas (uma instrução, CTEs)

```sql
WITH seeds AS (SELECT card_id FROM deck_cards WHERE deck_id = :deck_id),
support_decks AS (
  SELECT DISTINCT l.twda_deck_id FROM twda_deck_cards l JOIN seeds s ON s.card_id = l.card_id),
candidates AS (
  SELECT l.card_id, COUNT(DISTINCT l.twda_deck_id) AS support
  FROM twda_deck_cards l JOIN support_decks d ON d.twda_deck_id = l.twda_deck_id
  WHERE l.card_id IS NOT NULL
  GROUP BY l.card_id)
SELECT cards.*, candidates.support
FROM candidates JOIN cards ON cards.id = candidates.card_id
WHERE <filtros>
ORDER BY candidates.support DESC, lower(cards.name_search), cards.id
LIMIT 50 OFFSET :offset
```

- `COUNT(DISTINCT twda_deck_id)` conta o deck de suporte uma vez por candidata, sejam quantas forem as cópias (`count`), as linhas ou as sementes coincidentes (SUG-02).
- `l.card_id IS NOT NULL` ignora só as linhas não resolvidas; as demais linhas do mesmo deck continuam (SUG-15). Uma linha não resolvida não serve de semente porque o join com `seeds` exige `card_id` igual.
- Ordem: suporte desc, frequência desc (mesmo denominador, logo idêntica ao suporte; não há chave extra a ordenar), nome normalizado (`name_search` já é sem acento, AD-011) e `cards.id` como desempate final determinístico (SUG-03, SUG-14).
- Filtros (`WHERE`):
  - `section`: `cards.kind = 'crypt'|'library'` (SUG-05).
  - `exclude_present`: `cards.id NOT IN (SELECT card_id FROM seeds)` (SUG-06).
  - `legal_groups`: `cards.kind = 'library' OR cards.crypt_group = 'ANY' OR cards.crypt_group IN (:allowed)` (SUG-07). `:allowed` é calculado em Ruby: para cada valor distinto de `cards.crypt_group` concreto do catálogo, `Deck::Legality.groups_legal?(legality.crypt_groups + [g.to_i])`; o `IN` recebe os valores originais em string (`crypt_group` é `varchar`). Deck já ilegal → nenhum grupo concreto passa, só `ANY` e biblioteca ficam. Deck sem grupo concreto → todo grupo isolado passa. Lista vazia → `FALSE` para cripta concreta.
- Contagem da página: `SELECT COUNT(*)` sobre o mesmo `candidates` + filtros. Página além da última não roda a consulta de registros (padrão `DeckSearch`).

#### Par de maior suporte (SUG-04, D2-A)

Uma consulta para as candidatas da página:

```sql
SELECT DISTINCT ON (c.card_id) c.card_id AS candidate_id, s.card_id AS seed_id,
       COUNT(DISTINCT c.twda_deck_id) AS together
FROM twda_deck_cards c
JOIN twda_deck_cards s ON s.twda_deck_id = c.twda_deck_id AND s.card_id <> c.card_id
JOIN seeds ON seeds.card_id = s.card_id
JOIN cards seed_card ON seed_card.id = s.card_id
WHERE c.card_id IN (:page_ids)
GROUP BY c.card_id, s.card_id, seed_card.name_search
ORDER BY c.card_id, together DESC, lower(seed_card.name_search), s.card_id
```

- `s.card_id <> c.card_id`: uma candidata que também é semente (filtro de exclusão desligado) não forma par consigo mesma. Num deck de semente única essa candidata fica sem par: SUG-04 só exige par quando há coocorrência com uma semente.
- `seed_total` (decks com a semente) vem de um `GROUP BY card_id` sobre as sementes dos pares exibidos, na mesma consulta ou numa seguinte, sem crescer com as candidatas. As cartas-semente são carregadas numa consulta só.

#### Posse (SUG-08, D4-A)

Com `owned = "1"`: `CollectionItem.joins(:printing).where(user_id: user.id, printings: { card_id: page_ids }).group("printings.card_id").sum(:quantity)`. A quantidade soma todas as impressões, condições e idiomas. Só preenche `Row#owned` e não muda ordem, filtros nem contagem. Desligado, nada é consultado.

### `DeckSuggestionsController` — `app/controllers/deck_suggestions_controller.rb`

- **Purpose**: `show` carrega `Current.user.decks.find(params[:deck_id])` (404 para deck inexistente ou alheio, SUG-11) e expõe `@suggestions` e `@page = @suggestions.results(page: params[:page])`. Exige autenticação (padrão `ApplicationController`).
- **Rota**: `resource :suggestions, only: :show, controller: "deck_suggestions"` dentro de `resources :decks` → `deck_suggestions_path(deck)`.

### Views

- `app/views/deck_suggestions/show.html.erb`: tudo dentro de `turbo_frame_tag "deck_suggestions"`. Formulário GET (`form_with url: deck_suggestions_path(@deck), method: :get`) com seção (select), três caixas, botão "Filtrar"; o frame se atualiza sozinho. Estados vazios: sem sementes (SUG-09) e sem candidatas (corpus sem suporte ou filtros sem resultado). Tabela: carta (link `card_path`, `data: { turbo_frame: "_top" }`), seção, suporte, frequência (%), par ("<semente>: X de Y decks"), posse ("Você tem N"). Paginação no markup de `twda_decks/index`. Contexto: "Baseado em N decks da TWDA que contêm cartas deste deck".
- `app/views/decks/show.html.erb`: `turbo_frame_tag "deck_suggestions", src: deck_suggestions_path(@deck), loading: :lazy` só quando `@owner`, com texto de carregamento.
- Locale: `deck_suggestions.show.*` em `config/locales/pt-BR.yml` (`raise_on_missing_translations` ativo em teste).

---

## Data Models

Nenhuma tabela, coluna, índice ou migração (SUG-16, D6-A). Leitura de:

| Tabela | Colunas usadas | Papel |
| ------ | -------------- | ----- |
| `deck_cards` | `deck_id`, `card_id` | Sementes, só do deck consultado |
| `twda_deck_cards` | `twda_deck_id`, `card_id` | Corpus de evidência (SUG-13) |
| `cards` | `id`, `kind`, `name`, `name_search`, `crypt_group` | Nome, seção, ordenação e grupo |
| `collection_items` / `printings` | `user_id`, `quantity`, `printing_id` / `card_id` | Posse do próprio usuário (SUG-08) |

Nenhuma consulta lê `decks`/`deck_cards` de outro usuário: as sementes são filtradas por `deck_id` do deck já autorizado, e o corpus é só `twda_deck_cards` (SUG-13).

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Deck inexistente ou de outro usuário | `ActiveRecord::RecordNotFound` → 404 | Nada revelado (SUG-11) |
| Visitante sem sessão | `require_authentication` padrão | Redireciona ao login |
| Filtro ou página inválidos | Normalizados ao padrão; página < 1 → 1 | Lista padrão, sem erro |
| Deck sem cartas | `seeds?` falso; nenhuma consulta à TWDA | Estado vazio SUG-09 |
| Nenhum deck TWDA com semente / filtros sem resultado | `base_total` 0 ou página vazia | Estado vazio "sem sugestões" |
| Página além da última | Página vazia sem consulta de registros | Lista vazia com navegação |

---

## Risks & Concerns

| # | Concern | Location | Impact | Mitigation |
| - | ------- | -------- | ------ | ---------- |
| R1 | Semente muito comum (ex.: carta presente em quase toda a TWDA) faz `support_decks` cobrir ~4,7k decks e `candidates` agregar ~174k linhas | `Deck::Suggestions` | Painel lento | Índices existentes cobrem os dois joins; o par roda só para 50 candidatas. T8 mede com `EXPLAIN ANALYZE` na carga real e um deck 12+60; índice novo ou tabela derivada só com medição acima de 1 s, como proposta (needs_input), não nesta fase. |
| R2 | Candidatas populares (Master genéricos) dominam a ordem por suporte | D1-A | Sugestões pouco específicas | Consequência aceita no D1-A; frequência e par explicam; lift fica para depois (fora de escopo). |
| R3 | `decks#show` é público; um painel embutido não responderia 404 | `DecksController#show` | Vazamento de lista privada | Recurso próprio com `Current.user.decks.find`; frame só para `@owner`; testes de 404 e de ausência do frame para visitante e terceiro. |
| R4 | Filtro de legalidade depois do `LIMIT` quebraria paginação e ordem | `Deck::Suggestions` | Páginas incompletas, resultado não reproduzível | Grupos permitidos calculados antes e aplicados no `WHERE`. |
| R5 | Extrair `groups_legal?` mexe na F3 | `Deck::Legality` | Regressão da legalidade | Instância delega ao predicado; `test/models/deck/legality_test.rb` existente continua verde, mais casos do predicado. |
| R6 | Reimportação da TWDA (F4) durante a consulta | F4 × F5 | Leitura de estado parcial | Importação é transacional; a consulta lê um snapshot; sem cache (SUG-16). |
| R7 | Frame preguiçoso é padrão novo no projeto (não há `turbo_frame_tag` em uso) | `decks/show`, `deck_suggestions/show` | Navegação presa ao frame | Links de carta com `_top`; endpoint funciona como página completa; teste de integração cobre os dois. |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Armazenamento da análise (D6-A) | SQL agregado sob demanda, sem tabela de coocorrência | SUG-16. Sem estado duplicado para reconciliar a cada `twda:import`/`catalog:import`. Reverter é aditivo (criar tabela e trocar a fonte do PORO, sem migrar dados de usuário), por isso não vira AD. |
| Ponto de entrada (D5-A × SUG-11) | Turbo Frame preguiçoso na página do deck apontando para recurso exclusivo do dono | Atende "seção na página" e 404 para terceiros; isola o custo das outras ações de `decks/show`. |
| Padrão de `exclude_present` | Ligado | A spec não define padrão; com ele desligado as primeiras linhas seriam as próprias sementes, sem valor de descoberta. O usuário desliga para ver todas. |
| Padrões de `legal_groups`/`owned` | Desligados | D3-A (filtro de grupo desligado); `owned` desligado evita a consulta da coleção quando não pedida. |
| Paginação | 50 por página com `Catalog::ResultPage` | O corpus gera milhares de candidatas; um corte fixo violaria "cada candidata" (SUG-03). |
| Grupo permitido | Predicado de `Deck::Legality` aplicado a cada grupo concreto do catálogo | "Segundo `Deck::Legality`" literal, sem duplicar a regra em SQL. |
| Par | `DISTINCT ON` por candidata, `together` desc, nome normalizado da semente, id | D2-A, desempate estável (context.md). |
| Frequência | `Rational` no PORO, formatada em % na view | Exata nos testes; formatação só na apresentação. |

---

## Requirement Traceability

| Requirement | Components | Tasks |
| ----------- | ---------- | ----- |
| SUG-01 | `Deck::Suggestions` (sementes, `support_decks`) | T2 |
| SUG-02 | `COUNT(DISTINCT twda_deck_id)` | T2 |
| SUG-03 | Suporte, frequência, ordem, paginação, view | T2, T6 |
| SUG-04 | Consulta do par, view | T3, T6 |
| SUG-05 | Filtro `section`, formulário | T2, T6 |
| SUG-06 | Filtro `exclude_present`, formulário | T2, T6 |
| SUG-07 | `Deck::Legality.groups_legal?`, filtro `legal_groups` | T1, T4, T6 |
| SUG-08 | Posse por carta lógica, view | T5, T6 |
| SUG-09 | `seeds?`, estado vazio | T2, T6 |
| SUG-10 | Locale pt-BR, ação só de leitura, link para a carta | T6, T7 |
| SUG-11 | `DeckSuggestionsController`, frame só `@owner` | T6, T7 |
| SUG-12 | Consultas agregadas, `assert_queries_count`, medição D6 | T2, T3, T5, T8 |
| SUG-13 | Corpus só `twda_deck_cards` | T2 |
| SUG-14 | Desempates determinísticos | T2, T3 |
| SUG-15 | `card_id IS NOT NULL` | T2 |
| SUG-16 | Sem migração; medição D6 | T2, T8 |

Coverage: 16 de 16 requisitos mapeados.
