# Layout Adjustments Tasks

**Approved**: 2026-12-20 - user: "aprovo as tarefas"
**Approved**: 2026-12-24 - user: "D6 B (extrair subcomponentes do componente do deck e reutilizar nas páginas), D7 A (a lista compacta inclui as cartas já presentes), D8 B (o N é o total de candidatas), D9 A (falha do + Adicionar na página da carta). Critérios e tarefas APROVADOS." - incremento S19-S29 (ajustes 7 e 8), relayed pelo Orquestrador; a linha acima vale para S1-S18.
**Approved**: 2026-12-24 - user: "spec aprovada pode implementar." - incremento S30-S34 (ajustes 9 e 10), relayed pelo Orquestrador.
**Approved**: 2026-12-25 - user: "aprovado, seguir com as recomendações." - incremento S35-S38 (ajuste 11) e S40-S43 (correção das telas, Q20), relayed pelo Orquestrador; LAY-97 e a S39 do rascunho saíram (E5 = B).
**Approved**: 2026-12-25 - user: "R1. A, R2. A, R3. A" - incremento S44-S48 (correção final das telas), relayed pelo Orquestrador.
**Approved**: 2026-12-26 - user: "U1 B, U2 A, U3 C, U4 A, aprovo" - incremento S52-S55 (Fase 12, biblioteca padronizada), relayed pelo Orquestrador. W1 e W2 respondidas pelo usuário em 2026-12-26 ("W1. A, W2.A", relayed pelo Orquestrador): a S56 entra na mesma aprovação.

**Slice gate**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test <arquivos do "Gate" da fatia> -v`
**Run all**: `flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test test/components/krcg_icon_component_test.rb test/helpers/cards_helper_test.rb test/components/discipline_chip_component_test.rb test/components/deck_detail_component_test.rb test/controllers/cards_controller_test.rb test/integration/design_system_markup_test.rb test/integration/account_nav_test.rb test/integration/shared_paths_test.rb test/models/deck/list_summary_test.rb test/models/catalog/card_image_test.rb test/models/catalog/card_image_download_test.rb test/integration/card_images_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/models/collection/summary_test.rb test/controllers/collections_controller_test.rb test/controllers/collection_items_controller_test.rb test/controllers/collection_item_quantities_controller_test.rb test/models/collection_item_test.rb test/controllers/collection_imports_controller_test.rb test/integration/collection_csv_round_trip_test.rb test/models/deck/list_overview_test.rb test/controllers/decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/button_component_test.rb test/components/toggle_chip_component_test.rb test/components/nav_tabs_component_test.rb test/components/pagination_component_test.rb test/components/icon_component_test.rb test/components/previews_test.rb test/integration/design_tokens_contrast_test.rb test/integration/design_docs_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/models/deck/suggestions_test.rb test/controllers/admin/strategies_controller_test.rb test/controllers/twda_deck_strategies_controller_test.rb test/controllers/deck_imports_controller_test.rb test/components/deck_section_component_test.rb test/components/card_preview_component_test.rb test/components/distribution_component_test.rb test/components/stat_box_component_test.rb test/helpers/deck_summary_helper_test.rb test/helpers/decks_helper_test.rb test/models/user/style_profile_test.rb -v | sed -E 's/#test_/# /'`
**Build**: `env RAILS_ENV=test bin/rails zeitwerk:check; flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci`

Pré-condição da worktree (antes de `validate_tasks.py --execute`): `bundle config set --local path vendor/bundle && bundle install && bin/rails dartsass:build`. Nenhuma gem nova; sem teste de navegador (AD-014). Bateria sempre sob o `flock`, sem editar a árvore enquanto roda. Dimensionamento por `dimensionar-gate-de-testes` em **modo manual** (o repositório não tem `bin/testes-afetados` nem `test/categorias.yml`): o `Gate` de cada fatia é o N2 = testes diretos + testes que citam o símbolo alterado (`grep -rlw`) + a fronteira de layout (`design_system_markup_test.rb`, `design_tokens_contrast_test.rb`, `legacy_references_test.rb`, `previews_test.rb` quando a fatia toca componente, SCSS ou helper compartilhado). S2 e S3 mexem em helper, partial e SCSS renderizados em todas as páginas: o gate delas escala para N3 (`Build`). N3 também no fim de cada fase. Gate abaixo do exigido é PARTIAL. Cada teste começa pelo ID (`test "LAY-22 ..."`). Rota nova atualiza `test/fixtures/files/routes_snapshot.txt`. Commits em Conventional Commits pt-BR (`tipo(escopo): descrição`), validados por `check_commit.py`, com o rodapé `Co-Authored-By` da sessão. Papel de todas as fatias: **Desenvolvedor** (executor único, uma fase por janela, fases em sequência - Q6 = A); Designer não é necessário, as capturas e o design fixam o visual.

Decisões do design respondidas pelo usuário em 2026-12-20 (`spec.md` `## Answers`); nenhuma aberta. A Fase 1 (S1-S3) não depende das imagens. As imagens das cartas entram só na S10, um commit isolado que o usuário pode descartar antes de um push; nenhum download acontece antes da S9.

## Slices

### Fase 1 - ícones KRCG, créditos e sidebar

- [x] **S1** Renderizador KRCG e créditos: SVGs copiados, componente, aviso legal - LAY-42 **[Desenvolvedor]**
  Where: `app/assets/krcg/{disc/inf,disc/sup,icon}/*.svg` baixados de `https://static.krcg.org/svg/...` com `curl` (sem prólogo XML/DOCTYPE), `app/assets/krcg/NOTICE.md`; `app/shared/components/krcg_icon_component.rb`; `app/shared/partials/_legal.html.erb`, `config/locales/pt-BR.yml` (`icons_notice`). Testes do componente (nome acessível com e sem rótulo, mapa `fli`/`jud`/`viz`, superior sem arquivo → `nil`, tipo sem SVG → `nil`, nenhum arquivo com `none`) nomeados LAY-38; teste LAY-42 no rodapé (Dark Pack, `copyright`, novo `icons_notice`).
  Gate: `test/components/krcg_icon_component_test.rb test/integration/shared_paths_test.rb test/integration/design_system_markup_test.rb test/integration/legacy_references_test.rb test/integration/design_docs_test.rb`
  Commit: `feat(icones): copiar os SVGs da KRCG e creditar sob o Dark Pack`
- [x] **S2** SVGs em todas as páginas de disciplina e tipo; fonte Ankha retirada - LAY-38 **[Desenvolvedor]**
  Where: `CardsHelper` (helpers de ícone, `card_attribute_icons`, `card_discipline_chips`, `filter_checkboxes`; remove `DISCIPLINE_ICONS`/`CARD_TYPE_ICONS`), `DisciplineChipComponent` + `discipline_chip_controller.js`, `cards/show`, `cards/_search_form` (tipos e disciplinas), `cards/_results` (coluna Tipo), `precons/show` e `twda_decks/show` (tipos das linhas, disciplinas do arquétipo), `twda_decks/index` (select em texto, SVGs na coluna Arquétipo, Q5 = A; mapa `fli`/`jud`/`viz`, Q9 = A), `decks/_statistics`, `style_profiles/show`, `style_profiles/_buckets`, `deck_suggestions/show`, `DeckDetailComponent`, `_icons.scss` (sai `ankha2.otf`), `app/assets/fonts/ankha2.otf`. Reescrever no lugar as asserções de glifo listadas em `design.md` Risks (mesmo número ou mais), inclusive `cards_controller_test.rb:689-690`, que passa a afirmar o SVG `combat`; as de clã não mudam. Um teste LAY-38 por view listada, mais tipo duplo com os dois ícones e sem linha duplicada, e texto sem ícone para disciplina sem SVG.
  Gate: N3 (`Build`) - `CardsHelper`, `DisciplineChipComponent`, `DeckDetailComponent`, `_components.scss` e `_icons.scss` são compartilhados; antes, como N1 rápido: `test/components/krcg_icon_component_test.rb test/helpers/cards_helper_test.rb test/components/discipline_chip_component_test.rb test/components/deck_detail_component_test.rb test/controllers/cards_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/decks_controller_test.rb`
  Commit: `feat(icones): exibir disciplinas e tipos com os SVGs da KRCG`
- [x] **S3** Grupos da sidebar com ícone, título e fio; casca preservada nas seis telas - LAY-01, LAY-02, LAY-30 **[Desenvolvedor]**
  Where: `_sidebar.html.erb`, `app/assets/icons/{book-half,layers,gear,inventory}.svg`, `_components.scss` (`.sidebar-heading`, `.sidebar-heading-rule`, links, ativo). LAY-01 anônimo e autenticado (admin vê os quatro grupos), ordem, ícone 18px `aria-hidden`, sem `<hr>`, valores do SCSS; LAY-02 `aria-current` mantido; LAY-30 navbar, sidebar e breadcrumb em `/precons/:id`, `/twda/:id`, `/collection`, `/decks`, `/decks/new` e `/collection/import/new`.
  Gate: N3 (`Build`) - a sidebar é renderizada em todas as páginas; antes, como N1 rápido: `test/integration/account_nav_test.rb test/integration/design_system_markup_test.rb test/controllers/deck_suggestions_controller_test.rb`. Este N3 também fecha a fase.
  Commit: `feat(sidebar): destacar os grupos com ícone, título e fio`

