# Layout Refinements Specification

**Status:** Q1–Q26 respondidas pelo usuário (`## Answers`); R4 e itens 5–12 acrescentados por emendas pós-aprovação em 2026-12-16, com reverificação pelo Validador ao fim.

**Approved**: 2026-12-15 - user: "Aprovo o spec e o despacho (Recomendado)" (spec LRF-01..11; ordem R2 → R1 → R3; Designer claude-opus-5-5 para R2/R1 e Arquiteto para R3)

## Problem Statement

A página de detalhe de carta apresenta seus dados em uma lista simples e não oferece a hierarquia visual da referência. Os filtros de disciplina mostram níveis inferior e superior como opções separadas, e a carga registra códigos de segmentos de impressão sem um catálogo navegável de bundles/precons com conteúdo completo.

## Goals

- [ ] Apresentar todas as páginas de carta de cripta e biblioteca segundo a referência visual aprovada.
- [ ] Unificar a seleção de disciplina em um controle cíclico acessível.
- [ ] Permitir consultar bundles/precons e abrir seu conteúdo completo em uma página própria.
- [ ] Padronizar os detalhes de decks TWDA e precons com um componente compartilhado, badges de campos existentes e listas de cripta/biblioteca.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Alterar dados ou regras das cartas | Esta demanda trata de apresentação e navegação do catálogo. |
| Implementar a seção de Arbitragens/Rulings | Não há dados de rulings na aplicação nesta branch; implementação futura fica registrada no roadmap. |
| Busca, edição ou criação manual de produtos | Não solicitado; produto é identificado pelos segmentos classificados como bundle/precon na fonte aprovada. |
| Importar decks vencedores (TWDA) como precons | São decks de torneios existentes em domínio separado. |
| Scraping da VEKN durante requisições da aplicação | A decisão registrada exige descobrir os dados na carga. |
| Alterar os modelos ou a carga de TWDA/precons para preencher campos de apresentação | R4 padroniza a apresentação de dados já persistidos. |
| Acrescentar badges de clã ou seita por carta às listas TWDA | A view TWDA atual mostra tipo de carta, mas não clã nem seita; Q16 limita essa apresentação aos campos já mostrados. |
| Alterar as páginas de listagem TWDA/precons ou os campos de dados de suas fontes | R4 cobre os detalhes `/twda/:id` e `/precons/:slug`, preservando os campos atuais. |
| Aplicar a moldura centralizada do detalhe às listagens de cartas, precons ou TWDA | A moldura centralizada vale para páginas de detalhe; as listagens mantêm a navegação e a sidebar existentes. |
| Exibir breadcrumbs em páginas de erro e endpoints técnicos, respostas de arquivo/download ou ferramentas de infraestrutura, incluindo `/up` e ActiveStorage | Q23 confirmou a isenção dessas respostas/telas; páginas HTML de conteúdo do app continuam cobertas. |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | O estado acessível do chip jamais depende somente de ícone ou cor. | LRF-06 |
| N2 | A tela pode inventar nomes, cartas ou quantidades de produto ausentes da fonte aprovada. | LRF-09 |
| N3 | A apresentação de TWDA ou precons pode inventar ou inferir dados que a fonte não forneceu. | LRF-18 |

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
| Escopo R4 | Nesta branch, padronizar os detalhes TWDA e precon sem alterar R1–R3; pedir reverificação do Validador ao fim. | Resposta Q14 reabre o escopo desta branch. | y |
| Estrutura compartilhada de detalhe | Usar um componente compartilhado com cabeçalho, badges, resumo e listas de cripta/biblioteca; cada tipo fornece os próprios campos. | Resposta Q15; as views atuais têm templates separados com seções de cartas equivalentes. | y |
| Campos convertidos em badges | Precon mostra expansão, código e totais de cripta/biblioteca; TWDA mostra evento, jogador, resultado e totais; nas listas, apresentar como badge o tipo já exibido pela TWDA, sem adicionar clã/seita. | Resposta Q16; a view TWDA mostra `card_types` em texto e não exibe clã nem seita. | y |
| Moldura dos detalhes de carta, precon e TWDA | Usar sidebar, navbar enxuta, conteúdo centralizado até 66rem e barra da página com voltar, mantendo o comportamento responsivo existente da sidebar. | Respostas Q18/Q19 supersedem a interpretação anterior de moldura sem sidebar; o detalhe da carta já define 66rem e a barra de voltar. | y |
| Interpretação de “Aprovite” | Ler como “Aproveite” e ajustar os títulos dos grupos do menu. | A própria emenda registra explicitamente essa interpretação. | y |
| Rótulos das seções do breadcrumb fora das quatro seções principais | Aplicar os rótulos e nomes de página da tabela “Breadcrumb map”. | Resposta Q22 confirma todos os rótulos recomendados para decks pessoais, coleção, conta, perfil e acesso. | y |
| Breadcrumb da home, páginas de erro e endpoints técnicos | Na home, mostrar “Início” com ícone como item atual sem link; isentar páginas de erro, endpoints técnicos e respostas de arquivo/download. | Resposta Q23 confirma a proposta e as isenções. | y |
| Interpretação de “barra fixa” do breadcrumb | Barra de largura total sticky abaixo da navbar, visível durante a rolagem, com offset pela altura da navbar. | Resposta Q24 confirma o comportamento sticky visível durante a rolagem. | y |
| Tipografia dos rótulos dos chips informativos de carta e deck | Usar caixa alta e o estilo de rótulo tipográfico global `dt, legend` anterior aos cartões: `--text-xs`, peso 500, espaçamento de 0,06em, cor `--text-muted` e família herdada `--font-sans`, inclusive no rótulo `.deck-detail-badge-label`. | Item 12 supera a decisão da rodada 2 de acompanhar a caixa de frase da captura; o histórico pré-`c3707f5` identifica a regra global e `efcb987` registra sua substituição por caixa de frase. | y |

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
- Item 4 (emenda pós-aprovação, 2026-12-16): "Padronize o layout para as telas /twda/13110 e /precons/ce-pn , respeitando os campos de cada página mas estruturando em um mesmo layout. Proponho que as listagem das criptas e biblioteca sejam exibidas como no visualizar twda; e que os campos como expansão, sejam apresentados em badges de Tipo/Clã/Seita como em visualizar carta" - criteria LRF-14..18.
- Q14 (emenda pós-aprovação, 2026-12-16): Escopo R4: "Sim, R4 nesta branch (Recomendado)" (reabre a verificação; Validador reverifica ao fim) - criteria LRF-14..18; Assumptions (Escopo R4).
- Q15 (emenda pós-aprovação, 2026-12-16): Estrutura: "Componente compartilhado de detalhe de deck (Recomendado)" (mesmo cabeçalho, badges, listas de cripta e biblioteca como no twda hoje e resumo; cada página injeta seus campos: twda evento/jogador/resultado; precon expansão/código/totais) - criteria LRF-14..18; Assumptions (Estrutura compartilhada de detalhe).
- Q16 (emenda pós-aprovação, 2026-12-16): Badges: "Expansão e código como badges; total de cartas em badge (Recomendado)" (badges de Expansão, Código, Cripta N e Biblioteca N no cabeçalho do precon; no twda os campos equivalentes viram badges no mesmo estilo da página da carta; Tipo/Clã/Seita por carta nas listas se o twda já os mostra) - criteria LRF-15..18; Assumptions (Campos convertidos em badges).
- Item 5 (emenda pós-aprovação, 2026-12-16): "As páginas de visualizar Precon e visualizar Deck Vencedor devem term a mesma diposição centralizada de visualizar carta" - critério LRF-19, atualizado pelas respostas Q18/Q19.
- Item 6 (emenda pós-aprovação, 2026-12-16): "No menu o item Precons deve ficar posicionado dentro do grupo Decks acima de Vencedores. Aprovite e adicione mais bold ao títulos do agrupamentos e aumente um pouco a fonte." - criteria LRF-20..21; Assumptions (Interpretação de “Aprovite”).
- Q17 Interpretação do item 6: "Aprovite" lido como "Aproveite" - Assumptions (Interpretação de “Aprovite”), criteria LRF-21.
- Item 7 (emenda pós-aprovação, 2026-12-16): "Retorne o sidebar na página de Cripta." - criteria LRF-01 e LRF-19; decisão de moldura AD-049.
- Q18 (emenda pós-aprovação, 2026-12-16): pergunta "Qual página de Cripta deve voltar a ter a sidebar? A listagem /cards?kind=crypt já tem sidebar (conferido pelo Designer); só a página de detalhe da carta (ex. /cards/201733) está sem ela." Resposta: "Detalhe da carta de cripta e de biblioteca (Recomendado)" - criteria LRF-01 e LRF-19; Assumptions (Moldura dos detalhes de carta, precon e TWDA).
- Q19 (emenda pós-aprovação, 2026-12-16): pergunta "A sidebar volta também nas páginas de Precon e Deck Vencedor (item 5, 'mesma disposição centralizada de visualizar carta')? Elas seguem a página da carta." Resposta: "Sim, as três seguem o mesmo layout (Recomendado)" - criterion LRF-19; Assumptions (Moldura dos detalhes de carta, precon e TWDA).
- Item 8 (emenda pós-aprovação, 2026-12-16): "Adicione um breadcrumb em todas as páginas respeitando a hierarquia: home (icone da casinha) / Cripta/Biblioteca/Precon/Deck Vencedor / Item exibido" - criteria LRF-22..23; tabela “Breadcrumb map (proposta; needs_input)”.
- Q20 (emenda pós-aprovação, 2026-12-16): pergunta "'Todas as páginas' do breadcrumb: a hierarquia que você descreveu só cobre Cripta, Biblioteca, Precon e Deck Vencedor. Qual o alcance?" Resposta: "Todas as páginas do app" - criteria LRF-22..23; Assumptions (Rótulos das seções do breadcrumb fora de Cripta, Biblioteca, Precons e Decks Vencedores).
- Q21 (emenda pós-aprovação, 2026-12-16): pergunta "Na página do item (ex. detalhe da carta), o breadcrumb substitui a barra 'Voltar ao catálogo' ou convive com ela?" Resposta: "Breadcrumb substitui o 'Voltar' (Recomendado)" - criteria LRF-22..23.
- Q22 (emenda pós-aprovação, 2026-12-16): pergunta "Q22: confirma os rótulos de seção do breadcrumb fora das 4 seções? Meus decks (/decks e sub-páginas: Novo deck, nome do deck / Editar, Comparação, Sugestões, Importar), Coleção (Editar item, Importar coleção), Conta, Perfil / Perfil de estilo, Acesso / Entrar, Criar conta, Confirmar conta, Redefinir senha." Resposta: "Confirmo todos (Recomendado)" - critérios LRF-22..23; Assumptions (Rótulos das seções do breadcrumb fora das quatro seções principais).
- Q23 (emenda pós-aprovação, 2026-12-16): pergunta "Q23: na home o breadcrumb mostra só 'Ínicio' (casinha) como item atual, sem link, e páginas de erro e endpoints técnicos (/up, ActiveStorage, downloads/exports) ficam isentos?" Resposta: "Sim, como proposto (Recomendado)" - critérios LRF-22..23; Assumptions (Breadcrumb da home, páginas de erro e endpoints técnicos), Out of Scope.
- Item 9 (emenda pós-aprovação, 2026-12-16): "centralize verticalmente o icone home com os itens do breadcrumb. Posicionte o breadcrumb como uma barra fixa abaixo do menu superior." - criterion LRF-24; Assumptions (Interpretação de “barra fixa” do breadcrumb).
- Q24 (emenda pós-aprovação, 2026-12-16): pergunta "'Barra fixa abaixo do menu superior': como deve se comportar o breadcrumb?" Resposta: "Sticky, visível ao rolar (Recomendado)" - criterion LRF-24; Assumptions (Interpretação de “barra fixa” do breadcrumb).
- Item 10 (emenda pós-aprovação, 2026-12-16): "Na tela de visualizar cripta mova o botão \"decks vencedores com esta carta\" para um item acima de \"Seus Decks\". Mude o rótulo de \"Seus Decks\" para \"Meus Decks\". mova o id: # para um chip ao final dos itens ao lado do nome da carta." - criteria LRF-25..26.
- Q25 (emenda pós-aprovação, 2026-12-16): pergunta "Item 10 vale só para a página de carta de cripta ou também para a de biblioteca? (mesmo template; hoje o botão 'Decks vencedores' e o ID ficam na barra do breadcrumb)" Resposta: "Cripta e biblioteca (Recomendado)" - criteria LRF-25..26.
- Q26 (emenda pós-aprovação, 2026-12-16): pergunta "'Decks vencedores com esta carta' como item acima de 'Seus Decks': onde exatamente?" Resposta: "Dentro de Decks Relacionados, acima de 'Meus decks' (Recomendado)" - criterion LRF-25.
- Item 11 (emenda pós-aprovação, 2026-12-16): "Gostei do posicionamento do breadcrumb, mas ele não deve ficar acima do sidebar. o side bar ao expandir, o breadcrumb se apresenta apenas sobre o contéudo. Corrija a falha de rederização do sidebar expandido que ocorre ao recarregar a página, mostrando uma barra de rolabem e um link de Fechar algo, que atualmente causa uma experiência ruim." - criteria LRF-26..27; supersessão da geometria de LRF-24 registrada em AD-050.
- Item 12 (emenda pós-aprovação, 2026-12-16): "Nos chips que apresentam as informações no visualizar cartas / cripta / precons coloque o texto dos títulos como uppercase e com uma fonte diferente (como a que era utilizada antes de intrudozirmos o chip)" - criterion LRF-28; supersessão da decisão tipográfica da rodada 2 registrada em AD-051.
- Item 13 (emenda pós-aprovação, 2026-12-16): "Na tela visualizar card adeque que a listagem dos Bundles e precons adote o mesmo padrão de tabela da listagem das impressões. Aproveite e adeque o layout do chip dos campos tipo, Clã, etc... para que fiquem com o mesmo estilo do texto da carta 'card border-library card-detail-text'" - critérios LRF-29 e LRF-30.

