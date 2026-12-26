# sources-provenance Design

**Spec**: `.specs/features/sources-provenance/spec.md`
**Status**: Approved
**Reviewed**: review.md

Herda `.specs/features/vtes-intelligence/design.md` (AD-035, AD-036, AD-041, AD-044). Aqui só o que aquele design não fixa.

## Architecture Overview

```mermaid
graph TD
  R[recurring.yml produção] --> J[Sources::SyncJob]
  J --> D[Sources::Downloader]
  U[upload admin] --> IJ[Twda::ImportJob]
  K[rake catalog:import / twda:import / sources:import_krcg_cards] --> T[ImportRun.track]
  J --> T
  IJ --> T
  T --> C[Catalog::Importer]
  T --> V[Sources::KrcgCardsImporter]
  T --> W[Twda::Importer]
  J --> I[Catalog::CardImageDownload]
```

Os importadores não gravam execução; quem os chama grava. Um só caminho de registro: `ImportRun`.

## Code Reuse Analysis

| Component | Location | How to Use |
| --- | --- | --- |
| Transação + `LOCK_KEY` | `app/models/catalog/importer.rb` | Os três importadores usam a mesma trava |
| Leitor com erros acumulados | `app/models/twda/source.rb` | Molde do leitor do `vtes.json` |
| Execuções e reaper | `app/models/import_run.rb` | Estendido com fonte, gatilho, hash, `skipped` |
| Download de imagens | `app/models/catalog/card_image_download.rb` | Chamado pelo job; já pula as existentes |

## Components

### Source
- **Location**: `app/models/source.rb`, tabela `sources`.
- `Source::REGISTRY` (slug → name, url, source_type, reliability_level, license, attribution) e `Source.fetch(slug)` = `find_or_create_by!`.

| slug | name | url | source_type | licença |
| --- | --- | --- | --- | --- |
| `vekn_cards` | VEKN, lista oficial de cartas | `https://www.vekn.net/images/stories/downloads/vtescsv_utf8.zip` | `card_data` | Dark Pack (Paradox Interactive) |
| `krcg_vtes` | KRCG, rulings e traduções | `https://static.krcg.org/data/vtes.json` | `rulings` | Dark Pack (conteúdo); termos da compilação não verificados |
| `krcg_twda` | KRCG, Tournament Winning Deck Archive | `https://static.krcg.org/data/twda.json` | `tournament_decks` | Dark Pack (conteúdo); termos da compilação não verificados |

  Atribuição de `vekn_cards`: o aviso Paradox do `NOTICE.md` das imagens. Das duas KRCG: o mesmo aviso mais "Compilação: KRCG (static.krcg.org)". Sem seed nem data migration: serve banco novo, existente e de teste.
- Fontes: `vekn_cards` L1, `krcg_vtes` L2, `krcg_twda` L3. Níveis de `vtes-intelligence/proposta.md`.

### Proveniência e versões
- `Sources::Provenance.digest(hash)`: SHA-256 do `JSON.generate` do hash com chaves ordenadas.
- `card_versions`: `card_id`, `source_id`, `external_id`, `content_hash`, `collected_at`, `language` (`en`), `version` (inteiro por carta), `name`, `aka`, `card_type`, `text`, `flavor_text`, `current`; índice único parcial `(card_id) WHERE current`. O hash cobre exatamente essas cinco colunas de conteúdo.
- `card_rulings` (`card_id`, `source_id`, `external_id`, `content_hash`, `collected_at`, `language`, `version`, `group_name`, `text`, `current`) e `card_ruling_references` (`card_ruling_id`, `label`, `url`, `position`). O `vtes.json` não dá ID ao ruling e `group` repete ou vem vazio: identidade = (carta, hash de grupo + texto + referências). Texto alterado = antigo não corrente + linha nova. Índice único parcial `(card_id, content_hash) WHERE current`. `external_id` = `"<id VEKN>:<content_hash>"`, `version` = 1; `KrcgCards.read` descarta rulings idênticos da mesma carta.
- `card_translations` (`card_id`, `language` fr|es, `source_id`, `external_id`, `content_hash`, `collected_at`, `version`, `name`, `text`, `flavor_text`, `current`); único parcial `(card_id, language) WHERE current`.
- `printings` e `twda_decks` ganham `source_id`, `external_id`, `content_hash`, `collected_at`, `language`, `version` (incrementa quando o hash muda), sem histórico. `external_id` de printing = `"<id VEKN>:<sigla>"`; `twda_decks` já tem `external_id`.
- Linhas antigas sem `card_versions`: antes do `upsert_cards`, na mesma transação, o `Catalog::Importer` grava a versão 1 a partir das colunas atuais (`collected_at = cards.updated_at`). Assim a primeira importação não sobrescreve texto sem guardá-lo.

