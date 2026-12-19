# TWDA Strategy Categories Design

**Spec**: `.specs/features/strategy-categories/spec.md` (A), `.specs/features/strategy-admin/spec.md` (B), `.specs/features/strategy-user-decks/spec.md` (C)
**Status**: Draft
**Reviewed**: review.md

Design comum às três features (resposta "3 features"): A constrói S1–S6, B constrói S7–S8 e C constrói S9–S10 de `tasks.md` de cada pasta, nesta ordem, na mesma branch.

---

## Architecture Overview

Um classificador puro (`Strategy::Classifier`) recebe uma configuração imutável (`Strategy::Config`, carregada uma vez por operação) e a evidência de um deck (`Strategy::Evidence`, linhas + fatos das cartas). Dois adaptadores montam a evidência e gravam o resultado: `Twda::StrategyClassification` (importação em lote e ação do admin) e `Deck::StrategyClassification` (deck do usuário, dentro da transação de cada escrita de linhas). A categoria efetiva é sempre derivada na leitura: correção, se houver, senão a automática. A correção TWDA vive fora de `twda_decks`, chaveada pelo `external_id`, para sobreviver à poda do importador.

```mermaid
flowchart TD
    subgraph Config["Parametrização (admin)"]
        A[Admin::StrategiesController] --> T[(strategies / strategy_signals)]
        B[Admin::ComboSignaturesController] --> U[(strategy_combo_signatures / signature_cards / crypt_requirements)]
        S[Admin::StrategySettingsController] --> V[(strategy_settings)]
        A & B & S --> AU[(strategy_config_audits + changes)]
        SEED[Strategy::Seed - db/seeds.rb e migração] --> T & U & V
    end
    T & U & V --> CFG[Strategy::Config.load - uma vez por operação]
    CFG --> CL[Strategy::Classifier#call evidence]
    IMP[Twda::Importer - transação única] --> TA[Twda::StrategyClassification - lote] --> CL
    ADM[TwdaDeckStrategiesController#classify - admin] --> TA
    TA --> TD[(twda_decks.auto_strategy_id)]
    W[DeckCard after_save/after_destroy + Deck#replace_lines!] --> DA[Deck::StrategyClassification] --> CL
    OWN[DeckStrategiesController#classify - dono] --> DA
    DA --> DD[(decks.auto_strategy_id, strategy_state)]
    TC[TwdaDeckStrategiesController#update/destroy - admin] --> COR[(twda_strategy_corrections por external_id)]
    UC[DeckStrategiesController#update/destroy - dono] --> DC[(decks.strategy_corrected, corrected_strategy_id)]
    TC & UC --> CA[(strategy_correction_audits)]
    TD & COR --> EFF[Twda::Deck.with_effective_strategy - lista, filtro, detalhe, I6/I7]
```

Ordem das operações que importa:

