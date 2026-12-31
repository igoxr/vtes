# Padronização de layout: mapa (item 89)

Levantamento por leitura de código em 2026-12-31 (branch `feature/layout-refinements-2`), sem navegador. Nada aqui está implementado. Fonte visual: `prot_tipo_split_screen_deck_chatbot_vtes.html` ("protótipo"). Pedido: opções em botões, sem informação repetida, postura minimalista, mesmos padrões no sistema todo. Perguntas abertas em [questions.md](questions.md).

Regras do dono que prevalecem sobre o protótipo: AD-057 (todo botão preenchido, carmim só na ação principal, **links de texto continuam links**), LY3-30/31 (disciplinas sem borda, fundo ou margem), LY3-01 (só `main#conteudo` rola; no assistente rolam também a conversa e os painéis, LY3-25/26), vidro só no assistente (em revisão pelo dono).

## 1. Vocabulário do protótipo

| Elemento (classe no protótipo) | Descrição | Token no protótipo | Token do app | Conflito (vence a decisão) |
|---|---|---|---|---|
| Painel (`.card`) | caixa de cada bloco | fundo `rgba(15,22,20,.8)`, borda branca 8%, raio 16px, blur 12px, sombra | `--bg-surface-elevated`, `--border-subtle`, `--radius-xl` | blur em todo cartão × vidro só no assistente; paleta esmeralda × vinho |
| Cabeçalho do deck (`.deck-page-header`) | voltar, título, selos, pílulas à direita, estratégia, rodapé de ações | título 24.8px/700; corpo 16–24px | `.page-title`, `--text-xl`/`2xl`, `--space-4/6` | — |
| Selo (`.deck-badge`) | visibilidade, legalidade, estratégia | pílula, 11.5px, fundo 14–15% por tom | `--radius-pill`, `--text-xs`; já existe | — |
| Pílula de dado (`.stat-pill`, `--accent`) | "12 cartas", "CAPM 6,42" | pílula, 12.5px, borda 1px, número em círculo | `.badge` + `--selected-bg`/`--accent-primary` | — |
| Título de seção (`.section-box-title` + `.deck-tile`) | ícone em quadro 34px + nome | 18px/700, quadro raio 10px | `.deck-section-title` + `.deck-tile`; já existe | — |
| Linha de carta (`.deck-line`) | grade de colunas fixas, sem cabeçalho; arte da carta ao fundo | raio 10px, padding 7×10px, gap 5px | `.deck-line`, `--radius-md`, `--space-2` | — (arte ao fundo é recurso novo: Q7) |
| Contador (`.qty-counter`) | − n + numa caixa 76×26px | raio 6px, borda 1px | `.deck-line-stepper` | botões sem fundo × AD-057 (steppers preenchidos) |
| Disciplina (`.disc-glyph`) | losango/quadrado 19–22px com caixa | borda 1.5px, fundo | `.deck-chip` | caixa × LY3-30 |
| Custo (`.cost-chip`), título (`.title-badge`), tipo (`.type-pill`) | chips com borda | raio 6px / pílula, 11–12px | `.badge`, `--radius-xs` | — |
| Capacidade (`.cap-sphere`) | esfera vermelha 26px | gradiente | `.deck-line-capacity`; já existe | — |
| Cabeçalho de grupo (`.deck-group-header`) | "COMBAT 26% 24" | 11.5px maiúsculas, linha inferior | `.deck-detail-group`, `--text-xs` | — |
| Botão secundário (`.btn-secondary`) | neutro, ícone + texto | raio 8px, fundo branco 6% | `.btn-secondary`, `--radius-sm` | — |
| Botão só ícone (`.btn-icon`) | 32×32px com tooltip | raio 8px | `ButtonComponent` com `icon:`, `title`, `aria-label` | `btn-outline-*` × AD-057; só ícone: Q2 |
| Destrutivo (`.btn-danger`) | fundo vermelho 16% | raio 8px | `.btn-danger`, `--danger-fill` | — |
| Seletor segmentado (`.deck-view-switcher`) | 3 ícones: agrupada, única, faixas | grupo colado | `.deck-detail-choices` | `btn-outline` × AD-057 |
| Chat (`.deck-workspace__chat`) | cabeçalho, atalhos, balões, blocos, fontes, caixa de envio; fixo à direita | 58/42, `sticky`, altura da janela | telas do assistente (LY3-07…31) | rolagem própria na página do deck × LY3-01: Q1 |
| Modal de prévia / remover / toast | diálogos e aviso | raio 16px | painel `card-preview`, `deck-delete-modal`, flash | prévia em modal: Q8 |
| Estado vazio | não desenhado | — | `.deck-detail-empty` | — |

Escalas do app: raio `xs 6 · sm 8 · md 10 · lg 12 · xl 16 · pill`; texto `xs 11 · sm 12 · base 14 · md 16 · lg 18 · xl 22 · 2xl 30`; espaço `4 · 8 · 12 · 16 · 24`.