## User Stories

### P1: Ler detalhes de qualquer carta ⭐ MVP

**User Story**: Como visitante do catálogo, quero consultar uma carta em uma página hierarquizada para encontrar rapidamente sua imagem, atributos, disciplinas e impressões.

**Why P1**: O detalhe de carta é a principal tela de referência desta demanda.

**Acceptance Criteria**:

1. **LRF-01** WHEN uma pessoa abre qualquer carta existente de cripta ou biblioteca THEN o sistema SHALL apresentar a página em duas colunas com ID na barra e as seções e hierarquia de `captures/card-detail-reference.png`, incluindo “Decks Relacionados” abaixo de “Impressões”, dentro da moldura comum descrita em LRF-19.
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

### P1: Padronizar os detalhes de TWDA e precons ⭐ R4

**User Story**: Como visitante, quero consultar um deck TWDA ou precon com a mesma estrutura de detalhe e com seus próprios dados preservados.

**Why P1**: A mesma hierarquia torna legíveis os dois tipos de lista sem apagar diferenças de origem.

**Acceptance Criteria**:

1. **LRF-14** WHEN uma pessoa abre `/twda/:id` ou `/precons/:slug` THEN o sistema SHALL renderizar ambos pelo mesmo componente compartilhado de detalhe de deck, com cabeçalho, badges, resumo e listas de cripta e biblioteca na mesma ordem e estrutura visual das listas TWDA atuais, preservando os campos específicos de cada origem.
2. **LRF-15** WHEN uma pessoa abre `/precons/:slug` THEN o cabeçalho SHALL apresentar badges “Expansão” (nome completo do set, com fallback à sigla), “Código” (código do precon), “Cripta N” e “Biblioteca N”; N SHALL ser a soma das quantidades persistidas em cada seção, e data de lançamento e dados das cartas continuarão disponíveis no resumo/listas; voltar à listagem por `precons_path` e abrir cartas resolvidas por `card_path` continuará funcionando.
3. **LRF-16** WHEN uma pessoa abre `/twda/:id` THEN o cabeçalho SHALL apresentar badges “Evento” (`event.name`), “Jogador” (`player`), “Resultado” (os campos disponíveis `score_round_gw`, `score_round_vp`, `score_finals_vp` e `score_win`) e totais “Cripta N”/“Biblioteca N” (soma de `count` nas linhas de cada seção); data e intervalo de datas, local, país, formato, indicadores online/final, jogadores, rodadas, URL, autor, arquétipo, disciplinas e comentário continuarão disponíveis no resumo; também continuarão os links de URL do evento conforme validação atual, arquétipo/clã/disciplinas, retorno por `twda_decks_path`, cópia por `new_twda_deck_copy_path` e cartas resolvidas para `card_path`.
4. **LRF-17** WHEN o componente apresenta uma carta nas listas THEN o sistema SHALL manter quantidade, nome, links de cartas resolvidas, nomes de origem para linhas TWDA não resolvidas, comentários e tipos que a TWDA já apresenta; tipos serão badges e clã/seita não serão adicionados às linhas TWDA, que atualmente não os exibem.
5. **LRF-18** IF um campo TWDA ou precon não foi fornecido pela fonte THEN o sistema SHALL omitir seu badge/valor e não inferir ou fabricar conteúdo.
6. **LRF-19** WHEN uma pessoa abre `/cards/:slug`, `/precons/:slug` ou `/twda/:id` THEN cada detalhe SHALL usar a mesma moldura e o componente compartilhado de LRF-14: sidebar visível, navbar enxuta, conteúdo centralizado com largura máxima de 66rem e barra da página com ação de voltar; a sidebar SHALL conservar o comportamento responsivo existente, e as páginas de listagem não usarão esta moldura.