- **Importação TWDA:** dentro da transação e do advisory lock existentes, `Config.load` e `Strategy::CardFacts.load` rodam uma vez, antes de `upsert_decks`; a categoria automática entra nas próprias linhas do `upsert_all` de `twda_decks`. Nenhuma escrita em correções ou auditoria. Falha em qualquer ponto desfaz tudo (STRAT-22).
- **Escrita de linhas do deck do usuário:** a classificação roda depois que as linhas estão no banco e antes do commit, na mesma transação/lock; exceção do classificador desfaz linhas e categoria juntas (STRAT-31).
- **Correção:** valida a estratégia escolhida, lê o estado anterior, grava a correção e acrescenta a auditoria numa única transação.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --- | --- | --- |
| `Twda::Importer` | `app/models/twda/importer.rb` | Estender `load_catalog` com os fatos de estratégia e `upsert_decks` com `auto_strategy_id`; transação e lock reaproveitados. `Twda::Archetype` fica intocado (N1). |
| `Twda::DeckSearch` | `app/models/twda/deck_search.rb` | Novo critério `strategy` em `PLAIN_KEYS`: `relation` ganha o `LEFT JOIN` de `Twda::Deck.with_strategy_correction` e um `where("#{Twda::Deck::EFFECTIVE_STRATEGY_SQL} = :id")` (ou `IS NULL` para `none`); nenhum alias entra no SELECT, então `relation.count` (`deck_search.rb:46`) continua válido; `options[:strategies]`. |
| `Deck::Legality` | `app/models/deck/legality.rb` | Elegibilidade do deck do usuário (`legal?`) e mensagens de violação; sem alteração. |
| `Deck#replace_lines!`, `DeckCard.add`, `DeckCard` | `app/models/deck.rb`, `app/models/deck_card.rb` | Pontos de gatilho da classificação do deck do usuário. |
| Padrão de autorização admin | `app/controllers/admin/twda_imports_controller.rb` | `prepend_before_action` antes do CSRF: visitante vai ao login, sem papel `admin` recebe 404. |
| `User#role?` | `app/models/user.rb` | Checagem `admin`. |
| `Components::DeckDetailComponent` | `app/shared/components/deck_detail_component.rb` | Linha de resumo "Estratégia" no detalhe TWDA, separada de "Arquétipo". |
| `Components::BadgeComponent`, `FormFieldComponent`, `ButtonComponent`, `CardComponent`, `partials/_table` | `app/shared/` | Selo, formulários admin e tabelas (AD-028, AD-032). |
| `application_helper#import_admin_access?` | `app/helpers/application_helper.rb` | Modelo do novo `strategy_admin_access?` (só admin) para o link da sidebar. |
| `CatalogImportHelper` | `test/test_helpers/catalog_import_helper.rb` | Catálogo de teste; cartas de Combo são criadas no próprio teste com IDs explícitos (os CSV de fixture não as têm e não recebem linhas novas, porque testes do catálogo conferem contagens). |

### Integration Points

| System | Integration Method |
| --- | --- |
| Importação TWDA (rake `twda:import` e `Twda::ImportJob` da demanda B) | Ambos chamam `Twda::Importer#call`; o gancho no importador cobre os dois. |
| Catálogo (`cards`, `card_clans`, `card_disciplines`, `card_attributes`) | Leitura por `Strategy::CardFacts`: `kind`, `card_type`, `text`, `banned`, clãs, disciplinas (qualquer nível), títulos (`card_attributes.category = 'title'`). |
| I6/I7 (VtES Intelligence) | `Twda::Deck.with_effective_strategy` e `Twda::Deck#effective_strategy` (STRAT-07). |
| Sidebar "Administração" | Novo link "Estratégias" visível só para admin. |

---

## Components

### Strategy (model) e regras

- **Purpose**: estratégia parametrizável e suas regras.
- **Location**: `app/models/strategy.rb`, `app/models/strategy/signal.rb`, `strategy/combo_signature.rb`, `strategy/signature_card.rb`, `strategy/crypt_requirement.rb`, `strategy/setting.rb`
- **Interfaces**:
  - `Strategy.active`, `Strategy.score`, `Strategy#referenced?: Boolean` - usada por decks, correções, sinais ou assinaturas
  - `Strategy#deactivate!` - sempre `active = false`; nunca há exclusão física de estratégia (STRAT-23), então o seed nunca recria uma estratégia que o admin tirou de uso
  - `Strategy::Setting.current: Setting` - linha única (`id = 1`)
  - validações STRAT-26 no contexto `:admin` (`save(context: :admin)`), para o seed não depender do catálogo
  - `Strategy::Signal` no contexto `:admin` compila o padrão com o mesmo `timeout:` do classificador e o executa uma vez sobre `cards.text` (fonte `text`) ou `cards.card_type` (fonte `type`) de todo o catálogo; `RegexpError` ou `Regexp::TimeoutError` vira erro no campo `pattern` e nada é gravado (STRAT-26)
  - `Strategy::ComboSignature` ativa exige ao menos uma `signature_card`; `min_quantity >= 1` (STRAT-26, resposta R2 "Exigir")
- **Dependencies**: `cards` só na validação `:admin` (ID resolvível do tipo exigido)
- **Reuses**: convenções de check constraint do schema

### Strategy::Seed

