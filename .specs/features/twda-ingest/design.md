# TWDA Ingest Design

**Spec**: `.specs/features/twda-ingest/spec.md` (TWDA-01..24)
**Context**: `.specs/features/twda-ingest/context.md` (Q1–Q7 = A)
**Status**: Draft. Duas leituras da spec ajustadas a dados reais (D1, D2 abaixo) aguardam confirmação; o restante segue Q1–Q7 A, AD-003, AD-007, AD-010 e AD-012.

Convenções (AD-007): código, rotas, tabelas, colunas e chaves I18n em inglês; todo texto exibido vem de `config/locales/pt-BR.yml`. Nomes, comentários, locais e tipos vindos da KRCG aparecem como recebidos.

---

## Achados nos dados reais que ajustam a spec

Medição feita com `python3 -I` sobre `/tmp/claude-1831212669/twda/twda.json` (4.709 decks, 174.112 linhas), sem versionar a fonte.

| # | Achado | Conflito | Decisão de design (proposta) |
| - | ------ | -------- | ---------------------------- |
| D1 | 670 decks têm `name` = `""` (ex.: `10108`, `10211`, `10244`). | TWDA-02 rejeita registro "sem nome"; lido como "nome vazio", o arquivo real nunca importaria. | "Sem nome" = chave ausente ou valor que não é string. String vazia é válida, armazenada como recebida; a interface mostra `twda.decks.untitled` ("Deck sem nome de %{player}") e a cópia usa o mesmo texto (TWDA-22). |
| D2 | 9 URLs são compartilhadas por eventos distintos (nome/data/local diferentes): `http://www.almadrava.net/damnans` (Spanish NC 2007 LCQ × Continental MQ), posts `groups.google.com` com "NAC 2001 Day 1/Day 2/Thursday" e "Gateway Event 1/2". 2.175 decks não têm URL (`""`). | Q1-A/TWDA-03 reconciliam o evento "por URL quando presente"; isso fundiria 19 decks em 9 eventos e perderia nome/data/local (TWDA-01, edge case "mesmo texto em registros distintos"). | Identidade do evento = chave composta normalizada **sempre**: URL (vazia → ausente), nome, data, local e código do país. As 9 URLs ficam em eventos separados; `2012moset`/`2012mosieb` (sem URL, mesma chave) compartilham um evento. Proposta **AD-013** (ver Tech Decisions); registrada em `STATE.md` na T16 após confirmação. |
| D3 | `count` máximo 50; nome de deck ≤ 98 caracteres, sem `\r`/`\n`; `types` tem 1–2 itens e nenhum contém `/`; `format` sempre `Standard`; datas ISO `AAAA-MM-DD`; anos 1997–2026; 38 países. | — | `count` validado em 1..999 (`DeckCard::QUANTITY_RANGE`, compatível com a cópia); tipos guardados como texto unido por `/`. |

---

## Architecture Overview

```mermaid
graph TD
    OP[Operador: bin/rails twda:import FILE=...] --> RK[lib/tasks/twda.rake]
    RK --> IMP[Twda::Importer]
    IMP --> SRC[Twda::Source<br/>tamanho, UTF-8, JSON, estrutura]
    SRC -->|Dataset ou erros| IMP
    IMP --> ARC[Twda::Archetype<br/>clã dominante + tags]
    IMP -->|transação + advisory lock do catálogo| DB[(twda_countries, twda_events,<br/>twda_decks, twda_deck_cards,<br/>twda_archetype_disciplines)]
    IMP --> RES[Twda::ImportResult]
    DB -->|card_id SET NULL| CARDS[(cards F1)]
    V[Visitante/usuário] --> IDX[TwdaDecksController#index] --> SRCH[Twda::DeckSearch] --> DB
    V --> SHOW[TwdaDecksController#show] --> DB
    U[Usuário autenticado] --> CP[TwdaDeckCopiesController new/create] --> COPY[Twda::DeckCopy] --> DECK[(decks / deck_cards F3)]
    CARD[cards#show] -->|link card_id| IDX
```

### Fluxo de importação (TWDA-01..10)

