# Usability Adjustments Design

**Spec**: `.specs/features/usability-adjustments/spec.md` (Approved 2026-11-30, 40 requisitos)
**Context**: `.specs/features/usability-adjustments/context.md` (Q1–Q6, Q14–Q20)
**Coverage**: `.specs/features/usability-adjustments/coverage-matrix.md`
**Status**: Draft (aguarda aprovação junto com `tasks.md`)

Escopo: só a demanda A (itens 1, 2, 5, 6, 7 e 8). Admin de importação (B) e categoria de estratégia (C) ficam fora. Restrições ativas respeitadas: AD-007 (código em inglês, texto do locale `pt-BR`), AD-010 (`deck_cards.card_id` NOT NULL/RESTRICT), AD-012 (linha TWDA com `card_id` anulável), AD-014 (sem teste em navegador) e AD-015 (origem é um retrato que sobrevive à origem). Nenhuma AD ativa é substituída.

---

## Architecture Overview

São quatro mudanças independentes sobre código existente, sem serviço novo:

1. **Preferência de estilo**: coluna `users.prioritize_style`. `Deck::Suggestions` passa a ler o estilo do usuário, não da URL. Uma ação `update` no controller do painel grava o valor e redireciona para o painel com os mesmos filtros.
2. **Filtros e pares do painel**: o padrão de `legal_groups` vira `"1"`, entra um flag novo `only_owned` e a consulta de pares devolve todos os pares da página, não só o melhor.
3. **Origem da cópia TWDA**: a tabela `deck_twda_origins` é gravada por `Twda::DeckCopy#create!` na mesma transação. O selo aparece em "Meus decks".
4. **Comentário inline**: `Deck::TextImport` corta `\s+--.*` antes de resolver o nome, e a ajuda da tela é atualizada.

