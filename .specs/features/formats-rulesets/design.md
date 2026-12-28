# I2 formats-rulesets Design

**Spec**: `.specs/features/formats-rulesets/spec.md`
**Status**: Approved
**Reviewed**: review.md

---

## Architecture Overview

Limites de formato vêm de arquivos versionados (`db/rulesets/*.yml`). A banlist vem da coluna `Banned` do CSV VEKN e vive em tabelas. As duas têm versão própria; a validação grava o par usado. `Deck::Validation` é a única regra de legalidade; `Deck::Legality` é a fachada das telas.

```mermaid
flowchart TD
    Y[db/rulesets/*.yml] -->|Format::RulesetLoader: seed e migration| R[(formats, rulesets)]
    Z[ZIP VEKN] -->|Catalog::Importer, mesma transação| S[Banlist::Sync] --> B[(banlists, banlist_entries)]
    R --> V[Deck::Validation]
    B --> V
    V --> L[Deck::Legality] --> T[página, lista, prévia, sugestões]
    B --> C[estratégia do deck, TWDA, página da carta, filtro]
    R -->|versão nova| X[Deck::Reclassification]
    S -->|versão nova| X
```

---

## Code Reuse Analysis

| Component | Location | How to Use |
| --- | --- | --- |
| Importação atômica sob advisory lock | `app/models/catalog/importer.rb` (`apply`) | `Banlist::Sync` roda dentro da transação |
| Recusa de arquivo suspeito | `Catalog::Importer#missing_cards_error` | Mesmo padrão para FMT-34 |
| Erros e avisos de importação | `Catalog::ImportResult`, `ImportError`, `ImportRun.track` | FMT-22, FMT-34, FMT-35 |
| Regra de grupos | `Deck::Legality.groups_legal?` | Ganha o `span` por parâmetro |
| Seed + migration de dados | `db/seeds.rb`, `db/migrate/20261219120300_seed_strategies.rb` | Mesmo padrão para rulesets |
| Busca por 404 do dono | `DecksController#owned_deck` | FMT-21 |

---

## Components

### Banlist, Banlist::Entry
- **Purpose**: única fonte de cartas banidas.
- **Interfaces**: `Banlist.current → Banlist | nil`; `Banlist.current! → Banlist` (levanta `Banlist::NotLoaded`); `#active_years → { card_id => banned_year }` (entradas sem `lifted_year`); `#banned_in?(card_id, event_year)` (FMT-24).

### Banlist::Sync
- **Interfaces**: `Banlist::Sync.check(years) → ImportError | nil` não escreve nada: recusa o CSV que não marca carta alguma havendo bans ativos (FMT-34). `Banlist::Sync.apply(years, present_card_ids, source_url:, today:) → Change(banned: [card_id], lifted: [card_id]) | nil` (nil = nada mudou, FMT-36).
- Sem banlist corrente, `apply` cria a versão 1, mesmo vazia: toda importação bem-sucedida deixa uma banlist.
- Versão nova copia todas as entradas e vira corrente; a anterior não é alterada (FMT-32). Carta presente no CSV sem `Banned`: `lifted_year = today.year` (FMT-33). Carta ausente do CSV: entrada segue ativa. Ano diferente numa entrada ativa: a cópia troca `banned_year`, sem liberação (correção da fonte). Par `(carta, ano)` já liberado que volta: a cópia limpa `lifted_year`. Ano diferente após liberação: entrada nova.
- **Ordem no importer**: `check` junto de `missing_cards_error`, antes de qualquer escrita; `apply` depois de `upsert_cards`; reclassificação depois de `replace_card_joins`. `DatasetBuilder` recusa `Banned` que não seja `\A\d{4}\z` (FMT-35) e expõe `dataset.bans`.
- A mudança vai ao registro da execução como aviso `ImportError(key: :banlist_changed, value: "<banidas>; <liberadas>")`, com os nomes (FMT-22).