### P2: Navegar pela hierarquia do app com breadcrumb

**User Story**: Como pessoa que navega pelo app, quero ver minha posição na hierarquia e acessar os níveis ancestrais.

**Why P2**: A trilha liga a página atual às seções principais e substitui a navegação de retorno nas páginas de detalhe.

**Acceptance Criteria**:

1. **LRF-22** WHEN uma página HTML renderizada do app coberta pela tabela “Breadcrumb map” é aberta THEN o sistema SHALL exibir um componente compartilhado em `app/shared` com padrão Bootstrap breadcrumb e tokens do design system; a navegação SHALL ter `aria-label="Breadcrumb"` ou `aria-label="Trilha"`, mostrar o ícone de casa existente no projeto junto ao texto acessível “Início”, tornar links os ancestrais e expor o último item como texto sem link com `aria-current="page"`; na home “Início” será o único item atual sem link, e nas demais páginas “Início” será link para a home; os segmentos Cripta, Biblioteca, Precons e Decks Vencedores SHALL seguir os caminhos de listagem e detalhe definidos na tabela, e as demais trilhas SHALL usar os rótulos aprovados pelo usuário, inclusive em futuras páginas Admin.
2. **LRF-23** WHEN uma página de detalhe que hoje oferece ação “Voltar ao catálogo” ou equivalente é aberta THEN o sistema SHALL usar o breadcrumb em lugar dessa ação de voltar; a alteração de conteúdo da barra de detalhe da carta fica definida por LRF-25, e as barras das demais páginas conservam seus controles próprios.
3. **LRF-24** WHEN uma página coberta por LRF-22 é exibida THEN o breadcrumb SHALL permanecer visível durante a rolagem com posicionamento sticky imediatamente abaixo da navbar superior e offset pela altura da navbar; SHALL evitar cobrir conteúdo e funcionar nas larguras em que a sidebar se torna responsiva; o ícone de casa SHALL ficar centralizado verticalmente com os demais itens (alinhamento central e mesma linha de base visual), verificável por classe ou estilo computado. A largura e a relação espacial com a sidebar são definidas por LRF-26.
4. **LRF-25** WHEN `/cards/:slug` de uma carta de cripta ou biblioteca é aberta THEN a barra do breadcrumb SHALL omitir o ID e o botão “Decks vencedores com esta carta”; o ID SHALL aparecer como badge no estilo dos demais badges, ao final dos badges junto ao nome da carta, no formato “ID: #201733”; dentro de “Decks Relacionados”, SHALL exibir o link “Decks vencedores com esta carta” para `/twda?card_id=:id` acima da subseção “Meus decks”; o título atual “Seus decks” SHALL ser renomeado para “Meus decks”, inclusive no estado vazio e no convite sem autenticação, preservando o fallback “Nenhum deck adicionado ainda. Entre para adicionar a um deck”.
5. **LRF-26** WHEN uma página com sidebar e breadcrumb está aberta THEN o breadcrumb SHALL ocupar somente a coluna de conteúdo e permanecer sticky imediatamente abaixo da navbar; a sidebar expandida SHALL ocupar a altura disponível desde logo abaixo da navbar, sem ficar abaixo nem coberta pela barra do breadcrumb; esta disposição SHALL substituir, para a sidebar, o posicionamento abaixo da barra descrito anteriormente em LRF-24, conforme AD-050, e manter-se nas larguras suportadas com sidebar responsiva.
6. **LRF-27 (correção de defeito)** WHEN a página é carregada ou recarregada com a sidebar expandida em viewport largo THEN a sidebar SHALL renderizar já em seu estado final, sem barra de rolagem espúria, controle/link “Fechar” da folha mobile ou salto de layout, antes e depois da inicialização JavaScript; o controle “Fechar” SHALL aparecer somente quando a sidebar estiver aberta como folha em viewport estreito (<48rem). A verificação SHALL poder confirmar o estado pelo markup/CSS, incluindo ocultação do controle “Fechar” em breakpoint largo sem depender de JavaScript e ausência de rolagem desnecessária; a causa da falha fica para investigação do Designer e não é presumida nesta especificação.
7. **LRF-28** WHEN `/cards/:slug` (cripta ou biblioteca), `/precons/:slug` ou `/twda/:id` apresenta chips/cartões informativos THEN os rótulos dos campos (incluindo Tipo, Clã, Seita, Título, Capacidade, Caminho e Grupo nas cartas e os rótulos equivalentes nos detalhes de precon/deck) SHALL aparecer em maiúsculas (`text-transform: uppercase`) e usar o estilo de rótulo global `dt, legend` anterior à introdução dos cartões: `font-size: var(--text-xs)`, `font-weight: 500`, `letter-spacing: 0.06em`, `color: var(--text-muted)` e família tipográfica herdada `var(--font-sans)`; no componente compartilhado, o rótulo `.deck-detail-badge-label` SHALL seguir o mesmo estilo. Esta decisão substitui a caixa de frase adotada na rodada 2 para acompanhar a captura, conforme AD-051.
8. **LRF-29** WHEN `/cards/:slug` (cripta ou biblioteca) lista precons/bundles em Decks Relacionados THEN a listagem SHALL usar o mesmo padrão de tabela da listagem de Impressões (mesmo markup/classes de tabela, cabeçalho e estilo de linha), mantendo os links para `/precons/:slug`.
9. **LRF-30** WHEN `/cards/:slug` apresenta os cartões de atributo (Tipo, Clã, Seita, Título, Capacidade, Caminho, Grupo etc.) THEN cada cartão SHALL usar o mesmo estilo visual do cartão de texto da carta (`card border-<tone> card-detail-text`: borda, fundo e raio do `Components::CardComponent` com o tom da carta), preservando o rótulo em caixa alta de LRF-28.