```mermaid
graph TD
    P[Painel GET /decks/:id/suggestions] --> S[Deck::Suggestions]
    S -->|style| U[(users.prioritize_style)]
    S -->|only_owned| CI[(collection_items)]
    S -->|pairs_for: todos os pares| TDC[(twda_deck_cards)]
    F[Form PATCH /decks/:id/suggestions] --> UC[DeckSuggestionsController#update]
    UC --> U
    UC -->|303 com filtros e página| P
    C[POST /twda/:id/copy] --> DC[Twda::DeckCopy#create!]
    DC -->|transação| D[(decks + deck_cards)]
    DC -->|mesma transação| O[(deck_twda_origins)]
    O -.->|FK ON DELETE SET NULL| TD[(twda_decks)]
    O -.->|FK ON DELETE CASCADE| D
    I[Twda::Importer delete_all] --> TD
    L[GET /decks] --> H[DecksHelper#twda_origin_badge]
    H --> O
    T[Deck::TextImport#draft] -->|corta \s+--| R[Catalog::CardReference]
```

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Deck::Suggestions#normalize`, `FLAGS`, `DEFAULTS` | `app/models/deck/suggestions.rb:10-11`, `:244-248` | Acrescentar `only_owned`, trocar o padrão de `legal_groups` e tirar `style` dos flags de URL. Valor desconhecido continua voltando ao padrão (USA-49) |
| `Deck::Suggestions#pairs_for` | `app/models/deck/suggestions.rb:96-114` | Tirar o `DISTINCT ON` e agrupar em Ruby. Continuam 3 consultas por página (USA-42) |
| `Deck::Suggestions#owned_by_card` | `app/models/deck/suggestions.rb:118-123` | É a mesma agregação por carta lógica (AD-005) da coluna "Coleção" com `only_owned` (USA-11) |
| `Deck::Suggestions#allowed_groups`, `Deck::Legality.groups_legal?` | `app/models/deck/suggestions.rb:138-144`; `app/models/deck/legality.rb:13`, `:37` | Os grupos atuais da cripta passam a ser memoizados e reaproveitados no predicado do aviso USA-07 |
| `Twda::DeckCopy#create!` (transação `requires_new`) | `app/models/twda/deck_copy.rb:23-31` | Gravar a origem dentro do mesmo bloco (USA-13, USA-20) |
| `omitted_lines` | `app/models/twda/deck_copy.rb:13` | Fonte das duas contagens (USA-14) |
| Seam `define_singleton_method` para falha real no banco | `test/models/twda/deck_copy_test.rb:94-102` | Mesmo padrão para forçar a USA-20 (ver "Forçar a falha da USA-20") |
| `raw_insert` | `test/models/user_test.rb:8` | Insere usuário sem a coluna nova e prova o padrão `true` do banco (USA-02) |
| `assert_queries_count` | `test/models/deck/suggestions_test.rb:521-527`; `test/models/deck/collection_comparison_test.rb:99` | Mesmo número de consultas com páginas de tamanhos diferentes (USA-42) |
| `query_count` | `test/controllers/decks_controller_test.rb:140-145` | "Meus decks" sem N+1 com o selo |
| `display_name`, `to_param = external_id` | `app/models/twda/deck.rb:13`, `:16-20` | Nome guardado na origem e destino do link do selo |
| Padrão de 404 do dono | `app/controllers/decks_controller.rb:49-53`; `app/controllers/deck_suggestions_controller.rb:4` | `Current.user.decks.find` antes de qualquer escrita |
| Stimulus com `eagerLoadControllersFrom` | `app/javascript/controllers/index.js`; `config/importmap.rb` (`pin_all_from`) | Controller novo `auto-submit` sem pin extra |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Painel em turbo frame (`app/views/decks/show.html.erb:37`) | O form PATCH fica dentro do frame `deck_suggestions`. O redirect 303 volta ao GET do painel, e o Turbo troca só o frame |
| `Twda::Importer#upsert_decks` (`app/models/twda/importer.rb:102-103`) | Nenhuma mudança no importador. O `delete_all` dos decks que saíram da fonte aciona `ON DELETE SET NULL` em `deck_twda_origins.twda_deck_id` |
| `DecksController#destroy` (`app/controllers/decks_controller.rb:43-46`) | `has_one :twda_origin, dependent: :delete` mais FK `ON DELETE CASCADE` (USA-47) |
| `config/environments/test.rb:29` (`allow_forgery_protection = false`) | O teste de CSRF liga a proteção localmente e a restaura em `ensure` |

---

## Components

### Preferência de estilo (USA-01..04, 48, 50..52)

- **Purpose**: guardar, por usuário, se a ordem do painel é ponderada pelo estilo.
- **Location**: `db/migrate/20261130120000_add_prioritize_style_to_users.rb`; `app/models/deck/suggestions.rb`; `app/controllers/deck_suggestions_controller.rb`; `config/routes.rb`; `app/views/deck_suggestions/show.html.erb`; `app/javascript/controllers/auto_submit_controller.js`.
- **Interfaces**:
  - `add_column :users, :prioritize_style, :boolean, null: false, default: true`: o PostgreSQL preenche as linhas existentes com `true` (USA-02).
  - `Deck::Suggestions#criteria`: continua um Hash de strings. `criteria["style"]` agora sai de `@user.prioritize_style` (`"1"`/`"0"`), e `params["style"]` é ignorado (USA-03, USA-50). A view e os predicados existentes (`weighted?`, `results`) não mudam de forma.
  - `Deck::Suggestions#filters -> Hash`: é `criteria.except("style")`. É a única fonte dos links de paginação (USA-52), dos campos ocultos do form PATCH e do redirect (USA-51).
  - Rota `resource :suggestions, only: %i[show update]`, que dá `PATCH /decks/:deck_id/suggestions`.
  - `DeckSuggestionsController#update`:
    1. `deck = Current.user.decks.find(params[:deck_id])`. Um deck alheio dá 404 antes de qualquer escrita.
    2. `Current.user.update!(prioritize_style: params[:prioritize_style] == "1")`.
    3. `redirect_to deck_suggestions_path(deck, Deck::Suggestions.new(deck, Current.user, params).filters.merge(page)), status: :see_other`.
  - A `page` vem do parâmetro, só quando é um inteiro ≥ 1. Escolhemos 303 porque, num 302, o fetch repetiria o método não-GET.
  - Form no painel: `form_with url: deck_suggestions_path(deck), method: :patch, data: { controller: "auto-submit" }`.
    - Campos ocultos: `filters`, `page` e `prioritize_style=0`.
    - Checkbox `prioritize_style` com `data-action="change->auto-submit#submit"` e o rótulo `.style` ("Priorizar meu estilo").
    - Botão de reserva `.save_style` ("Salvar estilo") dentro de `<noscript>`.
    - O `style` sai do laço de flags do form GET (`show.html.erb:15`).
  - `auto_submit_controller.js`: `submit() { this.element.requestSubmit() }`.