1. `twda:import` lê `ENV["FILE"]` (padrão de `catalog:import`); sem `FILE` → uso em pt-BR e `exit 1` (TWDA-10). Nenhum endpoint HTTP escreve TWDA.
2. `Twda::Source.read(path)` (fora de transação):
   - arquivo inexistente → `file_not_found`; tamanho > `MAX_BYTES` (64 MiB; fonte real 29,2 MiB) → `file_too_large`, sem ler o conteúdo;
   - bytes não UTF-8 → `invalid_encoding`; `JSON.parse` falha → `invalid_json`; topo não é objeto ou vazio → `not_a_deck_object`;
   - cada registro é validado (tabela "Validação estrutural"); **todos** os erros são acumulados (limite de 50 listados + contagem) e qualquer erro devolve `ImportResult.failure` antes de abrir transação (TWDA-02).
   - Sucesso devolve `Twda::Source::Dataset` com países, eventos (por `identity_key`), decks e linhas já normalizados em hashes prontos para `upsert_all`.
3. `Twda::Importer#apply` (uma transação, `requires_new: true`):
   1. `pg_try_advisory_xact_lock(Catalog::Importer::LOCK_KEY)`; falso → `import_in_progress`. A mesma chave serializa TWDA×TWDA e TWDA×catálogo: a resolução de `card_id` e o arquétipo nunca leem um catálogo pela metade, e uma poda F1 concorrente não derruba o insert por FK.
   2. Mapas do catálogo carregados uma vez: `Card.pluck(:id, :kind)`; clãs (`CardClan.joins(:clan).pluck(:card_id, "clans.name")`) e disciplinas (`CardDiscipline.joins(:discipline).pluck(:card_id, "disciplines.abbrev")`) somente das cartas de cripta. Três consultas, sem N+1.
   3. Resolução por linha em memória: `card_id` = ID externo **se** existir e `Card.kind == kind.downcase`; senão `nil` com motivo `card_missing` ou `kind_mismatch` (TWDA-06/07).
   4. Arquétipo de cada deck por `Twda::Archetype.call(lines, clans_by_card, disciplines_by_card)` (Q5-A), antes do upsert.
   5. `upsert_all` em fatias de 1.000: `twda_countries` (`unique_by: :code`) → `twda_events` (`unique_by: :identity_key`, `country_id` via `pluck(:code, :id)`) → `twda_decks` (`unique_by: :external_id`, `twda_event_id` via `pluck(:identity_key, :id)`, colunas de arquétipo incluídas). IDs de eventos e decks ficam estáveis em reimportações (TWDA-03).
   6. Linhas e tags não têm identidade própria (padrão de `replace_card_joins` da F1): `Twda::DeckCard.delete_all` e `Twda::ArchetypeDiscipline.delete_all`, depois `insert_all!` em fatias de 5.000 (≈35 comandos para 174k linhas) com `twda_deck_id` via `pluck(:external_id, :id)`. A restrição `UNIQUE (twda_deck_id, external_card_id)` garante uma linha por carta e deck.
   7. Poda do que saiu da fonte: `Twda::Deck.where.not(external_id: ids).delete_all` (linhas e tags caem por `ON DELETE CASCADE`), eventos sem deck, países sem evento.
   8. Devolve `Twda::ImportResult` (sucesso) com `counts: { decks:, events:, countries:, lines:, resolved:, unresolved:, removed: }` e avisos (TWDA-04).
   - Qualquer exceção desfaz tudo; dados publicados antes permanecem (TWDA-02).
4. Avisos agregados por ID externo distinto não resolvido: `{ card_id:, value: printed_name, count: nº de linhas, key: card_missing|kind_mismatch }`, ordenados por ID. `ImportResult.warnings` guarda **todos** os IDs distintos (TWDA-07 e varredura de observabilidade: "IDs das referências não resolvidas no `ImportResult`"); só a impressão (`Twda::ImportResult#messages`) limita a 50 linhas de não resolvidas + uma linha `more_unresolved` ("e mais N"), porque o arquivo real pode gerar centenas. Conflito de metadados em decks do mesmo evento → aviso `event_conflict` (vence o primeiro deck em ordem de `external_id`, determinístico).

Desempenho esperado: parse ~1–2 s e ~300 MB de RAM para 30 MB de JSON (aceitável para tarefa de operador); ~50 comandos SQL em lote. Meta medida na T9: importação integral < 60 s em desenvolvimento; tempo e taxa de não resolvidas registrados no Done when.

### Leitura pública (TWDA-11..18, 21)

