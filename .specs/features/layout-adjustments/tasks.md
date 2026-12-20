# Layout Adjustments Tasks

**Approved**: pendente - a escrever com as palavras do usuário quando ele aprovar

**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos do "Gate" da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/components/krcg_icon_component_test.rb test/helpers/cards_helper_test.rb test/components/discipline_chip_component_test.rb test/components/deck_detail_component_test.rb test/controllers/cards_controller_test.rb test/integration/design_system_markup_test.rb test/integration/account_nav_test.rb test/integration/shared_paths_test.rb test/models/deck/list_summary_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/models/collection/summary_test.rb test/controllers/collections_controller_test.rb test/controllers/collection_items_controller_test.rb test/controllers/collection_item_quantities_controller_test.rb test/models/collection_item_test.rb test/controllers/collection_imports_controller_test.rb test/integration/collection_csv_round_trip_test.rb test/models/deck/list_overview_test.rb test/controllers/decks_controller_test.rb test/integration/bootstrap_integration_test.rb -v | sed -E 's/#test_/# /'`
**Build**: `env RAILS_ENV=test bin/rails zeitwerk:check; flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

Pré-condição da worktree (antes de `validate_tasks.py --execute`): `bundle config set --local path vendor/bundle && bundle install && bin/rails dartsass:build`. Nenhuma gem nova; sem teste de navegador (AD-014). Bateria sempre sob o `flock`, sem editar a árvore enquanto roda. Dimensionamento por `dimensionar-gate-de-testes` em **modo manual** (o repositório não tem `bin/testes-afetados` nem `test/categorias.yml`): o `Gate` de cada fatia é o N2 = testes diretos + testes que citam o símbolo alterado (`grep -rlw`) + a fronteira de layout (`design_system_markup_test.rb`, `design_tokens_contrast_test.rb`, `legacy_references_test.rb`, `previews_test.rb` quando a fatia toca componente, SCSS ou helper compartilhado). S2 e S3 mexem em helper, partial e SCSS renderizados em todas as páginas: o gate delas escala para N3 (`Build`). N3 também no fim de cada fase. Gate abaixo do exigido é PARTIAL. Cada teste começa pelo ID (`test "LAY-22 ..."`). Rota nova atualiza `test/fixtures/files/routes_snapshot.txt`. Commits em Conventional Commits pt-BR (`tipo(escopo): descrição`), validados por `check_commit.py`, com o rodapé `Co-Authored-By` da sessão. Papel de todas as fatias: **Desenvolvedor** (executor único, uma fase por janela, fases em sequência - proposta P5 do design); Designer não é necessário, as capturas e o design fixam o visual.

Decisões abertas em `design.md` `## Open Decisions`: S9 depende de P1; S4 de P2 e P3; S2 de P4 (só `twda_decks/index`); S8 de P6; a divisão em fases é P5. As fatias seguem a recomendação de cada uma e mudam se o usuário escolher outra opção.

## Slices

### Fase 1 - ícones KRCG, créditos e sidebar

- [ ] **S1** Renderizador KRCG e créditos: SVGs copiados, componente, aviso legal - LAY-42 **[Desenvolvedor]**
  Where: `app/assets/krcg/{disc/inf,disc/sup,icon}/*.svg` baixados de `https://static.krcg.org/svg/...` com `curl` (sem prólogo XML/DOCTYPE), `app/assets/krcg/NOTICE.md`; `app/shared/components/krcg_icon_component.rb`; `app/shared/partials/_legal.html.erb`, `config/locales/pt-BR.yml` (`icons_notice`). Testes do componente (nome acessível com e sem rótulo, mapa `fli`/`jud`/`viz`, superior sem arquivo → `nil`, tipo sem SVG → `nil`, nenhum arquivo com `none`) nomeados LAY-38; teste LAY-42 no rodapé (Dark Pack, `copyright`, novo `icons_notice`).
  Gate: `test/components/krcg_icon_component_test.rb test/integration/shared_paths_test.rb test/integration/design_system_markup_test.rb test/integration/legacy_references_test.rb test/integration/design_docs_test.rb`
  Commit: `feat(icones): copiar os SVGs da KRCG e creditar sob o Dark Pack`