### Fase 2 - detalhes de precon e TWDA

- [x] **S4** Resumo compartilhado e cabeçalho/cripta do precon com busca e atalhos - LAY-03, LAY-04, LAY-05, LAY-22 **[Desenvolvedor]**
  Where: `app/models/deck/list_summary.rb` (`ListEntry` com `kind`, `ListSummary` sobre `Deck::Statistics`, `filter`), `DeckDetailComponent` (assinatura nova com slots `admin`/`footer`, cabeçalho, form GET `q`/`type`/`view`, atalhos, seção com resumos), `precons_controller.rb` (includes, params), `precons/show.html.erb`, `twda_decks/show.html.erb` (só adaptado à assinatura nova: painel no slot `admin`, comentário no `footer`, sem redesenho), `test/components/previews/components/deck_detail_component_preview.rb`, `app/assets/icons/arrow-down.svg`, `pt-BR.yml`, `_components.scss`. Testes de modelo LAY-22 (total, únicas e %, média com vírgula, mín./máx. vindos de `Statistics`, grupos, todos os clãs por cópias (Q3 = C), três disciplinas base mais frequentes com empate pela abreviação (Q4 = B), filtro por nome sem acento; `type` não filtra a cripta; linha sem carta contada pelo `kind`); controller LAY-22 com `q` sem resultado: seção mantida com “Nenhuma carta encontrada.”; controller LAY-03/04/05 com o precon de fixture (ordem dos blocos, rótulos literais, destinos dos links, badge omitido sem dado).
  Gate: `test/models/deck/list_summary_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(precons): redesenhar o cabeçalho e a cripta do detalhe`
- [x] **S5** Biblioteca do precon: resumos, distribuição por tipo, pílulas e modos - LAY-23 **[Desenvolvedor]**
  Where: `Deck::ListSummary#library`, `DeckDetailComponent`, `precons/show.html.erb`. Testes: composição, foco principal, suporte = os dois tipos seguintes ao foco na distribuição (empate pelo nome), distribuição com tipo duplo contado em cada tipo e uma linha por carta, `type=` filtra, `view=grouped|flat` sem persistência, `view` inválido cai no padrão.
  Gate: `test/models/deck/list_summary_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(precons): resumir a biblioteca e filtrar por tipo`
- [x] **S6** Cabeçalho e cartões de resumo do TWDA, comentário depois das listas - LAY-06, LAY-09, LAY-24, LAY-33 **[Desenvolvedor]**
  Where: `twda_decks_controller.rb` (`DETAIL_INCLUDES`), `twda_decks/show.html.erb`, `DeckDetailComponent`, `app/assets/icons/box-arrow-up-right.svg`. Testes: ordem cabeçalho → Cripta → Biblioteca → Comentário (slot `footer`); badges de resultado; “Pilotado por”; cinco cartões na ordem e todos os valores de LAY-33 (campo ausente omitido); link “Evento” só para `https?://`; destinos de carta, arquétipo, clã, disciplina e retorno.
  Gate: `test/controllers/twda_decks_controller_test.rb test/controllers/precons_controller_test.rb test/components/deck_detail_component_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(twda): reorganizar o cabeçalho e o resumo do detalhe`
- [x] **S7** Painel administrativo preservado com histórico recolhido - LAY-08, LAY-26 **[Desenvolvedor]**
  Where: `twda_decks/_strategy_admin.html.erb` (`<details>`/`<summary>Histórico</summary>` sem `open`), `twda_decks/show.html.erb` (painel entre cabeçalho e Cripta). Testes com admin (formulário, “Identificar estratégia”, “Remover” só com correção, histórico fechado), usuário comum e visitante (nada do painel nem da auditoria no HTML).
  Gate: `test/controllers/twda_decks_controller_test.rb test/controllers/twda_deck_strategies_controller_test.rb test/integration/design_system_markup_test.rb`
  Commit: `feat(twda): recolher o histórico de correções do painel administrativo`
- [x] **S8** Linhas e resumos TWDA: atributos da cripta, biblioteca agrupada, resumos de seção, modos e linha não resolvida - LAY-07, LAY-25, LAY-35, LAY-43 **[Desenvolvedor]**
  Where: `DeckDetailComponent`, `twda_decks/show.html.erb`, `Deck::ListSummary` (entradas sem carta, `kind` de `deck_card.kind`). Resumos de seção na TWDA como no precon (Q8 = A, LAY-43), com linhas não resolvidas nos totais e tipos de origem e fora das médias. Testes: tipos duplos preservados, capacidade/grupo/clã/disciplinas na cripta, grupos com contagem e percentual sem somar híbrida duas vezes, nenhum código da expansão (Q7 = A), `view=tactical|banner`, linha não resolvida sem link e com “não resolvida”, comentário e tipos da fonte.
  Gate: `test/controllers/twda_decks_controller_test.rb test/controllers/precons_controller_test.rb test/models/deck/list_summary_test.rb test/components/deck_detail_component_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(twda): detalhar as linhas da cripta e da biblioteca`
- [x] **S9** Nome local da imagem e tarefa de download reproduzível, sem baixar nada - LAY-44 **[Desenvolvedor]**
  Where: `app/models/catalog/card_image.rb` (`file_name`, `path`, `available?`), `app/models/catalog/card_image_download.rb` (adaptador HTTP injetável, `.part` + rename, assinatura JPEG, `FORCE=1`, `NOTICE.md`, status 1 em falha), `lib/tasks/catalog.rake` (`catalog:card_images`), `config/application.rb` (`config.x.card_images_dir`). Testes de modelo LAY-44 para a regra do nome (artigo final, ł/ø, acento, grupo, ANY, ADV) e da tarefa com adaptador falso e pasta temporária (pula existente, repõe com `FORCE`, falha não grava nem interrompe, sem arquivo truncado, nada fora da pasta). Nenhuma requisição real.
  Gate: `test/models/catalog/card_image_test.rb test/models/catalog/card_image_download_test.rb test/integration/catalog_import_task_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(catalogo): preparar a tarefa de download das imagens de carta`
- [x] **S10** Imagens das cartas no repositório (commit isolado, descartável antes do push) - LAY-45 **[Desenvolvedor]**
  Rodar uma vez `bin/rails catalog:card_images` contra `vtes_development` (rede só aqui), conferir zero falhas e o total igual ao número de cartas do catálogo. O commit contém só `public/card-images/**` (JPEGs e `NOTICE.md`), `test/integration/card_images_test.rb` (LAY-45: cada arquivo casa `\A[a-z0-9]+\.jpg\z` e começa por `FF D8 FF`; `NOTICE.md` com origem, data e Dark Pack; rodapé com o crédito das imagens) e a linha de crédito em `config/locales/pt-BR.yml`. Nenhum código. Se o usuário descartar este commit, tirar `test/integration/card_images_test.rb` do `Run all` no mesmo passo.
  Gate: `test/integration/card_images_test.rb test/integration/shared_paths_test.rb test/integration/design_system_markup_test.rb`
  Commit: `chore(catalogo): adicionar as imagens das cartas copiadas da KRCG`
- [x] **S11** Prévia da carta em foco, ponteiro e toque, com imagem local - LAY-39 **[Desenvolvedor]**
  Where: `DeckDetailComponent` (`<template>` por carta resolvida, `<img>` de `Catalog::CardImage.path` só quando `available?`, botão “Prévia” com `IconComponent` `eye` como primeiro filho, `aria-expanded`/`aria-controls`), `app/assets/icons/eye.svg`, `app/javascript/controllers/card_preview_controller.js`. Testes com `card_images_dir` apontado para uma pasta temporária (não dependem da S10): template com tipo, nome, capacidade, metadados, cópias e `img alt` = nome e `src` local; carta sem arquivo → template sem `<img>`; nenhum `<img>` de carta fora do template; nenhuma URL `krcg.org` no HTML.
  Gate: `test/components/deck_detail_component_test.rb test/models/catalog/card_image_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/integration/shared_paths_test.rb test/components/previews_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`).
  Commit: `feat(decks): abrir a prévia da carta nos detalhes`

### Fase 3 - coleção e decks

- [x] **S12** Cabeçalho, estado vazio e resumos da coleção inteira - LAY-10, LAY-11, LAY-28, LAY-40 **[Desenvolvedor]**
  Where: `app/models/collection/summary.rb`, `collections_controller.rb`, `collections/show.html.erb`, `pt-BR.yml`. Testes de modelo LAY-40 (cópias, cripta/biblioteca e %, edições e cartas únicas com itens em mais de uma página); controller LAY-10 (ações com coleção vazia), LAY-11 (textos e ações), LAY-28 (link de importação real, sem “VDB”/“LackeyCCG”).
  Gate: `test/models/collection/summary_test.rb test/controllers/collections_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(colecao): resumir a coleção e redesenhar o estado vazio`
