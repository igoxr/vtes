# Layout Refinements Specification

**Status:** Q1–Q12 respondidas pelo usuário (`## Answers`). Aprovada.

**Approved**: 2026-12-15 - user: "Aprovo o spec e o despacho (Recomendado)" (spec LRF-01..11; ordem R2 → R1 → R3; Designer claude-opus-5-5 para R2/R1 e Arquiteto para R3)

## Problem Statement

A página de detalhe de carta apresenta seus dados em uma lista simples e não oferece a hierarquia visual da referência. Os filtros de disciplina mostram níveis inferior e superior como opções separadas, e a carga registra códigos de segmentos de impressão sem um catálogo navegável de bundles/precons com conteúdo completo.

## Goals

- [ ] Apresentar todas as páginas de carta de cripta e biblioteca segundo a referência visual aprovada.
- [ ] Unificar a seleção de disciplina em um controle cíclico acessível.
- [ ] Permitir consultar bundles/precons e abrir seu conteúdo completo em uma página própria.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Alterar dados ou regras das cartas | Esta demanda trata de apresentação e navegação do catálogo. |
| Implementar a seção de Arbitragens/Rulings | Não há dados de rulings na aplicação nesta branch; implementação futura fica registrada no roadmap. |
| Busca, edição ou criação manual de produtos | Não solicitado; produto é identificado pelos segmentos classificados como bundle/precon na fonte aprovada. |
| Importar decks vencedores (TWDA) como precons | São decks de torneios existentes em domínio separado. |
| Scraping da VEKN durante requisições da aplicação | A decisão registrada exige descobrir os dados na carga. |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | O estado acessível do chip jamais depende somente de ícone ou cor. | LRF-06 |
| N2 | A tela pode inventar nomes, cartas ou quantidades de produto ausentes da fonte aprovada. | LRF-09 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| A VEKN disponibiliza listas completas oficiais em texto, HTML e CSV e listas por expansão; explica códigos de raridade para starter decks e bundles. | doc | Leitura em 2026-12-15 de https://www.vekn.net/card-lists e https://www.vekn.net/images/stories/downloads/cardlist.txt; a página aponta CSV oficial em https://www.vekn.net/images/stories/downloads/vtescsv_utf8.zip. |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | --------------- | --------- | ---------- |
| Identidade visual da disciplina | O ícone do nível expressa inferior/superior; o rótulo contém somente o nome da disciplina. | Resposta Q5 define rótulo e ciclo; ícones existentes são do projeto. | y |
| Cobertura do chip | Aplicar o controle nos pontos que hoje apresentam inferior e superior como seleções separadas. | Resposta Q6 diz “Em todo lugar”; a busca existente apresenta essas opções no filtro da cripta. | y |
| Dados disponíveis para imagem de carta | Usar imagem já disponível no projeto; sem imagem, exibir placeholder do design system e não adicionar fonte de imagens. | Resposta Q12 confirma a fonte e o fallback visual. | y |
| Identidade e classificação de bundles/precons | Incluir somente segmentos classificados pela fonte; usar o nome oficial da carga e, sem nome, exibir o código. | Resposta Q9; a carga atual não possui entidade própria de produto. | y |
| Lista de cartas dos bundles/precons | Agregar cartas e quantidades do CSV VEKN por código e não publicar produto sem lista identificável. | Resposta Q10, compatível com segmentos e quantidades persistidos. | y |
| Rulings sem dados carregados | Omitir a seção quando não houver dados e registrar implementação futura no roadmap. | Resposta Q11; o código atual não contém carga de rulings. | y |

**Open questions: none**

## Answers