- **Purpose**: instala a configuração aprovada (Q16/Q17, STRAT-01..03, STRAT-15..21) sem duplicar nem sobrescrever.
- **Location**: `app/models/strategy/seed.rb`; chamado por `db/seeds.rb` e pela migração de dados que cria as tabelas.
- **Interfaces**: `Strategy::Seed.call: void`
- **Regra**: por `key` da estratégia: se existir, pula a estratégia e todos os filhos (sinais, assinaturas); se não, cria com filhos. `Strategy::Setting` só é criada se ausente. Nunca chama `update`. Assinaturas são criadas só junto com a estratégia Combo, por `name`.
- **Reuses**: `find_or_create_by` não é usado para filhos; a guarda é a existência do pai. Como estratégia nunca é excluída (só desativada), uma `key` que o admin tirou de uso nunca é recriada.

### Strategy::Config

- **Purpose**: retrato imutável da configuração ativa, lido uma vez por operação (STRAT-01, STRAT-24).
- **Location**: `app/models/strategy/config.rb`
- **Interfaces**:
  - `Strategy::Config.load: Config` - estratégias ativas com sinais (regex compiladas uma vez com `Regexp::IGNORECASE` e `timeout:`), assinaturas ativas de todas as estratégias `combo` ativas, ordenadas por `[position, id]` (determinístico mesmo com várias estratégias Combo), `min_coverage`, `toolbox_margin`, estratégia Toolbox ativa ou nil
  - `#points_for(card_facts): { strategy_id => Integer }` - memoizado por `card_id`
- **Dependencies**: tabelas de parametrização

### Strategy::CardFacts e Strategy::Evidence

- **Purpose**: fatos por carta e evidência por deck, iguais para TWDA e deck do usuário.
- **Location**: `app/models/strategy/card_facts.rb`, `app/models/strategy/evidence.rb`
- **Interfaces**:
  - `Strategy::CardFacts.load(card_ids = :all): { card_id => Fact }` - 4 consultas (cartas, clãs, disciplinas, títulos); `Fact = Data.define(:id, :kind, :card_type, :text, :banned, :clans, :disciplines, :titles)`
  - `Strategy::Evidence.new(lines:, facts:)` com `lines = [[card_id_or_nil, kind, count]]`; `#library_total` (todas as cópias, inclusive não resolvidas), `#resolved_library_total`, `#count_of(card_id)`, `#crypt_facts`, `#banned_years`
- **Reuses**: o mesmo agrupamento de `Twda::Importer#group`

### Strategy::Classifier

- **Purpose**: a regra única de classificação (STRAT-01..03, STRAT-15).
- **Location**: `app/models/strategy/classifier.rb`
- **Interfaces**: `Strategy::Classifier.new(config).call(evidence): Strategy | nil` (nil = "Sem estratégia definida")
- **Algoritmo**:
  1. Assinaturas Combo ativas, em ordem `[position, id]`: casa quando cada grupo de cartas é satisfeito (alguma carta do grupo com `count >= min_quantity`) e, se a assinatura tem requisitos de cripta, ao menos uma carta de cripta resolvida satisfaz algum requisito (`any` = qualquer carta de cripta resolvida, vampiro ou Imbued (P3); `card`; `clan` por nome exato; `title`; `discipline` por abrev. em qualquer nível; comparações sem caixa). Primeira que casa vence e atribui a estratégia da assinatura, sem limiar nem cobertura.
  2. `library_total == 0` ou `resolved_library_total < min_coverage * library_total` → nil.
  3. Pontos inteiros por estratégia de pontos ativa = soma, **só sobre linhas de library resolvidas**, de `count × peso` de cada sinal que casa a carta; linhas de cripta nunca pontuam (STRAT-01, Q10). Qualifica com `points >= min_points` e `points >= ratio_threshold * library_total` (comparação em `Rational`, sem float).
  4. Nenhuma qualifica → nil. Ordena por `[-points, tie_break_position]`; o primeiro lidera.
  5. Toolbox ativa, sem empate no topo, segunda **qualificada** existe (P2) e `top <= second * (1 + toolbox_margin)` (P10) → Toolbox; senão o líder.
- **Dependencies**: nenhuma além de `Config` e `Evidence` (PORO puro, testável sem banco).

### Twda::StrategyClassification