- [x] **S13** Cartões da coleção com dados, edição, remoção e paginação - LAY-13, LAY-27, LAY-34 **[Desenvolvedor]**
  Where: `collections/show.html.erb` (grade de `CardComponent`), `collection_items/edit.html.erb`. Testes: cada cartão com carta, expansão, quantidade, condição, idioma, grupo/avançada, “Editar”, “Remover” com `turbo_confirm`; total, página e “Anterior”/“Próxima”; editar abre o formulário com os campos e erros atuais.
  Gate: `test/controllers/collections_controller_test.rb test/controllers/collection_items_controller_test.rb test/components/card_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(colecao): listar os itens em cartões responsivos`
- [x] **S14** Stepper de quantidade com mínimo 1, só para o dono - LAY-37, LAY-41 **[Desenvolvedor]**
  Where: `config/routes.rb` + `test/fixtures/files/routes_snapshot.txt`, `app/controllers/collection_item_quantities_controller.rb`, `CollectionItem#step_quantity`, `collections/show.html.erb` (botões com `IconComponent` `dash-lg`/`plus-lg`; `app/assets/icons/dash-lg.svg`). Testes: +1 e −1 persistem e voltam à mesma página; −1 em 1 e +1 em 9999 não gravam e mostram erro sem aviso de sucesso; `step` inválido 422; item de outro usuário 404 sem alterar nem revelar dados.
  Gate: `test/controllers/collection_item_quantities_controller_test.rb test/models/collection_item_test.rb test/controllers/collections_controller_test.rb test/controllers/collection_items_controller_test.rb test/integration/collection_csv_round_trip_test.rb test/integration/bootstrap_integration_test.rb test/integration/design_system_markup_test.rb`
  Commit: `feat(colecao): ajustar a quantidade do item com os botões − e +`
- [x] **S15** Importação da coleção preservada com o visual aprovado - LAY-12, LAY-31, LAY-32 **[Desenvolvedor]**
  Where: `collection_imports/new.html.erb`, `show.html.erb`, `_rows.html.erb` (só classes e tokens). Testes: textos e contrato de `new`; prévia com filtros, colunas, ações e paginação; relatório aplicado com download de rejeitadas; CSV exportado reimportável com as colunas reais.
  Gate: `test/controllers/collection_imports_controller_test.rb test/integration/collection_csv_round_trip_test.rb test/models/collection/csv_import_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `style(colecao): alinhar a importação ao visual da coleção`
- [x] **S16** Cabeçalho de `/decks` com quatro métricas e tabela mantida - LAY-14, LAY-15, LAY-16, LAY-36 **[Desenvolvedor]**
  Where: `app/models/deck/list_overview.rb`, `decks/index.html.erb`, `pt-BR.yml`, `_components.scss`. Testes de modelo LAY-15 (média só com decks com cartas na seção, `nil` sem nenhum, públicos, legais); controller LAY-14 (título, badge, descrição, “Novo deck”, ordem das métricas), LAY-16 (sem decks: “Nenhum deck”, “—”, ação de criar), LAY-36 (colunas e badge TWDA).
  Gate: `test/models/deck/list_overview_test.rb test/models/deck/legality_test.rb test/controllers/decks_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): resumir os decks no cabeçalho da listagem`
- [x] **S17** Formulário de novo deck: hierarquia, sugestões, cancelar e erros - LAY-17, LAY-19, LAY-21, LAY-29 **[Desenvolvedor]**
  Where: `decks/new.html.erb`, `decks/_form.html.erb` (ramo `new_record?`), `app/javascript/controllers/name_suggestion_controller.js`, `pt-BR.yml`. Testes: textos da captura, placeholder, quatro chips `button.name-suggestion[type=button]` (sem `.btn`) com o nome, “Cancelar” com `IconComponent` `x-lg` (TAI-29), “Cancelar” para `/decks` sem criar, nome inválido 422 com valor e erro sem criar; edição continua com o checkbox atual.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): redesenhar o formulário de novo deck com sugestões`
- [x] **S18** Visibilidade escolhida na criação, privado por padrão - LAY-18, LAY-20 **[Desenvolvedor]**
  Where: `decks_controller.rb` (`deck_params` com `public`), `decks/_form.html.erb` (rádios com descrições). Testes: “Privado” marcado por padrão; criar público grava `public: true`; sem escolha fica privado; erro reapresenta a escolha sem criar; `user_id` alheio ignorado e deck privado continua invisível a outro usuário.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`).
  Commit: `feat(decks): escolher a visibilidade ao criar o deck`

### Fase 4 - botões preenchidos (ajuste 7)

Um Desenvolvedor; depende das fases 1-3 (feitas). As fatias seguem em ordem. Fatia que muda SCSS roda `bin/rails dartsass:build` antes do gate, porque os testes leem o CSS compilado. Asserção de contorno é reescrita no lugar, com o mesmo número ou mais (`check_commit.py`). Nas fatias a partir da S19, teste com ID LAY só entra em arquivo do `Run all`; os outros arquivos do gate são regressão.

- [x] **S19** Variantes preenchidas, neutro, perigo próprio e carmim só na ação principal - LAY-47, LAY-49, LAY-51 **[Desenvolvedor]**
  Where: `button_component.rb` e preview, `_bootstrap_theme.scss`, `tokens.css` (token de perigo), `DESIGN.md` §Buttons e `.impeccable/design.json`, `decks/_strategy.html.erb`, `twda_decks/_strategy_admin.html.erb`, `admin/strategies/index.html.erb`. Depende de: nenhuma. Testes: LAY-47 classe por variante, tamanho, ícone e erro do botão só com ícone; LAY-49 e LAY-51 contraste ≥ 4,5:1 em repouso e hover e fundos distintos; LAY-49 nenhum `.btn-primary` em `/decks/:id` com deck classificado, `/twda/:id` como admin e `/admin/strategies`; LAY-51 `.btn-danger` nas duas correções de estratégia e `turbo_confirm` mantido onde existe.
  Gate: N3 (`Build`); antes, como N1 rápido: `test/components/button_component_test.rb test/integration/bootstrap_integration_test.rb test/integration/design_docs_test.rb test/integration/account_nav_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/twda_deck_strategies_controller_test.rb test/controllers/admin/strategies_controller_test.rb`
  Commit: `feat(botoes): preencher as variantes neutra e de perigo`
- [x] **S20** Nenhum `btn-outline-*` e `btn-link` só no menu de conta - LAY-46, LAY-50, LAY-54, LAY-55 **[Desenvolvedor]**
  Where: os arquivos de “Classes literais” em `design.md`, `collections/show.html.erb`, `_bootstrap_theme.scss` (saem `.btn-outline-secondary` e `main .btn-link`). Depende de: S19. Testes: LAY-46 varre `app/views`, `app/shared`, `app/helpers` e `app/javascript`; LAY-50 cada ação listada na spec com `.btn-secondary`, destino, ícone e nome acessível; LAY-54 links de navbar, sidebar e texto sem `.btn-secondary` e com `aria-current`; LAY-55 “Meu estilo” e “Cancelar”.
  Gate: N3 (`Build`); antes, como N1 rápido: `test/components/button_component_test.rb test/integration/bootstrap_integration_test.rb test/integration/design_docs_test.rb test/integration/account_nav_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb test/components/toggle_chip_component_test.rb test/components/discipline_chip_component_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/controllers/cards_controller_test.rb test/controllers/collections_controller_test.rb test/controllers/collection_items_controller_test.rb test/controllers/collection_imports_controller_test.rb test/controllers/deck_imports_controller_test.rb test/controllers/deck_suggestions_controller_test.rb`
  Commit: `feat(botoes): retirar o contorno dos botões das telas`
- [x] **S21** Chips, filtros, modos e selos de total - LAY-53, LAY-56 **[Desenvolvedor]**
  Where: `_bootstrap_theme.scss`, `_components.scss`, `toggle_chip_component`, `discipline_chip_component`, `nav_tabs_component`, `deck_detail_component.html.erb`, `collections/show.html.erb`, `decks/index.html.erb`, `DESIGN.md` §Chips. Depende de: S20. Testes: LAY-53 repouso neutro, marcado `--selected-bg`/`--accent-primary`/600 e cor do lado em `[data-kind]`, bordas sem cor própria, nenhum chip `.btn-primary`; LAY-56 selos sem `border-secondary`/`text-body`, tokens e contraste.
  Gate: `test/components/toggle_chip_component_test.rb test/components/toggle_group_component_test.rb test/components/discipline_chip_component_test.rb test/components/nav_tabs_component_test.rb test/components/filter_group_component_test.rb test/components/button_component_test.rb test/integration/bootstrap_integration_test.rb test/integration/design_docs_test.rb test/integration/account_nav_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/cards_controller_test.rb test/controllers/home_controller_test.rb test/controllers/collections_controller_test.rb test/controllers/collection_imports_controller_test.rb test/controllers/decks_controller_test.rb`
  Commit: `feat(botoes): preencher chips, modos e selos de total`
- [x] **S22** Demais controles, foco e bordas de caixas e campos - LAY-48, LAY-52, LAY-57 **[Desenvolvedor]**
  Where: `_bootstrap_theme.scss`, `_components.scss`, `_base.scss` se o `summary` exigir, `DESIGN.md` (paginação e controles). Depende de: S21. Testes sobre o CSS compilado: LAY-48 um caso por controle da lista da spec (fundo opaco, borda 1px `transparent` ou igual ao fundo), “Histórico” com seta e fechado; LAY-52 foco 2px, halo em `main`, `Highlight` e chip marcado com 2px; LAY-57 bordas de caixas e campos com os valores de hoje.
  Gate: `test/components/pagination_component_test.rb test/components/nav_tabs_component_test.rb test/components/card_component_test.rb test/components/form_field_component_test.rb test/components/button_component_test.rb test/integration/bootstrap_integration_test.rb test/integration/design_docs_test.rb test/integration/account_nav_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb test/integration/public_error_pages_test.rb test/controllers/collections_controller_test.rb test/controllers/collection_imports_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/decks_controller_test.rb`
  Fim de fase: N3 (`Build`).
  Commit: `feat(botoes): preencher paginação, abas e controles da moldura`

### Fase 5 - página do deck: cabeçalho, remoção e listas (ajuste 8)

Um Desenvolvedor; depende da Fase 4 (os botões já nascem preenchidos). As fatias seguem em ordem. D6 = B: a S25 extrai os subcomponentes. Captura: `.specs/features/layout-adjustments/captures/deck.html`.

- [x] **S23** Cabeçalho do deck, barra de ações e estratégia - LAY-59, LAY-60, LAY-75 **[Desenvolvedor]**
  Where: `concerns/deck_page.rb`, `Deck#lines` (`card_disciplines: :discipline`), `decks/show.html.erb`, `decks/_header.html.erb` (novo), `decks/_strategy.html.erb`, `_components.scss`, `pt-BR.yml`. As tabelas de cripta e biblioteca ficam como estão até a S25. Depende de: S22. Testes: LAY-59 selos, clãs por cópias, “Grupos a–b”/“Grupo N”, parte sem dado omitida, mensagens de ilegalidade; LAY-60 dono, outro usuário e visitante; LAY-75 pílula, formulário, “Remover” e “corrigida” ao dono, só a estratégia visível ao visitante, e 422 da estratégia ainda renderiza a página.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/models/deck/list_summary_test.rb test/models/deck/legality_test.rb test/models/deck/statistics_test.rb test/helpers/decks_helper_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): redesenhar o cabeçalho da página do deck`