**Independent Test**: Abrir cada família de página listada na tabela e verificar hierarquia, destinos dos ancestrais, estado atual, nome acessível, ícone, links de retorno e preservação dos controles da barra de detalhe.

### Breadcrumb map (confirmado)

“Início” representa a home e o último segmento representa a tela aberta. A listagem cobre as views HTML atuais; ações de redirecionamento, mutação e respostas de arquivo não são páginas renderizadas. Páginas de erro e endpoints técnicos/arquivos são isentos. Uma futura página Admin segue o padrão de breadcrumb da área correspondente.

| Página/rota renderizada | Trilha (da raiz ao item atual) | Estado |
| ----------------------- | ------------------------------ | ------ |
| Home `/` | Início (ícone da casa; texto atual sem link) | Confirmado em Q23 |
| Biblioteca `/cards?kind=library` | Início / Biblioteca | Confirmado pelo pedido |
| Cripta `/cards?kind=crypt` | Início / Cripta | Confirmado pelo pedido |
| Detalhe de carta `/cards/:slug` (cripta ou biblioteca) | Início / Biblioteca ou Cripta / nome da carta | Confirmado pelo pedido; seção deriva do tipo da carta |
| Listagem de precons `/precons` | Início / Precons | Confirmado pelo pedido (“Precon”) e navegação atual |
| Detalhe de precon `/precons/:slug` | Início / Precons / nome oficial do precon | Confirmado; código como fallback de LRF-08 |
| Listagem TWDA `/twda` | Início / Decks Vencedores | Confirmado pelo pedido (“Deck Vencedor”); nome atual da navegação |
| Detalhe TWDA `/twda/:id` | Início / Decks Vencedores / nome do deck | Confirmado pelo pedido |
| Copiar TWDA `/twda/:id/copy/new` | Início / Decks Vencedores / nome do deck / Copiar deck | Confirmado pela hierarquia e padrão global |
| Meus decks `/decks` | Início / Meus decks | Confirmado em Q22 |
| Criar deck `/decks/new` | Início / Meus decks / Novo deck | Confirmado em Q22 |
| Detalhe de deck `/decks/:id-:slug` | Início / Meus decks / nome do deck | Confirmado em Q22 |
| Editar deck `/decks/:id-:slug/edit` | Início / Meus decks / nome do deck / Editar | Confirmado em Q22 |
| Comparação `/decks/:deck_id/comparison` | Início / Meus decks / nome do deck / Comparação | Confirmado em Q22 |
| Sugestões `/decks/:deck_id/suggestions` | Início / Meus decks / nome do deck / Sugestões | Confirmado em Q22 |
| Importação de deck `/decks/:deck_id/import/new` e prévia `/decks/:deck_id/import` | Início / Meus decks / nome do deck / Importar | Confirmado em Q22 |
| Coleção `/collection` | Início / Coleção | Confirmado em Q22 |
| Editar item da coleção `/collection/items/:id/edit` | Início / Coleção / Editar item | Confirmado em Q22 |
| Importação de coleção `/collection/import/new` e prévia `/collection/import` | Início / Coleção / Importar coleção | Confirmado em Q22 |
| Conta `/account` | Início / Conta | Confirmado em Q22 |
| Perfil de estilo `/style_profile` | Início / Perfil / Perfil de estilo | Confirmado em Q22 |
| Entrar `/session/new` | Início / Acesso / Entrar | Confirmado em Q22 |
| Cadastro `/registration/new` | Início / Acesso / Criar conta | Confirmado em Q22 |
| Confirmação `/confirmations/new` | Início / Acesso / Confirmar conta | Confirmado em Q22 |
| Redefinir senha `/passwords/new` e `/passwords/:token/edit` | Início / Acesso / Redefinir senha | Confirmado em Q22 |
| Não encontrado em cartas, precons e TWDA (`not_found`) | Isento | Confirmado em Q23 |
| Admin futuro | Início / seção correspondente / item exibido | Segue o requisito global LRF-22 |
| `/up`, endpoints ActiveStorage, exports/downloads e utilitários Rails | Isento (resposta técnica/arquivo ou infraestrutura) | Confirmado em Q23 |

