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
| Imagens de carta (LAY-39, LAY-44, LAY-45) | Nenhuma no app hoje. B1 = B: copiadas uma vez de `static.krcg.org/card/` para `public/card-images/` pela tarefa `catalog:card_images`; runtime só lê arquivos locais. Ver “Imagens das cartas” e AD-055. |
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
    - `crypt` → `total` (inclui linhas não resolvidas), `unique`, `unique_share`, `clans` de `Statistics` (todos, por cópias — Q3 = C), `base_disciplines` (as três disciplinas mais frequentes por cópias, qualquer nível, empate pela abreviação — Q4 = B).
    - `library` → `total` (inclui não resolvidas), `distinct`, `categories` (número de tipos), `distribution` (`[[tipo, cópias, percentual]]` sobre `Statistics#library.types`, mais os tipos de origem das linhas não resolvidas; ordem por cópias desc e nome), `main_focus` (primeiro da distribuição), `support` (os dois tipos seguintes ao `main_focus` na ordem da distribuição, empate pelo nome; menos de dois → só os que houver).
    - `filter(q:, type:)` → por seção: `q` casa nome (sem acento, sem caixa) ou algum tipo, em cripta e biblioteca; `type` filtra **só a biblioteca** (a cripta ignora). Vazio devolve tudo. Totais e resumos são sempre sobre o deck inteiro.
  - Linhas de cripta lidas de `Statistics` exigem `card.clans`; as de biblioteca, `card.card_types` e `card.card_discipline_requirements.discipline` nos includes.
- **Formatação**: a view formata número com `number_with_precision(separator: ",")` (vírgula decimal, LAY-04).

### Components::DeckDetailComponent (alterado)