- [x] **S24** Remoção do deck pelo modal - LAY-61 **[Desenvolvedor]**
  Where: `decks/show.html.erb`, partial `decks/_delete_modal.html.erb`, `_components.scss`, `pt-BR.yml`. Depende de: S23. Testes: gatilho `data-bs-toggle="modal"`, título, texto com o nome escapado, “Cancelar” com `data-bs-dismiss`, um só formulário `DELETE` do deck e dentro do modal, `DELETE` leva a `/decks` com o aviso, modal ausente para quem não é dono.
  Gate: `test/controllers/decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): confirmar a remoção do deck num modal`
- [x] **S25** Cripta e biblioteca com resumos, grupos e filtro por tipo - LAY-62, LAY-65, LAY-66, LAY-67 **[Desenvolvedor]**
  Primeiro a extração, sem mudar precon e TWDA e com os testes atuais delas sem edição; depois a página do deck.
  Where: `deck_section_component` e `card_preview_component` (novos, com teste e preview), `deck_detail_component` (passa a compô-los), `DESIGN.md` (componentes novos, BSD-25), `deck_summary_helper.rb`, `decks_controller.rb` (`type`), `decks/show.html.erb`, `decks/_line_controls.html.erb` (recebe o formulário e o “Remover” atuais), `decks/_statistics.html.erb`; sai `decks/_section.html.erb`. Depende de: S24. Testes: LAY-62 atributos da linha, avançada, grupos sem duplicar carta de tipo múltiplo, selo “Nx” ao visitante; LAY-65/66 descrições, resumos, distribuição, `?type=` filtra e não persiste, tipo desconhecido, formulário `deck-filter` com a URL do deck; LAY-67 cada valor de hoje e a nota de sobreposição; deck vazio. Incluir `test/components/deck_section_component_test.rb` e `test/components/card_preview_component_test.rb` no `Run all`.
  Gate: N3 (`Build`), porque a extração muda um componente compartilhado; antes, como N1 rápido: `test/components/deck_section_component_test.rb test/components/card_preview_component_test.rb test/integration/design_docs_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/models/deck/list_summary_test.rb test/models/deck/statistics_test.rb test/helpers/decks_helper_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): resumir e agrupar a cripta e a biblioteca do deck`
- [x] **S26** Steppers e remoção na linha, só do dono - LAY-63, LAY-64 **[Desenvolvedor]**
  Where: `decks/_line_controls.html.erb`, `_components.scss`, `pt-BR.yml`; rotas e `DeckCardsController` não mudam. Depende de: S25. Testes: LAY-63 rótulos, valores ∓1 enviados, desabilitado em 1 e em 999, gravação com “Quantidade atualizada.”, valor inválido 422 com a quantidade anterior e o erro, × com confirmação; LAY-64 `POST`, `PATCH` e `DELETE` contra deck alheio público e privado → 404 sem mudança.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`).
  Commit: `feat(decks): ajustar as quantidades do deck com − e +`

### Fase 6 - sugestões compactas e edição (ajuste 8)

Um Desenvolvedor; depende da Fase 5. D7 = A, D8 = B, D9 = A.

- [x] **S27** Lista compacta de sugestões com abas - LAY-68, LAY-69, LAY-71, LAY-72 **[Desenvolvedor]**
  Where: `deck/suggestions.rb` (`per_page:`), `deck_suggestions_controller.rb`, `deck_suggestions/compact.html.erb`, `decks/show.html.erb`, `pt-BR.yml`. Depende de: S26. Testes: modelo LAY-68 com `per_page` 6, ordem atual e 50 por padrão; controller LAY-68 linha de cripta e de biblioteca, frequência arredondada, “Nx no deck” em carta já presente (D7 = A), `[N]` = total com mais de 6 candidatas e só 6 linhas (D8 = B); LAY-69 cada aba com o total da sua seção em `[N]`, aba inválida cai em “Todas”, nada gravado; LAY-71 link `_top` e a página completa intacta; LAY-72 os dois textos.
  Gate: `test/models/deck/suggestions_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/decks_controller_test.rb test/helpers/deck_suggestions_helper_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): listar as sugestões da TWDA na página do deck`
- [x] **S28** Adicionar sugestão, prévia, visitante e composição final - LAY-58, LAY-70, LAY-73, LAY-74 **[Desenvolvedor]**
  Where: `deck_suggestions/compact.html.erb` (reutiliza o `CardPreviewComponent` da S25), `decks/show.html.erb`, `_components.scss`, `pt-BR.yml`. Depende de: S27. Testes: LAY-58 ordem dos blocos, colunas, moldura e seções vindas do subcomponente comum; LAY-70 carta nova, carta existente somada, falha em 999 sem alterar e com o erro na página da carta (D9 = A); LAY-73 visitante e outro usuário sem frames nem controles, frame compacto alheio 404; LAY-74 rodapés “Cópias no deck” e “Presença TWDA”, imagem só local, ids sem repetição.
  Gate: `test/components/card_preview_component_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/integration/design_docs_test.rb test/integration/shared_paths_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): adicionar e pré-visualizar as cartas sugeridas`
- [x] **S29** Edição do deck no visual da criação - LAY-76, LAY-77, LAY-78 **[Desenvolvedor]**
  Where: `decks/_form.html.erb`, `decks/edit.html.erb`, `pt-BR.yml`; captura `.specs/features/layout-adjustments/captures/decks-new.png`. Depende de: S22 (independente de S23-S28; fica por último). Testes: LAY-76 título, nome atual, rádio da visibilidade atual, sem chips; salvar nome e visibilidade; LAY-77 “Cancelar” leva a `/decks/:id`; LAY-78 422 com valores, visibilidade e erros, sem gravar. O teste do checkbox (`decks_controller_test.rb:593`) passa a afirmar os rádios; os da criação não mudam.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`), `check_proofs.py`, Verifier e telas.
  Commit: `feat(decks): editar o deck no visual da criação`

### Fase 7 - coluna única, barras e prévia em texto (ajustes 9 e 10)

Um Desenvolvedor; depende das fases 4 a 6. As fatias seguem em ordem. Fatia que muda SCSS roda `bin/rails dartsass:build` antes do gate. Asserção do layout anterior é reescrita no lugar, com o mesmo número ou mais.