- **Dependencies**: `User`, `Current.user`, Turbo frame do painel.
- **Reuses**: `normalize`, `weighted?` (STY-04 e STY-09 continuam: perfil vazio é neutro, USA-48; preferência desligada é a ordem da F5).

### Filtros do painel (USA-05..11, 49, 53)

- **Purpose**: padrão de grupos legais ligado, aviso de cripta ilegal e filtro de posse.
- **Location**: `app/models/deck/suggestions.rb`; `app/views/deck_suggestions/show.html.erb`; `config/locales/pt-BR.yml`.
- **Interfaces**:
  - `FLAGS = %w[exclude_present legal_groups owned only_owned]`; `DEFAULTS = { "section" => "all", "exclude_present" => "1", "legal_groups" => "1", "owned" => "0", "only_owned" => "0" }` (USA-05, USA-08). `legal_groups=0` desliga o filtro (USA-06).
  - `relation` com `only_owned == "1"`: `scope.where(id: CollectionItem.joins(:printing).where(user_id: @user.id).select("printings.card_id"))`. Vale qualquer impressão, condição ou idioma, e `quantity >= 1` já é garantida pela CHECK `collection_items_quantity` (USA-09).
  - `base_total` não muda, porque não lê `relation` (USA-10).
  - `#show_owned? -> Boolean`: `owned == "1" || only_owned == "1"`. A coluna "Coleção" e `owned_by_card` usam esse predicado (USA-11). O flag `owned` continua sem alterar resultados (SUG-08, USA-53).
  - `#illegal_crypt_notice? -> Boolean`: verdadeiro quando `legal_groups == "1"`, a seção é diferente de `"library"` e `!Deck::Legality.groups_legal?(current_crypt_groups)` (USA-07).
    - `current_crypt_groups` é memoizado e reaproveitado por `allowed_groups`, sem consulta extra.
    - O aviso aparece logo abaixo do contexto, com o texto exato da USA-07 em `.illegal_crypt_notice`.
  - Checkbox `only_owned` no laço de flags com o rótulo `.only_owned` ("Somente cartas que tenho") (USA-53).
- **Reuses**: `allowed_groups`, `owned_by_card`, `Deck::Legality`.

### Pares semente-candidata (USA-38..42, 54)

- **Purpose**: mostrar a semente principal como link em negrito e os demais pares numa seção expansível.
- **Location**: `app/models/deck/suggestions.rb`; `app/views/deck_suggestions/show.html.erb`; `config/locales/pt-BR.yml`.
- **Interfaces**:
  - `Row = Data.define(:card, :support, :frequency, :pair, :other_pairs, :owned, :affinity)`. `pair` é o primeiro par (USA-38, inalterado) e `other_pairs` é um `Array<Pair>`, vazio quando só há um par.
  - `pairs_for(card_ids) -> { candidate_id => Array<Pair> }`:
    - A mesma consulta agregada sem `DISTINCT ON`, com `ORDER BY c.card_id, together DESC, lower(unaccent(seed_card.name)), s.card_id` (SUG-14 = USA-41).
    - O agrupamento em Ruby preserva a ordem.
    - `seeds` e `seed_totals` passam a cobrir todas as sementes exibidas. São 3 consultas por página, qualquer que seja o tamanho (USA-42).
  - View:
    - Principal: `<strong>` com `link_to seed.name, card_path(seed), data: { turbo_frame: "_top" }` (USA-39), interpolado na chave `.pair_html`, que substitui `.pair` e mantém o plural.
    - Outros pares: `<details>` sem `open`, `<summary>` com `.other_pairs` ("Ver outros pares (%{number})"). A variável não se chama `count`, para o rótulo da spec não ser pluralizado. Uma `<li>` por par, com o mesmo `.pair_html`; a semente é link, sem negrito (USA-40, USA-41).
    - Sem `<details>` quando `other_pairs` está vazio (USA-54).
  - Escape: o nome da semente entra só por `link_to`, que escapa. Nunca se aplica `html_safe` na frase composta (mantém o teste de escape do controller, `deck_suggestions_controller_test.rb:180`).