- `GET /twda` → `TwdaDecksController#index` (`allow_unauthenticated_access`; chama `authenticated?` para retomar a sessão, como F3) → `Twda::DeckSearch.new(query_parameters).results(page:)` → `Catalog::ResultPage`.
- `GET /twda/:id` (`id` = `external_id`, estável entre reimportações) → `#show`, somente leitura; inexistente → 404 pt-BR.
- Link "Decks vencedores com esta carta" em `cards/show` → `/twda?card_id=<id>` (TWDA-18).

### Cópia para deck pessoal (TWDA-22..24)

- `GET /twda/:twda_deck_id/copy/new` (sessão obrigatória; visitante → login, nada criado — TWDA-24) → prévia: nome derivado, nº de linhas/cópias resolvidas, lista das linhas omitidas (rótulo, ID externo, quantidade) (TWDA-23).
- `POST /twda/:twda_deck_id/copy` recalcula a cópia (sem estado entre requisições, padrão de `DeckImportsController`) e cria via `Twda::DeckCopy#create!(user)`: `::Deck.transaction { deck = user.decks.create!(name:, public: false); deck.replace_lines!(quantities) }` — reutiliza `Deck#replace_lines!` da F3 (lock + `insert_all!`). Zero linhas resolvidas → nenhuma escrita, 422 com `twda_deck_copies.nothing_to_copy`. Redireciona para `deck_path(deck)` com aviso que inclui o nº de omitidas.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Catalog::ImportResult` | `app/models/catalog/import_result.rb` | `Twda::ImportResult < Catalog::ImportResult`; F1 extrai o literal `"catalog.import"` para `private def i18n_scope`, que a TWDA sobrescreve com `"twda.import"`. Mesmo contrato (`success?`, `counts`, `errors`, `warnings`, `messages`). |
| `Catalog::Importer::LOCK_KEY` | `app/models/catalog/importer.rb:6` | Chave do advisory lock compartilhada. |
| `catalog:import` | `lib/tasks/catalog.rake` | Mesmo formato de tarefa (`FILE=`, mensagens em stdout/stderr, `exit 1`). |
| `Catalog::ResultPage`, paginação de `CardSearch` | `app/models/catalog/result_page.rb`, `card_search.rb:55-66` | Página com `total_count`; offset só consultado se `< total_count`; `normalize_page`. |
| `CardsController#search_params` | `app/controllers/cards_controller.rb:21-25` | Remover `\0` dos parâmetros de busca antes do PostgreSQL. |
| `Deck`, `Deck#replace_lines!`, `DeckCard::QUANTITY_RANGE`, `Deck::NAME_LENGTH` | `app/models/deck.rb`, `deck_card.rb` | Cópia por fluxo de domínio da F3; limites de nome e quantidade. |
| Teste de tarefa rake | `test/integration/catalog_import_task_test.rb` | Invocação in-process, captura de stdout/stderr/`exit`. |
| Construção de cartas em teste | `test/models/printing_test.rb`, `test/models/deck/*` | `Card.create!` + `card_clans`/`card_disciplines` com IDs da amostra. |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Catálogo F1 | Leitura de `cards`, `card_clans`, `card_disciplines`; FK `twda_deck_cards.card_id → cards ON DELETE SET NULL` (AD-012). Nenhuma FK para `clans`/`disciplines`: arquétipo é snapshot textual, então `prune_lookups` da F1 nunca é bloqueado. |
| Decks F3 | `Twda::DeckCopy` cria `Deck`/`DeckCard` pelo domínio F3; FK RESTRICT de `deck_cards` (AD-010) passa a valer para a cópia. |
| Página de carta F1 | Link para `/twda?card_id=`. |
| Layout | Link "Decks vencedores" no `<nav>` visível a todos. |

---

## Components

### `Twda` (namespace) — `app/models/twda.rb`
`module Twda; def self.table_name_prefix = "twda_"; end`. Dentro do módulo, o deck F3 é sempre `::Deck`/`::DeckCard`.

### `Twda::Country`, `Twda::Event` (AR)
- Country: `code` único; `name`, `continent`, `flag`.
- Event: `belongs_to :country, optional: true, foreign_key: :country_id`; `has_many :decks, foreign_key: :twda_event_id`. `self.identity_key_for(attrs)` monta a chave D2: `[url.presence, name, date.iso8601, place, country_code]` com `I18n.transliterate(...).downcase.squish` nos textos, unidos por `"\u001F"`. Usado pelo `Source` e testado isoladamente.