- [ ] **S2** SVGs em todas as páginas de disciplina e tipo; fonte Ankha retirada - LAY-38 **[Desenvolvedor]**
  Where: `CardsHelper` (helpers de ícone, `card_attribute_icons`, `card_discipline_chips`, `filter_checkboxes`; remove `DISCIPLINE_ICONS`/`CARD_TYPE_ICONS`), `DisciplineChipComponent` + `discipline_chip_controller.js`, `cards/show`, `cards/_search_form` (tipos e disciplinas), `cards/_results` (coluna Tipo), `precons/show` e `twda_decks/show` (tipos das linhas, disciplinas do arquétipo), `twda_decks/index` (coluna Arquétipo, P4 = A), `decks/_statistics`, `style_profiles/show`, `style_profiles/_buckets`, `deck_suggestions/show`, `DeckDetailComponent`, `_icons.scss` (sai `ankha2.otf`), `app/assets/fonts/ankha2.otf`. Reescrever no lugar as asserções de glifo listadas em `design.md` Risks (mesmo número ou mais), inclusive `cards_controller_test.rb:689-690`, que passa a afirmar o SVG `combat`; as de clã não mudam. Um teste LAY-38 por view listada, mais tipo duplo com os dois ícones e sem linha duplicada, e texto sem ícone para disciplina sem SVG.
  Gate: N3 (`Build`) - `CardsHelper`, `DisciplineChipComponent`, `DeckDetailComponent`, `_components.scss` e `_icons.scss` são compartilhados; antes, como N1 rápido: `test/components/krcg_icon_component_test.rb test/helpers/cards_helper_test.rb test/components/discipline_chip_component_test.rb test/components/deck_detail_component_test.rb test/controllers/cards_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/decks_controller_test.rb`
  Commit: `feat(icones): exibir disciplinas e tipos com os SVGs da KRCG`
- [ ] **S3** Grupos da sidebar com ícone, título e fio; casca preservada nas seis telas - LAY-01, LAY-02, LAY-30 **[Desenvolvedor]**
  Where: `_sidebar.html.erb`, `app/assets/icons/{book-half,layers,gear,inventory}.svg`, `_components.scss` (`.sidebar-heading`, `.sidebar-heading-rule`, links, ativo). LAY-01 anônimo e autenticado (admin vê os quatro grupos), ordem, ícone 18px `aria-hidden`, sem `<hr>`, valores do SCSS; LAY-02 `aria-current` mantido; LAY-30 navbar, sidebar e breadcrumb em `/precons/:id`, `/twda/:id`, `/collection`, `/decks`, `/decks/new` e `/collection/import/new`.
  Gate: N3 (`Build`) - a sidebar é renderizada em todas as páginas; antes, como N1 rápido: `test/integration/account_nav_test.rb test/integration/design_system_markup_test.rb test/controllers/deck_suggestions_controller_test.rb`. Este N3 também fecha a fase.
  Commit: `feat(sidebar): destacar os grupos com ícone, título e fio`

### Fase 2 - detalhes de precon e TWDA

- [ ] **S4** Resumo compartilhado e cabeçalho/cripta do precon com busca e atalhos - LAY-03, LAY-04, LAY-05, LAY-22 **[Desenvolvedor]**
  Where: `app/models/deck/list_summary.rb` (`ListEntry` com `kind`, `ListSummary` sobre `Deck::Statistics`, `filter`), `DeckDetailComponent` (assinatura nova com slots `admin`/`footer`, cabeçalho, form GET `q`/`type`/`view`, atalhos, seção com resumos), `precons_controller.rb` (includes, params), `precons/show.html.erb`, `twda_decks/show.html.erb` (só adaptado à assinatura nova: painel no slot `admin`, comentário no `footer`, sem redesenho), `test/components/previews/components/deck_detail_component_preview.rb`, `app/assets/icons/arrow-down.svg`, `pt-BR.yml`, `_components.scss`. Testes de modelo LAY-22 (total, únicas e %, média com vírgula, mín./máx. vindos de `Statistics`, grupos, clã P2, disciplinas base P3, filtro por nome sem acento; `type` não filtra a cripta; linha sem carta contada pelo `kind`); controller LAY-22 com `q` sem resultado: seção mantida com “Nenhuma carta encontrada.”; controller LAY-03/04/05 com o precon de fixture (ordem dos blocos, rótulos literais, destinos dos links, badge omitido sem dado).
  Gate: `test/models/deck/list_summary_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(precons): redesenhar o cabeçalho e a cripta do detalhe`