### Catalog::Importer
- `cards.retired_at`, `printings.retired_at`; `Card.active` e `Printing.active` = `retired_at IS NULL`.
- Ausente recebe `retired_at` (mantém o primeiro valor); presente volta a nulo.
- `replace_card_joins` apaga só das cartas do dataset; segmentos só das impressões do dataset.
- `prune_lookups` apaga só o que está fora do dataset e sem nenhuma referência.
- Guarda SRC-17, dentro da trava e antes de escrever: (IDs ativos ausentes do arquivo / IDs ativos) > `config.x.sources.max_card_drop` (0.01) rejeita com `:too_many_cards_missing` e as duas contagens. Exatamente 1% passa.
- Saem `PRUNE_BLOCKERS`, o `rescue InvalidForeignKey` e as chaves `card_in_deck`/`printing_in_collection`.

### Leitura de cartas retiradas
- Excluem: `CardSearch`, filtros de impressão e `FilterOptions` (só ativas), `Deck::Suggestions#relation` e `allowed_groups`.
- Não excluem: `CardReference` e `Collection::PrintingReference` (nos dois a ativa vence a homônima retirada), `kinds` da TWDA, `CardFacts`, legalidade, validação de sinal.
- Não há geração de decks no código; a futura usa `Card.active`.

### Marca de retirada
- `Components::BadgeComponent` com o rótulo "Retirada" (chave `cards.retired`), na linha do deck, no item da coleção, nas prévias de importação (texto e CSV) e no cabeçalho e impressões da página da carta. Impressão retirada de carta ativa leva a mesma marca na impressão. Listas TWDA e precon não marcam.

### Sources::KrcgCards e KrcgCardsImporter
- `KrcgCards.read(path) → Result(success, cards, errors, warnings)`; cada carta: `id`, `rulings`, `translations`. JSON inválido ou estrutura errada rejeita tudo.
- `KrcgCardsImporter.new(path).call → Sources::ImportResult`: trava, guarda SRC-17 sobre os IDs, ID fora do catálogo vira aviso, versiona e retira (SRC-16: `current = false`).

### Sinais (#29)
- `Strategy::SignalTimeout < StandardError` com `signal_name` (`"<estratégia>: <padrão>"`), levantado por `Matcher#match?`.
- TWDA: no primeiro timeout, o sinal sai da `Config` inteira, o cache de pontos é limpo, os decks são reclassificados do início e há um aviso por sinal. Resultado consistente e no máximo um timeout por sinal ruim.
- Deck do usuário: a exceção propaga e a transação desfaz a escrita. `ApplicationController` faz `rescue_from`, loga o nome do sinal e redireciona com alerta para o destino que a ação define em `signal_timeout_path`: página do deck (`deck_cards#update/destroy`, `deck_imports`, `deck_strategies`), página da carta (`deck_cards#create`), página do deck TWDA (`twda_deck_copies`, `twda_deck_strategies`).