- Pedido original: "Gostaria de antes de prosseguir uma branche de pequenas melhorias de layouts" - criteria LRF-01..11.
- Item 1: "Melhore o layout das páginas das cartas a exemplo de /cards/201733-aaradhya-the-callous-tyrant utilize de referência a proposta na imagem [Image #2] e o esboço do layout em código" - criteria LRF-01..03.
- Item 2: "Unificar a apresentação dos elementos da imagem das disciplinas básico e superior em um único compoenente, sendo alternado entre não selecionado -> básico -> superior. Só que quando for superior não exibir o sufixo "(superior)", alternado apenas o ícone. [Image #4]" - criteria LRF-04..07.
- Item 3: "Adicione uma página para visualizar a listagem de bundles / precons (Decks pré-construídos). Caso precise pode verificar as listagens em https://www.vekn.net/card-lists, ou identificar uma forma de manter essa informação durante a carga das cartas. os links dos decks nas cartas devem vir para a pagina de detalhamento do decks." - criteria LRF-08..11.
- Q1 Esboço HTML: "Só estrutura": layout de duas colunas e seções do esboço, com tokens --bs-*, componentes de app/shared e ícones do projeto; sem Google Fonts nem Lucide - criteria LRF-01..03.
- Q2 Divergência entre imagem e esboço: "Imagem prevalece" (imagem: ID no topo, Capacidade e Grupo como cartões de atributo, ano ao lado do artista, disciplinas com ícone) - criteria LRF-01..03.
- Q3 Escopo do item 1: "Todas as cartas" (cripta e biblioteca, mesma página /cards/:slug) - criteria LRF-01..03.
- Q4 Onde: "Em todo lugar" (todo ponto que hoje mostra os chips básico e superior separados). Interação: "Um clique avança o ciclo" (não selecionado → básico → superior → não selecionado; ícone muda por estado; rótulo só o nome, sem "(superior)"; estado exposto por aria/texto acessível) - criteria LRF-04..07.
- Q5 Escopo do item 3: "Manter nesta branch" - criteria LRF-08..11.
- Q6 Fonte: "Descobrir na carga das cartas" (verificar se a carga atual já traz produto/set e se vekn.net/card-lists complementa; sem scraping em runtime) - criteria LRF-08..11.
- Q7 Detalhe: "Detalhe do precon, a criar" (nova página, ex. /precons/:slug, com cripta e biblioteca do deck; os links 'Decks' nas cartas apontam para ela) - criteria LRF-08..11.
- Q8 Ordem de execução: "Lista completa: 3 itens. Ordem de execução proposta: R2 (chip), R1 (página da carta), R3 (precons). Pode sugerir outra se houver dependência técnica." - ordem sugerida registrada nos critérios LRF-04..10.
- Q9 Identidade dos produtos: "Só os da fonte; nome oficial (Recomendado)" - usar somente segmentos que a fonte classifica como bundle/precon, usar o nome oficial da carga e, se não houver nome, mostrar o código sem inventar; Assumptions (Identidade e classificação de bundles/precons), criteria LRF-08..10.
- Q10 Conteúdo dos produtos: "Agregar do CSV VEKN (Recomendado)" - agregar cartas e quantidades por código de segmento; não publicar produto sem lista identificável; Assumptions (Lista de cartas dos bundles/precons), criteria LRF-08..10.
- Q11 Rulings: "Registre no backlog para implementação futura." - omitir a seção quando não houver dados, registrar a implementação futura no roadmap, e aprovar essa diferença em relação à captura; Assumptions (Rulings sem dados carregados), Out of Scope, Differences from the source, criterion LRF-03.
- Q12 Imagens: "Imagem já disponível no projeto (Recomendado)" - usar imagens já servidas pelo projeto; sem imagem, usar placeholder do design system e não introduzir nova fonte; Assumptions (Dados disponíveis para imagem de carta), criterion LRF-03.
- Q13 (emenda pós-aprovação, 2026-12-15, achado do Verifier): pergunta "A captura mostra 'Decks Relacionados' abaixo de Impressões, e a página não tem essa seção. O link 'Decks' do item 3 foi para o código do segmento nas Impressões. O que fazer?" Resposta: "Seção lista precons e decks do usuário" - criteria LRF-01, LRF-10, LRF-12 e LRF-13.

## User Stories

### P1: Ler detalhes de qualquer carta ⭐ MVP

**User Story**: Como visitante do catálogo, quero consultar uma carta em uma página hierarquizada para encontrar rapidamente sua imagem, atributos, disciplinas e impressões.

**Why P1**: O detalhe de carta é a principal tela de referência desta demanda.

**Acceptance Criteria**:

1. **LRF-01** WHEN uma pessoa abre qualquer carta existente de cripta ou biblioteca THEN o sistema SHALL apresentar a página em duas colunas conforme `captures/card-detail-reference.png`, mostrando ID na barra superior e as seções e a hierarquia desenhadas pela imagem, incluindo “Decks Relacionados” abaixo de “Impressões”.
2. **LRF-02** WHEN uma pessoa abre uma carta de cripta THEN o sistema SHALL mostrar capacidade e grupo como cartões de atributo, disciplinas com ícones, artistas com o ano de lançamento associado quando disponível e os dados de carta existentes.
3. **LRF-03** WHEN a página não possui dado disponível para uma seção ou atributo THEN o sistema SHALL omitir o valor inexistente sem inventá-lo e manter o estado vazio conforme conteúdo disponível; a imagem deverá usar um asset já servido pela aplicação ou, quando indisponível, o placeholder do design system; a seção de Arbitragens/Rulings deverá ser omitida quando não houver dados.

**Independent Test**: Abrir cartas de cripta e biblioteca e conferir cada dado apresentado contra seus registros e contra a captura vinculante.

### P1: Selecionar nível da disciplina ⭐ MVP

**User Story**: Como pessoa que filtra ou consulta disciplinas, quero alternar os estados em um único chip para selecionar um nível sem duplicar opções.

**Why P1**: A interação é comum aos filtros e à leitura de disciplinas.

**Acceptance Criteria**:

