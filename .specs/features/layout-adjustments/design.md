# Layout Adjustments Design

**Spec**: `.specs/features/layout-adjustments/spec.md`
**Status**: Draft

As capturas em `## Sources` da spec são vinculantes; por isso não há leitura fria (`screen_led`) e a conferência visual fica com o sub-agente de telas (`tasks.md` `## Checks`).

---

## Architecture Overview

Mudança de apresentação em Rails 8.1 + Bootstrap 5.3 + ViewComponent (AD-028, AD-032), sem gem nova e sem teste de navegador (AD-014). Todo número, contagem, filtro e ordenação que a pessoa vê é calculado em Ruby (PORO ou controller), testado por Minitest; o Stimulus fica só com o que não é regra: abrir a prévia da carta, preencher o nome pela sugestão e trocar o SVG do chip de disciplina.

```mermaid
flowchart TD
  R[GET /precons/:id ou /twda/:id ?q=&type=&view=] --> C[PreconsController / TwdaDecksController]
  C --> E[Deck::ListEntry por linha<br/>carta, quantidade, tipos]
  E --> S[Deck::ListSummary<br/>totais, médias, distribuição, filtro]
  S --> V[Components::DeckDetailComponent<br/>cabeçalho, seções, linhas]
  V --> K[Components::KrcgIconComponent<br/>SVG inline de app/assets/krcg]
  V --> P[card_preview_controller.js<br/>abre o template da prévia]
  R2[GET /collection] --> CC[CollectionsController] --> CS[Collection::Summary] --> CV[collections/show]
  R3[PATCH /collection/items/:id/quantity] --> QI[CollectionItemQuantitiesController] --> CI[CollectionItem#step_quantity]
  R4[GET /decks] --> DC[DecksController#index] --> DO[Deck::ListOverview] --> DV[decks/index]
```

Ordem de construção: renderizador de SVG e créditos primeiro (Fase 1), para que os detalhes redesenhados (Fase 2) já nasçam com os ícones; coleção e decks (Fase 3) não dependem da Fase 2.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --- | --- | --- |
| `Components::IconComponent` | `app/shared/components/icon_component.rb` | Ícones dos grupos da sidebar; acrescentar `book-half.svg`, `layers.svg`, `gear.svg` (Bootstrap Icons 1.11.3, MIT, licença já em `app/assets/icons/LICENSE-bootstrap-icons.txt`) e `inventory.svg` (desenho do handoff em `captures/menu.html`). Padrão de cache em `Concurrent::Map` reaproveitado pelo componente KRCG. |
| `Components::DeckDetailComponent` | `app/shared/components/deck_detail_component.*` | Continua o detalhe compartilhado de precon e TWDA (AD-048); ganha cabeçalho, resumos, busca e modos. |
| `Components::DisciplineChipComponent` + `discipline_chip_controller.js` | `app/shared/components/`, `app/javascript/controllers/` | Troca o glifo de fonte pelo SVG; o controller passa a alternar `hidden` entre SVGs já renderizados. |
| `CardsHelper` | `app/helpers/cards_helper.rb` | `DISCIPLINE_ICONS`/`CARD_TYPE_ICONS` dão lugar ao mapa KRCG; `CLAN_ICONS` fica (AD-054). |
| `Deck::Legality` | `app/models/deck/legality.rb` | `crypt_total`, `library_total`, `legal?` por deck no resumo de `/decks` (LAY-15). |
| `Deck::Statistics` | `app/models/deck/statistics.rb` | Regra de tipo múltiplo (cada cópia conta em cada tipo) já usada; `ListSummary` segue a mesma regra (Q17). |
| `Catalog::ResultPage`, `PaginationComponent` | `app/models/catalog/result_page.rb`, `app/shared/components/` | Paginação da coleção mantida (LAY-27). |
| `CollectionItem::QUANTITY_RANGE`, `owned_item` | `app/models/collection_item.rb`, `collection_items_controller.rb` | Limites e escopo de dono do stepper (LAY-37/41). |
| `auto_submit_controller.js` | `app/javascript/controllers/` | Envia o formulário GET de filtro dos detalhes ao mudar a pílula de tipo ou o modo. |
| `partials/table`, `BadgeComponent`, `ButtonComponent`, `CardComponent` | `app/shared/` | Tabela de `/decks` (LAY-36), badges e cartões de métrica. |