**Independent Test**: Abrir um detalhe TWDA e um precon; comparar a estrutura comum e conferir badges, totais, campos específicos, conteúdo/link de cartas e tratamento de campos ausentes contra os registros atuais.

### P2: Organizar a navegação e os títulos dos grupos

**User Story**: Como pessoa que navega pelo catálogo e decks, quero encontrar Precons no grupo Decks e reconhecer melhor os títulos dos grupos.

**Why P2**: A organização deixa explícito que Precons e decks vencedores são conteúdo de deck, mantendo a hierarquia existente.

**Acceptance Criteria**:

1. **LRF-20** WHEN a navegação é renderizada THEN a sidebar SHALL colocar “Precons” dentro do grupo “Decks”, imediatamente antes de “Vencedores”; a barra superior, que permanece sem rótulo de grupo, SHALL colocar “Precons” imediatamente antes de “Decks Vencedores”; os demais links SHALL permanecer em seus grupos e destinos existentes.
2. **LRF-21** WHILE os títulos dos grupos da sidebar estão visíveis THEN seus estilos computados SHALL usar `font-weight` maior que o valor atual 600 e `font-size` maior que o valor atual `--text-xs` (0.6875rem), usando a escala/tokens existentes do design system; o valor final fica a cargo do Designer, e o texto não deve cortar, sobrepor links ou romper a ordem/hierarquia dos grupos nas larguras suportadas.