1. **LRF-04** WHEN uma pessoa ativa um chip de disciplina THEN o sistema SHALL percorrer os estados não selecionado → básico → superior → não selecionado a cada clique.
2. **LRF-05** WHILE um chip de disciplina está nos estados básico ou superior THEN o sistema SHALL exibir apenas o nome da disciplina e o ícone correspondente ao estado, conforme `captures/discipline-cycle-reference.png`, sem o sufixo “(superior)”.
3. **LRF-06** WHILE um chip de disciplina está em qualquer estado THEN o sistema SHALL expor seu estado por texto acessível ou atributo ARIA e conservar a semântica de submissão do filtro existente.

**Independent Test**: Avançar um chip por três cliques e verificar rótulo, ícone, estado acessível e valor de filtro em cada etapa.

### P1: Consultar bundles e precons

**User Story**: Como visitante, quero encontrar bundles/precons e abrir a lista de cartas de cada produto.

**Why P1**: A lista e o conteúdo dos produtos são necessários para tornar úteis os links “Decks” no detalhe da carta.

**Acceptance Criteria**:

1. **LRF-08** WHEN uma pessoa abre a listagem de bundles/precons THEN o sistema SHALL apresentar cada produto identificado pela fonte VEKN, limitada aos segmentos classificados como bundle/precon, com nome oficial ou código do segmento como rótulo e permitir navegar ao seu detalhe.
2. **LRF-09** WHEN uma pessoa abre um produto THEN o sistema SHALL apresentar suas cartas de cripta e biblioteca, com quantidades conforme a segmentos identificáveis do CSV VEKN.
3. **LRF-10** WHEN uma pessoa abre as Impressões de uma carta THEN o sistema SHALL manter cada código de segmento que corresponde a um bundle/precon reconhecido como link para o detalhe desse produto em `/precons/:slug`.
4. **LRF-12** WHEN uma pessoa abre uma carta THEN o sistema SHALL mostrar “Decks Relacionados” abaixo de “Impressões”, listando cada precon que contém a carta por sua relação de conteúdo `precon_cards` com link para `/precons/:slug`; WHILE a pessoa está autenticada, SHALL listar somente os decks de `Current.user` que contêm a carta por `deck_cards`, cada um com link de detalhe `/decks/:id-:slug`; WHILE a pessoa não está autenticada, SHALL mostrar “Nenhum deck adicionado ainda. Entre para adicionar a um deck” com convite ligado a `new_session_path`; IF uma das listas não contém itens, SHALL mostrar um estado vazio para essa lista sem inventar itens.
5. **LRF-13** WHEN a página de carta mostra a caixa lateral “Coleção / Decks” THEN o sistema SHALL manter o formulário existente de adicionar a um deck, oferecendo os decks atuais da pessoa autenticada; a adição à coleção permanece nos formulários existentes de cada impressão, sem criar novas ações.

**Independent Test**: Abrir a listagem, entrar em um produto e conferir todas as cartas e quantidades da fonte acordada; seguir até ali pelo link do segmento nas Impressões; na carta, verificar precons e decks relacionados, os destinos de cada link e os estados sem itens/autenticação.

## Edge Cases

- **LRF-07** IF uma disciplina não possui nível superior ou básico disponível na carta THEN o sistema SHALL oferecer somente os estados sustentados pelos dados existentes, sem criar um nível ausente.
- **LRF-11** IF uma carta não pertence a bundle/precon reconhecido pela fonte acordada THEN o sistema SHALL não criar um link para produto inexistente.

## Differences from the source

| Source shows | Product shows | Confirmed |
| ------------ | ------------- | --------- |
| A captura inclui a seção “Arbitragens / Rulings”. | A seção fica omitida quando não há rulings carregados; a implementação de rulings fica para fase futura registrada no roadmap. | y - AD-045 |
| A captura agrupa “Coleção / Decks” na lateral com ações de adicionar. | A lateral conserva o formulário existente de adicionar aos decks atuais da pessoa; a coleção continua sendo adicionada por impressão na tabela existente. Nenhuma ação nova é criada. | y - AD-047 |

## Sources

- Pedido original e respostas do usuário transcritas em `## Answers`.
- ![Referência do detalhe da carta](captures/card-detail-reference.png) - binding - estrutura e hierarquia da página de detalhe, incluindo imagem, ID, atributos, disciplinas, arbitragens, impressões e decks.
- ![Referência de chips de disciplina](captures/discipline-cycle-reference.png) - binding - apresentação do rótulo e ícone de disciplina.
- [VEKN Card Lists](https://www.vekn.net/card-lists) - listas oficiais completas e por expansão, formatos publicados e explicação de códigos.
- Código atual: `CardsController#show`, `Card#detailed`, `Catalog::DatasetBuilder`, `Catalog::SetField`, `PrintingSegment`, `Catalog::FilterOptions`, `cards/_search_form`, `Deck`, `DeckCard`, `PreconCard`, `DecksController#show`, `DecksController#index` e rotas `deck_path`, `precon_path`, `new_session_path`.

## Checks

Run unit: `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v test/components/discipline_chip_component_test.rb test/controllers/cards_controller_test.rb test/controllers/precons_controller_test.rb test/models/catalog/filter_options_test.rb test/models/catalog/importer_test.rb test/models/catalog/precons_test.rb`