- [x] **S30** Página do deck em coluna única centralizada, sem “Meu estilo”, com a lixeira na linha - LAY-79, LAY-81, LAY-84 **[Desenvolvedor]**
  Where: `decks/show.html.erb`, `decks/_line_controls.html.erb`, `_components.scss`, `pt-BR.yml`. Depende de: S28. Testes: LAY-79 `data-page-frame="lean"`, nenhuma `col-lg-*` nas listas, ordem cabeçalho, Cripta, Biblioteca, Estatísticas e sugestões; LAY-81 nenhum frame nem link de `/style_profile` na página para dono, outro usuário e visitante, e o botão em `/decks`; LAY-84 `icon-trash` em “Remover deck” e na linha, com nome, `title` e confirmação. Os testes LAY-58 (lado a lado) e do frame do estilo são reescritos.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/controllers/style_profiles_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): empilhar as listas do deck numa coluna central`
- [x] **S31** Componente de distribuição em barra e Estatísticas do deck - LAY-80, LAY-83 **[Desenvolvedor]**
  Primeiro a extração de `DeckSectionComponent`, com os testes atuais dele, de precon e de TWDA sem edição; depois as estatísticas.
  Where: `distribution_component` (novo, com teste e preview), `deck_section_component`, `deck_summary_helper.rb`, `cards_helper.rb` (`dimension_icon` com clã), `decks/_statistics.html.erb`, `_components.scss` (`deck-tone--*`), `pt-BR.yml`, `DESIGN.md` e `.impeccable/design.json` (componente novo, BSD-25). Depende de: S30. Testes: LAY-83 segmentos somam 100, percentual sobre a seção passando de 100% com carta de dois tipos, ícone por dimensão, clã sem glifo, décimo item, “Sem disciplina”, nomes escapados, nenhum controle na legenda; LAY-80 todos os valores que o teste LAY-67 fixa hoje, visitante, deck vazio e capacidade não informada. Incluir `test/components/distribution_component_test.rb` no `Run all`.
  Gate: N3 (`Build`), porque a extração muda um componente compartilhado; antes, como N1 rápido: `test/components/distribution_component_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/components/card_preview_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/helpers/cards_helper_test.rb test/helpers/decks_helper_test.rb test/models/deck/statistics_test.rb test/integration/design_docs_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): mostrar as estatísticas do deck em barras`
- [x] **S32** Perfil de estilo em barras - LAY-82 **[Desenvolvedor]**
  Where: `style_profiles/show.html.erb`; sai `style_profiles/_buckets.html.erb`; `pt-BR.yml`. Depende de: S31. Testes: totais, média, cópias e percentuais que os testes STY fixam hoje, ícones, escopo, nota, vazio sem barra, nomes escapados, só o próprio perfil e visitante no login.
  Gate: `test/controllers/style_profiles_controller_test.rb test/components/distribution_component_test.rb test/controllers/decks_controller_test.rb test/controllers/cards_controller_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(estilo): mostrar o perfil de estilo em barras`
- [x] **S33** Prévia que continua aberta ao passar para o painel - LAY-89 **[Desenvolvedor]**
  Where: `card_preview_controller.js`, `card_preview_component.html.erb`. Depende de: S28. Testes de marcação: as ações de entrar e sair do painel por ponteiro e foco, e as atuais dos links, nas quatro telas; o comportamento fica no Check C21.
  Gate: `test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/components/card_preview_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/decks_controller_test.rb test/integration/shared_paths_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): manter a prévia aberta ao alcançar o painel`
- [x] **S34** Alternância entre imagem e texto na prévia - LAY-85, LAY-86, LAY-87, LAY-88 **[Desenvolvedor]**
  Where: `card_preview_component.*` e preview, `card_preview_controller.js` (`flip`), `app/assets/icons/arrow-repeat.svg`, `icon_component_test.rb` (`CATALOG`), `_components.scss`, `pt-BR.yml`. Depende de: S33. Testes: LAY-85 imagem visível, texto com `hidden`, botão com ícone, rótulo e `aria-pressed="false"`, em deck, sugestões, precon e TWDA; LAY-86 cada campo em cripta e biblioteca, campo ausente omitido, grupo `ANY`, texto com quebras e escapado, nenhum link e um só botão no template; LAY-87 todo template nasce na imagem e o controller não cita `localStorage`, `sessionStorage` nem `cookie`; LAY-88 texto visível, sem `<img>` e sem botão. As asserções do `dl` em `card_preview_component_test.rb` e `deck_detail_component_test.rb` passam ao modo texto.
  Gate: `test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/components/card_preview_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/models/catalog/card_image_test.rb test/helpers/cards_helper_test.rb test/integration/shared_paths_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`), `check_proofs.py`, Verifier e telas.
  Commit: `feat(decks): alternar a prévia da carta entre imagem e texto`

### Fase 8 - correção das telas (Q20)

Um Desenvolvedor, em sequência; vem antes do ajuste 11. Captura: `.specs/features/layout-adjustments/captures/deck.html`. SCSS alterado pede `bin/rails dartsass:build` antes do gate. Altura, largura e sobreposição são conferidas por foto; os testes fixam ordem no HTML, classes e CSS compilado.

- [x] **S40** Lupa e botão de prévia sem cobrir nada - LAY-99, LAY-100 **[Desenvolvedor]**
  Where: `_components.scss` (`.deck-detail-search`, `.deck-line-name`, `.deck-card-preview-toggle`), `deck_detail_component.html.erb` e `deck_section_component.html.erb` se a marcação exigir. Depende de: S34. Testes: LAY-99 borda do campo intacta no CSS, botão preenchido, nome e envio; LAY-100 botão sem posição sobreposta e sem encolher, nas três telas.
  Gate: `test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/controllers/decks_controller_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): separar a lupa e a prévia do texto`
- [x] **S41** Linhas compactas e stepper em pílula - LAY-102, LAY-103, LAY-104, LAY-105 **[Desenvolvedor]**
  Where: `deck_section_component.html.erb` (`Line#actions` no fim), `decks/_line_controls.html.erb`, `_components.scss`. Depende de: S40. Testes: LAY-102 nenhuma margem própria entre cartões; LAY-103 e LAY-104 nome antes dos controles no HTML, contagem do visitante, de precon e de TWDA no lugar atual; LAY-105 os três controles num só grupo com rótulos, limites e campo editável, e os testes LAY-63 sem perda.
  Gate: N3 (`Build`), porque a linha é compartilhada; antes, como N1 rápido: `test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): compactar as linhas e o ajuste de quantidade`
- [x] **S42** Sugestões como na captura - LAY-101, LAY-106 **[Desenvolvedor]**
  Where: `deck_suggestions/compact.html.erb`, `_components.scss`, `_bootstrap_theme.scss` (`.nav-pills`). Depende de: S41. Testes: LAY-101 aba ativa com os tokens do selecionado e nenhum carmim de ação no CSS compilado; LAY-106 ladrilho, abas no cabeçalho, chip de tipo e de clã e o texto de “+ Adicionar” em `span`; estados vazios.
  Gate: `test/controllers/deck_suggestions_controller_test.rb test/components/nav_tabs_component_test.rb test/controllers/collection_imports_controller_test.rb test/controllers/decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): alinhar as sugestões da TWDA à captura`