### `Twda::Deck` (AR)
`belongs_to :event, foreign_key: :twda_event_id`; `has_many :deck_cards, -> { order(:position) }, foreign_key: :twda_deck_id`; `has_many :archetype_disciplines, foreign_key: :twda_deck_id`. (As colunas levam o prefixo `twda_`, então toda associação dentro de `Twda::` declara `foreign_key` explícito.) `#to_param = external_id`; `#display_name` (D1); `#score?`; `#lines` com `includes(:card)`. Somente leitura na aplicação (sem rota de escrita).

### `Twda::DeckCard` (AR)
`belongs_to :deck, foreign_key: :twda_deck_id`; `belongs_to :card, optional: true`; `#resolved? = card_id.present?` (derivado, sem coluna booleana — continua correto depois de uma poda); `#section` = `kind`.

### `Twda::ArchetypeDiscipline` (AR)
Tag de arquétipo (`discipline_abbrev`), uma por deck/abreviatura.

### `Twda::ImportResult`, `Twda::ImportError`
- `ImportResult < Catalog::ImportResult` com `i18n_scope = "twda.import"`; sobrescreve `messages` só para limitar a 50 as linhas de avisos `card_missing`/`kind_mismatch` e acrescentar `more_unresolved` com o restante (os dados completos continuam em `warnings`).
- `ImportError = Data.define(:key, :deck_id, :card_id, :field, :value, :count)` (todos opcionais exceto `key`); mensagens em `twda.import.problems.*`.

### `Twda::Source` (PORO)
`self.read(path) → Result(success?, dataset, errors, warnings)`. Validação estrutural (abaixo), normalização (strings verbatim; ausente/`null` → `nil`; URL `""` → `nil` só na chave de identidade, coluna guarda o valor recebido) e montagem do `Dataset` (`countries`, `events` por `identity_key`, `decks`, `lines` por `external_id` do deck). Não toca no banco.

### `Twda::Archetype` (PORO, função pura)
Regra Q5-A, exata:
- Entrada: linhas de cripta **resolvidas** `(card_id, count)`; `clans_by_card`; `disciplines_by_card` (abreviaturas, nível inferior ou superior contam igual).
- `copies[clan] += count` para **cada** clã da carta (carta multiclã conta em todos).
- Sem nenhum clã → `clan: nil, tags: [], label: nil` → exibido como `twda.archetype.none` ("Sem clã") (TWDA-20).
- Dominante = maior `copies`; empate pela chave `[I18n.transliterate(name).downcase, name]` crescente (TWDA-19).
- `total` = cópias das cartas do clã dominante; disciplina `d` vira tag quando `2 * copias_com_d >= total` (contando só cartas do clã dominante).
- Tags ordenadas por `abbrev.downcase`; `label = "#{clan} (#{tags.join(' ')})"`, ou só `clan` sem tags.
- Mesmos dados → mesmo resultado (sem dependência de ordem de entrada).

### `Twda::Importer` (PORO)
`new(path).call → Twda::ImportResult`. Orquestra `Source`, lock, resolução, `Archetype`, upserts, substituição de linhas, poda e contagens (fluxo acima). Métodos privados por etapa; `upsert`/`insert` em fatias.

### `Twda::DeckSearch` (PORO)
Espelha `CardSearch`: `PER_PAGE = 50`, `MAX_TERM_LENGTH = 200`; parâmetros desconhecidos descartados, inválidos voltam ao padrão; `criteria` normalizado é o que as views reemitem em links de página/ordenação (TWDA-15).