### Origem da cópia TWDA (USA-12..15, 19, 20, 46, 47)

- **Purpose**: retrato da origem da cópia, gravado uma vez e nunca recalculado (AD-015).
- **Location**: `db/migrate/20261130121000_create_deck_twda_origins.rb`; `app/models/deck/twda_origin.rb`; `app/models/deck.rb`; `app/models/twda/deck_copy.rb`.
- **Interfaces**:
  - `Deck::TwdaOrigin < ApplicationRecord`, com `self.table_name = "deck_twda_origins"`:
    - `belongs_to :deck, class_name: "::Deck", inverse_of: :twda_origin`.
    - `belongs_to :twda_deck, class_name: "Twda::Deck", optional: true`.
    - `attr_readonly :twda_external_id, :twda_name, :unrecognized_cards, :unrecognized_copies` (USA-15). Com `load_defaults 8.1`, atribuir um desses campos num registro persistido levanta `ActiveRecord::ReadonlyAttributeError`.
    - `badge? = unrecognized_cards.positive?`.
    - Sem validações de número no modelo: as CHECKs do banco são a fonte (ver USA-20).
  - `Deck`: `has_one :twda_origin, class_name: "Deck::TwdaOrigin", dependent: :delete, inverse_of: :deck`.
  - `Twda::DeckCopy#create!`: dentro da transação existente, depois de `replace_lines!`, chama `deck.create_twda_origin!(origin_attributes)`.
  - `origin_attributes` é privado:
    - `twda_deck: @twda_deck`
    - `twda_external_id: @twda_deck.external_id`
    - `twda_name: @twda_deck.display_name`
    - `unrecognized_cards: omitted_lines.size`
    - `unrecognized_copies: omitted_lines.sum(&:count)`
  - Sem linha resolvida, continua devolvendo `nil` antes da transação (USA-46).
- **Reuses**: `omitted_lines`, `display_name`, transação `requires_new`.

### Selo em "Meus decks" (USA-16..18, 21, 56)

- **Purpose**: ícone com tooltip nas cópias com cartas não reconhecidas.
- **Location**: `app/helpers/decks_helper.rb` (novo); `app/views/decks/index.html.erb`; `app/controllers/decks_controller.rb`; `config/locales/pt-BR.yml`.
- **Interfaces**:
  - `DecksController#index`: `Current.user.decks.includes(:twda_origin, deck_cards: :card)`. Só o dono lista os próprios decks (USA-21), e a carga custa uma consulta a mais, fixa.
  - `DecksHelper#twda_origin_badge(origin) -> SafeBuffer | nil`. Devolve `nil` quando `origin` é nil ou `!origin.badge?` (USA-17). Caso contrário:
    - Texto: `t("decks.twda_origin_badge.text", copies: t(".copies", count: origin.unrecognized_copies), cards: t(".cards", count: origin.unrecognized_cards))`. São dois plurais independentes, e "não reconhecida(s)" concorda com cartas. Casos possíveis: (1,1) "1 cópia de 1 carta não reconhecida no catálogo", (3,1) "3 cópias de 1 carta não reconhecida no catálogo", (3,2) "3 cópias de 2 cartas não reconhecidas no catálogo". Como cada linha tem `count >= 1`, sempre vale cópias ≥ cartas.
    - Atributos comuns: `title: text`, `aria-label: text`, `tabindex: "0"`, `class: "twda-origin-badge"`. O conteúdo visível é só "⚠" (USA-18).
    - Com `origin.twda_deck_id` presente: `link_to "⚠", twda_deck_path(origin.twda_external_id), **attrs` (USA-56). O `external_id` guardado é a chave da URL e não muda entre reimportações (`importer.rb:102`), então o link não exige carregar o deck TWDA.
    - Sem origem: `tag.span "⚠", role: "img", **attrs`. Num `<span>` genérico, o `aria-label` só vale com `role="img"`.
  - A view chama o helper na célula do nome, depois do link do deck. Não há coluna nova nem linha "Copiado de" em `decks#show` (USA-56).