- [x] **S43** Cabeçalho do deck e modal - LAY-107, LAY-108 **[Desenvolvedor]**
  Where: `decks/_header.html.erb`, `decks/_delete_modal.html.erb`, `decks_helper.rb`, `app/assets/icons/lock.svg`, `icon_component_test.rb` (`CATALOG`), `_components.scss`. Depende de: S42. Testes: LAY-107 cadeado só no privado, ✓ só no legal, clãs em `<strong>` e escapados, nota só para o dono; LAY-108 ladrilho com `trash`, e os testes LAY-61 sem perda.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/helpers/decks_helper_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`).
  Commit: `fix(decks): completar o cabeçalho e o modal do deck`

### Fase 9 - “Meu estilo” e “Estatísticas” conforme as propostas (ajuste 11)

Um Desenvolvedor, em sequência; depois da Fase 8. E1–E4 = A, E5 = B. A S39 do rascunho não existe mais. Asserção da marcação atual é reescrita no lugar, com o mesmo número ou mais. SCSS alterado pede `bin/rails dartsass:build` antes do gate.

- [x] **S35** Trilha “Meu estilo” - LAY-90 **[Desenvolvedor]**
  Where: `config/locales/pt-BR.yml` (`breadcrumbs.style_profile`), `test/controllers/cards_controller_test.rb` (tabela de trilhas, `:564`), `test/controllers/style_profiles_controller_test.rb` (teste LAY-90). Depende de: nenhuma.
  Gate: `test/controllers/cards_controller_test.rb test/controllers/style_profiles_controller_test.rb test/components/breadcrumb_component_test.rb test/integration/design_system_markup_test.rb`
  Commit: `fix(estilo): chamar a página de Meu estilo na trilha`
- [x] **S36** Caixa com badges e “Estatísticas” do deck - LAY-94, LAY-95, LAY-96 **[Desenvolvedor]**
  Where: `stat_box_component` (novo, com teste e preview), `distribution_component` (`note:`), `deck_summary_helper.rb`, `decks/_statistics.html.erb`, `_components.scss`, `pt-BR.yml`, `DESIGN.md` e `.impeccable/design.json` (BSD-25). Depende de: S35, S41. Testes: LAY-94 descrição, duas caixas, badge com o total e nenhum colchete na caixa; LAY-95 cada indicador, “Sem disciplina” à frente sem virar líder, grupo único, deck vazio, sem capacidade; LAY-96 soma acima de 100% e a caixa que filtra sem nota. Incluir `test/components/stat_box_component_test.rb` e `test/helpers/deck_summary_helper_test.rb` no `Run all`.
  Gate: N3 (`Build`), porque `DistributionComponent` é compartilhado; antes, como N1 rápido: `test/components/stat_box_component_test.rb test/components/distribution_component_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/helpers/deck_summary_helper_test.rb test/controllers/decks_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/models/deck/statistics_test.rb test/models/deck/legality_test.rb test/integration/design_docs_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): organizar as estatísticas do deck em caixas com badges`
- [x] **S37** Página “Meu estilo” conforme a proposta - LAY-91, LAY-92, LAY-98 **[Desenvolvedor]**
  Where: `style_profiles/show.html.erb`, `_components.scss`, `pt-BR.yml`. Depende de: S36. Testes: LAY-91 moldura, pílulas e ordem; LAY-92 badges com e sem dado; LAY-98 todo valor de LAY-80 e LAY-82 nas duas telas, estado vazio sem caixas, só o próprio perfil, nomes escapados, nenhum “Mid-Cap”.
  Gate: `test/controllers/style_profiles_controller_test.rb test/controllers/decks_controller_test.rb test/components/stat_box_component_test.rb test/components/distribution_component_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/helpers/deck_summary_helper_test.rb test/models/user/style_profile_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(estilo): redesenhar a página Meu estilo`
- [x] **S38** Assinatura do jogador - LAY-93 **[Desenvolvedor]**
  Where: `user/style_profile.rb` (`signature`), `style_profiles/show.html.erb`, `_components.scss`, `pt-BR.yml`. Depende de: S37. Testes: modelo com empate de clãs, um só tipo, menos de três disciplinas, “Sem disciplina” fora e só cripta ou só biblioteca; controller com a faixa e com a parte omitida. Incluir `test/models/user/style_profile_test.rb` no `Run all`.
  Gate: `test/models/user/style_profile_test.rb test/controllers/style_profiles_controller_test.rb test/models/deck/suggestions_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`), `check_proofs.py`, Verifier e a passada final das telas, que julga as duas fases.
  Commit: `feat(estilo): resumir a assinatura do jogador`

### Fase 10 - correção final das telas (R1, R2)

Um Desenvolvedor, em sequência; depende da Fase 9. Capturas: `.specs/features/layout-adjustments/captures/{deck,meu-estilo,estatisticas}.html`. SCSS alterado pede `bin/rails dartsass:build` antes do gate. Asserção do desenho anterior é reescrita no lugar, com o mesmo número ou mais.

- [x] **S44** Textos legíveis e busca sem letra coberta - LAY-109, LAY-110 **[Desenvolvedor]**
  Where: `decks/_statistics.html.erb`, `style_profiles/show.html.erb`, `_components.scss` (`.deck-detail-search`). Depende de: S38. Testes: LAY-109 nenhuma classe `text-secondary` em `app/views`, `app/shared` e `app/helpers`, a classe nova nos dois textos e contraste ≥ 4,5:1; LAY-110 recuo do campo maior que o fim do botão no CSS compilado, com o teste LAY-99 mantido.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/deck_detail_component_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): tornar legíveis as descrições e o texto da busca`
- [x] **S45** Linhas do dono: colunas, stepper, tipos e largura estreita - LAY-111, LAY-112, LAY-113, LAY-114 **[Desenvolvedor]**
  Where: `deck_section_component.html.erb` (`.deck-line-types`), `_components.scss`. Depende de: S44. Testes: LAY-111 mínimo por coluna só em `.deck-page`; LAY-112 botões de `1.5rem`, borda e raio pelos tokens, foco (reescreve o teste LAY-105 de `1.375rem`); LAY-113 badges num contêiner na linha do dono, sem efeito em precon, TWDA e visitante; LAY-114 controles em linha própria no estreito e nome sem `anywhere`.
  Gate: N3 (`Build`), porque a linha é compartilhada; antes, como N1 rápido: `test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): ajustar as linhas do deck à largura`
- [x] **S46** Abas e nomes das sugestões - LAY-115, LAY-116 **[Desenvolvedor]**
  Where: `_components.scss`, `_bootstrap_theme.scss`, `deck_suggestions/compact.html.erb` se a marcação exigir. Depende de: S45. Testes: LAY-115 caixa, aba ativa sem sublinhado e com peso 600, marca em `forced-colors`, `aria-current` mantido e as outras abas iguais; LAY-116 regra do nome em repouso e no hover.
  Gate: `test/controllers/deck_suggestions_controller_test.rb test/components/nav_tabs_component_test.rb test/controllers/collection_imports_controller_test.rb test/integration/account_nav_test.rb test/controllers/decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): agrupar as abas das sugestões numa caixa`
- [x] **S47** Barras, legendas e caixa “Estatísticas” - LAY-117, LAY-118 **[Desenvolvedor]**
  Where: `decks/_statistics.html.erb`, `_components.scss`, `pt-BR.yml` (`decks.statistics.overlap_note`). Depende de: S46. Testes: LAY-117 altura, raio, chip e percentual sem parênteses só sob `.stat-box`, itens sem margem própria, nenhum controle na legenda; LAY-118 classes do título, dos fios, da nota e da faixa legal, contraste de `--success`, texto novo da nota.
  Gate: `test/components/distribution_component_test.rb test/components/stat_box_component_test.rb test/components/deck_section_component_test.rb test/helpers/deck_summary_helper_test.rb test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): desenhar as estatísticas conforme a proposta`
- [x] **S48** Painel e assinatura de “Meu estilo” - LAY-119, LAY-120 **[Desenvolvedor]**
  Where: `style_profiles/show.html.erb`, `_components.scss`. Depende de: S47. Testes: LAY-119 um só painel com título, pílulas no cabeçalho, caixas e nota, estado vazio sem painel, valores de LAY-98 mantidos; LAY-120 “•” com `aria-hidden` só entre partes, nenhum com uma parte só, título no texto original.
  Gate: `test/controllers/style_profiles_controller_test.rb test/models/user/style_profile_test.rb test/components/stat_box_component_test.rb test/components/card_component_test.rb test/controllers/decks_controller_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`), `check_proofs.py`, Verifier e a última passada de fotos (R3 = A).
  Commit: `fix(estilo): desenhar a página Meu estilo conforme a proposta`

### Fase 11 - correção das divergências da rodada final (S1 = A)

Um Desenvolvedor, uma fatia. Depende da Fase 10. Sem nova rodada de fotos (Q23 = A): as correções são provadas por testes de CSS e registradas no `screens.md` como não refotografadas. SCSS alterado pede `bin/rails dartsass:build` antes do gate.