### Integration Points

| System | Integration Method |
| --- | --- |
| Arquivos KRCG (`static.krcg.org/svg/disc/inf`, `disc/sup`, `icon`) | Copiados uma vez para `app/assets/krcg/` na Fase 1 com `curl`, sem chamada em runtime (AD-054). Conferido em 2026-12-20 arquivo por arquivo (104 SVGs nas três pastas): todos os de disciplina e os 13 de tipo usam `currentColor`, nenhum contém `none`; só os quatro `*-badge.svg` de `icon/`, que não são usados, não têm `currentColor`. Os arquivos trazem prólogo `<?xml …?>` e `<!DOCTYPE …>`. |
| Imagens de carta (LAY-39) | Nenhuma no app hoje (sem `image_tag` de carta, sem coluna). Origem pendente: pergunta P1 em `## Open Decisions`. |
| Rotas | Uma rota nova: `PATCH /collection/items/:item_id/quantity` (LAY-37); atualiza `test/fixtures/files/routes_snapshot.txt`. |
| Banco | Sem migração. `decks.public` já existe com padrão `false`. |

---

## Components

### Components::KrcgIconComponent (novo)

- **Purpose**: inline de um SVG KRCG de disciplina ou tipo de carta, com acessibilidade conforme o rótulo visível.
- **Location**: `app/shared/components/krcg_icon_component.rb`; arquivos em `app/assets/krcg/disc/inf/*.svg`, `app/assets/krcg/disc/sup/*.svg`, `app/assets/krcg/icon/*.svg`, mais `app/assets/krcg/NOTICE.md` (origem e Dark Pack).
- **Interfaces**:
  - `Components::KrcgIconComponent.discipline(abbrev, level: :inferior | :superior, label: nil)` → componente ou `nil` quando não há SVG (a view mostra só o texto, LAY-38).
  - `Components::KrcgIconComponent.card_type(name, label: nil)` → componente ou `nil` (`Vampire`, `Imbued` e tipo desconhecido não têm SVG).
  - `call` → `<svg class="icon icon-krcg icon-krcg--<kind>" width=… height=…>`; sem `label`: `aria-hidden="true" focusable="false"`; com `label` (ícone sem texto visível): `role="img" aria-label="<label>"`.
- **Mapa** (constantes no componente): disciplina do catálogo → arquivo KRCG, igual à abreviação exceto `fli` → `flight`, `jud` → `jus`, `viz` → `vin` (inferido pelos nomes dos arquivos KRCG, que não trazem título; a KRCG em `data/vtes.json` usa `jud`/`viz`; confirmado visualmente pelo Check C10 — a regra literal `disc/inf/<abbrev>.svg` de LAY-38 falha para essas três); `disc/sup` não existe para `def`, `inn`, `jud`, `mar`, `red`, `ven`, `viz`, `fli` (catálogo não tem nível superior para elas; consultado em `vtes_development`), e superior sem arquivo cai no texto. Tipo → arquivo: `Master`→`master`, `Action`→`action`, `Action Modifier`→`modifier`, `Political Action`→`political`, `Ally`→`ally`, `Combat`→`combat`, `Equipment`→`equipment`, `Reaction`→`reaction`, `Reflex`→`reflex`, `Retainer`→`retainer`, `Power`→`power`, `Conviction`→`conviction`, `Event`→`event`.
- **Leitura do arquivo**: uma vez por arquivo, em cache, removendo `<?xml…?>`, `<!DOCTYPE…>` e espaço entre tags; a cópia no repositório já sai sem o prólogo. Nenhum arquivo pode conter a palavra `none` (STY-08 em `deck_suggestions_controller_test.rb:408`); o teste LAY-38 varre a pasta.
- **Reuses**: padrão de `IconComponent` (cache, `option!`).