### ImportRun
- Migration: `user_id` e `file_token` anuláveis; `source_id` anulável (execuções antigas); `trigger` (`upload`|`cli`|`scheduled`, default `upload`); `file_hash`; status `skipped` (entra no CHECK de `finished_at`).
- `ImportRun.track(source:, trigger:, path:, user: nil) { result } → run`: só CLI e job. Cria `running` com o SHA-256, fecha com `finish!(result)`; exceção fecha como `failed` e relança.
- `ImportRun.record!(source:, trigger:, status:, message:, file_hash: nil) → run`: execução já terminada, sem arquivo, para download que falhou (SRC-11) e `skipped`.
- Upload admin: `submit` grava `krcg_twda` e o hash na execução `queued` que já cria; o job não usa `track`.
- Todo resultado responde `success?`, `counts` e `full_messages`; `Catalog::ImportResult` e `Sources::ImportResult` ganham `full_messages`.
- Sem `file_token`, `delete_file` não faz nada, então `finish!`, `fail!` e o reaper servem às execuções sem arquivo.
- `admin/twda_imports` lista todas as execuções com fonte e origem (envio, linha de comando, agendada); sem usuário mostra "Sistema".

### Sources::Downloader e SyncJob
- `Sources::Downloader#fetch(url) → Tempfile | raise Sources::DownloadError`: Net::HTTP só HTTPS, open/read timeout 30 s, prazo total 120 s, limite 100 MB, qualquer status ≠ 200 (inclusive redirect) é falha.
- `FakeDownloader` em `test/test_helpers/`; `config.x.sources.downloader` injeta.
- `SyncJob#perform`: VEKN → `vtes.json` → `twda.json`; uma `ImportRun` por fonte; falha de uma não impede as seguintes. Hash igual ao da última execução `succeeded` da fonte grava `skipped`.
- SRC-20: a TWDA e o `vtes.json` reimportam com hash igual quando existe execução `succeeded` de `vekn_cards` terminada depois do início da última `succeeded` da própria fonte. Deriva do banco, então uma TWDA que falhou é refeita no dia seguinte.
- Imagens: em toda execução, depois das importações, `CardImageDownload.new.call(Card.active)`; falhas viram avisos na execução `vekn_cards`, gravados depois, sem mudar o status. `public/card-images` não está em volume, então o job repõe o que o deploy apagou.
- `CardImage.listing`: cache invalidado pelo mtime do diretório (job e Puma são processos separados).
- Agendamento em `config/recurring.yml`, bloco `production:`: `"0 3 * * * America/Sao_Paulo"`.
- `Twda::Importer`, guarda SRC-15 dentro da trava: (publicados − no arquivo) / publicados > `config.x.sources.twda_max_deck_drop` (0.01) rejeita com as duas contagens.
- `config/environments/test.rb` põe os dois limites em 1.0 (fixtures têm 8 decks e 12 cartas); os testes de SRC-15 e SRC-17 usam 0.01.

### Página da carta
- Seção "Arbitragens" com texto, fonte (nome e nível) e links das referências só `http(s)`; omitida sem dados (AD-045).
- Link para `https://vdb.im/cards/<id>` (rota `cards/:id` do VDB, `frontend/src/router.jsx`).

### Bug #34
- Validação de faixa de 4 bytes nos campos inteiros do formulário de estratégia, antes de gravar e de auditar.

## Must never

| # | Mechanism |
| --- | --- |
| N5 | Nenhum importador faz `delete`/`update` de conteúdo em `card_versions`, `card_rulings`, `card_translations`: só `insert` e `current = false`. FKs para `cards` sem cascade. Versão 1 gravada antes do primeiro `upsert_cards`. Falha de sincronização não abre transação de escrita. |

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
| --- | --- | --- | --- |
| Testes provam a poda | `test/models/catalog/importer_test.rb` | Contradizem SRC-04 | Reescritos para retirada, com aval do dono |
| TWDA classifica antes de escrever, sob a trava | `app/models/twda/importer.rb:35` | Sinal ruim prende a trava | Sinal descartado no primeiro timeout |
| `public/card-images` some no deploy | `config/deploy.yml` | Cartas novas sem imagem até a próxima sincronização | Job repõe as faltantes todo dia |

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Runtime acessa a KRCG na sincronização | AD-062, supera em parte a AD-055 | Resposta P8 A |
| Sem gem | Net::HTTP e Digest | Pedido do dono |