- **Reuses**: `twda_deck_path` (`to_param = external_id`), locale.

### Comentário inline (USA-43..45, 55)

- **Purpose**: ignorar comentário iniciado por espaço seguido de `--` na linha da carta.
- **Location**: `app/models/deck/text_import.rb`; `app/views/deck_imports/new.html.erb`; `config/locales/pt-BR.yml`.
- **Interfaces**:
  - `INLINE_COMMENT = /\s+--.*\z/`. Em `draft`, `body = match[2].sub(INLINE_COMMENT, "")` vem antes do `split(CRYPT_COLUMNS, 2)` da cripta e do nome da biblioteca (USA-43). `draft[:text]`, a linha exibida na prévia, continua inteira.
  - Como `\s+` exige espaço antes, `1x -- x` continua com o nome `-- x`, que dá `card_not_found`. O nome nunca fica vazio.
  - Parênteses e o qualificador `(G<n> ADV)` não mudam (USA-44). No catálogo, nenhum nome contém `--` (`context.md`, item 8).
  - Ajuda:
    - `format_extras` fica "Subtítulos de tipo da biblioteca, como \"Master (19)\", são ignorados."
    - Nova `format_comments` (USA-45): "Na linha da carta, o texto a partir de \" --\" é um comentário e é ignorado, como em \"3x Govern the Unaligned -- ótima\"."
    - Nova `format_errors` (USA-55): "Outros comentários na linha, como \"//\" ou texto entre parênteses, e qualquer outro texto dentro das seções continuam sendo apontados como erro."
    - Cada chave vira um `<li>` na lista de formato de `deck_imports/new` (junto de `format_extras`, `app/views/deck_imports/new.html.erb:16`).

---

## Data Models

### `users` (coluna nova)

```ruby
add_column :users, :prioritize_style, :boolean, null: false, default: true
```

### `deck_twda_origins` (tabela nova)

```ruby
create_table :deck_twda_origins do |t|
  t.references :deck, null: false, index: { unique: true }, foreign_key: { on_delete: :cascade }
  t.references :twda_deck, null: true, foreign_key: { on_delete: :nullify }
  t.string :twda_external_id, null: false
  t.string :twda_name, null: false
  t.integer :unrecognized_cards, null: false
  t.integer :unrecognized_copies, null: false
  t.timestamps
  t.check_constraint "unrecognized_cards >= 0 AND unrecognized_copies >= unrecognized_cards",
    name: "deck_twda_origins_counts"
end
```

**Relationships**:
- `Deck` 1:0..1 `Deck::TwdaOrigin`. Apagar o deck apaga a origem por `dependent: :delete` e pelo cascade no banco (USA-47).
- `Twda::Deck` 1:N origens, pela FK `ON DELETE SET NULL`. Não há associação inversa em `Twda::Deck`: ninguém lê nesse sentido, e o importador usa `delete_all`.

A CHECK reproduz a invariante de domínio: cada linha não resolvida tem `count >= 1`, então cópias ≥ cartas ≥ 0. Ela também é o ponto de falha real da USA-20.

### Nullify sob `delete_all` (USA-19)