- **Purpose**: aplica o classificador a decks TWDA, com a regra de banimento por ano (STRAT-33).
- **Location**: `app/models/twda/strategy_classification.rb`
- **Interfaces**:
  - `.new(config:, facts:)` e `#call(lines:, event_date:): strategy_id | nil` - se alguma carta resolvida tem `banned.present? && banned.to_i < event_date.year`, devolve nil (carta sem `banned` nunca exclui) antes de Combo e pontos
  - `.reclassify!(twda_deck): :ok | :import_in_progress` - ação do admin: numa transação, toma `pg_try_advisory_xact_lock(Catalog::Importer::LOCK_KEY)` (o mesmo do importador); sem o lock devolve `:import_in_progress` (alerta pt-BR, nada gravado); com o lock carrega linhas, fatos e config do próprio deck e grava `auto_strategy_id`
- **Reuses**: `Twda::Importer` passa `facts` de todo o catálogo e `config` carregados uma vez

### Deck::StrategyClassification

- **Purpose**: classifica o deck do usuário e controla a elegibilidade (STRAT-25, STRAT-27, STRAT-28, STRAT-31).
- **Location**: `app/models/deck/strategy_classification.rb`
- **Interfaces**:
  - `.new(deck).call: self` - relê as linhas do banco, `eligible = Legality#legal? && nenhuma carta com banned presente`; elegível → `strategy_state = classified` e `auto_strategy_id`; senão `strategy_state = ineligible`, `auto_strategy_id = nil`; grava com `update_columns` (sem `touch`, sem recursão)
  - `#problems: [String]` - `Legality#messages` + "Cartas banidas: <nomes>" quando houver (P5)
- **Gatilhos (todos os caminhos que escrevem linhas):**
  - `DeckCard` `after_save` e `after_destroy` → `Deck#reclassify_strategy!` (dentro da transação do save/destroy): cobre `DeckCard.add` (`deck_cards#create`, adicionar pela página da carta), `deck_cards#update`, `deck_cards#destroy`
  - `Deck#replace_lines!` chama `reclassify_strategy!` dentro do `with_lock` depois do `insert_all!` (o `insert_all` pula callbacks): cobre a confirmação da importação de texto e a cópia de deck TWDA (`Twda::DeckCopy#create!`)
  - `Deck#update` de nome/visibilidade não toca linhas e não classifica

### Strategy::Correction

- **Purpose**: grava, troca e remove correções com auditoria, para os dois tipos de deck (STRAT-10, STRAT-11, STRAT-32).
- **Location**: `app/models/strategy/correction.rb`, `app/models/twda/strategy_correction.rb`, `app/models/strategy/correction_audit.rb`
- **Interfaces**:
  - `Strategy::Correction.set!(subject, strategy_key_or_none, actor:)` e `.remove!(subject, actor:)` - transação: primeiro trava a linha do sujeito (`twda_deck.lock!` ou `deck.lock!`), depois lê automático e efetivo anteriores, grava (`twda_strategy_corrections` por `upsert` em `external_id`) e acrescenta auditoria (`create` | `update` | `remove`); remover sem correção é no-op sem auditoria. A trava serializa correções concorrentes do mesmo deck: `prior_effective` nunca fica obsoleto e a UNIQUE de `external_id` nunca vira 500
  - `subject` = `Twda::Deck` (correção em `twda_strategy_corrections` por `external_id`) ou `::Deck` (colunas em `decks`)
  - estratégia aceita: ativa ou "none"; inativa ou inexistente → erro de validação, nada gravado (P6: correção já gravada para estratégia depois desativada continua efetiva)
  - deck do usuário inelegível (`strategy_state != classified`) → 422 com `Deck::StrategyClassification#problems`, nada gravado (P7 "Não permitir")

### Leitura da categoria efetiva