| Parâmetro | SQL (AND entre todos) | Req. |
| --------- | --------------------- | ---- |
| `q` | `unaccent(twda_decks.name) ILIKE unaccent(:t) OR unaccent(twda_events.name) ILIKE … OR unaccent(twda_decks.player) ILIKE …`, `:t = "%#{sanitize_sql_like(q)}%"` | TWDA-12 |
| `event` | `unaccent(twda_events.name) ILIKE` | TWDA-13 |
| `player` | `unaccent(twda_decks.player) ILIKE` | TWDA-13 |
| `year` | inteiro 1990..2100; `twda_events.date >= :jan1 AND < :jan1_next` (usa índice de `date`) | TWDA-13 |
| `clan` | `archetype_clan = :clan`; valor `none` → `archetype_clan IS NULL` | TWDA-13, 21 |
| `discipline` | `EXISTS (SELECT 1 FROM twda_archetype_disciplines t WHERE t.twda_deck_id = twda_decks.id AND t.discipline_abbrev = :d)` | TWDA-21 |
| `archetype` | `archetype_label = :label` | TWDA-21 |
| `card_id` | `EXISTS (… twda_deck_cards l WHERE l.twda_deck_id = twda_decks.id AND l.card_id = :id)`; linha não resolvida nunca casa | TWDA-13, 18 |
| `card` (nome) | IDs de `Card.where("lower(name_search) = lower(unaccent(?))", nome)`; nenhum → `card_error: :card_not_found` e página vazia; vários (homônimos) → qualquer um | TWDA-18 |
| `sort` | lista branca: `date` → `twda_events.date DESC, twda_decks.external_id`; `name` → `lower(unaccent(twda_decks.name)), external_id`; `event` → `lower(unaccent(twda_events.name)), twda_events.date DESC, external_id`; `player` → `lower(unaccent(player)), external_id`; padrão `date` | TWDA-11, 14 |

`results(page:)` faz `count` e, se houver, `limit/offset` com `includes(event: :country)`; total de consultas limitado e independente do tamanho da página. `options` (cacheável por requisição): anos distintos, clãs distintos de `archetype_clan` + `none`, abreviaturas distintas de tags.

Sem gem nova: 4.709 decks cabem em varredura sequencial com `ILIKE` em poucos ms; `pg_trgm` só se a medição da T10 mostrar > 200 ms (risco R6).

### `Twda::DeckCopy` (PORO)
`new(twda_deck)`: `resolved_lines`, `omitted_lines`, `quantities` (`{card_id => count}`), `name` (`display_name.squish.truncate(::Deck::NAME_LENGTH.max)`; nunca vazio, sem `\r\n`), `copyable?`, `create!(user)` (nil se nada a copiar). Não escreve na TWDA (TWDA-22).

### Controllers, rotas e views

```ruby
resources :twda_decks, path: "twda", only: %i[index show] do
  resource :copy, only: %i[new create], controller: "twda_deck_copies"
end
```

- `TwdaDecksController` (`allow_unauthenticated_access`; `RecordNotFound` → 404): `index` (formulário GET de busca/filtros com valores preservados, tabela nome/evento/data/jogador/arquétipo, ordenação por links, paginação, estado vazio `twda_decks.index.empty`), `show` (metadados presentes apenas — país, data final, URL, placar, autor e comentário omitidos quando nulos/vazios; seções Cripta/Biblioteca com quantidade, rótulo `printed_name` + sufixos, tipos, comentário da linha, link para a carta se resolvida ou selo "não resolvida"; arquétipo com link para filtro; botão "Copiar para meus decks").
- `TwdaDeckCopiesController` (`require_authentication` padrão): `new`, `create`.
- `cards/show`: link para `/twda?card_id=`. Layout: item de navegação.
- Locale: `twda.import.*`, `twda.archetype.none`, `twda.decks.untitled`, `twda_decks.*`, `twda_deck_copies.*`, `activerecord.models/attributes.twda/*`, `layouts.application.twda`.

---

## Data Models