O `Twda::Importer#upsert_decks` apaga com `Deck.where.not(external_id: ...).delete_all` (`app/models/twda/importer.rb:103`). `delete_all` emite um `DELETE` direto, sem instanciar modelos nem rodar callbacks ou `dependent:`. Por isso, nenhuma regra no modelo (`has_many ..., dependent: :nullify` ou `before_destroy`) seria acionada. A única garantia é a FK no banco, `ON DELETE SET NULL`, que o PostgreSQL aplica dentro do mesmo `DELETE`:

- O registro de origem sobrevive com `twda_external_id`, `twda_name` e as contagens. Só `twda_deck_id` vira `NULL`, e a importação não falha (não há RESTRICT).
- Num reimport em que o deck continua na fonte, o upsert por `external_id` mantém o `id` (`importer.rb:102`). O `replace_lines` só apaga as linhas (`twda_deck_cards`), então a referência não muda.
- O teste roda pelo importador real (`Twda::Importer` com uma amostra sem o deck de origem). Um `destroy` de modelo não vale como prova.
- Um deck que sai e volta com o mesmo `external_id` ganha um `id` novo. A origem continua sem link, porque a anulação é definitiva (ver Risks).

### Forçar a falha da USA-20

O projeto usa minitest 6.0.6 (`Gemfile.lock`). Essa versão não traz `minitest/mock` (não há `lib/minitest/mock.rb` na gem), e o projeto não depende de `minitest-mock`. O mecanismo segue o padrão já usado em `test/models/twda/deck_copy_test.rb:94-102`: um `define_singleton_method` sobre a instância de `Twda::DeckCopy` provoca uma falha real no banco.

```ruby
result = copy
result.define_singleton_method(:origin_attributes) { super().merge(unrecognized_copies: -1) }
assert_no_difference -> { [ ::Deck.count, ::Deck::TwdaOrigin.count, DeckCard.count ] } do
  assert_raises(ActiveRecord::StatementInvalid) { result.create!(@user) }
end
```

- O `-1` viola a CHECK `deck_twda_origins_counts`. O PostgreSQL rejeita o `INSERT` depois que o deck e as linhas já foram escritos, e o savepoint de `requires_new` desfaz os dois.
- A asserção usa `ActiveRecord::StatementInvalid`, a superclasse do erro de CHECK, porque o modelo não valida números. Uma validação no modelo trocaria o erro por `RecordInvalid` e mudaria o teste.
- No namespace `Twda`, `Deck` resolve para `Twda::Deck`; por isso o teste escreve `::Deck` e `::Deck::TwdaOrigin`, como `deck_copy_test.rb:99`.
- `super()` explícito chama o método privado original, já que o `super` implícito não é permitido em `define_method`.
- O teste existente de falha nas linhas (`:94`) ganha a asserção de que nenhuma origem foi gravada.
- No controller, o erro não é resgatado. É uma falha de banco sem caminho de usuário, e o usuário vê a página de erro sem deck criado.

---

## Flows

1. **Abrir o painel**: `GET /decks/:id/suggestions?…`. `normalize(params)` usa os padrões (grupos ligado, posse desligado), `criteria["style"]` vem do usuário e o `style` da URL é descartado. Os links de paginação usam `filters`, sem `style`.
2. **Trocar o estilo**:
   1. A mudança do checkbox chama `requestSubmit()`; sem JS, há o botão em `<noscript>`.
   2. `PATCH /decks/:id/suggestions` vai com o token CSRF do `form_with`, `prioritize_style`, `filters` e `page`.
   3. O controller acha o deck do dono e grava `users.prioritize_style`.
   4. Responde `303` para o GET com os mesmos filtros e a mesma página.
   5. O Turbo recarrega o frame.