- **Location**: `app/models/twda/deck.rb`, `app/models/deck.rb`
- **Interfaces**:
  - `Twda::Deck::EFFECTIVE_STRATEGY_SQL = "CASE WHEN twda_strategy_corrections.id IS NOT NULL THEN twda_strategy_corrections.strategy_id ELSE twda_decks.auto_strategy_id END"` - a expressão única, usada no `WHERE` do filtro (o PostgreSQL não aceita alias do SELECT no WHERE)
  - `Twda::Deck.with_strategy_correction` - só o `LEFT JOIN twda_strategy_corrections ON twda_strategy_corrections.external_id = twda_decks.external_id`, sem `select`; seguro para `count`
  - `Twda::Deck.with_effective_strategy` - `with_strategy_correction.select("twda_decks.*", "#{EFFECTIVE_STRATEGY_SQL} AS effective_strategy_id", "(twda_strategy_corrections.id IS NOT NULL) AS strategy_corrected")`, só para carregar registros (lista paginada, I6/I7); contagens usam `count(:all)` ou a relação sem `select`. Deck TWDA nunca classificado tem efetiva vazia e aparece como "Sem estratégia definida" e no filtro `none`, como a STRAT-06 manda (P1 "Sem estratégia")
  - `Twda::Deck#effective_strategy: Strategy | nil`, `#strategy_corrected?` (STRAT-07)
  - `Deck#effective_strategy`, `#strategy_visible?` (`strategy_state == classified`), `#strategy_corrected?` (só conta quando visível: correção suspensa fica oculta, STRAT-27/32)

### Controllers e rotas

| Rota | Controller#ação | Quem | IDs |
| --- | --- | --- | --- |
| `GET /twda?strategy=<key>\|none` | `TwdaDecksController#index` | todos | STRAT-06 |
| `GET /twda/:id` | `TwdaDecksController#show` | todos; admin vê formulário, botão e auditoria | STRAT-04, 10, 14, 30 |
| `PATCH/DELETE /twda/:twda_deck_id/strategy`, `POST .../strategy/classify` | `TwdaDeckStrategiesController#update/destroy/classify` | só admin (`prepend_before_action`: visitante → login; outro → 404) | STRAT-10, 11, 13, 29 |
| `GET /decks/:id` | `DecksController#show` | `Deck.visible_to` | STRAT-30 |
| `PATCH/DELETE /decks/:deck_id/strategy`, `POST .../strategy/classify` | `DeckStrategiesController#update/destroy/classify` | só dono (`Current.user.decks.find` → 404) | STRAT-28, 32 |
| `/admin/strategies` (`index new create edit update`; desativar = `update` com `active = false`) | `Admin::StrategiesController` | só admin | STRAT-23, 24, 26 |
| `/admin/combo_signatures` (`new create edit update`; desativar = `active = false`) | `Admin::ComboSignaturesController` | só admin | STRAT-23, 26 |
| `/admin/strategy_settings` (`edit update`, singular) | `Admin::StrategySettingsController` | só admin | STRAT-23, 26 |

Rotas novas atualizam `test/fixtures/files/routes_snapshot.txt`. Os formulários admin usam `accepts_nested_attributes_for` (sinais; cartas e requisitos de cripta das assinaturas) com linhas existentes + 3 linhas em branco (`reject_if: :all_blank`, `allow_destroy: true`), sem JavaScript novo. A auditoria de configuração é gravada pelo próprio modelo dentro da transação do save (`Strategy::ConfigAudit.record!(record, actor:, operation:) { record.save(context: :admin) }`), comparando um retrato plano antes/depois (`"name"`, `"signals.<id>.pattern"`, ...).

---

## Data Models

Relacional (AD-003); sem `jsonb` (AD-037). `strategy_id` em decks e correções referencia `strategies` com `ON DELETE RESTRICT`, por isso estratégia usada só pode ser desativada.