## 2. Telas de `/decks/:deck`

### 2.1 Variações
- **Perfis:** dono; visitante logado (deck público); anônimo. Simular e Comparar exigem login; só o dono vê voltar, estratégia, controles de linha, sugestões e "Perguntar ao assistente".
- **Estados:** ilegal; validação desatualizada; problemas de estratégia; erro de linha; seção vazia; filtro por tipo; agrupada/única.
- **Exportar** é download (`deck_exports_controller.rb`), sem tela. **Revisões** não existem (ver `.specs/features/deck-revisions/`, V1–V9 abertas).

### 2.2 Repetições (mesmo dado em 2+ lugares da tela)

| Dado | Onde aparece | Proposta (decidir em Q5) |
|---|---|---|
| Total de cripta e biblioteca | resumo do cabeçalho (`decks_helper.rb:28-29`), título `[N]` da seção, selo das Estatísticas (`_statistics:32,41`), filtro "Todos" (`deck_section_component.html.erb:22`) | manter só no título da seção |
| Tipos da biblioteca | pílulas de filtro (`section:23-31`), títulos de grupo (`:46-49`), gráfico (`_statistics:43`), ícone/selo de cada linha (`:88-94`) | manter filtro e grupos; tirar a fatia do título do grupo ou do filtro |
| Grupo | resumo (`decks_helper.rb:25-27`), lateral das Estatísticas (`:31`), distribuição (`:36`), cada linha da cripta (`section:81`) | cabeçalho; na linha só se o deck tiver 2 grupos |
| Clã | resumo (`decks_helper.rb:24`), distribuição (`_statistics:35`), linha quando `line.clan` | cabeçalho |
| Estratégia | selo (`_header:15-20`) e bloco de correção (`_strategy`) | um só: selo que abre a correção |
| Tipo/disciplina dominante | tiles (`_statistics:42`) e primeira linha das distribuições | tirar os tiles |
| Caminho de volta | breadcrumb (`show:3`) e "Voltar" (`_header:7`) | ficar com um (Q3) |

### 2.3 Por tela: opções fora de botão, excesso, proposta

| Tela / arquivo | (a) fora de botão | (c) excesso | (d) proposta |
|---|---|---|---|
| Cabeçalho `decks/_header.html.erb` | "Voltar" é link (`:7`) | dica do dono (`:26`), linha de versão do regulamento (`:29-33`), resumo (`:22-24`) | versão vira `title` do selo de legalidade; dica some; resumo vira pílulas de clã e grupo |
| Ações `_header:54-64` | — | 6 botões com ícone+texto e `variant: :outline` (que já desenha preenchido) | usar `:secondary`; receber "Perguntar ao assistente" (`show.html.erb:18`, hoje sozinho num `<p>` e com ícone de busca) |
| Estratégia `decks/_strategy.html.erb` | select de correção (`:24-26`) | rótulo, título e 3 botões com texto; Salvar sem `btn-sm` (`:28`) | uma linha: Recalcular, select, Salvar, Remover, todos `btn-sm` (Q6) |
| Modos e busca `show.html.erb:30-33`, `shared/partials/_deck_views` | — | — | já é botão; virar componente de seletor segmentado |
| Seções `shared/components/deck_section_component.html.erb` | nome da carta é link (`:64`), "Prévia" é ícone ghost (`:65-67`) | descrição da seção (`:6`), colchetes (`:48`, `heading`), resumo (`:7-16`) | cabeçalho "tile + nome + pílula de total"; sem colchetes (Q5) |
| Controles de linha `decks/_line_controls.html.erb` | número editável (`:12`) | 4 controles por linha | contador compacto do protótipo + remover (Q9) |
| Estatísticas `decks/_statistics.html.erb` | — | título + descrição (`:26-27`), nota de sobreposição (`:47`), totais e dominantes repetidos | recolhível; sem descrição (Q4) |
| Sugestões `deck_suggestions/compact.html.erb` | "Ver todas" é link (`:71`) | descrição de contexto (`:28`) | "Adicionar" já é botão; "Ver todas" conforme Q3 |
| Remover `decks/_delete_modal.html.erb` | — | — | padrão a adotar em toda confirmação (hoje o resto usa `turbo_confirm`) |
| Sugestões completas `deck_suggestions/show.html.erb` | select de seção (`:18`), 2 checkboxes (`:23`, `:35`) | explicação de estilo (`:46`), total + página (`:52`) | seção e filtros em chips de alternância (`ToggleChipComponent`); botão Buscar já existe |
| Simulação `deck_simulations/show.html.erb` | "Voltar" `<p><a>` (`:4`), checkboxes por carta (`:98`) | semente, tolerância e aviso (`:36-41`, `:72-73`) | voltar padrão; detalhes em `<details>` |
| Comparação `deck_comparisons/show.html.erb` | "Voltar" `<p><a>` (`:4`) | tabela sem destaque do que falta | voltar e cabeçalho padrão; `partials/table` |
| Editar `decks/edit.html.erb`, `_form` | visibilidade em rádios (`_form:37`), formato em select (`:29`) | descrições (`_form:17,39`) | visibilidade em seletor segmentado; select fica (Q6) |
| Importar `deck_imports/new`, `preview` | "Voltar" link (`new:30`, `preview:4`), select por linha (`preview:44`) | legalidade repetida em texto (`preview:64`, `decks/_legality`) | voltar padrão |
| Assistente com deck `assistant_conversations/_workspace.html.erb` | — (Nova, Histórico, Deck, menu já são botões, `:63-81`) | nome do deck no contexto e no painel (`:127`) | referência do padrão de cabeçalho de painel |