- **Interfaces**: `new(title:, kicker:, subtitle:, badges:, summary_cards:, sections:, search:)` com slots `admin` (antes das seções) e `footer` (depois das seções); `Section` ganha `kind`, `summary` (lista de cartões; vazia = sem resumo) e `view`; `Line` passa a carregar `Deck::ListEntry` (capacidade, grupo, clã, disciplinas, tipos, código da expansão, prévia). A troca de assinatura acontece na S4 e já atualiza os três chamadores: `precons/show.html.erb`, `twda_decks/show.html.erb` (só adaptado aos argumentos novos, sem o redesenho da S6) e `test/components/previews/components/deck_detail_component_preview.rb`.
- **Seção filtrada**: uma seção que tinha linhas antes do filtro continua renderizada (título, contagem total e resumo) e, sem linhas depois do filtro, mostra “Nenhuma carta encontrada.”; só some a seção sem nenhuma linha no deck (comportamento atual).
- **Resumo por seção na TWDA**: Q8 = A (LAY-43): a TWDA passa os mesmos cartões do precon a `Section#summary`, calculados por `ListSummary` sobre as linhas TWDA.
- **Botões (TAI-29, `design_system_markup_test.rb:681-712`)**: todo `.btn` de ação em `main` (decks#index, decks#new, twda_decks#show e, por consistência, precons#show e collections#show) é `ButtonComponent` com `IconComponent` como primeiro filho (`svg.icon.icon-<nome>`, `aria-hidden`), sem `input[type=submit]`. Ícones declarados: filtro “Filtrar” → `search`; atalhos “Ir para Cripta/Biblioteca” → `arrow-down` (novo, Bootstrap Icons 1.11.3); “Prévia” → `eye` (novo); link “Evento” → `box-arrow-up-right` (novo); stepper → `dash-lg`/`plus-lg` (`dash-lg` novo); “Salvar” → `check-lg`; “Cancelar” → `x-lg`; “Novo deck” → `plus-lg` (atual). Pílulas de tipo/modo e rádios de visibilidade são `label.btn` de `btn-check` (fora da regra). Chips de sugestão não usam `.btn` (classe própria `.name-suggestion`). Nenhum SVG KRCG é primeiro filho de `.btn`: quando um botão ou pílula leva ícone KRCG, ele vem depois do `IconComponent` ou do texto.
- **Busca e modos**: um `form method=get` no cabeçalho com `q` (“Filtrar carta no deck...”), pílulas `type` (rádios, “Todos” + um por tipo da distribuição) e `view` (precon: `grouped`/`flat` = “Agrupada por Tipo”/“Lista Única Original”; TWDA: `tactical`/`banner` = “Lista Tática (VDB)”/“Faixas Ilustradas (VTES)”). Controller valida `view` contra a lista fixa (padrão: primeiro). Sem JS o botão de envio filtra; com JS `auto_submit` envia ao mudar pílula ou modo. Nada é persistido (Q18). Atalhos “Ir para Cripta [N]”/“Ir para Biblioteca [N]” são âncoras para os ids de seção.
- **“Faixas Ilustradas”** sem imagem de carta (Out of Scope): só o estilo de faixa com tokens.
- **Prévia (LAY-39)**: cada nome de carta resolvida tem um `<template>` com tipo, nome, capacidade, metadados, cópias e, quando `Catalog::CardImage.available?(card)`, `<img src="/card-images/<nome>.jpg" alt="<nome da carta>" loading="lazy">`; sem arquivo, nenhum `<img>`; `card_preview_controller.js` (novo) o mostra em `mouseenter`/`focusin` e, em toque, por um botão “Prévia” (`aria-expanded`, `aria-controls`) que abre e fecha. O link da carta mantém o destino (LAY-05/09).

### Detalhe do precon (`precons_controller.rb`, `precons/show.html.erb`)

- `show` carrega `precon_cards: { card: [:clans, :card_types, { card_disciplines: :discipline }] }` (sem N+1), monta `ListEntry` e `ListSummary`, lê `q`/`type`/`view`.
- Cabeçalho: “Deck Pré-Construído”, “Lançamento em <data>” (`card_set.release_date`, omitido sem data), `Precon#label`, clãs da cripta, todos, ordenados por cópias (Q3 = C), badges “Expansão”, “Código”, “Cripta”, “Biblioteca”.

### Detalhe TWDA (`twda_decks_controller.rb`, `twda_decks/show.html.erb`, `_strategy_admin.html.erb`)

- `DETAIL_INCLUDES` ganha `deck_cards: { card: [:clans, :card_types, { card_disciplines: :discipline }] }`
- Cabeçalho LAY-24; cartões “Evento & Data”, “Localização”, “Formato & Modalidade”, “Escala do Torneio”, “Desempenho” agrupam exatamente as linhas de hoje (`rows`) e o link “Evento” usa `event.url` com a mesma checagem `https?://` (LAY-33).
- Ordem: cabeçalho → painel admin (só `@strategy_admin`) → Cripta → Biblioteca → “Comentário do deck” (hoje o comentário vem antes das listas: muda para depois, LAY-33). Como: o painel vai no slot `admin` (renderizado antes das seções) e o comentário no slot `footer` (renderizado depois das seções); o bloco `content` atual deixa de existir.
- Painel admin: formulário, “Identificar estratégia”, “Remover” como hoje; a tabela de auditoria vai dentro de `<details>` com `<summary>Histórico</summary>`, fechado por padrão (LAY-26), sem JS.
- Linhas: cripta com capacidade, grupo, clã e disciplinas (SVG); biblioteca agrupada por tipo com contagem e percentual do grupo; linha híbrida aparece uma vez por grupo de cada tipo no modo agrupado, sem somar duas vezes o total (LAY-25); sem código da expansão (Q7 = A: o TWDA não guarda a impressão).

### Imagens das cartas (novo; LAY-39, LAY-44, LAY-45)

- **Armazenamento**: `public/card-images/<nome>.jpg`, fora de `app/assets`: o Propshaft não varre nem gera digest para ~4.200 arquivos, `assets:precompile` não muda de duração e o `public_file_server`/Thruster serve direto com o `cache-control` de 1 ano de `config/environments/production.rb:19`. O nome é estável; uma imagem trocada pela KRCG só chega ao navegador depois do cache (risco aceito; a tarefa com `FORCE=1` repõe o arquivo).
- **`Catalog::CardImage`** (`app/models/catalog/card_image.rb`):
  - `file_name(card)` → nome pela regra de `spec.md` `## External behavior` (testado com artigo final, ł/ø, acento, grupo, ANY, ADV).
  - `available?(card)` → consulta um `Set` dos nomes presentes em `Rails.configuration.x.card_images_dir` (padrão `public/card-images`), lido uma vez por processo; os testes apontam a configuração para uma pasta temporária.
  - `path(card)` → `"/card-images/#{file_name(card)}"`.
- **Tarefa `catalog:card_images`** (`lib/tasks/catalog.rake`) chama `Catalog::CardImageDownload` (`app/models/catalog/card_image_download.rb`): percorre `Card.find_each`, pula arquivo existente (salvo `FORCE=1`), baixa por um adaptador HTTP injetável (`Net::HTTP`, biblioteca padrão, sem gem; testes usam um adaptador falso, sem rede, regra A-06), grava em `<nome>.jpg.part` e renomeia só depois de conferir status 200 e assinatura JPEG (`FF D8 FF`), escreve/atualiza `NOTICE.md` com data e contagens; uma falha não interrompe as outras; ao fim imprime baixadas/existentes/falhas e sai com status 1 se houve falha. Nunca escreve fora da pasta configurada.
- **Atribuição**: `public/card-images/NOTICE.md` (origem `static.krcg.org/card`, data, acordo Dark Pack, texto de copyright da Paradox) e `fan_notice`/`icons_notice` em `pt-BR.yml` dizendo que as imagens das cartas vêm da KRCG e são servidas localmente (LAY-45, LAY-42).
- **Docker e deploy**: `.dockerignore` não exclui `public/card-images`, e `Dockerfile:48` (`COPY . .`) e `:70` levam a pasta para a imagem: a prévia funciona em produção sem rede externa; a imagem Docker e cada `kamal deploy` crescem ~340 MB. Sem volume nem CDN (não pedidos).
- **Git**: ~340 MB de binários no histórico, sem Git LFS (não instalado; seria ferramenta nova). As imagens entram num commit isolado (fatia S10) que contém só `public/card-images/**`, o teste de integridade LAY-45 e a linha de crédito; o usuário pode descartá-lo antes de um push e o app continua funcionando, com a prévia sem imagem (LAY-39, ramo sem arquivo).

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

### Incremento: botões preenchidos (ajuste 7, LAY-46–LAY-57, AD-057)

Só apresentação: nenhuma rota, regra ou dado muda. O que pode ser testado sem navegador é o markup renderizado (classes) e o CSS compilado (`app/assets/builds/application.css`, depois de `bin/rails dartsass:build`), como `bootstrap_integration_test.rb` já faz.

- **`Components::ButtonComponent`**: `VARIANTS` passa a `primary: "btn-primary"`, `secondary`/`outline`/`ghost: "btn-secondary"`, `destructive: "btn-danger"` (LAY-47). As chaves `outline` e `ghost` ficam (os chamadores não mudam); o preview do componente mostra as cinco.
- **Tema (`_bootstrap_theme.scss`)**:
  - `.btn` em repouso: `--bs-btn-border-color` igual ao fundo ou `transparent`, borda de 1px mantida (LAY-48).
  - `.btn-secondary`: fundo `--bg-surface-hover`, texto `--text-primary`, hover num fundo diferente (`--border-subtle`, a confirmar pelo teste de contraste ≥ 4,5:1) e borda transparente (LAY-49).
  - `.btn-danger`: fundo de perigo próprio num token novo de `tokens.css` (nome e valor escolhidos na S19, distintos de `--bg-surface-hover` e `--action-primary`), texto com ≥ 4,5:1 em repouso e hover (LAY-51). Hoje `.btn-danger` é texto `--danger` sobre `--bg-surface` com borda: muda.
  - Saem as regras `.btn-outline-secondary` (`:48-59`) e `main .btn-link` (`:149-153`), sem uso depois da S20; o gatilho do menu de conta (`btn btn-link nav-link`) é estilizado pelas regras de navbar, não por `main .btn-link` (fora de `main`).
  - Foco e `forced-colors` intactos (Must never N4).
- **Token novo**: entra em `tokens.css`, em `COLORS` de `design_tokens_contrast_test.rb` (o teste fixa todo token), em `DESIGN.md` e em `.impeccable/design.json`, que `design_docs_test.rb` (BSD-25) confere contra `tokens.css`. O token não exige literal em `_bootstrap_variables.scss`: a paridade (`bootstrap_integration_test.rb:85`) confere literal contra token, não o contrário. `DESIGN.md` §Buttons/§Chips é reescrito conforme AD-057 nas S19, S21 e S22.
- **Carmim (LAY-49)**: três botões primários hoje ficam em página sem formulário principal e passam ao neutro: “Salvar” da correção em `decks/_strategy.html.erb:33` e em `twda_decks/_strategy_admin.html.erb:23` (o tour DSY-16 já lista as duas páginas em `WITHOUT_PRIMARY`, mas seu deck não está classificado e não os renderiza) e “Nova estratégia” de `admin/strategies/index.html.erb:4`.
- **Classes literais (LAY-46)**: `btn-outline-*` sai de `deck_detail_component.html.erb` (3), `discipline_chip_component.html.erb`, `toggle_chip_component.html.erb`, `_account_menu.html.erb`, `cards/_printings.html.erb`, `deck_imports/preview.html.erb`, `decks/_section.html.erb`, `decks/_strategy.html.erb` (2), `deck_suggestions/show.html.erb` (2), `twda_decks/_strategy_admin.html.erb` (2); os steppers da coleção (`collections/show.html.erb:77,80`) trocam `btn-link` por `btn-secondary`. `btn-link` fica só em `_account_menu.html.erb:15` (LAY-54). `decks/_section.html.erb` muda na S20 mesmo sendo substituído na S25: a varredura LAY-46 roda desde a S20.
- **Outros controles (LAY-48)**: `.page-link`, `.nav-tabs .nav-link`, `.name-suggestion`, o `summary` “Histórico”, o gatilho e o “Fechar menu” da sidebar e `.account-card__logout-btn` ganham as mesmas propriedades de repouso no SCSS (`_bootstrap_theme.scss`, `_components.scss`), mantendo seta, recolhimento e nome acessível.
- **Chips, filtros e modos (LAY-53)**: `.btn-check + .btn` não marcado com o neutro; marcado com `--selected-bg`, `--accent-primary`, peso 600 (cores já em `_bootstrap_theme.scss:110-114`); as bordas visíveis do marcado (`--selected-border`, `:113`) e do hover (`:120`, `:124`) passam à cor do preenchimento, e a de `[data-kind]` (`_components.scss:951-954`) também, mantendo ali fundo e texto do lado; a borda `Highlight` de 2px em `forced-colors` fica; `NavTabsComponent` ativo com o mesmo par. Nunca `.btn-primary`.
- **Selos (LAY-56)**: “N cartas” (`collections/show`) e “N decks” (`decks/index`) trocam `border-secondary text-body` por uma classe própria em `_components.scss` com `--selected-bg`, `--accent-primary` e borda `--selected-border`.
- **Páginas de erro**: `errors.scss` importa `bootstrap/buttons` com os literais de `_bootstrap_variables.scss`, não o tema; as páginas usam só `.btn-primary`. Nada muda em `public/bootstrap-errors.css` desde que `_bootstrap_variables.scss` não mude (BSD-38).

### Incremento: página do deck e edição (ajuste 8, LAY-58–LAY-78, AD-058)

```mermaid
flowchart TD
  G[GET /decks/:id ?type=] --> DC[DecksController#show]
  U[PATCH /decks/:deck_id/cards/:id com erro] --> DCC[DeckCardsController#update]
  DC --> DP[DeckPage#load_deck_page<br/>linhas, Legality, Statistics,<br/>ListEntry + ListSummary, @owner]
  DCC --> DP
  ST[DeckStrategiesController com erro] --> DP
  DP --> V[decks/show<br/>decks/_header, DeckSectionComponent x2,<br/>CardPreviewComponent]
  V --> M[.modal Bootstrap<br/>DELETE /decks/:id]
  V -->|só @owner, lazy| F[turbo-frame deck_suggestions<br/>GET /decks/:id/suggestions?panel=compact&section=]
  F --> S[Deck::Suggestions#results per_page: 6]
  F -->|+ Adicionar, _top| A[POST /deck_cards quantity 1]
  F -->|Ver todas, _top| P[GET /decks/:id/suggestions]
```

- **Arquitetura (D6 = B)**: dois subcomponentes saem de `DeckDetailComponent`, que passa a compô-los para precon e TWDA (AD-048); a página do deck compõe os mesmos dois com cabeçalho próprio, sobre `deck_sections` e `Deck::ListSummary`. A extração é a primeira parte da S25, sem mudar o HTML de precon e TWDA além dos ids dos templates, e os testes atuais das duas páginas passam sem edição antes de a fatia seguir.
- **`Components::DeckSectionComponent`** (novo, `app/shared/components/deck_section_component.*`): `new(section:, preview_panel: "card-preview")` renderiza o que hoje está no laço de seções de `deck_detail_component.html.erb` (título, descrição, resumos, distribuição com pílulas, grupos e linhas com o botão “Prévia”). Recebe `Section`, `Group`, `Distribution`, `SummaryCard` e `Line`; `DeckDetailComponent` mantém constantes com esses nomes apontando para as novas, então helpers, views, previews e testes não mudam. `Line` ganha `actions:` (HTML, `nil` por padrão). `#previews` devolve uma entrada por linha com `preview`, com id `card-preview-template-<section.id>-<índice>`.
- **`Components::CardPreviewComponent`** (novo, `app/shared/components/card_preview_component.*`): `new(entries:, id: "card-preview")` renderiza o painel e um `<template>` por `Entry(id, card, types, footer_label, footer_value)`, o trecho hoje no fim de `deck_detail_component.html.erb`.
- **`DeckPage#load_deck_page(deck, type: nil)`** (`app/controllers/concerns/deck_page.rb`): além do que já calcula, monta `@entries` (`Deck::ListEntry.new(kind: card.kind, quantity:, card:, name:, types: card.card_type.split("/"), comment: nil)`, como `precons_controller.rb:31`) sobre `deck.lines` (já inclui `clans`, `card_types`, `card_discipline_requirements`; acrescentar `card_disciplines: :discipline` para as disciplinas da cripta), `@summary = Deck::ListSummary.new(@entries)` e `@type`. `DeckCardsController#update` e `DeckStrategiesController#render_deck` renderizam `decks/show` com 422 e passam pelo mesmo método, então a página nunca depende de variável que só `DecksController#show` define.
- **`decks/show.html.erb`**: raiz `.deck-detail` com `data-controller="auto-submit card-preview"` e o Esc, como a do `DeckDetailComponent`, e dentro dela:
  - partial novo `decks/_header.html.erb`: nome, selos (“Deck privado|público”, “Deck legal|Fora da faixa legal”, pílula de estratégia), a linha “Clã … · Grupos … · Cripta N · Biblioteca N” (de `Statistics#crypt.clans`/`groups` e dos totais, parte sem dado omitida), “Voltar aos decks” e o texto do dono, a barra (LAY-60) com `ButtonComponent` e o gatilho do modal à direita;
  - mensagens de `Deck::Legality` quando ilegal e o formulário de estratégia do dono (`decks/_strategy`, LAY-75);
  - uma `row` com dois `DeckSectionComponent` de `deck_sections(@summary, …, grouped: true, type: @type)`: empilhados desde o ajuste 9 (LAY-79; antes, `col-lg-5` e `col-lg-7`);
  - `Line#actions`: no dono, o partial novo `decks/_line_controls.html.erb` (−, campo “Quantidade”, +, ×) no lugar da contagem; no visitante, a contagem “Nx” (LAY-62/63). `decks/_section.html.erb` fica órfão e sai na S25. `decks/_legality` continua em uso por `deck_imports/preview.html.erb:63`;
  - `decks/_statistics.html.erb` como bloco próprio depois das duas colunas (LAY-67), restilizado com `CardComponent`; nenhum valor sai;
  - um `CardPreviewComponent` com as entradas das duas seções;
  - **pílulas sem busca**: os rádios de tipo usam `form="deck-filter"`; a view emite esse formulário GET (sem `q`), com `url` explícita `deck_path(@deck)` (na resposta 422 a URL corrente é a de escrita) e um botão de envio em `<noscript>`.
  - Fora dessa raiz, os frames lazy do dono: a lista compacta de sugestões; “Meu estilo” saiu no ajuste 9 (LAY-81).
- **Steppers (LAY-63)**: dois `button_to deck_card_path(deck, line), method: :patch, params: { deck_card: { quantity: q ∓ 1 } }` com `IconComponent` `dash-lg`/`plus-lg`, `disabled` em 1/999; o campo atual com Enter; × = `button_to … method: :delete` com o `turbo_confirm` atual e `aria-label`/`title` “Remover <nome>”. Rota e controller não mudam; a validação `DeckCard::QUANTITY_RANGE` é a guarda.
- **Modal (LAY-61)**: markup Bootstrap 5.3 `.modal.fade#delete-deck-modal` (`tabindex="-1"`, `aria-labelledby`, `aria-modal` via JS do Bootstrap); “Cancelar” com `data-bs-dismiss="modal"`; “Confirmar remoção” = `button_to deck_path(@deck), method: :delete` (`.btn-danger`). JS e SCSS do modal já carregados (`config/importmap.rb`, `application.scss:40`). Foco ao abrir, Esc e foco de volta ao gatilho são do `Modal` do Bootstrap (data API); verificados por walk (AD-014).
- **Lista compacta de sugestões (LAY-68–LAY-72)**: `DeckSuggestionsController#show` com `panel=compact` renderiza `deck_suggestions/compact.html.erb` no frame `deck_suggestions`, com o mesmo `Current.user.decks.find` (SUG-11). `Deck::Suggestions#results(page: 1, per_page: PER_PAGE)` ganha `per_page:` (padrão 50 inalterado); a lista pede 6 com `section` = aba. Abas = links dentro do frame (`section=all|crypt|library`), recarregam só o frame e não gravam nada. A lista passa `exclude_present=0` (D7 = A) e mantém os outros padrões, inclusive grupos legais. `[N]` = `total_count` da aba (D8 = B), que `results` já calcula, sem consulta nova. A página completa mantém `exclude_present=1` por padrão, então seu total pode ser menor que o `[N]`. Linha: capacidade ou ícone do tipo (`KrcgIconComponent`), link da carta (`_top`), “Nx no deck”, tipo ou clã · grupo, “em N% dos TWDA” (`(frequency * 100).round`), “+ Adicionar” = `button_to deck_cards_path, params: { deck_card: { deck_id:, card_id:, quantity: 1 } }`, `form: { data: { turbo_frame: "_top" } }` (LAY-70, falha: `cards/show` com 422 e o erro, como hoje, D9 = A). “Ver todas as sugestões” → `deck_suggestions_path(deck)` com `_top`. Textos vazios reutilizam `deck_suggestions.show.no_seeds` e `.empty`.
- **Prévia (LAY-74)**: as linhas do deck usam o rodapé “Cópias no deck”, que já existe em `pt-BR.yml`; a lista compacta usa “Presença TWDA” e a frequência. Ela fica fora da raiz da página e tem seu próprio `data-controller="card-preview"` e outro `CardPreviewComponent`, com `id: "suggestion-preview"` e templates com esse prefixo, para nenhum id se repetir na página.
- **Edição (LAY-76–LAY-78)**: `_form` deixa de ramificar o painel inteiro por `new_record?`: nome em `form-control-lg`, rádios de visibilidade com descrições e “Salvar”/“Cancelar” valem para os dois; só os chips de nome ficam em `new_record?`. “Cancelar” vai a `deck_path(deck)` na edição e a `decks_path` na criação. `edit.html.erb` ganha “Voltar ao deck” e o título “Editar deck” no lugar do `<h1>` atual. `DecksController#update` já permite `public` e reapresenta com 422.

### Incremento: coluna única, barras e prévia em texto (ajustes 9 e 10, LAY-79–LAY-89, AD-059)

- **Moldura (LAY-79)**: `decks/show.html.erb` ganha `content_for :page_frame, "lean"`, como `twda_decks/show` e `precons/show`; o CSS existente (`_components.scss:1191-1223`) centraliza cada filho de `main` em 66rem, inclusive o `turbo-frame` das sugestões, que precisa de `display: block` para a margem valer. A `row` com `col-lg-*` dá lugar aos dois `DeckSectionComponent` em sequência. Saem as regras que só serviam às colunas: a lista da cripta forçada a uma coluna (`:1728-1733`) e a margem zerada das seções (`:1735-1737`).
- **`Components::DistributionComponent`** (novo, `app/shared/components/distribution_component.*`): `new(title:, rows:, bar_label:, empty: nil, heading: :h3)`, com `Row(label, copies, share, icon, tone)`. Renderiza `.deck-detail-distribution` com título, barra SVG (`segments`, que sai de `DeckSectionComponent`) e a legenda: uma `<ul>` de itens com ícone decorativo, nome, cópias (com “cópias” só para leitor de tela) e percentual (`deck_percent`). Um bloco opcional substitui a legenda: `DeckSectionComponent` passa por ele as pílulas de rádio atuais, com o mesmo HTML. Sem linhas, mostra `empty` e nenhuma barra. Não é controle: nenhum rádio, link ou botão fora do bloco.
- **Cores**: tipo usa a classe `deck-type--<tipo>` de hoje; clã, grupo e disciplina usam `deck-tone--1` a `deck-tone--9`, por posição, que apontam para os nove `--type-*` de `tokens.css` e recomeçam no décimo item; “Sem disciplina” fica no neutro. Nenhum token novo, então os testes de contraste 3:1 desses tokens já valem.
- **Linhas da distribuição**: `DeckSummaryHelper#distribution_rows(dimension, buckets, total)` monta as `Row` a partir de `{ balde => cópias }`: percentual = cópias / total da seção, ícone por `dimension_icon`, que ganha o caso `clan` (glifo de `CLAN_ICONS`), e o rótulo “Sem disciplina” e “Grupo N”. A ordem é a de `Deck::Statistics#tally`. A regra de contagem não muda em nenhum modelo.
- **Estatísticas (LAY-80)**: `decks/_statistics.html.erb` mantém `CardComponent` e o `h2`; totais e capacidades viram um `dl.card-attributes`, como os resumos das seções; cada dimensão, um `DistributionComponent`. A distribuição por tipo se repete na caixa da Biblioteca, que filtra; aqui é só leitura.
- **Perfil (LAY-81, LAY-82)**: `decks/show` perde o frame e as chaves `style_profile*` de `decks.show`. `style_profiles/show.html.erb` perde o `turbo_frame_tag`, que fica sem consumidor, e troca `_buckets` por `DistributionComponent`; `_buckets.html.erb` sai. Rota, controller e `User::StyleProfile` não mudam.
- **Lixeira (LAY-84)**: `_line_controls.html.erb` troca `x-lg` por `trash`; “Remover deck” já usa `trash`, e o teste passa a fixar isso. O × da correção de estratégia, dos “Cancelar” e do fechar da prévia não muda.
- **Prévia (LAY-85, LAY-86, LAY-88)**: cada `<template>` de `CardPreviewComponent` passa a ter dois blocos, `data-card-preview-target="image"` (a `<img>`, visível) e `"text"` (com `hidden`), o rodapé e o botão `data-action="card-preview#flip"` com `IconComponent` `arrow-repeat`. Sem arquivo local só existe o bloco de texto, visível, e nenhum botão. O texto usa `card_text` (já escapa e preserva quebras), `CLAN_ICONS` e `crypt_line_disciplines` na cripta, os requisitos com `discipline_name_icon` na biblioteca. Grupo sai como “G7”; grupo `ANY` sai como “ANY”. Tudo vem de associações que os includes de hoje já carregam.
- **`arrow-repeat.svg`** (novo, Bootstrap Icons 1.11.3, MIT, licença já no repositório) entra em `app/assets/icons` e em `CATALOG` de `icon_component_test.rb`, que compara a pasta inteira.
- **`card_preview_controller.js`**: `flip` alterna `hidden` dos dois blocos e `aria-pressed`. `fill` já clona o template a cada abertura, então toda prévia começa pela imagem (LAY-87) sem nada para apagar. Para LAY-89, `hide` por `mouseleave`/`blur` passa a agendar o fechamento (250 ms); o painel cancela em `mouseenter`/`focusin` e agenda de novo em `mouseleave`/`focusout`; `show`, `toggle`, Esc e `disconnect` limpam o agendamento. Hoje o painel fecha assim que o ponteiro sai do link, e o botão novo ficaria inalcançável.

### Incremento: “Meu estilo” e “Estatísticas” conforme as propostas (ajuste 11, LAY-90–LAY-98)

E1–E4 = A e E5 = B (`spec.md` `## Answers`). Nenhuma rota, migração, consulta ou regra de contagem muda.

- **Trilha (LAY-90)**: só o valor de `breadcrumbs.style_profile` em `pt-BR.yml:21`; a chave fica. `cards_controller_test.rb:564` fixa o texto antigo.
- **`Components::StatBoxComponent`** (novo, `app/shared/components/stat_box_component.*`): caixa com ladrilho, título e badges no cabeçalho e um bloco para o conteúdo. `new(id:, title:, icon:, badges: [], aside: nil)`, com `Badge(label, value, accent)`. As duas telas usam o mesmo componente; os ladrilhos reaproveitam `.deck-tile` e os ícones de `DeckSectionComponent::SECTION_ICONS`; a média usa o selo de capacidade `.deck-line-capacity`.
- **`DistributionComponent`**: ganha `note:` (texto ao lado do título, `nil` por padrão). Sem ela, o HTML de hoje não muda, então a caixa que filtra, precon e TWDA ficam iguais.
- **Onde as regras rodam**: `User::StyleProfile#signature` devolve clãs, tipos e disciplinas de LAY-93; tipo dominante e disciplina líder saem de `DeckSummaryHelper#leading_bucket(buckets)`, o primeiro balde que não é `:none`; ocorrências e percentual saem de `distribution_note(buckets, total)`. Tudo em Ruby, coberto por teste de modelo e de helper.
- **Estatísticas (LAY-94, LAY-95)**: `decks/_statistics.html.erb` compõe dois `StatBoxComponent` na grade `.deck-statistics-columns`, que já existe; os quadros são o `dl.card-attributes` de hoje.
- **Meu estilo (LAY-91–LAY-93)**: `style_profiles/show.html.erb` ganha `page_frame` `lean`, que dá a coluna centralizada da proposta e da página do deck. O estado vazio continua só com o texto atual, sem caixas nem assinatura.

### Incremento: correção das telas (Q20, LAY-99–LAY-108, AD-060)

Quase tudo é CSS e ordem de marcação; nenhuma rota, regra ou dado muda. Altura e largura só se provam por foto (AD-014), então os testes fixam a ordem no HTML, as classes e as regras do CSS compilado.

- **Detalhes compartilhados (LAY-99, LAY-100)**: `.deck-detail-search` põe o botão da lupa dentro da borda do campo, com recuo de 1px e preenchimento próprio. O botão “Prévia” deixa de se sobrepor: `.deck-line-name` vira flex, com o nome podendo quebrar e o botão sem encolher. Vale para precon, TWDA e deck, porque a linha é a mesma.
- **Linhas do dono (LAY-102–LAY-105)**: `DeckSectionComponent` passa a renderizar `Line#actions` no fim do `<li>`; a contagem de quem não é dono, de precon e de TWDA continua no começo. O arranjo fica em regras de `.deck-page .deck-line` com grid, então as linhas de precon e TWDA não mudam de desenho. A capacidade vai para a primeira coluna pelo grid. O stepper é um contêiner com raio de pílula em volta dos três controles atuais; os formulários, rótulos e limites não mudam. A margem de 4px que desalinha as fileiras sai da regra que a põe em todo cartão menos no primeiro.
- **Sugestões (LAY-101, LAY-106)**: `compact.html.erb` ganha um cabeçalho flex com `.deck-tile` e `trophy`, título e abas. A aba ativa usa os tokens do selecionado na regra de `.nav-pills`, que é a variante `:pills` de `NavTabsComponent`. Tipo e clã usam `BadgeComponent`. “+ Adicionar” passa a usar `action_label`, que envolve o texto e recebe o espaço já definido para os outros botões.
- **Cabeçalho e modal (LAY-107, LAY-108)**: `deck_header_summary` devolve os clãs em `<strong>`, escapados com `safe_join`. O cadeado pede `lock.svg` novo (Bootstrap Icons 1.11.3, MIT), que entra em `CATALOG` de `icon_component_test.rb`; o ✓ é `check-lg`, e a lixeira do modal, `trash` em `.deck-tile`.

### Incremento: correção final das telas (R1, R2, LAY-109–LAY-120, AD-060)

CSS e marcação; nenhuma rota, regra ou dado muda. Como antes, os testes fixam classes, ordem e CSS compilado, e as medidas se provam por foto (AD-014).

- **Causa do texto ilegível (LAY-109)**: a utilidade `.text-secondary` do Bootstrap usa `$secondary`, que é `--bg-surface-hover` (`_bootstrap_variables.scss:8`). As duas ocorrências são `decks/_statistics.html.erb:27` e `style_profiles/show.html.erb:21`; ambas passam a `.deck-detail-description`, que usa `var(--text-secondary)` do contexto. Um teste varre `app` atrás da classe, e o de contraste mede o texto sobre o fundo do painel.
- **Busca (LAY-110)**: o recuo do texto (`2.5rem`, 40px) é menor que o fim do botão (43px); passa a `3rem`.
- **Linhas do dono (LAY-111–LAY-114)**, sempre sob `.deck-page` ou `.deck-line--owner`, sem tocar precon e TWDA:
  - as duas colunas da cripta vêm de `_components.scss:1533`; na página do deck a grade passa a `auto-fit` com mínimo de cerca de 26rem por coluna, o que dá uma coluna a 1024px, como na captura, e duas a 1440px;
  - o stepper vai a `1.5rem` por botão, com `--border-subtle` e `--radius-sm` no lugar de `--text-muted` e `--radius-pill`;
  - as badges de tipo ganham um contêiner `.deck-line-types` em `DeckSectionComponent`, com `display: contents` por padrão e flex só na linha do dono, onde hoje cada badge vira uma linha do grid;
  - em largura estreita os controles vão para uma linha própria do grid; o nome troca `overflow-wrap: anywhere` por `break-word`.
- **Sugestões (LAY-115, LAY-116)**: a caixa é a `.nav` do cabeçalho das sugestões; o sublinhado vem de `.nav-link[aria-current="page"]` (`_bootstrap_theme.scss:186`), que continua valendo na navbar e nas outras abas. O peso 600 é a marca além da cor, e `forced-colors` ganha borda `Highlight`.
- **Distribuições (LAY-117)**: regras sob `.stat-box`, porque `.deck-detail-bar` e `.deck-detail-share` também servem à caixa da Biblioteca, a precon e a TWDA, cujas fotos já conferem. O desnível de 2px e 4px vem da margem geral `li + li` (`_base.scss:162`), zerada na legenda, nas pílulas e na assinatura.
- **Estatísticas (LAY-118)**: `--text-xl` (22px) é o token mais próximo dos 24px da proposta. Fios com `--border-subtle`. O verde é da faixa como referência, não do deck: o estado legal ou ilegal continua no selo do cabeçalho. A nota muda só em `decks.statistics.overlap_note`; o teste LAY-67 que fixa o texto antigo é reescrito.
- **Meu estilo (LAY-119, LAY-120)**: o conteúdo com cartas entra num `CardComponent`, que também devolve as cores de texto de superfície; o estado vazio não muda. O título fica no `h2` atual com `.page-title`. As maiúsculas são `text-transform`, e o “•” é um elemento `aria-hidden`, para o nome acessível não mudar.

### Incremento: biblioteca padronizada em duas colunas (Q25, LAY-125–LAY-128, AD-061)

- **O que já é comum**: `decks/show` renderiza `DeckSectionComponent` diretamente, e `DeckDetailComponent` o renderiza para precon e TWDA; as três montam as seções por `deck_sections`. O componente único que o usuário pede já existe desde a S25. O que as separa é CSS da página do deck e opções de `Line`: `actions` (dono), `code` (precon), `comment`/`note` e tipo visível (TWDA).
- **Colunas (LAY-125, LAY-126)**: uma só regra em `.deck-detail-boxes`: `repeat(auto-fit, minmax(min(100%, max(19rem, 50% - var(--space-3))), 1fr))`. O `max` com metade da largura impede a terceira coluna, que os 19rem de hoje permitem a 1440px; o `min` com 100% dá a coluna única em seção estreita. Não precisa de media query e responde à largura da seção, já descontada a sidebar. A regra `.deck-page .deck-detail-boxes` sai.
- **Conta a 1024px**: seção de 686px, grupo de 337px, conteúdo da linha de cerca de 300px. Controles ocupam 112px (stepper 78, lixeira 26, vão 8); ícone e vãos, cerca de 40px; sobram perto de 150px para nome e botão de prévia. As duas badges pedem 192px e cabem na fileira própria, mas não ao lado dos controles.
- **Linha do dono na biblioteca (LAY-127, LAY-128)**: `.deck-line--owner` da biblioteca deixa o grid de quatro colunas e volta ao flex com quebra da linha comum: nome com `flex: 1 1 min-content`, controles com `margin-inline-start: auto`, badges com base de 100% e `order` depois dos controles. Como a base do nome é a palavra mais longa, o navegador só desce os controles quando ela não cabe; isso substitui, na biblioteca, o corte fixo de `36rem` da LAY-114. A ordem no HTML não muda: nome, badges, controles. A linha da cripta mantém o grid e o corte atuais.
- **Descartado**: controles sempre na segunda fileira, que levaria toda linha a cerca de 70px contra os 41px de LAY-104; e reticências no nome, como na captura, que esconderiam parte do nome.
- **Ordem dos tipos (LAY-129)**: a lista que hoje está em `precons/show.html.erb` vira `DeckSummaryHelper::TYPE_ORDER`, e `deck_sections` a aplica sempre; o parâmetro `type_order:` sai. `in_order` já ordena pílulas, barra e grupos e põe os tipos fora da lista no fim. `Deck::ListSummary` não muda: “Foco Principal” e “Suporte & Economia” continuam por cópias.
- **Tipo na linha (LAY-130)**: a TWDA passa `quiet_types: true` nas entradas de biblioteca. `DeckSectionComponent` só silencia o tipo quando existe o SVG dele, para uma linha sem ícone nunca ficar sem tipo visível na lista única.
- **Modos (LAY-131, LAY-132)**: concern novo `DeckListView`, com `VIEWS = %w[grouped flat banner]` e a leitura de `params[:view]`, no lugar das constantes de `PreconsController` e `TwdaDeckDetail`. `tactical` não tem CSS próprio e já desenha o mesmo que `grouped`, então endereços antigos caem no padrão sem mudança visível. `grouped:` de `deck_sections` é `view != "flat"`, e a raiz `.deck-detail` leva `deck-detail--<view>`, também em `decks/show`.
- **Seletor comum**: o grupo de rádios sai de `deck_detail_component.html.erb` para `app/shared/partials/_deck_views.html.erb`, usado também em `decks/show` dentro do formulário `deck-filter`, acima da Cripta, porque “Faixas Ilustradas” muda as duas seções. O deck não ganha busca nem atalhos, que não foram pedidos. Como tipo e modo estão no mesmo formulário, um preserva o outro.
- **Dono (LAY-133, S56)**: na S55, `decks/show` mostra o seletor só a quem não é o dono; a S56 tira essa condição. Os controles vêm de `Line#actions`, que não depende do modo, e o cache `controls` da view já evita desenhá-los duas vezes para a mesma carta.
- **Volta ao modo e ao tipo (LAY-134)**: os quatro formulários de `_line_controls` (−, campo, +, lixeira) levam `view` e `type` como campos ocultos, só quando diferem do padrão. `DeckCardsController#update` e `#destroy` redirecionam a `deck_path(deck, view:, type:)`, com `view` validado por `DeckListView`; nada do endereço vem de URL enviada, então não há redirecionamento para fora. No 422, `load_deck_page` recebe os dois valores. Os formulários de adicionar carta e de estratégia continuam voltando ao padrão, porque a resposta só trata de quantidade e remoção.
- **Última carta de um tipo**: removida com o filtro ligado, a página volta no mesmo tipo, com “Nenhuma carta encontrada.” e a pílula “Todos” à mão, que é o comportamento atual de um tipo sem cartas (LAY-66).
- **Testes que mudam**: `bootstrap_integration_test.rb` fixa os 26rem da biblioteca (LAY-122 e LAY-104), o piso de 12rem e o grid da linha do dono; são reescritos no lugar, com o mesmo número de asserções ou mais. Os da cripta ficam sem edição.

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
| N4 | As regras de foco de `_bootstrap_theme.scss:170-178` (`:focus-visible` com 2px `--border-focus`, afastamento 2px, halo `--bg-canvas` em `main`) e o bloco `forced-colors: active` com `Highlight` não mudam; o repouso troca só o preenchimento e a cor da borda de 1px para `transparent`, que o modo `forced-colors` repinta com a cor do sistema, então o limite continua visível. Testes LAY-52 leem o CSS compilado (`app/assets/builds/application.css`) e afirmam as duas regras e a borda de 1px. |
| N5 | A view do deck mostra controles do dono e sugestões só sob `@owner` (`DeckPage#load_deck_page`) e não traz “Meu estilo” (LAY-81); no servidor, `DeckCardsController#create/update/destroy` acham o deck por `Current.user.decks.find` (deck alheio → 404, DECK-06), `DeckSuggestionsController` (página e lista compacta) por `Current.user.decks.find` (SUG-11) e `StyleProfilesController` só lê o usuário logado. Testes LAY-60/64/73 com dono, outro usuário autenticado e visitante, incluindo POST/PATCH/DELETE e GET do frame compacto contra deck alheio público. |
| N6 | O único formulário `DELETE /decks/:id` da página fica dentro do `.modal` de remoção; o gatilho “Remover deck” é `button type="button"` com `data-bs-toggle="modal"`, sem formulário nem `turbo_confirm`. É uma guarda de marcação (o servidor não sabe se houve confirmação): teste LAY-61 conta os formulários `DELETE` da página (um, dentro do modal) e o walk C13 confere o modal. Sem JS o gatilho não abre nada e o deck não é removido (ver Risks). |

---

## Open Decisions

Todas respondidas pelo usuário em 2026-12-20 (`spec.md` `## Answers`): P1 = B (imagens copiadas para o repositório: “Imagens das cartas”), P2 = C (todos os clãs, por cópias), P3 = B (três disciplinas mais frequentes), P4 = A (select em texto, SVGs na coluna Arquétipo), P5 = A (três fases, mesma spec e `tasks.md`), P6 = A (sem código da expansão na TWDA), Q8 = A (resumos de seção na TWDA, LAY-43), Q9 = A (mapa explícito `fli`/`jud`/`viz`). Nenhuma decisão aberta.

**Incremento (ajustes 7 e 8)**: respondidas pelo usuário em 2026-12-24 (`spec.md` `## Answers`). Nenhuma decisão aberta.

- **D6 = B**: extrair `DeckSectionComponent` e `CardPreviewComponent` e reutilizá-los. Descartadas: estender `DeckDetailComponent` (A) e markup próprio (C).
- **D7 = A**: a lista compacta passa `exclude_present=0`; a página completa mantém o padrão.
- **D8 = B**: `[N]` = total de candidatas da aba.
- **D9 = A**: a falha do “+ Adicionar” continua em `cards/show` com 422.

**Ajustes 9 e 10**: M1–M5 e P1–P5 respondidas em 2026-12-24 (`spec.md` `## Answers`). Escolhas de menor escopo registradas aqui, sem mudar o que foi respondido: “Meu estilo” fora da página do deck também para o dono (M1 C prevalece sobre M4 A); cores das barras reaproveitadas por posição; carta sem imagem abre no texto, sem botão; o rodapé da prévia aparece nos dois modos; `/style_profile` não muda de moldura. Nenhuma decisão aberta.

**Ajuste 11 e correção das telas**: E1–E5 e N1–N2 respondidas em 2026-12-25 (`spec.md` `## Answers`, AD-060). Nenhuma decisão aberta.

**Correção final das telas**: R1–R3 respondidas em 2026-12-25 (`spec.md` `## Answers`, AD-060). Nenhuma decisão aberta.

**Biblioteca padronizada (Q25)**: U1–U4, W1 e W2 respondidas em 2026-12-26 (`spec.md` `## Answers`, AD-061). Nenhuma decisão aberta.

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| --- | --- | --- | --- |
| Testes atuais afirmam o glifo da fonte | `test/controllers/cards_controller_test.rb:222`, `:706`; `test/components/discipline_chip_component_test.rb:37`, `:73`; `test/integration/design_system_markup_test.rb:614`; `test/controllers/cards_controller_test.rb:689-690` (glifo Ankha `"4"` de Combat no cartão Tipo) | A troca para SVG quebra essas asserções; `check_commit.py` recusa perda de asserção | S2 reescreve cada uma no lugar para afirmar o SVG (mesmo número de asserções ou mais; em `:689-690`, o SVG `combat` com `aria-hidden`), por exigência de LAY-38/AD-054. As asserções de clã (`cards_controller_test.rb:704`, `design_system_markup_test.rb:613`, `cards_helper_test.rb:19`) ficam intactas: clã continua na fonte. |
| Palavra `none` proibida no corpo autenticado | `test/controllers/deck_suggestions_controller_test.rb:408` | SVG com `fill="none"` na sidebar quebra STY-08 em toda página logada | `inventory.svg` com `fill="transparent"`; teste LAY-38 varre `app/assets/krcg` e `app/assets/icons` atrás de `none`. |
| Nomes KRCG divergentes | `fli`/`jud`/`viz` no catálogo × `flight`/`jus`/`vin` na KRCG | Ícone errado ou ausente para Flight, Judgment e Vision | Mapa explícito no componente; S1 confere visualmente as três (Check C10). |
| N+1 nos detalhes | `precons_controller.rb:17`, `twda_decks_controller.rb:10` | Capacidade, clã, disciplinas e impressões por linha | Includes ampliados (Components); teste de consultas não exigido, medir no walk. |
| `_form` compartilhado entre novo e edição | `app/views/decks/_form.html.erb:14` | Rádios novos poderiam mudar a edição | Ramo por `deck.new_record?`; teste de edição existente continua no gate de S17/S18. |
| Comentário TWDA hoje antes das listas | `app/views/twda_decks/show.html.erb:64` | LAY-33 exige depois | S6 move e testa a ordem. |
| Prévia, sugestão e chip dependem de JS sem teste (AD-014) | `card_preview_controller.js`, `name_suggestion_controller.js`, `discipline_chip_controller.js` | Comportamento só verificado manualmente | Dados e marcação testados no servidor; comportamento em `## Checks` com walk. |
| Regra TAI-29 de botões com ícone | `test/integration/design_system_markup_test.rb:681-712` | Botão novo sem `IconComponent` como primeiro filho quebra o tour de ícones | Ícone declarado por botão em DeckDetailComponent/“Botões”; S4, S6, S11, S14, S16–S18 rodam o teste. |
| ~340 MB de imagens no repositório e na imagem Docker | `public/card-images/`, `Dockerfile:48`, `:70` | Clone, push e deploy mais pesados; histórico não encolhe depois do push | Commit isolado S10, descartável antes do push; app degrada para prévia sem imagem; nenhuma imagem é baixada antes de S9 aprovada. |
| Imagem trocada na KRCG com nome igual | `config/environments/production.rb:19` | Navegador guarda a versão antiga até 1 ano | `FORCE=1` repõe o arquivo; para invalidar o cache seria preciso versionar o nome (fora do escopo). |
| `ankha2.otf` órfã | `app/assets/stylesheets/_icons.scss:2`, `_components.scss:512` (`.icon--discipline`) | Fonte servida sem uso | Removida com o mapa de glifos em S2 (órfão criado por esta mudança). |
| Testes que fixam contorno | `button_component_test.rb`, `toggle_chip_component_test.rb`, `design_system_markup_test.rb`, `account_nav_test.rb`, `bootstrap_integration_test.rb`, `design_tokens_contrast_test.rb` (BSD-23), lista em spec LAY-57 | Asserções de `btn-outline-*`/`btn-link` quebram; `check_commit.py` recusa perda de asserção | Cada uma reescrita no lugar, mesmo número ou mais, na fatia que a quebra (S19-S22), como S2 fez. |
| `ButtonComponent` e tema são globais | `app/shared/components/button_component.rb:7-13`, `_bootstrap_theme.scss` | Toda página muda; regressão em qualquer tela | Gate N3 (`Build`) nas S19 e S20; as fotos aprovadas (C1-C6) são refeitas no fim (C18). |
| Remover deck depende de JS | gatilho do modal em `decks/show` | Sem JS não há como remover o deck (antes o envio saía direto, sem confirmação) | Falha para o lado seguro (N6); D4 = B pede o modal. |
| Steppers enviam quantidade absoluta | `DeckCardsController#update` (rota atual, D1 = A) | Dois cliques rápidos antes da recarga enviam o mesmo `q+1`: grava +1 em vez de +2 (nunca fora de `1..999`) | Aceito pela escolha “rota atual”; o stepper da coleção usa passo relativo, este não. |
| Sugestões caras | `Deck::Suggestions#results` (430-640 ms com estilo, STATE Handoff “Medição (T5)”) | Calcular as três abas no `decks#show` (31-35 ms hoje) somaria até ~2 s | Frame lazy com uma aba por requisição (Tech Decisions); `per_page: 6` reduz pares e linhas, não a ordenação. |
| `decks/show` renderizado por três controllers | `deck_cards_controller.rb:25-26`, `deck_strategies_controller.rb:39-40` | Variável nova definida só em `DecksController#show` quebra o 422 da linha e o da estratégia | Tudo em `DeckPage#load_deck_page`; os testes de 422 dos dois controllers entram no gate da S23 à S26. |
| Extração mexe em precon e TWDA | `deck_detail_component.html.erb`, `deck_detail_component.rb` | Regressão em duas telas já aprovadas | S25 extrai primeiro, com os testes atuais das duas páginas sem edição; N3 na S25; C2, C3 e C7 refeitos no C18. |
| Primário escondido do tour DSY-16 | `design_system_markup_test.rb:525-543` | O tour não classifica o deck: o “Salvar” carmim da correção passa sem ser visto | S19 testa LAY-49 com deck classificado e com admin na TWDA. |
| Teste da edição com checkbox | `decks_controller_test.rb:593-605` | LAY-76 troca o checkbox por rádios | Reescrito na S29 para os rádios, mesmo número ou mais de asserções. |
| Prévia fecha ao sair do link | `card_preview_controller.js`, `hide` | Botão de alternância inalcançável pelo ponteiro | LAY-89 entra antes da alternância (S33); comportamento só verificável por walk (C21, AD-014). |
| Teclado longe do painel | `card_preview_component.html.erb`, painel no fim do componente | Quem abre por “Prévia” com o teclado atravessa as linhas seguintes até o botão | Já vale hoje para o “Fechar prévia”; não muda neste incremento, levado ao usuário. |
| Texto das cartas em cada `<template>` | `CardPreviewComponent` | HTML maior por linha de deck | Sem consulta nova; o texto é escapado por `card_text`; conferir o tamanho no walk. |
| Extração da distribuição mexe em precon e TWDA | `deck_section_component.*` | Regressão nas pílulas e na barra | O HTML das pílulas não muda e os testes atuais passam sem edição; N3 na S31. |
| Muitos clãs ou disciplinas | `DistributionComponent` | Segmentos finos e cores repetidas depois do nono item | A legenda traz todo valor em texto (LAY-83). |
| Testes que fixam o layout anterior | `decks_controller_test.rb` (frame do estilo, LAY-58, LAY-67), `style_profiles_controller_test.rb`, `card_preview_component_test.rb`, `deck_detail_component_test.rb` | Asserções quebram; `check_commit.py` recusa perda | Reescritas no lugar, mesmo número ou mais, na fatia que as quebra. |
| Duas telas refeitas logo depois de aprovadas (ajuste 11) | `decks/_statistics.html.erb`, `style_profiles/show.html.erb` | Testes LAY-80 e LAY-82 fixam a marcação atual | Reescritos no lugar com todos os valores mantidos (LAY-98); `check_commit.py` recusa perda de asserção. |
| Duas colunas na largura útil (ajuste 11) | `.deck-statistics-columns`, 66rem menos a sidebar | Legendas longas quebram em caixas estreitas | A grade só abre a segunda coluna com espaço; conferir a 1024px no Check C23. |
| Linha do deck compartilhada com precon e TWDA | `deck_section_component.html.erb` | A correção da página do deck muda telas já conferidas | Só `Line#actions` muda de lugar, e o grid fica sob `.deck-page`; precon e TWDA no gate e nas fotos. |
| Alvos pequenos na pílula de ~74px | `_line_controls.html.erb` | Toque e foco mais difíceis | Cada parte com pelo menos 24px de lado e foco próprio (LAY-105); conferir no Check C26. |
| Fotos refeitas uma só vez | `screens.md` | O que divergir depois da passada final não tem outra rodada | S40–S43 e S35–S38 prontas antes dela; o que sobrar vai ao usuário (AD-060). |
| Utilidade do Bootstrap com cor trocada | `_bootstrap_variables.scss:8`, `.text-secondary` | O mesmo erro pode voltar em outra tela | Teste LAY-109 recusa a classe em `app`. |
| Última passada de fotos | `screens.md` | O que divergir depois dela não é corrigido sem nova decisão | Conferir C26 a C28 no walk antes da passada. |
| Precon e TWDA mudam a 1440px | `.deck-detail-boxes` | De três colunas possíveis para duas | É o pedido (LAY-125); a 1024px nada muda nas duas. |
| Nomes longos em duas linhas de texto na página do dono | coluna de 337px | Linhas de cerca de 60px onde hoje são 41px | Aceito por LAY-127; a página fica mais curta porque os grupos voltam a ficar lado a lado. |
| Medidas só no navegador | LAY-127, LAY-128 | O CSS compilado não prova largura nem quebra | Check C29 nas quatro larguras (AD-014). |
| Dono sem os modos entre S55 e S56 | `decks/show.html.erb` | U3 = C fica incompleta num commit intermediário | S56 vem logo depois, e a fase só fecha nela, com as fotos. |
| Ordem e modos mudam telas já aprovadas | precon, TWDA e deck | Testes LAY-23, LAY-25 e LAY-62 fixam a ordem, `tactical` e o tipo em texto | Reescritos no lugar, com o mesmo número de asserções ou mais; passada de fotos de U4. |

---

## Tech Decisions

| Decision | Choice | Rationale |
| --- | --- | --- |
| Busca, pílulas de tipo e modos | Parâmetros GET (`q`, `type`, `view`) tratados no servidor; `auto_submit` só envia | Filtrar é regra (skill, regra 7): fica testável por controller e funciona sem JS; URL não é preferência persistida (Q18). |
| SVG inline | Ler o arquivo e inserir no HTML, não `<img>` | Os SVGs KRCG usam `currentColor`; só inline segue o tema e os tokens. |
| Tipos múltiplos | Cada cópia conta em cada tipo nos gráficos e pílulas, uma linha por carta | Q17; mesma regra de `Deck::Statistics`. |
| Histórico TWDA recolhido | `<details>` nativo | Q26 sem JS, testável no HTML. |
| Stepper | Rota própria com `step` relativo e `UPDATE` condicional | Dois cliques concorrentes não gravam valor fora de `1..9999` (LAY-37). |
| Botões preenchidos | `outline`/`ghost` do `ButtonComponent` viram `btn-secondary`; chaves mantidas | Um ponto muda todas as telas sem tocar os chamadores (LAY-47). |
| Prova dos botões | Classes no markup + regras no CSS compilado | Sem navegador (AD-014); o CSS compilado é o que a página recebe. |
| Sugestões na página do deck | Frame lazy `deck_suggestions` com `panel=compact`, uma aba por requisição | Mantém `decks#show` em ~35 ms e a seleção no servidor (regra 7); AD-058 troca o conteúdo do painel, não o carregamento. |
| Abas das sugestões | Links `section=` dentro do frame | Filtrar é regra: testável por controller; nada persiste (LAY-69). |
| Modal de remoção | Modal do Bootstrap 5.3 pela data API | Já carregado; foco, Esc e retorno do foco vêm prontos. |
| Estatísticas da página do deck | `decks/_statistics` como bloco próprio depois da Biblioteca, em barras (LAY-80) | Nenhum valor some e nada é recalculado. |
| Alternância da prévia | Dois blocos no mesmo `<template>`, trocados por `hidden` | Conteúdo renderizado e testado no servidor; o Stimulus só mostra um ou outro, e reabrir recomeça na imagem sem guardar estado. |