3. **Copiar um deck TWDA**: `POST /twda/:id/copy` chama `DeckCopy#create!`, que roda uma transação: deck, linhas e origem. Uma falha em qualquer passo faz rollback de tudo.
4. **Reimportar a TWDA**: um deck que saiu da fonte é apagado com `delete_all`, a FK anula `twda_deck_id`, o selo continua e o ícone perde o link.
5. **Listar "Meus decks"**: `includes(:twda_origin)`. Com `badge?`, aparece o ícone: link enquanto `twda_deck_id` existir, `span` focável depois.
6. **Importar texto**: a linha `3x Govern the Unaligned  -- great` vira o nome `Govern the Unaligned` antes do `CardReference.parse`.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| PATCH de estilo sem token CSRF | `protect_from_forgery` padrão levanta `InvalidAuthenticityToken`; `show_exceptions = :rescuable` responde 422 e não grava nada | Erro 422; preferência intacta |
| PATCH ou GET em deck alheio ou inexistente | `Current.user.decks.find` responde 404 antes da escrita | 404, como hoje |
| Visitante no PATCH | `Authentication` redireciona ao login | Tela de login |
| Parâmetro de filtro inválido | `normalize` volta ao padrão (USA-49) | Painel com os padrões |
| Falha ao gravar a origem | Rollback da transação `requires_new`; exceção não resgatada | Página de erro; nenhum deck criado (USA-20) |
| Deck TWDA sem linha resolvida | `create!` devolve `nil` (USA-46) | 422 com a mensagem atual |
| Deck TWDA removido na reimportação | FK nullify; o importador segue | Selo sem link, ainda focável (USA-19, USA-56) |
| Atualizar contagem da origem | `ReadonlyAttributeError` | Nenhum caminho de UI faz isso (USA-15) |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| Testes da F5 passam `style=0` pela URL. Com o parâmetro ignorado, eles passariam a rodar ponderados sem acusar, porque o deck do próprio `@user` forma um perfil | `test/models/deck/suggestions_test.rb:40-43`, `:471`, `:510-518`; `test/controllers/deck_suggestions_controller_test.rb:78-321` | Asserções da ordem da F5 cobrindo outra coisa | T2 troca o helper e os testes para a preferência salva (`prioritize_style: false`), com as mesmas asserções. `:517-518` viram o teste da USA-50 |
| Testes que dependem de `legal_groups` desligado por padrão | `test/models/deck/suggestions_test.rb:292-339`; hrefs de paginação em `deck_suggestions_controller_test.rb:171`, `:210`, `:214` | Falsos vermelhos ou cobertura invertida | T4 passa `legal_groups=0` explícito onde o teste é sobre a lista completa. `:338-339` (`"sim"`) passam a esperar o conjunto filtrado e `"1"`, e um teste separado com `"0"` cobre a USA-06 |
| `delete_all` ignora callbacks | `app/models/twda/importer.rb:103` | Uma regra só no modelo não anularia a referência | FK `ON DELETE SET NULL` e teste pelo importador real (T7) |
| CSRF desligado no ambiente de teste | `config/environments/test.rb:29` | Um POST comum não prova CSRF | T3 liga `ActionController::Base.allow_forgery_protection` no teste e restaura em `ensure`. O caminho positivo tira o token do form renderizado com a proteção ligada |
| 302 depois de PATCH | Turbo/fetch | O redirect poderia repetir o método | `status: :see_other`, com asserção no teste |
| HTML maior com todos os pares (até 50 candidatas × sementes distintas do deck) | `app/models/deck/suggestions.rb:96-114` | Painel mais pesado em decks grandes | `<details>` fechado; medição em T12 sobre clone descartável. Se passar do limite de 1 s da F6, a decisão vai ao usuário |
| Subconsulta de posse em `relation` | `app/models/deck/suggestions.rb:125-134` | Custo do `count` e da página com `only_owned` | Índice `collection_items(user_id, …)` existente; medição em T12 |
| Envio automático sem teste (AD-014) | `app/javascript/controllers/auto_submit_controller.js` | Regressão do JS não detectada | Botão de reserva em `<noscript>` coberto por integração; a integração verifica os atributos `data-controller` e `data-action` |
| Tooltip não aparece no toque (Q6 = B) | `app/helpers/decks_helper.rb` | Usuário móvel sem as contagens | Risco aceito pelo usuário; `aria-label` igual ao texto |
| Deck TWDA que sai e volta com o mesmo `external_id` | `app/models/twda/importer.rb:102-103` | A origem continua sem link, embora exista um deck com o mesmo ID | Comportamento da USA-19 ("anular só a referência"): a anulação é definitiva e não há re-link |
| Uma consulta a mais em "Meus decks" | `app/controllers/decks_controller.rb:7` | Custo fixo | `includes(:twda_origin)`; teste com `query_count` igual para 1 e 3 decks com origem |
| Citações `file:line` defasam (P-01 do `STATE.md`) | `tasks.md` Evidence | Evidência quebrada | Cada tarefa cita as linhas no próprio commit; T12 confere |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Onde gravar o estilo | `PATCH /decks/:deck_id/suggestions` (`DeckSuggestionsController#update`) | Reaproveita o 404 do dono e já sabe para onde voltar. Uma rota `/style_preference` exigiria passar o deck e os filtros de volta |
| Nome do parâmetro do PATCH | `prioritize_style` | Separado do `style` ignorado na URL (USA-50) |
| `criteria["style"]` mantido, derivado do usuário | Sim; `filters` = `criteria.except("style")` | A view e os predicados não mudam; um só ponto tira o `style` das URLs |
| Mecanismo da USA-20 | `define_singleton_method` + violação de CHECK | Minitest 6 sem `minitest/mock`; mesmo padrão de `deck_copy_test.rb:97`; falha real no banco |
| Link do selo | `twda_deck_path(origin.twda_external_id)` quando `twda_deck_id` presente | Sem consulta ao deck TWDA; a chave pública é estável |
| Contagens imutáveis | `attr_readonly` + nenhuma rotina de recálculo | Torna a USA-15 verificável no modelo |
| Validação numérica | Só CHECK no banco | Evita dois erros possíveis para a mesma falha; o teste afirma um só tipo |