### Format, Format::Ruleset, Format::RulesetLoader
- **Interfaces**: `Format.default`; `Format#current_ruleset → Format::Ruleset | nil`; `Format::RulesetLoader.call(dir = Rails.root.join("db/rulesets")) → [Format]` com versão corrente nova. Idempotente por `(format, version)` (FMT-14). Conteúdo diferente numa versão já gravada levanta erro e nada é escrito (FMT-15). A maior `version` (inteiro) do arquivo vira corrente. Um arquivo por formato, com lista `versions`.
- Roda em `db/seeds.rb`, na migration das tabelas e a cada deploy: tarefa `bin/rails rulesets:load`, chamada em `bin/docker-entrypoint` depois do `db:prepare`, porque o `db:prepare` só semeia banco novo (FMT-15, FMT-30).
- O formato padrão é a chave `default: true` do arquivo, não um slug no código (FMT-30).

### Deck::Validation
- **Interfaces**: `Deck::Validation.new(lines, ruleset:, banlist:).call → Result(valid, errors, warnings, ruleset_version, banlist_version, validated_at)` (FMT-03). `errors` é lista de `Issue(key, params)`; o texto pt-BR sai em `#message`. `lines` responde a `card` e `quantity`; `card` nil vira erro de carta inexistente, com o texto digitado. A prévia de importação passa também as linhas `card_not_found` (card nil e o nome), que hoje `preview_lines` descarta (FMT-04). Sem `ruleset` ou sem `banlist`: `valid: false`, erro `:not_validated` (FMT-13). `warnings` recebe `:outdated` quando o chamador informa o par gravado (`recorded:`).

### Deck::Legality (fachada)
- **Interfaces**: `Deck::Legality.new(lines, format: nil, banlist: Banlist.current)`; `format` nil usa `Format.default`. Mantém `legal?`, `violations`, `messages`, `crypt_total`, `library_total`, `crypt_groups`; ganha `ruleset`, `crypt_min`, `library_range`, `validated?`.
- Os três números da lista e do gráfico (`decks/index.html.erb`, `decks/_statistics.html.erb`) e o span das sugestões (`Deck::Suggestions`) saem do ruleset (FMT-01, FMT-12).

### Registro da validação
- `Deck#record_validation!` grava `validated_ruleset_id`, `validated_banlist_id`, `validated_at` com `update_columns`, sob o lock do deck.
- Chamado por `Deck#replace_lines!` e callbacks de `DeckCard`; a troca de formato grava o registro e reclassifica sob o mesmo lock (FMT-17, FMT-12).
- `decks.format_id` é permitido em create e update; `Deck` valida que o formato existe e tem ruleset corrente, com erro no formulário (422).
- Chamado ainda por `DeckValidationsController#create` (`POST /decks/:deck_id/validation`, FMT-18, FMT-21). Reclassificação em massa não grava registro, senão o aviso nunca apareceria (FMT-06).
- Desatualizada = há registro e (`ruleset` corrente do formato ≠ gravado ou `banlist` corrente ≠ gravada).

### Deck::Reclassification
- **Interfaces**: `Deck::Reclassification.call(scope = Deck.all) → [sinais que excederam o tempo]. Uma banlist nova também reclassifica todos os decks TWDA (`Twda::StrategyClassification.reclassify_all!`); uma migration final reclassifica os decks uma vez no deploy`. Chama `reclassify_strategy!` por deck, sob lock. `Strategy::SignalTimeout` num deck o deixa como estava e vira aviso, como no importer da TWDA, sem desfazer a operação.
- Chamado pelo loader (decks dos formatos com versão nova; o padrão inclui decks sem formato), pelo importer quando a banlist muda (todos) e, sem mudança de banlist, para os decks com carta que a importação retirou ou reativou (FMT-26, FMT-27).