- [x] **S49** Larguras, badges lado a lado e palavras inteiras - LAY-121, LAY-122, LAY-123 **[Desenvolvedor]**
  Where: `_base.scss` (limite `72ch` de `p, li, dd`), `_components.scss` (`.deck-line-types`, `.deck-line--owner`, linhas de TWDA e precon). Depende de: S48. Testes: LAY-121 o limite de `72ch` não alcança linhas, notas e fios dentro de `.deck-detail`, `.stat-box` e `.style-profile` no CSS compilado; LAY-122 a coluna do nome do dono tem mínimo que comporta as duas badges (≥ 192px) e `.deck-line-types` com `flex-wrap: nowrap` a partir de 320px, sem tirar LAY-111/LAY-114; LAY-123 `overflow-wrap` das linhas de TWDA e precon sem `word-break: break-all`. Incluir os testes no `Run all`.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/style_profiles_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`), `check_proofs.py` e Verifier (sem nova passada de fotos).
  Commit: `fix(decks): corrigir larguras, badges e quebra de palavras`

- [x] **S50** Nota “Avançada” na cripta do dono - LAY-124 **[Desenvolvedor]**
  Where: `_components.scss` (`.deck-line--owner` da cripta). Depende de: S49. Testes: LAY-124 grade `auto minmax(0, 1fr) auto auto` só na linha do dono da cripta, sem tocar biblioteca, precon e TWDA. Incluir o teste no `Run all`.
  Gate: o da S49
  Fim de fase: N3 (`Build`), `check_proofs.py`, Verifier e uma nova passada de fotos (Q24 = C, AD-060 emendada).
  Commit: `fix(decks): conter os controles da nota avançada`

- [x] **S51** Comentário da TWDA volta ao limite de leitura - LAY-121 **[Desenvolvedor]**
  Where: `_base.scss` (regra `:is(.deck-detail, .stat-box, .style-profile-panel) :is(p, li, dd)`). Depende de: S50. Testes: LAY-121 o comentário do autor em `/twda/:id` continua com `max-width: 72ch`, e linhas, notas e fios das caixas seguem sem limite. Incluir o teste no `Run all`.
  Gate: o da S49
  Fim de fase: N3 (`Build`), `check_proofs.py` e Verifier.
  Commit: `fix(twda): manter o limite de leitura no comentário`

### Fase 12 - biblioteca padronizada (Q25)

Um Desenvolvedor, em sequência; depende da Fase 11. U1 = B, U2 = A, U3 = C, U4 = A. W1 = A, W2 = A: os modos para o dono estão na S56, que fecha a fase. SCSS alterado pede `bin/rails dartsass:build` antes do gate. Asserção do desenho anterior é reescrita no lugar, com o mesmo número ou mais.

- [x] **S52** Linha do dono que cabe em meia largura - LAY-127, LAY-128 **[Desenvolvedor]**
  Where: `_components.scss` (`.deck-line--owner` e `.deck-line-types` da biblioteca), `test/integration/bootstrap_integration_test.rb`. Vem antes das colunas, para a linha nunca vazar entre commits. Depende de: S51. Testes: LAY-127 nome e controles na mesma fileira, badges em fileira própria e lado a lado, ordem no HTML mantida; LAY-128 base do nome em `min-content` e quebra permitida; a cripta com as regras de LAY-111 e LAY-124 sem edição; os testes de LAY-104, LAY-113, LAY-114 e LAY-122 adaptados na biblioteca.
  Gate: `test/integration/bootstrap_integration_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): fazer a linha do dono caber em meia largura`
- [x] **S53** Uma só regra de colunas nas três páginas - LAY-125, LAY-126 **[Desenvolvedor]**
  Where: `_components.scss` (`.deck-detail-boxes`; sai `.deck-page .deck-detail-boxes`), `bootstrap_integration_test.rb`, `decks_controller_test.rb`, `precons_controller_test.rb`, `twda_decks_controller_test.rb`. Depende de: S52. Testes: LAY-125 a regra compilada com o máximo de duas colunas e o mínimo de 19rem; LAY-126 um só seletor declara colunas para os grupos, e a mesma marcação de grupo e de linha nas três páginas, para dono, visitante, precon e TWDA.
  Gate: N3 (`Build`), porque a regra é compartilhada; antes, como N1 rápido: `test/integration/bootstrap_integration_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): padronizar a biblioteca em duas colunas`
- [x] **S54** Mesma ordem de tipos e linha sem tipo repetido - LAY-129, LAY-130 **[Desenvolvedor]**
  Where: `deck_summary_helper.rb` (`TYPE_ORDER`; sai `type_order:`), `precons/show.html.erb`, `twda_decks/show.html.erb`, `deck_section_component.html.erb`. Depende de: S53. Testes: LAY-129 pílulas, barra e grupos na ordem fixa nas três páginas com cópias em ordem contrária, tipo fora da lista no fim, Estatísticas por cópias; LAY-130 tipo único com ícone só para leitor de tela, dois tipos com badges, tipo sem ícone em texto, cripta da TWDA, código do precon, comentário e linha não resolvida mantidos.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/twda_deck_strategies_controller_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/helpers/deck_summary_helper_test.rb test/models/deck/list_summary_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `fix(decks): usar a mesma ordem e a mesma linha na biblioteca`
- [x] **S55** Mesmos modos de exibição nas três páginas - LAY-131, LAY-132 **[Desenvolvedor]**
  Where: `app/controllers/concerns/deck_list_view.rb` (novo), `precons_controller.rb`, `concerns/twda_deck_detail.rb`, `concerns/deck_page.rb`, `decks_controller.rb`, `app/shared/partials/_deck_views.html.erb` (novo), `deck_detail_component`, as três views `show`, `pt-BR.yml`. Depende de: S54. Testes: LAY-131 os três modos e o desenho de cada um em precon, TWDA e deck de outro dono e visitante; dono sem o seletor até a S56; LAY-132 modo com busca e tipo mantidos, padrão para ausente, desconhecido e `tactical`, nada gravado, prévia e totais em cada modo, e o 422 da estratégia da TWDA e do deck ainda renderiza.
  Gate: N3 (`Build`), porque muda as três páginas e seus controllers; antes, como N1 rápido: `test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/controllers/twda_deck_strategies_controller_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/helpers/deck_summary_helper_test.rb test/models/deck/list_summary_test.rb test/integration/shared_paths_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Commit: `feat(decks): oferecer os mesmos modos de exibição nas três páginas`
- [x] **S56** Modos para o dono, com controles e volta ao mesmo lugar - LAY-133, LAY-134 **[Desenvolvedor]**
  Where: `decks/show.html.erb`, `decks/_line_controls.html.erb`, `deck_cards_controller.rb`, `_components.scss` se a linha do dono pedir ajuste em “Faixas Ilustradas”. Depende de: S55. Testes: LAY-133 os três modos com os quatro controles na cripta e na biblioteca, uma vez por carta, e o visitante ainda sem controles; LAY-134 −, campo, + e remoção voltando com `view` e `type`, sem parâmetros no padrão, modo desconhecido, 422 no mesmo modo e tipo com a quantidade anterior, última carta do tipo filtrado, e deck alheio 404 sem mudança.
  Gate: `test/controllers/decks_controller_test.rb test/controllers/deck_cards_controller_test.rb test/controllers/deck_strategies_controller_test.rb test/controllers/deck_suggestions_controller_test.rb test/controllers/precons_controller_test.rb test/controllers/twda_decks_controller_test.rb test/components/deck_section_component_test.rb test/components/deck_detail_component_test.rb test/integration/bootstrap_integration_test.rb test/components/previews_test.rb test/components/icon_component_test.rb test/integration/design_system_markup_test.rb test/integration/design_tokens_contrast_test.rb test/integration/legacy_references_test.rb`
  Fim de fase: N3 (`Build`), `check_proofs.py`, Verifier e a passada de fotos só de `deck`, `precons`, `twda` e `twda-admin` (U4 = A).
  Commit: `feat(decks): dar os modos de exibição ao dono do deck`

- [x] **S57** Altura da linha do dono, espaço do seletor e testes nomeados - LAY-127, LAY-128, LAY-132, LAY-134 **[Desenvolvedor]**
  Where: `_components.scss` (`.deck-detail-section--library .deck-detail-list .deck-line--owner`: sem `row-gap`, com margem só nas badges e nos controles que descem, para a linha ficar com cerca de 41px; seletor de modos com 16px de espaço abaixo, como as outras caixas), `bootstrap_integration_test.rb` (teste cujo nome COMECE por `LAY-128`), `deck_cards_controller_test.rb` (o teste do 422 deve falhar sem o filtro de tipo). Depende de: S56. Testes: LAY-127 sem `row-gap` na linha da biblioteca e margem só quando há badges; LAY-132 espaço abaixo do seletor igual ao das caixas; LAY-128 teste nomeado; LAY-134 422 com a lista filtrada. Incluir no `Run all`.
  Gate: o da S56
  Fim de fase: N3 (`Build`) e `check_proofs.py`; sem nova passada de fotos (AD-060 esgotada), as correções ficam registradas como não refotografadas.
  Commit: `fix(decks): ajustar a altura da linha e o espaço do seletor`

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

**C11** - Prévia mostra a imagem local da carta e nenhuma requisição sai para `krcg.org` (LAY-39)
Proof: walk - `/precons/sw-pb` com a aba de rede aberta, depois da S10

**C12** - `/decks/:id` como dono e como visitante igual à captura, salvo as diferenças de AD-058 e AD-059, sem overflow a 320, 768 e 1024px (LAY-58)
Proof: browser captures/deck.running.png

**C13** - Modal de remoção recebe o foco, fecha com Esc e “Cancelar”, devolve o foco e só remove em “Confirmar remoção” (LAY-61)
Proof: walk - `/decks/:id` como dono, teclado e ponteiro, incluindo voltar no navegador

**C14** - − e +, Enter no campo e “+ Adicionar” recarregam a página inteira com o aviso; as abas trocam só o frame (LAY-69)
Proof: walk - `/decks/:id` como dono

**C15** - Prévia das linhas e das sugestões abre a carta certa, com o rodapé certo, por ponteiro, foco e toque (LAY-74)
Proof: walk - `/decks/:id` como dono, uma carta de cada lista

**C16** - `/decks/:id/edit` segue `captures/decks-new.png`, sem os chips (LAY-76)
Proof: walk - `/decks/:id/edit` a 1024px e a 320px

**C17** - Foco de teclado e `forced-colors` mantêm o limite dos botões e dos chips (LAY-52)
Proof: walk - `/cards`, `/decks` e `/decks/:id`, Tab e emulação de `forced-colors: active`

**C18** - Nenhum botão com contorno em repouso; as imagens de C1 a C6 são refeitas com os botões novos (LAY-48)
Proof: walk - páginas de C1 a C6, `/cards`, `/account`, `/admin/strategies` e a prévia da importação

**C19** - Listas empilhadas e centralizadas como em `/twda/:id`, barras legíveis com muitos clãs e disciplinas (LAY-79)
Proof: walk - `/decks/:id` e `/twda/10109` lado a lado, a 320, 768, 1024 e 1440px

**C20** - Perfil de estilo em barras, sem overflow (LAY-82)
Proof: walk - `/style_profile` com e sem cartas, a 320 e 1024px

**C21** - O ponteiro vai da carta ao painel sem a prévia fechar; ela fecha ao sair dos dois e com Esc (LAY-89)
Proof: walk - `/decks/:id`, sugestões, `/precons/sw-pb` e `/twda/10109`, por ponteiro, Tab e toque