### CardsHelper (alterado)

- **Purpose**: pontos de uso dos ícones nas views listadas em LAY-38.
- **Interfaces**:
  - `discipline_icon(abbrev, level: :inferior, label: nil)` e `card_type_icon(name, label: nil)` → delegam ao componente.
  - `card_type_with_icons(card_type_string)` → para cada tipo de `"A/B"`, SVG decorativo + nome, juntos sem repetir linha (LAY-07/38).
  - `discipline_name_icon(name)` → para views que recebem o **nome** da disciplina (`Deck::Statistics`, `style_profiles/_buckets`, `deck_suggestions/show`): resolve a abreviação por `Discipline.pluck(:name, :abbrev)` memorizado na requisição; nível inferior (requisito de biblioteca, LAY-38).
  - `card_attribute_icons`, `card_discipline_chips`, `filter_checkboxes(... icons:)`: passam a emitir SVG para disciplina/tipo; clã continua com `CLAN_ICONS` e a fonte (AD-054).
- **Remove**: `DISCIPLINE_ICONS` e `CARD_TYPE_ICONS` ficam órfãos com a troca e saem; `ankha2.otf` e seu `@font-face` também (só serviam a disciplina/tipo). `vtes-clans.otf` fica.

### Components::DisciplineChipComponent + discipline_chip_controller.js (alterado)

- O rótulo renderiza um SVG por nível oferecido (`data-discipline-chip-target="icon"`, `data-level`), só o do nível mostrado visível; o controller alterna `hidden` em vez de `textContent = dataset.glyph`. Sem JS o chip continua igual ao de hoje. A pílula somente-leitura (página da carta) mostra o SVG do nível fixo.

### Sidebar (`app/shared/partials/_sidebar.html.erb`, `_components.scss`)

- Cada `.sidebar-group` ganha `.sidebar-heading` flex com `IconComponent` 18px decorativo, o texto e `<span class="sidebar-heading-rule" aria-hidden="true">`; o `<hr>` sai. Estrutura `nav` único + `role="group"` + `aria-labelledby` mantida (Q3). Valores de LAY-01/02 em SCSS com os tokens mapeados na spec. `inventory.svg` usa `fill="transparent"` (como `log-out.svg`), nunca `none`.

### Deck::ListEntry e Deck::ListSummary (novos, PORO)

- **Purpose**: uma única regra para os números e o filtro dos detalhes de precon e TWDA (LAY-04, LAY-22, LAY-23, LAY-25).
- **Location**: `app/models/deck/list_summary.rb`.
- **Interfaces**:
  - `Deck::ListEntry = Data.define(:kind, :quantity, :card, :name, :types, :comment, :set_code)` — `kind` é `"crypt"`/`"library"` e vem de `card.kind` no precon e de `deck_card.kind` no TWDA, porque `card` é `nil` na linha TWDA não resolvida (LAY-35); `quantity` e `card` seguem o contrato de linha de `Deck::Statistics` (`card`, `quantity`); `types` vem do catálogo ou da fonte.
  - `Deck::ListSummary.new(entries)` separa por `kind` e **reutiliza `Deck::Statistics`** (`app/models/deck/statistics.rb`) nas entradas com `card`: dele vêm `crypt.total`, `capacity_min`, `capacity_max`, `capacity_average`, `clans`, `groups` e `library.types` (já com a regra de tipo múltiplo, Q17). `ListSummary` acrescenta só o que falta:
    - `crypt` → `total` (inclui linhas não resolvidas), `unique`, `unique_share`, `base_disciplines` (decisão P3).
    - `library` → `total` (inclui não resolvidas), `distinct`, `categories` (número de tipos), `distribution` (`[[tipo, cópias, percentual]]` sobre `Statistics#library.types`, mais os tipos de origem das linhas não resolvidas; ordem por cópias desc e nome), `main_focus` (primeiro da distribuição), `support` (os dois tipos seguintes ao `main_focus` na ordem da distribuição, empate pelo nome; menos de dois → só os que houver).
    - `filter(q:, type:)` → por seção: `q` casa nome (sem acento, sem caixa) ou algum tipo, em cripta e biblioteca; `type` filtra **só a biblioteca** (a cripta ignora). Vazio devolve tudo. Totais e resumos são sempre sobre o deck inteiro.
  - Linhas de cripta lidas de `Statistics` exigem `card.clans`; as de biblioteca, `card.card_types` e `card.card_discipline_requirements.discipline` nos includes.