### Consumidores da banlist
- `Deck::StrategyClassification`: `Banlist.current!` (FMT-28); elegível = `Deck::Legality` legal, que já cobre banida e retirada (FMT-23, FMT-26). `problems` mantém a frase agregada de banidas.
- `Twda::StrategyClassification`: recebe a banlist; `Twda::Importer` devolve falha `:banlist_missing` sem gravar nada quando não há banlist (FMT-28).
- Página da carta (`cards_helper.rb`) e filtro "banned" (`Catalog::Search`, `Catalog::FilterOptions`): leem `Banlist.current` (FMT-25).

### Remoção (última fatia)
- Migration: compara cada `cards.banned` com a entrada ativa de mesmo ano na banlist corrente; divergência levanta e a transação desfaz (FMT-31). Depois apaga as linhas `trait = banned` de `card_attributes` e a coluna. `DatasetBuilder`, `AttributeClassifier` e `Strategy::CardFacts` deixam de ler ou gravar o campo (FMT-29).

---

## Data Models

| Tabela | Colunas | Restrições |
| --- | --- | --- |
| `formats` | `slug`, `name`, `default` | `slug` único; índice parcial único em `default` |
| `rulesets` | `format_id`, `version` (inteiro), `effective_on`, `source_url`, `crypt_min`, `library_min`, `library_max`, `crypt_group_span` (nulo = sem limite), `current` | único `(format_id, version)`; parcial único `format_id WHERE current` |
| `banlists` | `version` (inteiro), `effective_on` (data da importação ou da migration), `source_url` (URL da fonte `vekn_cards`, nula permitida), `current` | `version` único; parcial único `WHERE current` |
| `banlist_entries` | `banlist_id`, `card_id`, `banned_year`, `lifted_year` | único `(banlist_id, card_id, banned_year)`; FK `card_id` `restrict` |
| `decks` | + `format_id`, `validated_ruleset_id`, `validated_banlist_id`, `validated_at` | FKs `restrict`; todas nulas para decks existentes |

A migration das tabelas cria a banlist v1 a partir de `cards.banned` quando há carta banida (FMT-37) e carrega os rulesets.

Testes: fixtures `formats.yml`, `rulesets.yml`, `banlists.yml` (v1 vazia), para nenhum teste existente rodar sem ruleset.

---

## Error Handling

- Importação recusada (FMT-34, FMT-35) segue o caminho de `ImportResult.failure`: nada é escrito.
- Outra falha na reclassificação dentro da importação ou do loader desfaz a transação; timeout de sinal não (ver Deck::Reclassification).

---

## Must never

| # | Mechanism |
| --- | --- |
| N1 | `Deck::Validation` devolve `valid: false` sem ruleset ou banlist; toda tela lê `legal?` dela |
| N2 | Erros de carta banida e retirada na mesma validação |
| N3 | O loader só insere; versão existente com conteúdo diferente levanta. `Banlist::Sync` só insere versões |
| N4 | `Current.user.decks.find` nas ações de revalidar e editar |

---

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
| --- | --- | --- | --- |
| Reclassificar todos os decks dentro da importação alonga a transação | `catalog/importer.rb` | Lock mais longo | Só quando a banlist muda |
| `Deck::Legality` é construída por deck na lista | `deck/list_overview.rb` | N+1 de ruleset e banlist | Carregar uma vez e passar por parâmetro |
| Testes existentes gravam `cards.banned` direto | `test/` | Passam a não banir nada | Helper `ban!(card, year)`; asserções mantidas |

---

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Versões de ruleset e banlist | Independentes; deck grava as duas | Ban nova não exige editar arquivo |
| Rulesets em arquivo | Um YAML por formato, com lista de versões | Formato novo entra só com dados (FMT-30) |
| Carta liberada | `lifted_year` = ano da importação | O CSV não informa o ano |

AD-067 registra em `.specs/STATE.md` a banlist única alimentada pelo CSV.