- [ ] **S5** Biblioteca do precon: resumos, distribuição por tipo, pílulas e modos - LAY-23 **[Desenvolvedor]**
  Where: `Deck::ListSummary#library`, `DeckDetailComponent`, `precons/show.html.erb`. Testes: composição, foco principal, suporte = os dois tipos seguintes ao foco na distribuição (empate pelo nome), distribuição com tipo duplo contado em cada tipo e uma linha por carta, `type=` filtra, `view=grouped|flat` sem persistência, `view` inválido cai no padrão.
  Gate: `test/models/deck/list_summary_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(precons): resumir a biblioteca e filtrar por tipo`
- [ ] **S6** Cabeçalho e cartões de resumo do TWDA, comentário depois das listas - LAY-06, LAY-09, LAY-24, LAY-33 **[Desenvolvedor]**
  Where: `twda_decks_controller.rb` (`DETAIL_INCLUDES`), `twda_decks/show.html.erb`, `DeckDetailComponent`, `app/assets/icons/box-arrow-up-right.svg`. Testes: ordem cabeçalho → Cripta → Biblioteca → Comentário (slot `footer`); badges de resultado; “Pilotado por”; cinco cartões na ordem e todos os valores de LAY-33 (campo ausente omitido); link “Evento” só para `https?://`; destinos de carta, arquétipo, clã, disciplina e retorno.
  Gate: `test/controllers/twda_decks_controller_test.rb test/controllers/precons_controller_test.rb test/components/deck_detail_component_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(twda): reorganizar o cabeçalho e o resumo do detalhe`
- [ ] **S7** Painel administrativo preservado com histórico recolhido - LAY-08, LAY-26 **[Desenvolvedor]**
  Where: `twda_decks/_strategy_admin.html.erb` (`<details>`/`<summary>Histórico</summary>` sem `open`), `twda_decks/show.html.erb` (painel entre cabeçalho e Cripta). Testes com admin (formulário, “Identificar estratégia”, “Remover” só com correção, histórico fechado), usuário comum e visitante (nada do painel nem da auditoria no HTML).
  Gate: `test/controllers/twda_decks_controller_test.rb test/controllers/twda_deck_strategies_controller_test.rb test/integration/design_system_markup_test.rb`
  Commit: `feat(twda): recolher o histórico de correções do painel administrativo`
- [ ] **S8** Linhas TWDA: atributos da cripta, biblioteca agrupada, modos e linha não resolvida - LAY-07, LAY-25, LAY-35 **[Desenvolvedor]**
  Where: `DeckDetailComponent`, `twda_decks/show.html.erb`, `Deck::ListSummary` (entradas sem carta, `kind` de `deck_card.kind`). Resumos de seção na TWDA conforme Q8: `Section#summary` preenchido ou `[]`, testado no ramo escolhido. Testes: tipos duplos preservados, capacidade/grupo/clã/disciplinas na cripta, grupos com contagem e percentual sem somar híbrida duas vezes, código da expansão conforme P6 (recomendação: omitido no TWDA), `view=tactical|banner`, linha não resolvida sem link e com “não resolvida”, comentário e tipos da fonte.
  Gate: `test/controllers/twda_decks_controller_test.rb test/controllers/precons_controller_test.rb test/models/deck/list_summary_test.rb test/components/deck_detail_component_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(twda): detalhar as linhas da cripta e da biblioteca`