## 3. Padrões existentes e conjunto único

### 3.1 Onde divergem

| Elemento | Versões hoje |
|---|---|
| Cabeçalho de página | `deck-page-header` (deck), `deck-detail-header` via `DeckDetailComponent` (precon, TWDA), `decks-header`, `deck-new-header`, cartão com `page-title` (coleção, perfil), `<h1>` solto (simulação, comparação, importação, admin, sugestões com `<h2>`) |
| Voltar | `.deck-back` com ícone × `<p><%= link_to %></p>` |
| Botões | `ButtonComponent` (`:outline` 29 usos e `:ghost` 14, que rendem o mesmo preenchimento neutro) × classes `btn` à mão em `button_to`/`form.button` |
| Ação primária | AD-057 pede no máximo uma por página; o assistente pode mostrar "Nova conversa", "Destacar" e "Aplicar" juntos |
| Stepper | `decks/_line_controls` × `collections/show:78-83` |
| Correção de estratégia | `decks/_strategy` × `twda_decks/_strategy_admin` (quase cópia) |
| Seletores | rádios segmentados, pílulas de filtro, `NavTabsComponent`, `select`, checkboxes |
| Estado vazio | `.deck-detail-empty` × `<p>` solto × cartão com `h2` e botões (coleção, o melhor modelo) |
| Tabela | `partials/table` × `<table class="table">` à mão |
| Ícone + nome | `.icon-label` (LY3-31) × margem em `.card-attribute .icon` |

### 3.2 Componentes propostos (não implementar ainda)

| Componente | Função | Base existente |
|---|---|---|
| `PageHeaderComponent` | voltar, título, selos, pílulas, barra de ações | `_header` + `DeckDetailComponent` |
| `ActionBar` (slot do cabeçalho) | ações à esquerda, modo à direita, destrutiva separada | `.deck-page-actions` |
| `BackButton` | um só "voltar" | `.deck-back` |
| `SegmentedComponent` | escolha curta e exclusiva | `_deck_views`, `ToggleChipComponent` |
| `StatPill` | rótulo + número | `BadgeComponent` |
| `SectionHeading` | tile + nome + pílulas | `.deck-section-title` |
| `QuantityStepper` | − n + | `.deck-line-stepper` |
| `EmptyState` | frase + ação | coleção vazia |
| `ButtonComponent` | único caminho para botão, inclusive `button_to`; variantes `primary`, `secondary`, `destructive`, só ícone | já existe |

### 3.3 Ordem de adoção

| # | Telas | Componentes | Specs/testes que tocam |
|---|---|---|---|
| 1 | todas (sem mudança visual) | `ButtonComponent` em tudo; fundir `:outline`/`:ghost` | LAY-47, DSY-16, `design_system_markup_test` |
| 2 | `decks/show` e partials | PageHeader, ActionBar, BackButton, Segmented, StatPill | LAY-59/60/75/96, LAY-131/134, `decks_controller_test` |
| 3 | seções de lista (deck, assistente) | SectionHeading, QuantityStepper | LAY-105/113, LY3-11/22, `deck_section_component` |
| 4 | precon, TWDA | mesmo PageHeader (aposenta a duplicação do `DeckDetailComponent`) | `deck_detail_component_test`, `precons`/`twda_decks` |
| 5 | subtelas do deck (sugestões, simulação, comparação, importar, editar) | PageHeader, BackButton, EmptyState | DECK, `deck_suggestions`, `deck_simulations` |
| 6 | decks index, cards, coleção, perfil de estilo | EmptyState, Stepper, StatPill | LAY (capturas), `collections`, `cards_controller_test` |
| 7 | admin, conta/sessão, home | cabeçalho e botões | STRAT, `admin/*` |

## 4. Riscos
- Vários itens a cortar vieram de capturas já aprovadas (cabeçalho, estatísticas, dica do dono, colchetes): cortar **reverte** decisões e muda testes; só com aceite.
- A contagem de linhas e repetições vem do código, não da tela renderizada.
- **Não levantado em detalhe:** `decks/index` e `new`, resultados e busca de `cards`, `precons/index`, `twda_decks/index`, home, changelogs, conta/sessão, importação de coleção, demais telas admin e o layout geral (barra, sidebar, rodapé).