```ruby
strategies            # id, key string NOT NULL UNIQUE (imutável, ^[a-z][a-z0-9_]*$), name string NOT NULL UNIQUE,
                      # kind string NOT NULL CHECK IN ('score','toolbox','combo'), active bool NOT NULL DEFAULT true,
                      # min_points int NULL CHECK >= 0, ratio_threshold decimal(5,4) NULL CHECK 0..1,
                      # tie_break_position int NULL UNIQUE; CHECK kind='score' <=> (min_points, ratio_threshold,
                      # tie_break_position) NOT NULL; índice único parcial em kind WHERE kind='toolbox'
strategy_signals      # id, strategy_id FK CASCADE, source CHECK IN ('text','type'), pattern string NOT NULL,
                      # weight int NOT NULL CHECK >= 0
strategy_settings     # id = 1 (CHECK), min_coverage decimal(5,4) CHECK 0..1, toolbox_margin decimal(5,4) CHECK 0..1
strategy_combo_signatures   # id, strategy_id FK RESTRICT (kind combo), name string NOT NULL UNIQUE,
                            # active bool NOT NULL DEFAULT true, position int NOT NULL
strategy_signature_cards    # id, combo_signature_id FK CASCADE, card_id int NOT NULL (ID VEKN, sem FK),
                            # min_quantity int NOT NULL CHECK >= 1, alternative_group int NOT NULL;
                            # UNIQUE (combo_signature_id, card_id)
strategy_crypt_requirements # id, combo_signature_id FK CASCADE, kind CHECK IN ('any','card','clan','title','discipline'),
                            # value string NULL (NULL só para 'any')
strategy_config_audits      # id, actor_id bigint NOT NULL (sem FK), subject_type string, subject_id bigint,
                            # operation CHECK IN ('create','update','deactivate'), created_at
strategy_config_audit_changes # id, config_audit_id FK CASCADE, field string, before_value text, after_value text
twda_decks            # + auto_strategy_id FK RESTRICT NULL (índice)
twda_strategy_corrections   # id, external_id string NOT NULL UNIQUE (sem FK para twda_decks),
                            # strategy_id FK RESTRICT NULL (NULL = "Sem estratégia definida"), actor_id bigint NOT NULL, timestamps
decks                 # + auto_strategy_id FK RESTRICT NULL, + strategy_state string NOT NULL DEFAULT 'pending'
                      #   CHECK IN ('pending','classified','ineligible'), + strategy_corrected bool NOT NULL DEFAULT false,
                      # + corrected_strategy_id FK RESTRICT NULL; CHECK NOT strategy_corrected => corrected_strategy_id IS NULL
strategy_correction_audits  # id, actor_id bigint NOT NULL (sem FK), twda_external_id string NULL, deck_id FK CASCADE NULL,
                            # CHECK exatamente um dos dois; action CHECK IN ('create','update','remove'),
                            # prior_automatic, prior_effective, resulting_effective: string NULL (key da estratégia;
                            # NULL = "Sem estratégia definida"), created_at; índices (twda_external_id, created_at), (deck_id, created_at)
```

**Relationships**: `Strategy has_many :signals, :combo_signatures`; `ComboSignature has_many :signature_cards, :crypt_requirements`; `Twda::Deck belongs_to :auto_strategy, optional` e `has_one :strategy_correction, primary_key: :external_id, foreign_key: :external_id` (sem `dependent`: a correção não segue a poda); `Deck belongs_to :auto_strategy, :corrected_strategy, optional`.

**Seed (valores de STRAT-01..03 e STRAT-15..21):** Bleed, Vote, Wall, Rush (`score`, `min_points` 10, `ratio_threshold` 0.20, desempate Vote 1, Bleed 2, Wall 3, Rush 4, sinais da STRAT-01); Toolbox (`toolbox`); Combo (`combo`) com as seis assinaturas e seus grupos/requisitos; `strategy_settings` com `min_coverage` 0.90 e `toolbox_margin` 0.25. Cybelotron: grupos 1–4 com uma carta cada e o grupo 5 com as 13 Master: Discipline; requisito de cripta `card 200305`. Nergal: requisitos `card 201048` e `card 201049`. Chameleon: `title baron`. Madness Reversal: `clan Malkavian` e `clan Malkavian antitribu` (P4). Spirit Marionette: `discipline dom` e `discipline obe`. Baltimore Purge: `any`.

**Migração:** uma migração de esquema por fatia que cria tabela. `db/seeds.rb` chama `Strategy::Seed.call` desde a S1 (banco novo e `db:seed:replant` do `bin/ci`, com catálogo vazio); os testes chamam o seed diretamente. Uma única migração de dados, criada na S3 (seed completo) com timestamp posterior a todas as migrações de esquema das S1–S2, chama `Strategy::Seed.call` após `reset_column_information` para instalar nos bancos existentes. Assim um `db:migrate` do zero nunca roda o seed antes das tabelas de Combo, e nenhum banco recebe um seed parcial que a guarda por estratégia impediria de completar. Não rodar `db:seed` no banco de desenvolvimento antes da S3.

---

## Error Handling