- [ ] **S9** Prévia da carta em foco, ponteiro e toque - LAY-39 **[Desenvolvedor]** (bloqueada até P1)
  Where: `DeckDetailComponent` (`<template>` por carta resolvida e botão “Prévia” com `IconComponent` `eye` como primeiro filho, `aria-expanded`/`aria-controls`), `app/assets/icons/eye.svg`, `app/javascript/controllers/card_preview_controller.js`, `CardsHelper#krcg_card_image_url` (se P1 = A; teste com nomes de artigo final, acento, ł/ø, grupo e ADV), `_legal`/`pt-BR.yml` se a origem mudar. Testes: template com tipo, nome, capacidade, metadados, cópias e `img alt` = nome; nenhum `<img>` de carta fora do template.
  Gate: `test/components/deck_detail_component_test.rb test/helpers/cards_helper_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/integration/shared_paths_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`).
  Commit: `feat(decks): abrir a prévia da carta nos detalhes`

### Fase 3 - coleção e decks

- [ ] **S10** Cabeçalho, estado vazio e resumos da coleção inteira - LAY-10, LAY-11, LAY-28, LAY-40 **[Desenvolvedor]**
  Where: `app/models/collection/summary.rb`, `collections_controller.rb`, `collections/show.html.erb`, `pt-BR.yml`. Testes de modelo LAY-40 (cópias, cripta/biblioteca e %, edições e cartas únicas com itens em mais de uma página); controller LAY-10 (ações com coleção vazia), LAY-11 (textos e ações), LAY-28 (link de importação real, sem “VDB”/“LackeyCCG”).
  Gate: `test/models/collection/summary_test.rb test/controllers/collections_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(colecao): resumir a coleção e redesenhar o estado vazio`
- [ ] **S11** Cartões da coleção com dados, edição, remoção e paginação - LAY-13, LAY-27, LAY-34 **[Desenvolvedor]**
  Where: `collections/show.html.erb` (grade de `CardComponent`), `collection_items/edit.html.erb`. Testes: cada cartão com carta, expansão, quantidade, condição, idioma, grupo/avançada, “Editar”, “Remover” com `turbo_confirm`; total, página e “Anterior”/“Próxima”; editar abre o formulário com os campos e erros atuais.
  Gate: `test/controllers/collections_controller_test.rb test/controllers/collection_items_controller_test.rb test/components/card_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(colecao): listar os itens em cartões responsivos`
- [ ] **S12** Stepper de quantidade com mínimo 1, só para o dono - LAY-37, LAY-41 **[Desenvolvedor]**
  Where: `config/routes.rb` + `test/fixtures/files/routes_snapshot.txt`, `app/controllers/collection_item_quantities_controller.rb`, `CollectionItem#step_quantity`, `collections/show.html.erb` (botões com `IconComponent` `dash-lg`/`plus-lg`; `app/assets/icons/dash-lg.svg`). Testes: +1 e −1 persistem e voltam à mesma página; −1 em 1 e +1 em 9999 não gravam e mostram erro sem aviso de sucesso; `step` inválido 422; item de outro usuário 404 sem alterar nem revelar dados.
  Gate: `test/controllers/collection_item_quantities_controller_test.rb test/models/collection_item_test.rb test/controllers/collections_controller_test.rb test/controllers/collection_items_controller_test.rb test/integration/collection_csv_round_trip_test.rb test/integration/bootstrap_integration_test.rb test/integration/design_system_markup_test.rb`
  Commit: `feat(colecao): ajustar a quantidade do item com os botões − e +`