```text
# twda_countries
#   id bigserial PK
#   code string NOT NULL UNIQUE             # "PH"
#   name string NOT NULL; continent string NULL; flag string NULL
#   timestamps
#
# twda_events
#   id bigserial PK
#   identity_key text NOT NULL UNIQUE       # D2/AD-013: url|nome|data|local|país normalizados
#   name string NOT NULL
#   date date NOT NULL                      # ordenação padrão (TWDA-11)
#   end_date date NULL
#   place string NULL; format string NULL; url string NULL
#   online boolean NULL; finals boolean NULL
#   players_count integer NULL CHECK (>= 0); rounds integer NULL CHECK (>= 0)
#   country_id bigint NULL FK twda_countries ON DELETE RESTRICT
#   timestamps
#   INDEX (date); INDEX (country_id)
#
# twda_decks
#   id bigserial PK
#   external_id string NOT NULL UNIQUE      # chave do objeto KRCG (UUID ou "10008")
#   twda_event_id bigint NOT NULL FK twda_events ON DELETE RESTRICT
#   name string NOT NULL                    # pode ser "" (D1)
#   player string NULL; author string NULL; comment text NULL; raven integer NULL
#   score_round_gw integer NULL; score_round_vp decimal(6,1) NULL
#   score_finals_vp decimal(6,1) NULL; score_win boolean NULL
#   CHECK (as 4 colunas de placar todas NULL ou todas NOT NULL)
#   archetype_clan string NULL              # snapshot do nome do clã; NULL = Sem clã
#   archetype_label string NULL             # "Ventrue (dom for pre)"
#   timestamps
#   INDEX (twda_event_id); INDEX (archetype_clan); INDEX (archetype_label)
#
# twda_deck_cards
#   id bigserial PK
#   twda_deck_id bigint NOT NULL FK twda_decks ON DELETE CASCADE
#   card_id bigint NULL FK cards ON DELETE SET NULL      # AD-012; NULL = não resolvida
#   external_card_id integer NOT NULL                    # ID VEKN recebido
#   kind string NOT NULL CHECK (kind IN ('crypt','library'))
#   count integer NOT NULL CHECK (count BETWEEN 1 AND 999)
#   position integer NOT NULL                            # ordem da fonte
#   printed_name string NOT NULL; suffix string NULL; unicity_suffix string NULL
#   card_types string NULL                               # tipos unidos por "/" (D3)
#   comment text NULL
#   timestamps
#   UNIQUE (twda_deck_id, external_card_id)              # TWDA-03
#   INDEX (card_id, twda_deck_id)                        # filtro por carta (EXISTS)
#
# twda_archetype_disciplines
#   id bigserial PK
#   twda_deck_id bigint NOT NULL FK twda_decks ON DELETE CASCADE
#   discipline_abbrev string NOT NULL                    # snapshot; sem FK (não bloqueia F1)
#   timestamps
#   UNIQUE (twda_deck_id, discipline_abbrev); INDEX (discipline_abbrev)
```

Sem `jsonb` nem arrays (TWDA-09, AD-003). Todas as FKs para o catálogo são `SET NULL` ou inexistentes; nenhuma é `NO ACTION`/`RESTRICT`, então `Catalog::Importer#upsert_cards`/`prune_lookups` não muda de comportamento.

### Validação estrutural (TWDA-02, 05)

| Nível | Obrigatório (erro → carga rejeitada) | Opcional (ausente/`null` → `NULL`; tipo errado → erro `invalid_field`) |
| ----- | ------------------------------------ | --------------------------------------------------------------------- |
| Topo | objeto JSON não vazio | — |
| Deck | `id` string não vazia e igual à chave; `name` string (pode ser vazia, D1); `cards` array não vazio; `event` objeto | `player`, `author`, `comment` (string); `raven` (inteiro); `score` (objeto com `round_gw` inteiro, `round_vp`/`finals_vp` número, `win` booleano — subchave ausente → erro, para respeitar o CHECK) |
| Evento | `name` string não vazia; `date` ISO válida | `end_date` (ISO), `place`, `format`, `url` (string), `online`, `finals` (booleano), `players_count`, `rounds` (inteiro ≥ 0), `country` (objeto com `code` string não vazia; `name`, `continent`, `flag` strings) |
| Linha | `id` inteiro > 0; `count` inteiro 1..999; `kind` `Crypt`/`Library`; `printed_name` string não vazia; ID único no deck (`duplicate_card`) | `suffix`, `unicity_suffix`, `comment` (string); `types` (array de strings) |

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| `FILE` ausente | Tarefa imprime `twda.import.usage` | stderr pt-BR, `exit 1` |
| Arquivo inexistente, > 64 MiB, não UTF-8, JSON inválido, topo não objeto | `Source` falha antes da transação | Mensagens pt-BR; dados TWDA intactos (TWDA-02) |
| Registro sem campo obrigatório ou com tipo inválido | Todos os erros acumulados (até 50 + contagem), identificados por deck/campo/carta | Carga rejeitada; nada alterado |
| Carta inexistente ou `kind` divergente | Linha gravada com `card_id NULL`; aviso agregado | Importação concluída com avisos (TWDA-07) |
| Outra importação TWDA ou de catálogo em curso | `pg_try_advisory_xact_lock` falso | `import_in_progress`; nada alterado |
| Exceção no meio da aplicação | Rollback da transação | Dados anteriores intactos |
| Poda F1 de carta usada por linha TWDA | FK `SET NULL` | Catálogo atualiza; linha mantém ID/rótulo e passa a "não resolvida" (TWDA-08) |
| Deck TWDA inexistente em `show`/cópia | `find_by!(external_id:)` → 404 | Página 404 pt-BR |
| Visitante em `copy/new` ou `copy` | `require_authentication` | Redireciona ao login; nenhum deck criado (TWDA-24) |
| Cópia sem nenhuma linha resolvida | `DeckCopy#create!` não escreve | 422 com `nothing_to_copy` (edge case TWDA-23) |
| Parâmetros de busca inválidos (`year=abc`, `sort=x`, `page=-1`, `\0`) | Normalização volta ao padrão / remove `\0` | Lista padrão, nunca 500 |