- Importação: exceção do classificador (inclusive `Regexp::TimeoutError`) sobe dentro da transação do importador; o `ImportRun` da demanda B registra `unexpected_error` e nada muda (STRAT-22).
- Escrita de linhas: exceção do classificador desfaz a escrita; o controller devolve o erro padrão do Rails (500), sem gravação parcial (STRAT-31).
- Formulários admin: `save(context: :admin)` numa transação com a auditoria; qualquer inválido devolve 422 com erros por campo e não grava pai, filhos nem auditoria (STRAT-26).
- Correção com estratégia inexistente ou inativa: 422, nada gravado.

---

## Must never

| # | Mechanism |
| --- | --- |
| N1 | A categoria tem colunas e tabelas próprias; `Twda::Archetype`, `archetype_clan`, `archetype_label` e o filtro `archetype` exato de `Twda::DeckSearch` não são editados. Teste STRAT-04 compara rótulo e filtro antes/depois da classificação. |
| N2 | `Strategy::Classifier` só devolve estratégia pelos passos 1–5; cobertura baixa, biblioteca vazia ou nenhuma qualificada devolvem nil; o banimento é testado em `Twda::StrategyClassification` e `Deck::StrategyClassification` antes do classificador. |
| N3 | `auto_strategy_id` é coluna do upsert por `external_id` (sem linha nova); o importador não escreve em `twda_strategy_corrections` nem em `strategy_correction_audits`; `external_id` é UNIQUE na tabela de correções. |
| N4 | A correção TWDA está em `twda_strategy_corrections`, sem FK para `twda_decks` e fora de toda escrita do importador; a categoria efetiva prioriza a correção na leitura. |
| N5 | `TwdaDeckStrategiesController` exige `admin` num `prepend_before_action` antes do CSRF e de qualquer leitura. |
| N6 | Não existe constante de 60 cópias no classificador; o denominador é `library_total` e o critério é `min_points` + `ratio_threshold` + `min_coverage` lidos da configuração. |
| N7 | Toda escrita da importação ocorre na transação única de `Twda::Importer#apply`; correções e auditoria nunca são escritas pelo importador. |
| N8 | Nenhum callback, job ou migração reclassifica decks quando a configuração muda; só `Twda::Importer`, as ações `classify` e os gatilhos de escrita de linhas chamam o classificador. Teste STRAT-24 altera parâmetros e confere decks intactos. |
| N9 | `Admin::StrategiesController`, `Admin::ComboSignaturesController` e `Admin::StrategySettingsController` usam o `prepend_before_action` de admin (404 para não admin, inclusive moderator). |
| N10 | `Deck::StrategyClassification` grava `ineligible` e `auto_strategy_id = nil` quando `Legality#legal?` é falso ou alguma carta tem `banned` presente, sem chamar o classificador. |
| N12 | `DeckStrategiesController` encontra o deck só por `Current.user.decks.find` (404 para outro usuário); `Strategy::Correction` para `::Deck` só é chamada por ele. |
| N11 | A única escrita em `twda_strategy_corrections` é `Strategy::Correction`, chamada só por `TwdaDeckStrategiesController` atrás da guarda de admin. |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| --- | --- | --- | --- |
| Poda do importador apaga decks ausentes, e linhas/tags com eles | `app/models/twda/importer.rb:103` | Correção e auditoria se perderiam se dependessem de `twda_decks.id` | Correção e auditoria chaveadas por `external_id`, sem FK (N4, STRAT-12). |
| `insert_all!` pula callbacks | `app/models/deck.rb:28` | A importação de texto e a cópia TWDA ficariam sem categoria | Chamada explícita em `replace_lines!` dentro do lock; teste STRAT-27 por caminho. |
| Regex do admin pode ser cara (ReDoS) | `Strategy::Config` | Importação e escrita de linhas falhariam | Barrada na gravação: a validação `:admin` do sinal executa o padrão com o mesmo `timeout:` (0,1 s) sobre o catálogo inteiro (R6). Em execução o `timeout:` continua como rede final, com rollback. Regex compilada uma vez por operação. |
| Desempenho da importação (~4.700 decks, ~174 mil linhas) | `Twda::Importer#apply` | Importação mais lenta | `CardFacts.load` em 4 consultas para o catálogo inteiro; pontos por carta memoizados (~4,2 mil cartas × 7 sinais); custo por deck = soma linear das linhas; zero consultas por deck; resultado vai no mesmo `upsert_all`. Na S4 o executor mede uma vez a importação completa num clone descartável de `vtes_development` (`createdb -T`, guarda `current_database`, `dropdb` ao fim, como a T12 de `usability-adjustments`) e registra tempo e contagens no `## Handoff`; se passar de 2× a referência de 14,4 s (Handoff do STATE), a decisão vai ao usuário. |
| `bin/ci` roda `db:seed:replant` com catálogo vazio | `config/ci.rb` | Seed falharia se validasse cartas | Seed não usa o contexto `:admin`; `card_id` das assinaturas sem FK. |
| Cartas de Combo ausentes do catálogo de teste | `test/fixtures/files/vekn/*.csv` | Testes de assinatura sem dados | Classificador testado com `Evidence` em memória; testes de integração criam `Card` com IDs explícitos. |
| Decks TWDA existentes ficam sem categoria até a próxima importação | dados atuais | Lista e filtro `none` mostram "Sem estratégia definida" para todos até a importação | Comportamento da STRAT-06/STRAT-08 (Q24 "Próxima importação"); o admin pode importar logo após o deploy. Confirmado pela P1 ("Sem estratégia"). |
| Classificação síncrona em cada escrita de linha | `DeckCard` callbacks | Latência por linha editada | Config + fatos só das cartas do deck: ~6 consultas; aceitável para um deck (≤ ~100 linhas). |
| `DeckCard#save` só resgata `RecordNotUnique` | `app/models/deck_card.rb:13` | Nenhum | Exceção do classificador propaga e desfaz o save (desejado, STRAT-31). |