### AD proposta (não registrada; registro em T12 se o usuário aprovar)

**AD-016 — "Priorizar meu estilo" é uma preferência persistida por usuário**
- **Decisão:** a ponderação do painel de sugestões é controlada por `users.prioritize_style` (boolean NOT NULL DEFAULT true), gravada só por `PATCH /decks/:deck_id/suggestions` com token CSRF. O parâmetro de URL `style` deixa de existir para o painel: é ignorado e não aparece em links. O STY-09 passa a ser acionado pela preferência salva.
- **Motivo:** decisão 1 e Q2 = A do usuário (2026-11-29). Links antigos com `style=0` perdem o efeito, e reverter exigiria remover a coluna e voltar ao parâmetro em view, testes e paginação.

---

## Requirement Traceability

| Requirement | Component | Task |
| ----------- | --------- | ---- |
| USA-01, USA-02 | coluna `users.prioritize_style` | T1 |
| USA-03, USA-48, USA-50, USA-52 | `Deck::Suggestions#criteria`/`#filters`, paginação | T2 |
| USA-04, USA-51 | `DeckSuggestionsController#update`, form PATCH, `auto-submit` | T3 |
| USA-05, USA-06, USA-07, USA-49 | `DEFAULTS`, `#illegal_crypt_notice?` | T4 |
| USA-08, USA-09, USA-10, USA-11, USA-53 | flag `only_owned`, `#show_owned?` | T5 |
| USA-38, USA-39, USA-40, USA-41, USA-42, USA-54 | `pairs_for`, `Row#other_pairs`, `<details>` | T6 |
| USA-15, USA-19, USA-47 | `deck_twda_origins`, `Deck::TwdaOrigin`, `Deck#twda_origin` | T7 |
| USA-12, USA-13, USA-14, USA-20, USA-46 | `Twda::DeckCopy#create!` | T8 |
| USA-16, USA-17, USA-18, USA-21, USA-56 | `DecksHelper#twda_origin_badge`, `decks#index` | T9 |
| USA-43, USA-44 | `Deck::TextImport::INLINE_COMMENT` | T10 |
| USA-45, USA-55 | ajuda de `deck_imports/new` | T11 |

40 de 40 requisitos mapeados. A USA-49 é coberta também por T5 (`only_owned` inválido), e a USA-15 também por T8 (alteração do catálogo depois da cópia).