---

## Risks & Concerns

| # | Concern | Location | Impact | Mitigation |
| - | ------- | -------- | ------ | ---------- |
| R1 | D1/D2 divergem da letra da spec aprovada (nome vazio; identidade do evento sem prioridade da URL) | `spec.md` TWDA-02/03; Q1-A | Implementação diverge do texto aprovado | Pergunta ao usuário (needs_input); T16 registra AD-013 e ajusta a nota da spec após a confirmação. Sem D1 o arquivo real não importa; sem D2 há perda de dados. |
| R2 | Arquivo parcial (ex.: amostra de 8 decks) importado em produção poda os outros 4.701 | `Twda::Importer` poda | Base pública some até nova carga | Semântica "arquivo = fonte inteira" documentada no `usage`; `counts[:removed]` sempre impresso; reimportação do arquivo completo restaura (IDs de decks novos mudam, `external_id` não). |
| R3 | Catálogo reimportado depois da TWDA deixa arquétipos e resoluções defasados (cartas novas não se ligam sozinhas; clãs mudam) | F1 × F4 | Arquétipo/“não resolvida” desatualizados | Procedimento: rodar `twda:import` após `catalog:import` (idempotente, recalcula tudo); citado no `usage` e no Handoff (T16). |
| R4 | Taxa real de não resolvidas desconhecida (fixtures VEKN só têm 12 cartas) | `context.md` | Muitos avisos | Avisos agregados por ID (todos no resultado, impressão limitada a 50 + "e mais N"); T9 mede com catálogo completo + arquivo real e registra o número. |
| R5 | Memória do `JSON.parse` (~10× o arquivo) | `Twda::Source` | Pico ~300 MB na tarefa | Limite de 64 MiB; execução local de operador; parser em streaming adiado. |
| R6 | `ILIKE` + `unaccent` sem índice | `Twda::DeckSearch` | Lento se a base crescer muito | 4.709 linhas; T10 registra tempo da consulta mais cara; `pg_trgm` só com evidência. |
| R7 | `allow_unauthenticated_access` não retoma sessão | `concerns/authentication.rb` | Usuário logado veria a página sem botão de cópia | `authenticated?` no `before_action` de `TwdaDecksController` (padrão F3); testado. |
| R8 | Nome `Twda::Deck` x `::Deck` | namespace | Constante errada na cópia | `::Deck` explícito; teste de cópia verifica a classe criada. |
| R9 | Mesma URL/chave de evento com metadados diferentes em decks distintos | Fonte | Último a vencer seria não determinístico | Primeiro por `external_id` vence + aviso `event_conflict`. |
| R10 | Duplicata de carta no mesmo deck (não observada) | Fonte | Violaria a UNIQUE | Erro estrutural `duplicate_card` identificando deck/carta. |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| AD-013 (proposta) — identidade do evento | Chave composta normalizada (URL, nome, data, local, país) em `identity_key` NOT NULL UNIQUE calculada em Ruby | D2: URL sozinha funde eventos distintos. PostgreSQL 14.22 não tem `NULLS NOT DISTINCT`, então uma UNIQUE sobre colunas anuláveis não deduplicaria; a coluna calculada serve de `unique_by` no `upsert_all`. Reverter exigiria refundir eventos. |
| Nome vazio | Aceito e exibido com fallback i18n | D1: 670 decks reais. |
| Placar | 4 colunas em `twda_decks` com CHECK "tudo ou nada" | Relação 1:1 opcional; tabela separada só adicionaria join. |
| País | Tabela `twda_countries` | 38 valores repetidos em milhares de eventos; relacional (Q1-A). |
| Tipos da linha | `card_types` string unida por `/` | Snapshot da fonte, não consultado; 1–2 itens sem `/` (D3); tipos consultáveis já existem em `card_card_types` para cartas resolvidas. Evita 174k linhas em tabela filha e `text[]`. |
| Arquétipo | Snapshot textual (`archetype_clan`, `archetype_label`, tags por abreviatura) sem FK ao catálogo | Não bloqueia nem é apagado pela poda F1; recalculado em cada `twda:import`. |
| Linhas e tags | Substituição integral a cada carga | Sem identidade própria (como `card_clans` F1); 174k linhas em ~35 inserts; IDs de evento/deck continuam estáveis. |
| Lock | Mesma chave do catálogo | Uma chave serializa as duas cargas, sem leitura de catálogo parcial. |
| Erros estruturais | Acumulados (até 50 listados + `too_many_errors`) | O operador corrige o arquivo numa só passada. |
| Avisos de não resolvidas | Todos no `ImportResult`; impressão limitada a 50 + "e mais N" | TWDA-07 exige o relato no resultado; o terminal não recebe centenas de linhas. |
| `ImportResult` | Subclasse com `i18n_scope` | Reaproveita o contrato F1 com mudança de 1 método. |
| Busca | SQL + `unaccent` + `ILIKE`, paginação própria | Sem gem nova (padrão `CardSearch`). |
| Cópia | Prévia + confirmação sem estado; nome = nome exibido truncado a 100 | TWDA-23 exige informar antes; reaproveita `Deck#replace_lines!`. |
| `to_param` | `external_id` | URL pública estável entre reimportações. |
| Ordenação | Chaves fixas com direção fixa (data desc; textos asc) e desempate por `external_id` | TWDA-14 pede ordenações suportadas, não direção livre. |