- **Formatação**: a view formata número com `number_with_precision(separator: ",")` (vírgula decimal, LAY-04).

### Components::DeckDetailComponent (alterado)

- **Interfaces**: `new(title:, kicker:, subtitle:, badges:, summary_cards:, sections:, search:)` com slots `admin` (antes das seções) e `footer` (depois das seções); `Section` ganha `kind`, `summary` (lista de cartões; vazia = sem resumo) e `view`; `Line` passa a carregar `Deck::ListEntry` (capacidade, grupo, clã, disciplinas, tipos, código da expansão, prévia). A troca de assinatura acontece na S4 e já atualiza os três chamadores: `precons/show.html.erb`, `twda_decks/show.html.erb` (só adaptado aos argumentos novos, sem o redesenho da S6) e `test/components/previews/components/deck_detail_component_preview.rb`.
- **Seção filtrada**: uma seção que tinha linhas antes do filtro continua renderizada (título, contagem total e resumo) e, sem linhas depois do filtro, mostra “Nenhuma carta encontrada.”; só some a seção sem nenhuma linha no deck (comportamento atual).
- **Resumo por seção na TWDA**: depende da resposta do usuário (Q8 no inbox). O componente só renderiza os cartões de `Section#summary`; o precon sempre os passa; a TWDA passa `ListSummary` se a resposta for mostrar e `[]` se não. Nenhuma outra mudança depende da resposta.
- **Botões (TAI-29, `design_system_markup_test.rb:681-712`)**: todo `.btn` de ação em `main` (decks#index, decks#new, twda_decks#show e, por consistência, precons#show e collections#show) é `ButtonComponent` com `IconComponent` como primeiro filho (`svg.icon.icon-<nome>`, `aria-hidden`), sem `input[type=submit]`. Ícones declarados: filtro “Filtrar” → `search`; atalhos “Ir para Cripta/Biblioteca” → `arrow-down` (novo, Bootstrap Icons 1.11.3); “Prévia” → `eye` (novo); link “Evento” → `box-arrow-up-right` (novo); stepper → `dash-lg`/`plus-lg` (`dash-lg` novo); “Salvar” → `check-lg`; “Cancelar” → `x-lg`; “Novo deck” → `plus-lg` (atual). Pílulas de tipo/modo e rádios de visibilidade são `label.btn` de `btn-check` (fora da regra). Chips de sugestão não usam `.btn` (classe própria `.name-suggestion`). Nenhum SVG KRCG é primeiro filho de `.btn`: quando um botão ou pílula leva ícone KRCG, ele vem depois do `IconComponent` ou do texto.
- **Busca e modos**: um `form method=get` no cabeçalho com `q` (“Filtrar carta no deck...”), pílulas `type` (rádios, “Todos” + um por tipo da distribuição) e `view` (precon: `grouped`/`flat` = “Agrupada por Tipo”/“Lista Única Original”; TWDA: `tactical`/`banner` = “Lista Tática (VDB)”/“Faixas Ilustradas (VTES)”). Controller valida `view` contra a lista fixa (padrão: primeiro). Sem JS o botão de envio filtra; com JS `auto_submit` envia ao mudar pílula ou modo. Nada é persistido (Q18). Atalhos “Ir para Cripta [N]”/“Ir para Biblioteca [N]” são âncoras para os ids de seção.
- **“Faixas Ilustradas”** sem imagem de carta (Out of Scope): só o estilo de faixa com tokens.
- **Prévia (LAY-39)**: cada nome de carta resolvida tem um `<template>` com tipo, nome, capacidade, metadados, cópias e (conforme P1) a imagem com `alt` = nome; `card_preview_controller.js` (novo) o mostra em `mouseenter`/`focusin` e, em toque, por um botão “Prévia” (`aria-expanded`, `aria-controls`) que abre e fecha. O link da carta mantém o destino (LAY-05/09).

### Detalhe do precon (`precons_controller.rb`, `precons/show.html.erb`)

- `show` carrega `precon_cards: { card: [:clans, :card_types, { card_disciplines: :discipline }] }` (sem N+1), monta `ListEntry` e `ListSummary`, lê `q`/`type`/`view`.
- Cabeçalho: “Deck Pré-Construído”, “Lançamento em <data>” (`card_set.release_date`, omitido sem data), `Precon#label`, rótulo de clã (decisão P2), badges “Expansão”, “Código”, “Cripta”, “Biblioteca”.

### Detalhe TWDA (`twda_decks_controller.rb`, `twda_decks/show.html.erb`, `_strategy_admin.html.erb`)

- `DETAIL_INCLUDES` ganha `deck_cards: { card: [:clans, :card_types, { card_disciplines: :discipline }] }` (mais `printings: :card_set` só se P6 = B).
- Cabeçalho LAY-24; cartões “Evento & Data”, “Localização”, “Formato & Modalidade”, “Escala do Torneio”, “Desempenho” agrupam exatamente as linhas de hoje (`rows`) e o link “Evento” usa `event.url` com a mesma checagem `https?://` (LAY-33).
- Ordem: cabeçalho → painel admin (só `@strategy_admin`) → Cripta → Biblioteca → “Comentário do deck” (hoje o comentário vem antes das listas: muda para depois, LAY-33). Como: o painel vai no slot `admin` (renderizado antes das seções) e o comentário no slot `footer` (renderizado depois das seções); o bloco `content` atual deixa de existir.
- Painel admin: formulário, “Identificar estratégia”, “Remover” como hoje; a tabela de auditoria vai dentro de `<details>` com `<summary>Histórico</summary>`, fechado por padrão (LAY-26), sem JS.
- Linhas: cripta com capacidade, grupo, clã e disciplinas (SVG); biblioteca agrupada por tipo com contagem e percentual do grupo; linha híbrida aparece uma vez por grupo de cada tipo no modo agrupado, sem somar duas vezes o total (LAY-25); código da expansão conforme P6 (o TWDA não guarda a impressão; pela recomendação, omitido).

### Collection::Summary (novo, PORO)

- **Location**: `app/models/collection/summary.rb`.
- **Interface**: `Collection::Summary.new(user)` → `total_copies`, `crypt_copies`, `library_copies`, `crypt_share`, `library_share`, `sets` (edições distintas), `unique_cards`; uma consulta agregada sobre `user.collection_items` com `printings`/`cards`, nunca sobre a página (LAY-40).

### Coleção (`collections/show.html.erb`, `collection_items/edit.html.erb`)

- Cabeçalho LAY-10 com badge de total e ações sempre visíveis; vazio LAY-11/28 sem o texto de compatibilidade VDB/Lackey; grade `row-cols-1 row-cols-lg-2` de `CardComponent` por item com carta, expansão, quantidade com stepper, condição, idioma, grupo/avançada, “Editar” e “Remover” (`turbo_confirm` atual), mais total/página/paginação (LAY-27).

### Stepper de quantidade (novo)

- **Rota**: `resource :quantity, only: :update, controller: "collection_item_quantities"` dentro de `resources :items` → `PATCH /collection/items/:item_id/quantity`, parâmetro `step` ∈ {`-1`, `1`} e `page` para voltar à mesma página.
- **Controller** `CollectionItemQuantitiesController#update`: `Current.user.collection_items.find(params[:item_id])` (outro dono → 404 sem dados, LAY-41); `step` fora de {-1, 1} → 422.
- **Modelo** `CollectionItem#step_quantity(step)` → `true` se gravou; um `UPDATE … SET quantity = quantity + :step WHERE id = :id AND quantity + :step BETWEEN 1 AND 9999` (atômico, sem corrida entre dois cliques); `false` deixa a quantidade intacta.
- Sucesso: redirect para `collection_path(page:)` com aviso; falha: redirect com `alert` associado ao item (“A quantidade mínima é 1.” ou máximo), sem aviso de sucesso (LAY-37). O “−” vem `disabled` quando a quantidade é 1, mas o servidor é a guarda.

### Deck::ListOverview (novo, PORO)

- **Location**: `app/models/deck/list_overview.rb`.
- **Interface**: `Deck::ListOverview.new(decks)` → `total`, `public_count`, `crypt_average`, `library_average` (média só entre decks com ao menos uma carta naquela seção, `nil` quando nenhum, Q25), `legal_count`; usa `Deck::Legality` por deck sobre os `deck_cards` já carregados em `index`.
- View: “Total de decks” + “Públicos N”; “Cripta média” + “Mín. 12” (`Deck::Legality::CRYPT_MIN`); “Biblioteca média”; “Legalidade” “N de M legais” ou “Nenhum deck”. Média `nil` mostra “—”, nunca 0 (LAY-16). Tabela atual e “Meu estilo” sem mudança (LAY-36).

### Novo deck (`decks/new.html.erb`, `decks/_form.html.erb`, `decks_controller.rb`)

- `deck_params` passa a `params.expect(deck: %i[name public])`; `Current.user.decks.build` continua a única origem do dono.
- `_form` é compartilhado com a edição: a edição mantém o checkbox `public` atual; só `new` (`deck.new_record?`) mostra os rádios “Privado” (marcado se `public` falso) / “Público” com as descrições, as sugestões e “Salvar”/“Cancelar” (`decks_path`).
- Sugestões: quatro `<button type="button">` com `data-action="name-suggestion#fill"`; `name_suggestion_controller.js` (novo) copia o texto para o campo Nome e foca; nunca envia o formulário (LAY-29).

### Créditos (`app/shared/partials/_legal.html.erb`, `config/locales/pt-BR.yml`)

- `icons_notice` passa a: SVGs de disciplinas e tipos de carta da KRCG (static.krcg.org), copiados localmente, sob o acordo Dark Pack; ícones de clã pela fonte KRCG. Link Dark Pack, `fan_notice` e `copyright` intactos (LAY-42).

---

## Data Models

Sem tabela nova nem migração. Estruturas em memória: `Deck::ListEntry`, `Deck::ListSummary` (crypt/library como `Data`), `Collection::Summary`, `Deck::ListOverview`.

---

## Error Handling

- Detalhes: `view` fora da lista cai no padrão; `type` desconhecido deixa a biblioteca vazia com “Nenhuma carta encontrada.” (a seção continua); `q` só é lido como texto (sem SQL, o filtro é em memória sobre ≤ 90 linhas).
- Stepper: dono antes de tudo (404); `step` inválido 422 antes de qualquer escrita; a escrita é um único `UPDATE` condicional.
- Novo deck: erro de validação re-renderiza `new` com 422, nome e visibilidade escolhidos (LAY-18/21).

---

## Must never

| # | Mechanism |
| --- | --- |
| N1 | As views da coleção só leem; `Collection::Summary` é consulta agregada sem escrita; a única escrita nova é `CollectionItem#step_quantity`, um `UPDATE` condicional preso ao item do dono e a `1..9999`; `Collection::CsvImport::HEADERS`, `CsvExport` e o fluxo de importação não mudam, guardados por `collection_csv_round_trip_test.rb` e pelos testes LAY-12/37/41. |
| N2 | `DecksController#create` constrói só por `Current.user.decks` e `deck_params` permite apenas `name` e `public` (nunca `user_id`); `decks.public` tem padrão `false`; leitura continua por `Deck.visible_to` e `owned_deck`. Testes LAY-18/20 enviam `user_id` alheio e conferem dono e privacidade. |
| N3 | O painel continua renderizado só sob `@strategy_admin = Current.user&.role?(:admin)` em `twda_decks/show`; o `<details>` do histórico só existe dentro dele; as rotas de correção mantêm sua autorização. Testes LAY-08/26 com admin, usuário comum e visitante. |

---

## Open Decisions

Não decididas pelo Arquiteto; registradas no inbox da orquestração. As fatias afetadas estão marcadas em `tasks.md`.

| # | Questão | Opções | Recomendação |
| --- | --- | --- | --- |
| P1 | Origem da imagem da prévia (LAY-39). O app não tem imagem de carta; a spec diz `External behavior: None` e AD-054 proíbe hotlink só para SVG. | A) `https://static.krcg.org/card/<nome>.jpg` em runtime, nome calculado em Ruby (artigo final “, The” vai para a frente; transliteração ł/ø; NFKD; minúsculas; só `[a-z0-9]`; cripta + `g<grupo>` quando não ANY + `adv`), `loading="lazy"`, `alt` = nome; exige emenda da spec em `## External behavior` e uma linha em `_legal` (o `fan_notice` já credita imagens à KRCG). Conferido contra `static.krcg.org/data/vtes.json`: 4.212 de 4.212 cartas do catálogo acertam. B) Copiar ~4.200 JPG (~80 KB cada, ~340 MB) para o repositório. C) Prévia sem imagem (contraria LAY-39 e Q19). | A |
| P2 | Rótulo de clã do precon (“Brujah antitribu”), sem coluna de origem. | A) O clã de todas as cartas da cripta; omitido se houver mais de um. B) Clã com mais da metade das cópias da cripta; omitido sem maioria. C) Todos os clãs distintos, por cópias. | B |
| P3 | “Disciplinas Base” da cripta (LAY-22), sem regra na spec. | A) Disciplinas presentes em ao menos metade das cópias da cripta (qualquer nível), por frequência. B) As três mais frequentes. C) Todas, por frequência. | A |
| P4 | `twda_decks/index.html.erb` (LAY-38) mostra disciplina num `<select>` nativo; `<option>` não aceita SVG. | A) Select continua texto; os SVGs entram na coluna “Arquétipo” (ícone de cada disciplina de `archetype_disciplines`, decorativo, ao lado do rótulo atual). B) Trocar o select por pílulas de rádio com ícone (muda o controle de filtro). C) Excluir o índice de LAY-38. | A |
| P5 | Tamanho: 42 requisitos em 16 fatias passam de uma janela de executor. | A) Três fases sequenciais, cada uma uma janela (1: ícones, créditos e sidebar; 2: detalhes de precon e TWDA; 3: coleção e decks), mesma spec e `tasks.md`. B) Dividir em três features com specs próprias. | A |
| P6 | Código da expansão nas linhas de biblioteca TWDA (LAY-25 “quando disponível”); o TWDA não guarda a impressão usada. | A) Omitir sempre no TWDA (sem dado de origem, AD-053/LAY-05). B) Mostrar quando a carta tem uma única impressão no catálogo (inferência). | A |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| --- | --- | --- | --- |
| Testes atuais afirmam o glifo da fonte | `test/controllers/cards_controller_test.rb:222`, `:706`; `test/components/discipline_chip_component_test.rb:37`, `:73`; `test/integration/design_system_markup_test.rb:614`; `test/controllers/cards_controller_test.rb:689-690` (glifo Ankha `"4"` de Combat no cartão Tipo) | A troca para SVG quebra essas asserções; `check_commit.py` recusa perda de asserção | S2 reescreve cada uma no lugar para afirmar o SVG (mesmo número de asserções ou mais; em `:689-690`, o SVG `combat` com `aria-hidden`), por exigência de LAY-38/AD-054. As asserções de clã (`cards_controller_test.rb:704`, `design_system_markup_test.rb:613`, `cards_helper_test.rb:19`) ficam intactas: clã continua na fonte. |
| Palavra `none` proibida no corpo autenticado | `test/controllers/deck_suggestions_controller_test.rb:408` | SVG com `fill="none"` na sidebar quebra STY-08 em toda página logada | `inventory.svg` com `fill="transparent"`; teste LAY-38 varre `app/assets/krcg` e `app/assets/icons` atrás de `none`. |
| Nomes KRCG divergentes | `fli`/`jud`/`viz` no catálogo × `flight`/`jus`/`vin` na KRCG | Ícone errado ou ausente para Flight, Judgment e Vision | Mapa explícito no componente; S1 confere visualmente as três (Check C10). |
| N+1 nos detalhes | `precons_controller.rb:17`, `twda_decks_controller.rb:10` | Capacidade, clã, disciplinas e impressões por linha | Includes ampliados (Components); teste de consultas não exigido, medir no walk. |
| `_form` compartilhado entre novo e edição | `app/views/decks/_form.html.erb:14` | Rádios novos poderiam mudar a edição | Ramo por `deck.new_record?`; teste de edição existente continua no gate de S15/S16. |
| Comentário TWDA hoje antes das listas | `app/views/twda_decks/show.html.erb:64` | LAY-33 exige depois | S6 move e testa a ordem. |
| Prévia, sugestão e chip dependem de JS sem teste (AD-014) | `card_preview_controller.js`, `name_suggestion_controller.js`, `discipline_chip_controller.js` | Comportamento só verificado manualmente | Dados e marcação testados no servidor; comportamento em `## Checks` com walk. |
| Regra TAI-29 de botões com ícone | `test/integration/design_system_markup_test.rb:681-712` | Botão novo sem `IconComponent` como primeiro filho quebra o tour de ícones | Ícone declarado por botão em DeckDetailComponent/“Botões”; S4, S6, S9, S12, S14–S16 rodam o teste. |
| Hotlink de imagem (se P1 = A) | — | Sem rede a prévia fica sem imagem | `alt` com o nome e atributos em texto continuam (LAY-39). |
| `ankha2.otf` órfã | `app/assets/stylesheets/_icons.scss:2`, `_components.scss:512` (`.icon--discipline`) | Fonte servida sem uso | Removida com o mapa de glifos em S2 (órfão criado por esta mudança). |

---

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Busca, pílulas de tipo e modos | Parâmetros GET (`q`, `type`, `view`) tratados no servidor; `auto_submit` só envia | Filtrar é regra (skill, regra 7): fica testável por controller e funciona sem JS; URL não é preferência persistida (Q18). |
| SVG inline | Ler o arquivo e inserir no HTML, não `<img>` | Os SVGs KRCG usam `currentColor`; só inline segue o tema e os tokens. |
| Tipos múltiplos | Cada cópia conta em cada tipo nos gráficos e pílulas, uma linha por carta | Q17; mesma regra de `Deck::Statistics`. |
| Histórico TWDA recolhido | `<details>` nativo | Q26 sem JS, testável no HTML. |
| Stepper | Rota própria com `step` relativo e `UPDATE` condicional | Dois cliques concorrentes não gravam valor fora de `1..9999` (LAY-37). |