- [ ] **S13** Importação da coleção preservada com o visual aprovado - LAY-12, LAY-31, LAY-32 **[Desenvolvedor]**
  Where: `collection_imports/new.html.erb`, `show.html.erb`, `_rows.html.erb` (só classes e tokens). Testes: textos e contrato de `new`; prévia com filtros, colunas, ações e paginação; relatório aplicado com download de rejeitadas; CSV exportado reimportável com as colunas reais.
  Gate: `test/controllers/collection_imports_controller_test.rb test/integration/collection_csv_round_trip_test.rb test/models/collection/csv_import_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `style(colecao): alinhar a importação ao visual da coleção`
- [ ] **S14** Cabeçalho de `/decks` com quatro métricas e tabela mantida - LAY-14, LAY-15, LAY-16, LAY-36 **[Desenvolvedor]**
  Where: `app/models/deck/list_overview.rb`, `decks/index.html.erb`, `pt-BR.yml`, `_components.scss`. Testes de modelo LAY-15 (média só com decks com cartas na seção, `nil` sem nenhum, públicos, legais); controller LAY-14 (título, badge, descrição, “Novo deck”, ordem das métricas), LAY-16 (sem decks: “Nenhum deck”, “—”, ação de criar), LAY-36 (colunas e badge TWDA).
  Gate: `test/models/deck/list_overview_test.rb test/models/deck/legality_test.rb test/controllers/decks_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): resumir os decks no cabeçalho da listagem`
- [ ] **S15** Formulário de novo deck: hierarquia, sugestões, cancelar e erros - LAY-17, LAY-19, LAY-21, LAY-29 **[Desenvolvedor]**
  Where: `decks/new.html.erb`, `decks/_form.html.erb` (ramo `new_record?`), `app/javascript/controllers/name_suggestion_controller.js`, `pt-BR.yml`. Testes: textos da captura, placeholder, quatro chips `button.name-suggestion[type=button]` (sem `.btn`) com o nome, “Cancelar” com `IconComponent` `x-lg` (TAI-29), “Cancelar” para `/decks` sem criar, nome inválido 422 com valor e erro sem criar; edição continua com o checkbox atual.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): redesenhar o formulário de novo deck com sugestões`
- [ ] **S16** Visibilidade escolhida na criação, privado por padrão - LAY-18, LAY-20 **[Desenvolvedor]**
  Where: `decks_controller.rb` (`deck_params` com `public`), `decks/_form.html.erb` (rádios com descrições). Testes: “Privado” marcado por padrão; criar público grava `public: true`; sem escolha fica privado; erro reapresenta a escolha sem criar; `user_id` alheio ignorado e deck privado continua invisível a outro usuário.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`).
  Commit: `feat(decks): escolher a visibilidade ao criar o deck`

## Checks

**C1** - Sidebar anônima e autenticada (admin) igual à captura (LAY-01)
Proof: browser captures/menu.running.png

**C2** - Detalhe `/precons/sw-pb` igual à captura a 1024px, sem overflow a 320px e 768px (LAY-03)
Proof: browser captures/precons.running.png

**C3** - Detalhe `/twda/10109` como visitante e como admin igual à captura (LAY-06)
Proof: browser captures/twda.running.png

**C4** - `/collection` vazia e preenchida igual à captura (LAY-10)
Proof: browser captures/collection.running.png

**C5** - Cabeçalho de `/decks` igual à captura (LAY-14)
Proof: browser captures/decks-header.running.png

**C6** - `/decks/new` igual à captura (LAY-17)
Proof: browser captures/decks-new.running.png

**C7** - Prévia abre em ponteiro e foco no desktop e pelo botão “Prévia” em toque, e fecha (LAY-39)
Proof: walk - `/precons/sw-pb` e `/twda/10109`, ponteiro, Tab e emulação de toque

**C8** - Chip de sugestão preenche o Nome sem enviar (LAY-29)
Proof: walk - `/decks/new`, clicar em cada chip e conferir que a URL e a lista de decks não mudam

**C9** - Chip de disciplina do filtro troca o SVG ao ciclar inferior → superior → nenhum (LAY-38)
Proof: walk - `/cards?kind=crypt`, ciclar Animalism e Auspex

**C10** - Flight, Judgment e Vision mostram o ícone KRCG certo (LAY-38)
Proof: walk - página de uma carta com cada uma e comparação com `static.krcg.org/svg/disc/inf/{flight,jus,vin}.svg`

## Handoff

The feature's live state, written as it happens - a compaction gives no warning.

**Settled mid-build:** none
**Dispatched:** none
**Walked:** none