---

## Requirement Traceability

| Requirement | Components | Tasks |
| ----------- | ---------- | ----- |
| TWDA-01 | `Twda::Source`, `Twda::Importer`, tabelas `twda_*` | T1, T2, T6, T8 |
| TWDA-02 | `Twda::Source`, transação do `Importer` | T6, T8, T9 |
| TWDA-03 | `identity_key`, `external_id`, UNIQUE de linha, upserts | T1, T2, T3, T6, T8 |
| TWDA-04 | `Twda::ImportResult`, contagens/avisos, rake | T5, T8, T9 |
| TWDA-05 | Validação opcional/`NULL`, view de detalhe | T1, T2, T6, T13 |
| TWDA-06 | Resolução por `Card.id` + `kind` | T3, T8 |
| TWDA-07 | Linha `card_id NULL`, avisos agregados (todos no resultado) | T3, T5, T8 |
| TWDA-08 | FK `SET NULL`, teste F1 | T3, T4 |
| TWDA-09 | Esquema relacional, índices, FKs | T1, T2, T3 |
| TWDA-10 | `twda:import` | T9 |
| TWDA-11 | `DeckSearch` ordem padrão, `index` | T10, T12 |
| TWDA-12 | `DeckSearch` `q` | T10, T12 |
| TWDA-13 | `DeckSearch` filtros | T10, T12 |
| TWDA-14 | `DeckSearch` `sort` | T10, T12 |
| TWDA-15 | Critérios preservados, estado vazio | T10, T12 |
| TWDA-16 | `show` | T13 |
| TWDA-17 | Locale pt-BR | T5, T9, T12, T13, T14, T15 |
| TWDA-18 | Filtro `card_id`/`card`, link da página de carta, selo "não resolvida" | T10, T13, T14 |
| TWDA-19 | `Twda::Archetype` | T7, T8 |
| TWDA-20 | `Twda::Archetype` sem clã | T7, T13 |
| TWDA-21 | Filtros `clan`/`discipline`/`archetype` | T10, T12 |
| TWDA-22 | `Twda::DeckCopy`, `TwdaDeckCopiesController` | T11, T15 |
| TWDA-23 | Prévia de omitidas, cópia vazia | T11, T15 |
| TWDA-24 | `require_authentication` | T15 |

Coverage: 24 de 24 requisitos mapeados.