---

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Onde guardar a categoria | Colunas em `twda_decks`/`decks` + tabela de correção TWDA por `external_id` | Automática é recalculada a cada evento; correção TWDA precisa sobreviver à poda. Alternativa: tabela única `strategy_classifications` polimórfica (mais joins na lista, sem ganho). |
| Margem do Toolbox | `toolbox_margin = 0.25` aplicado como `top <= second × (1 + margem)` | Concilia o 1,25× da STRAT-03 com a faixa 0..1 da STRAT-26, com o mesmo comportamento. |
| Configuração vs. fixtures | Sem fixtures YAML de estratégia; os testes que dependem da configuração chamam o helper `reset_strategy_config!` (`test/test_helpers/strategy_config_helper.rb`) no `setup`: dentro da transação do teste, anula `auto_strategy_id`/`corrected_strategy_id` em `twda_decks` e `decks`, apaga auditorias, correções, filhos das assinaturas, assinaturas, sinais, `strategy_settings` e `strategies`, e então chama `Strategy::Seed.call` | `fixtures :all` conflitaria com o teste do seed; e o `db:seed:replant` do `bin/ci` deixa o banco de teste principal com estratégias gravadas, onde as baterias abaixo do limiar de paralelização rodam em série (review R10). A transação do teste desfaz a limpeza. |
| Grupos de alternativas | `alternative_group` em `strategy_signature_cards` | Expressa "qualquer uma das 13 Master" (STRAT-19) sem tabela extra. |
| Auditoria de configuração | Uma linha por campo alterado | "Antes/depois" relacional, sem `jsonb` (AD-003, AD-037). |
| Valores da auditoria de correção | `key` da estratégia (imutável) | Sobrevive a renomear a estratégia. |
| Ordem das opções do filtro | Por `name`, todas as estratégias (seed e criadas pelo admin, STRAT-06 com "Criar e desativar") | A spec não fixa ordem; sem coluna de posição de exibição. |
| Atores na auditoria | `actor_id` sem FK | O ID do ator sobrevive à exclusão da conta. |

> **Proposta de AD para `.specs/STATE.md`** (não gravada nesta fase; decide o orquestrador): "Correção e auditoria TWDA chaveadas por `external_id`, fora de `twda_decks`, para sobreviver à poda; I6/I7 leem a categoria só por `Twda::Deck.with_effective_strategy`."

---

## Questions

P1–P10 e R2 foram respondidas pelo usuário; as respostas estão, verbatim, em `## Answers` de cada spec (A: P1–P4, P6, P8–P10; B: P6, P8, R2; C: P5, P7). Divergência em relação à proposta anterior: P4 = "Sim" (o seed inclui `clan Malkavian antitribu`). Achados do review: `review.md`.