**C22** - O botão alterna imagem e texto e a prévia reaberta volta à imagem (LAY-87)
Proof: walk - uma carta de cripta e uma de biblioteca em cada tela de C21, e uma carta sem imagem local

**C23** - “Meu estilo” igual à proposta, salvo as diferenças registradas, sem overflow a 320, 768 e 1024px (LAY-91)
Proof: browser captures/meu-estilo.running.png

**C25** - “Estatísticas” igual à proposta, salvo as diferenças registradas (LAY-94)
Proof: browser captures/estatisticas.running.png

**C26** - Linhas do deck com cerca de 50px (cripta) e 41px (biblioteca), stepper de cerca de 78px com botões de 24px ou mais, badges de tipo na largura do texto, nada coberto por botão e nenhuma palavra partida que caiba na linha, a 320, 768 e 1024px (LAY-103)
Proof: walk - `/decks/:id` como dono e visitante, `/precons/sw-pb` e `/twda/10109`, por ponteiro e teclado

**C27** - Descrição de “Estatísticas” e escopo de “Meu estilo” legíveis, e “Filtrar carta no deck…” inteiro (LAY-109)
Proof: walk - `/decks/:id` como dono e visitante, `/style_profile`, `/precons/sw-pb` e `/twda/10109`, a 320, 768 e 1024px

**C28** - Aba ativa das sugestões e stepper distinguíveis em `forced-colors` e no foco (LAY-115)
Proof: walk - `/decks/:id` como dono, Tab e emulação de `forced-colors: active`

**C29** - Biblioteca em duas colunas a 1024 e 1440px nas três páginas, uma em seção estreita, linha do dono sem vazar, sobrepor nem partir palavra (LAY-125)
Proof: walk - `/decks/:id` como dono e visitante, com carta de dois tipos, `/precons/sw-pb` e `/twda/10109`, a 320, 768, 1024 e 1440px

**C30** - Modos trocam e preservam busca e tipo, e a prévia abre em cada um, nas três páginas (LAY-132)
Proof: walk - `/decks/:id` como dono e visitante, `/precons/sw-pb` e `/twda/10109`, nos três modos, a 320 e 1024px; como dono, mudar a quantidade e remover uma carta em cada modo com um tipo filtrado

**Telas (AD-060):** a rodada depois da S38 foi a segunda do incremento e ainda divergiu. Por decisão do usuário (R3 = A), há uma última passada depois da S48: refaz todas as fotos, mantém `**Round**: 2` em `screens.md` com a nota da exceção, e o que divergir vai ao usuário. Emenda de 2026-12-26 (U4 = A): mais uma passada depois da Fase 12, só de `deck`, `precons`, `twda` e `twda-admin`.

## Handoff

The feature's live state, written as it happens - a compaction gives no warning.

**Settled mid-build:** none
**Dispatched:** 2026-12-20 - Verifier (verification.md) e subagente de telas (screens.md), claude-opus-5-5, em paralelo sobre o mesmo HEAD
**Walked:** 2026-12-20, Chrome headless sobre o banco descartável `vtes_walk_aly3` (cópia de `vtes_development`; usuários `walk-filled@example.test` (admin, coleção e 7 decks) e `walk-empty@example.test` (vazio), senha `Walk-pass-123456`; `DATABASE_URL=postgresql://postgres:root@localhost/vtes_walk_aly3?host=/var/run/postgresql bin/rails server -p 3999`, depois de `bin/rails dartsass:build`). Sidebar e detalhes: `/precons/sw-pb` e `/twda/10109` como visitante e admin sem overflow a 320, 768 e 1024px; prévia abre por ponteiro, foco e toque, fecha por Esc, blur e botão do painel, imagem local, nenhuma requisição a krcg.org (o toque não fechava a prévia: corrigido em b79fee2). Coleção: vazia e preenchida, −/+ persiste, editar salva, remover confirma, importação com prévia e aplicação. `/decks`: quatro métricas e tabela. `/decks/new`: os quatro chips preenchem sem enviar, salvar público persiste, cancelar não cria. `/cards?kind=crypt`: Animalism e Auspex ciclam inferior, superior e nenhum. Flight, Judgment e Vision (cartas 100102, 200397, 200102) com o mesmo traçado de `static.krcg.org/svg/disc/inf/{flight,jus,vin}.svg`. Sem erro de console.

**Dispatched:** 2026-12-24 - Verifier (verification.md) e subagente de telas (screens.md), claude-opus-5-5, em paralelo sobre o mesmo HEAD (incremento S19-S34)

**Dispatched:** 2026-12-25 - Verifier (verification.md) e subagente de telas (screens.md, rodada 2 do incremento S19-S43), claude-opus-5-5, em paralelo sobre o mesmo HEAD

**Dispatched:** 2026-12-25 - Verifier (verification.md) e subagente de telas (screens.md, última rodada do incremento, AD-060 emendada), claude-opus-5-5, em paralelo sobre o mesmo HEAD

**Walked:** 2026-12-25, Chrome headless sobre o banco descartável `vtes_walk_aly5` (cópia de `vtes_walk_aly3`, apagado no fim), servidor na porta 3997, HEAD `d73e30e`; usuários `walk-filled` e `walk-empty` da linha de 2026-12-20 e `walk-owner@example.test` (mesma senha), criado como dono dos decks 2 a 8. A 320, 768, 1024 e 1440px: `/decks/8` e `/decks/8/edit` como dono, `/decks/18` como dono e visitante, `/style_profile`, `/precons/sw-pb`, `/twda/10109` como visitante e admin, `/collection`, `/decks` e `/decks/new`, sem overflow horizontal, erro de console ou requisição externa. Prévia em `/decks/8`, `/precons/sw-pb` e `/twda/10109`: por ponteiro e por Tab a 320 e 1024px e por toque a 320px, abre na imagem, alterna ao texto e fecha por Esc, perda de foco e ×. Abas das sugestões (Todas, Cripta, Biblioteca) a 320 e 768px. `forced-colors` e foco no stepper e nas abas; modal de remoção abre, fecha com Esc e devolve o foco, sem confirmar.

**Dispatched:** 2026-12-25 - Verifier (verification.md), claude-opus-5-5, sobre a correção S49 (LAY-121 a LAY-123), sem subagente de telas nem nova rodada de fotos (Q23 = A)

**Dispatched:** 2026-12-25 - Verifier (verification.md), claude-opus-5-5, segunda passada sobre a S49 após o achado Major da LAY-122 corrigido em 37fbae0, sem nova rodada de fotos (Q23 = A)

**Dispatched:** 2026-12-25 - Verifier (verification.md) e subagente de telas (screens.md, quarta passada do incremento, AD-060 emendada, Q24 = C), claude-opus-5-5, em paralelo sobre o mesmo HEAD (S49 e S50)

**Dispatched:** 2026-12-26 - Verifier (verification.md) e subagente de telas (screens.md, passada de fotos de deck, precons, twda e twda-admin, U4 = A, AD-060 emendada), claude-opus-5-5, em paralelo sobre o mesmo HEAD (Fase 12, S52 a S56)

**Dispatched:** 2026-12-26 - Verifier (verification.md), claude-opus-5-5, sobre a S57, sem subagente de telas (AD-060 esgotada)

**Walked:** 2026-12-25, quarta passada, Chrome headless sobre o banco descartável `vtes_walk_aly6` (cópia de `vtes_walk_aly3`, apagado no fim), servidor na porta 3997, HEAD `1b53c21`; usuários das linhas anteriores e `walk-adv@example.test` (mesma senha), criado com um deck de sete vampiros “Avançada”, dois de nome longo e doze cartas de biblioteca, oito delas de dois tipos. A 320, 768, 1024 e 1440px: `/decks/8` e o deck com “Avançada” como dono, `/decks/18` como visitante, `/style_profile`, `/precons/sw-pb`, `/twda/10109` como visitante e admin, e `/collection`, sem overflow horizontal, palavra partida, erro de console ou requisição externa. Deck com “Avançada” de 320 a 1920px, de 10 em 10px, com e sem barra de rolagem clássica: controles sempre dentro da borda. `/collection` vazia, `/decks` e `/decks/new` só na largura da foto.

**Walked:** 2026-12-26, quinta passada (U4 = A), Chrome headless sobre o banco descartável `vtes_walk_aly7` (cópia de `vtes_walk_aly3`, apagado no fim), servidor na porta 3997, HEAD `ef7b35b`; usuários das linhas anteriores, com `walk-adv@example.test` dono de um deck público com vampiros “Avançada”, oito cartas de dois tipos, nomes longos e doze tipos de biblioteca. Nos três modos, a 320, 768, 1024 e 1440px: `/decks/8` e o deck de `walk-adv` como dono, este também como visitante e outro usuário, `/precons/sw-pb` e `/twda/10109`; o deck de `walk-adv` também de 320 a 1920px, de 20 em 20px, com e sem barra de rolagem clássica. Troca de modo por clique com tipo e busca, `view` desconhecido e prévia por ponteiro em cada modo, a 320 e 1024px. Como dono em `/decks/8`, em cada modo com `type=Combat`: “+”, “−”, campo, quantidade inválida e remoção, sempre de volta ao mesmo modo e tipo.