**Independent Test**: Inspecionar a ordem dos links na barra superior e nos grupos da sidebar, e conferir estilos computados dos títulos em larguras suportadas, incluindo a largura mínima de 320px.

## Edge Cases

- **LRF-07** IF uma disciplina não possui nível superior ou básico disponível na carta THEN o sistema SHALL oferecer somente os estados sustentados pelos dados existentes, sem criar um nível ausente.
- **LRF-11** IF uma carta não pertence a bundle/precon reconhecido pela fonte acordada THEN o sistema SHALL não criar um link para produto inexistente.

## Differences from the source

| Source shows | Product shows | Confirmed |
| ------------ | ------------- | --------- |
| A captura inclui a seção “Arbitragens / Rulings”. | A seção fica omitida quando não há rulings carregados; a implementação de rulings fica para fase futura registrada no roadmap. | y - AD-045 |
| A captura do detalhe da carta não mostra a sidebar. | Os detalhes de carta de cripta/biblioteca, precon e TWDA usam sidebar junto à navbar enxuta, conteúdo centralizado até 66rem e barra de página com voltar. As respostas Q18/Q19 estendem a sidebar às três páginas. | y - AD-049 |
| A captura agrupa “Coleção / Decks” na lateral com ações de adicionar. | A lateral conserva o formulário existente de adicionar aos decks atuais da pessoa; a coleção continua sendo adicionada por impressão na tabela existente. Nenhuma ação nova é criada. | y - AD-047 |
| A captura mostra os rótulos dos atributos em caixa de frase. | Os rótulos dos chips/cartões informativos de carta, precon e deck aparecem em caixa alta e usam o estilo de rótulo global `dt, legend` do design system, conforme pedido do usuário. | y - AD-051 |

## Sources

- Pedido original e respostas do usuário transcritas em `## Answers`.
- ![Referência do detalhe da carta](captures/card-detail-reference.png) - binding - estrutura e hierarquia da página de detalhe, incluindo imagem, ID, atributos, disciplinas, arbitragens, impressões e decks.
- ![Referência de chips de disciplina](captures/discipline-cycle-reference.png) - binding - apresentação do rótulo e ícone de disciplina.
- [VEKN Card Lists](https://www.vekn.net/card-lists) - listas oficiais completas e por expansão, formatos publicados e explicação de códigos.
- Código atual: `CardsController#show`, `Card#detailed`, `Catalog::DatasetBuilder`, `Catalog::SetField`, `PrintingSegment`, `Catalog::FilterOptions`, `cards/_search_form`, `Deck`, `DeckCard`, `PreconCard`, `DecksController#show`, `DecksController#index` e rotas `deck_path`, `precon_path`, `new_session_path`; `TwdaDecksController#show`, `PreconsController#show`, `twda_decks/show`, `precons/show`, `Twda::Deck`, `Twda::DeckCard`, `Twda::Event` e `Precon`/`PreconCard`; `layouts/application`, `partials/_sidebar`, `_components.scss` (`.sidebar-heading`, moldura `lean`), `tokens.css` (`--text-xs: 0.6875rem`) e `DesignSystemMarkupTest` (ordem de navegação e ausência de grupo Decks no topo).
- Histórico tipográfico dos rótulos: antes de `c3707f5`, `app/assets/stylesheets/_base.scss` estiliza globalmente `dt, legend` com `--text-xs`, peso 500, caixa alta, espaçamento 0,06em e `--text-muted`, herdando `--font-sans` de `tokens.css`; `efcb987` introduz a regra `.card-attribute dt` em caixa de frase por seguir a captura. No detalhe compartilhado atual os rótulos de badges usam `.deck-detail-badge-label`.
- Implementação atual relacionada a LRF-25: `cards/show.html.erb` coloca o ID e o botão em `content_for :page_actions`; `cards/_related_decks.html.erb` contém as subseções de precons e “Seus decks”; `config/locales/pt-BR.yml` define `cards.show.twda_decks`, `cards.related_decks.your_decks`, `no_user_decks` e `none_yet`; o botão usa `twda_decks_path(card_id: @card.id)`, que gera `/twda?card_id=:id`.

## Checks

Run unit: `flock /tmp/vtes-test-db.lock env RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test -v test/components/discipline_chip_component_test.rb test/controllers/cards_controller_test.rb test/controllers/precons_controller_test.rb test/models/catalog/filter_options_test.rb test/models/catalog/importer_test.rb test/models/catalog/precons_test.rb`
