# TWDA Ingest Specification

**Status:** Specify; opções recomendadas assumidas conforme `context.md`.

## Problem Statement

A aplicação possui catálogo VEKN e decks pessoais, mas não oferece os decks vencedores publicados no Tournament Winning Deck Archive (TWDA). A F4 importa o JSON da KRCG, preserva os metadados relacionais dos torneios e liga as linhas ao catálogo para permitir consulta pública, busca e classificação em arquétipos. A fonte observada contém 4.709 decks e aproximadamente 30,6 MB; o formato efetivo está documentado em `context.md` e coberto por uma amostra de oito registros em `test/fixtures/files/twda_sample.json`.

## Goals

- [ ] Importar/reimportar a TWDA sem duplicar decks, eventos ou linhas, informando resultado operacional e referências de carta não resolvidas.
- [ ] Navegar, filtrar e abrir decks vencedores publicamente, com interface em pt-BR.
- [ ] Associar cada deck a um arquétipo derivado por regra determinística e permitir filtrar por clã/arquetipo.
- [ ] Permitir iniciar um deck pessoal a partir de uma lista TWDA sem alterar a lista de origem.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Download automático ou sincronização por rede da KRCG | O operador fornece um arquivo local; a fonte externa pode falhar e credenciais/rede não são necessárias para o contrato da F4. |
| Editar/corrigir dados TWDA pela interface | A fonte KRCG permanece autoritativa; esta fase importa e consulta. |
| Sugestões por coocorrência, popularidade personalizada ou estilo | F5/F6 consomem a base TWDA depois desta fase. |
| Corrigir o parser textual de decks da F3 para comentários inline (`--`/`#`) | TWDA chega em JSON e seus comentários de linha são campos próprios; G-04 é um limite do fluxo de texto da F3, independente do importador desta fase. |
| Regras de torneio, legalidade histórica e validação de listas | A TWDA registra listas submetidas; F4 não as revalida contra regras atuais nem altera sua composição. |
| Clonar eventos, jogadores ou cartas em registros editáveis de usuário | Metadados importados são somente leitura. |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | ------------- | --------- | ---------- |
| Persistência do conteúdo de torneio | Tabelas relacionais para eventos, decks TWDA, linhas e relações de arquétipo; sem `jsonb`. Preservar campos conhecidos e opcionais em colunas tipadas. Evento é identificado pela combinação normalizada de URL (vazia = ausente), nome, data, local e país, nunca pela URL sozinha (AD-013: 9 URLs reais são compartilhadas por eventos distintos). Assumido (Q1), ajustado pela AD-013. | AD-003 exige domínio relacional e filtros indexáveis. A amostra contém evento aninhado sem ID próprio, não payload variável sem esquema. | n — recomendação adotada até discussão |
| Identidade e reconciliação de cartas | Usar `cards.id` (ID VEKN inteiro, IDs de biblioteca 100xxx e cripta 200xxx) como referência; validar também `kind`. Preservar ID externo, rótulo recebido e comentário na linha. Linha sem carta correspondente fica registrada como não resolvida, não aborta o lote. Assumido (Q2). | IDs KRCG da amostra coincidem com IDs VEKN; rótulo impresso pode divergir do nome atual e precisa sobreviver ao vínculo. | n — recomendação adotada até discussão |
| Efeito de poda do catálogo | `twda_deck_cards.card_id` anulável com `ON DELETE SET NULL`, mais ID VEKN externo e snapshot textual; podar carta não apaga linha TWDA nem bloqueia a reimportação F1. Assumido (Q3). | AD-009/010 protegem dados do usuário, mas TWDA é fonte reimportável e histórica; uma FK `RESTRICT` criaria bloqueio permanente de poda em F1. | n — recomendação adotada; registrar como proposta de AD em design/decisão do projeto |
| Execução da importação | Tarefa rake local recebe caminho de arquivo e operador de implantação; sem tela administrativa até existir papel/admin no projeto. Importação integral e atômica. Assumido (Q4). | Ainda não há modelo de autorização administrativa; caminho local mantém escrita fora de endpoint público e é compatível com `ImportResult`. | n — recomendação adotada até discussão |
| Regra de arquétipo | Um arquétipo principal calculado: clã que cobre mais cópias da cripta; empate por ordem alfabética normalizada. Disciplinas de cripta presentes em ao menos metade das cópias do clã dominante formam tags ordenadas; rótulo é clã + tags, ou `Sem clã`. Assumido (Q5). | É reprodutível usando `Card.clans` e `Card.disciplines`, não depende de comentário/editoria manual e produz facetagem navegável. É uma classificação aproximada, recalculável quando catálogo ou fórmula mudar. | n — recomendação adotada até discussão |
| Copiar lista para deck pessoal | Criar um novo deck privado do usuário com as linhas resolvidas e quantidades; manter linhas sem resolução fora da cópia e informar quantas foram omitidas. Assumido (Q6). | Reutiliza `Deck`/`DeckCard` da F3; não altera a TWDA e evita inventar resolução automática de cartas ausentes. | n — recomendação adotada até discussão |
| Comentários inline G-04 | Não alterar F3 nesta entrega; preservar `cards[].comment` como anotação da linha TWDA, separada da identidade da carta. Assumido (Q7). | O problema é específico do parser textual. O JSON real oferece campo estruturado e não precisa do parser textual. | n — recomendação adotada até discussão |
| Open questions | none — recomendações Q1–Q7 estão explicitadas em `context.md` e assumidas acima para permitir design. | A fase de discussão pode substituir qualquer padrão antes da implementação. | n |

**Open questions:** none — Q1–Q7 estão registradas em `context.md`; suas opções recomendadas são pressupostos revisáveis.

## User Stories

### P1: Importar arquivo TWDA ⭐ MVP

**User Story**: Como operador, quero importar a exportação JSON da KRCG para disponibilizar os decks vencedores sem duplicar dados em reexecuções.

**Why P1**: Busca e consulta públicas dependem de uma carga consistente ligada ao catálogo.

**Acceptance Criteria**:

1. WHEN o operador executa a tarefa de importação com um JSON KRCG válido THEN the system SHALL ler o objeto indexado por ID de deck e preservar em relações/colunas os metadados observados de deck, evento, país e placar, sem coluna `jsonb` (TWDA-01).
2. IF o arquivo não for JSON válido, não for um objeto de decks, ou um registro não tiver ID, nome ou lista `cards` válida THEN the system SHALL rejeitar a carga sem alterar os dados TWDA já publicados e retornar erro identificável em `ImportResult` (TWDA-02).
3. WHEN o mesmo conjunto de decks é importado novamente THEN the system SHALL reconciliar decks por ID externo e eventos pela chave composta normalizada de URL, nome, data, local e país (AD-013), atualizar valores da fonte e manter uma única linha por ID externo de carta e deck (TWDA-03).
4. WHEN a importação é concluída THEN the system SHALL retornar `ImportResult` com sucesso/falha, contagens de decks, eventos, linhas resolvidas/não resolvidas e avisos, com mensagens operacionais em pt-BR (TWDA-04).
5. IF um campo opcional ou metadado aninhado vier ausente ou nulo THEN the system SHALL armazenar ausência sem inventar valor e continuar a importação (TWDA-05).
6. WHEN uma linha TWDA informa um ID de carta THEN the system SHALL associá-la a `Card.id` somente quando o ID VEKN existir e `kind` corresponder ao tipo esperado, preservando o ID externo, nome impresso, sufixos, quantidade, tipos e comentário da fonte (TWDA-06).
7. IF uma carta não existir no catálogo ou seu tipo divergir THEN the system SHALL persistir a linha sem associação `card_id`, marcá-la não resolvida e reportá-la no resultado sem abortar os demais registros (TWDA-07).
8. WHEN a importação remove ou atualiza cartas do catálogo depois de uma carga TWDA THEN the system SHALL preservar as linhas históricas TWDA com `card_id` nulo em caso de poda, sem bloquear a transação de catálogo (TWDA-08).
9. The system SHALL manter eventos, decks TWDA, linhas, arquétipos e vínculos em PostgreSQL relacional, com chaves e índices para identidade externa, busca e integridade, sem atributos de domínio em `jsonb` (TWDA-09).
10. WHEN o operador fornece o arquivo local à tarefa de importação THEN the system SHALL executar a carga pelo caminho operacional definido sem endpoint público de escrita (TWDA-10).

**Independent Test**: Importar `test/fixtures/files/twda_sample.json`, validar metadados e relações, repetir a carga e comparar contagens/IDs; testar JSON inválido, campos opcionais ausentes e uma referência de carta desconhecida.

### P1: Navegar e buscar decks vencedores ⭐ MVP

**User Story**: Como visitante ou usuário, quero encontrar decks vencedores por torneio, ano, jogador, clã, arquétipo ou carta para estudar listas relevantes.

**Why P1**: Navegação pesquisável é a entrega visível principal da F4 e alimenta sugestões futuras.

**Acceptance Criteria**:

1. WHEN uma pessoa abre a navegação TWDA THEN the system SHALL exibir decks paginados em ordem padrão determinística por data do evento decrescente e ID externo como desempate, incluindo nome, torneio, data, jogador e arquétipo disponível (TWDA-11).
2. WHEN uma pessoa informa texto de busca THEN the system SHALL buscar por trecho sem distinção de caixa em nome do deck, evento e jogador, combinando texto e filtros distintos por AND (TWDA-12).
3. WHEN uma pessoa filtra por evento, ano, jogador, clã/arquétipo ou carta presente THEN the system SHALL retornar somente decks que satisfaçam os filtros e permitir compor filtros simultaneamente (TWDA-13).
4. WHEN uma pessoa escolhe outra ordenação suportada THEN the system SHALL ordenar por data do evento, nome do deck, evento ou jogador com desempate estável por ID externo (TWDA-14).
5. WHEN uma pessoa navega páginas ou altera filtros THEN the system SHALL preservar os critérios selecionados e apresentar estado vazio em pt-BR quando não houver correspondências (TWDA-15).
6. WHEN uma pessoa abre um deck TWDA THEN the system SHALL mostrar em modo somente leitura as linhas de cripta e biblioteca, quantidades, rótulos da fonte, comentários, metadados disponíveis do deck/evento e status de resolução das cartas (TWDA-16).
7. The system SHALL obter textos de navegação, filtros, estados vazios e mensagens do locale `pt-BR`, mantendo nomes/comentários da fonte no idioma recebido (TWDA-17).
8. WHEN a navegação filtra por carta THEN the system SHALL permitir seleção de cartas do catálogo por nome e exibir distintamente linhas TWDA não resolvidas, que não correspondem a filtro de carta catalogada (TWDA-18).

**Independent Test**: Consultar a listagem e um detalhe público, combinar texto com ano/evento/jogador/clã/carta, alternar ordenação e paginação e verificar estado sem resultados.

### P1: Classificar e reutilizar decks ⭐ MVP

**User Story**: Como jogador, quero explorar arquétipos e copiar uma lista vencedora para começar meu próprio deck.

**Why P1**: Arquétipos tornam a coleção TWDA navegável; cópia liga a pesquisa ao deckbuilder F3.

**Acceptance Criteria**:

1. WHEN o sistema calcula arquétipos THEN the system SHALL contar cópias de cartas da cripta por clã catalogado, escolher maior contagem e desempatar pelo nome do clã normalizado, então compor tags com disciplinas presentes em pelo menos metade das cópias do clã dominante, em ordem alfabética (TWDA-19).
2. IF nenhuma carta resolvida da cripta possuir clã catalogado THEN the system SHALL classificar o deck como `Sem clã` e não inventar tags de disciplina (TWDA-20).
3. WHEN uma pessoa filtra por clã ou arquétipo THEN the system SHALL incluir decks associados ao clã dominante ou ao rótulo/tag determinísticos correspondentes (TWDA-21).
4. WHEN um usuário autenticado escolhe copiar um deck TWDA THEN the system SHALL criar um novo deck privado pertencente ao usuário, com nome derivado do deck fonte e quantidades das linhas resolvidas, sem modificar o deck TWDA nem qualquer deck existente (TWDA-22).
5. IF uma linha do deck fonte não estiver resolvida no catálogo THEN the system SHALL omiti-la da cópia e informar quantidade e identificação das linhas omitidas antes de confirmar a criação (TWDA-23).
6. IF uma pessoa não autenticada tenta copiar um deck TWDA THEN the system SHALL exigir autenticação e não criar dados pessoais (TWDA-24).

**Independent Test**: Usar decks com clã dominante, empate, disciplina limítrofe, cripta sem clã resolvido e linha desconhecida; comparar resultado de arquétipo em reexecução e copiar com/sem linhas não resolvidas.

## Edge Cases

- IF o score, país, data final, URL ou comentário for nulo THEN the system SHALL exibir somente os metadados presentes sem erro nem placeholder enganoso (TWDA-05, TWDA-16).
- IF evento ou jogador tiver o mesmo texto em registros distintos THEN the system SHALL manter a identidade relacional pelos IDs externos e filtros não deverão colapsar decks (TWDA-03, TWDA-13).
- IF o catálogo podar carta já referenciada THEN the system SHALL reter a linha importada e seu snapshot com associação nula (TWDA-08).
- IF clã ou disciplinas empatarem na classificação THEN the system SHALL produzir o mesmo resultado pela regra de desempate/ordem alfabética (TWDA-19).
- IF cópia gerar lista sem linhas resolvidas THEN the system SHALL não criar deck vazio e informar que nenhuma carta pôde ser copiada (TWDA-23).

## Implicit-requirement sweep

| Dimensão | Cobertura |
| -------- | --------- |
| Validação e limites | TWDA-02, 05–07: shape mínimo, campos opcionais e validação de ID/tipo; limites de arquivo, página e lote serão definidos no Design com base em 30,6 MB/4.709 decks. |
| Falha / falha parcial | TWDA-02 e 07: falha estrutural é atômica; carta não resolvida é parcial e reportada. |
| Idempotência / duplicados | TWDA-03: IDs externos e restrição única por deck/carta externa. |
| Autenticação e limites | TWDA-10 leitura pública/escrita operacional; TWDA-22–24 cópia exige usuário autenticado e cria deck privado. |
| Concorrência / ordenação | TWDA-03 e 14: identidade/reexecução e ordenação estável; serialização de importações e consultas ficará no Design. |
| Ciclo de vida | TWDA-08: `SET NULL` mantém linha/snapshot e deixa F1 podar catálogo; evento/deck despublicado/removido pela fonte será reconciliado na transação. |
| Observabilidade | TWDA-04 e 07: contagens, avisos e IDs das referências não resolvidas no `ImportResult`. |
| Falha de dependência externa | TWDA-10: entrada local; nenhum download ocorre durante a importação. |
| Integridade de estado | TWDA-02–09 e 22–24: lote consistente, FKs, visibilidade pública somente leitura e isolamento do deck do usuário. |

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| TWDA-01 | P1: Importar arquivo TWDA | Execute | Implemented (T1, T2, T6, T8) |
| TWDA-02 | P1: Importar arquivo TWDA | Execute | Implemented (T6, T8, T9) |
| TWDA-03 | P1: Importar arquivo TWDA | Execute | Implemented (T1, T2, T3, T6, T8) |
| TWDA-04 | P1: Importar arquivo TWDA | Execute | Implemented (T5, T8, T9) |
| TWDA-05 | P1: Importar arquivo TWDA | Execute | Implemented (T1, T2, T6, T13) |
| TWDA-06 | P1: Importar arquivo TWDA | Execute | Implemented (T3, T8) |
| TWDA-07 | P1: Importar arquivo TWDA | Execute | Implemented (T3, T5, T8) |
| TWDA-08 | P1: Importar arquivo TWDA | Execute | Implemented (T3, T4) |
| TWDA-09 | P1: Importar arquivo TWDA | Execute | Implemented (T1, T2, T3) |
| TWDA-10 | P1: Importar arquivo TWDA | Execute | Implemented (T9) |
| TWDA-11 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T10, T12) |
| TWDA-12 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T10, T12) |
| TWDA-13 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T10, T12) |
| TWDA-14 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T10, T12) |
| TWDA-15 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T10, T12) |
| TWDA-16 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T13) |
| TWDA-17 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T5, T9, T12, T13, T14, T15) |
| TWDA-18 | P1: Navegar e buscar decks vencedores | Execute | Implemented (T10, T13, T14) |
| TWDA-19 | P1: Classificar e reutilizar decks | Execute | Implemented (T7, T8) |
| TWDA-20 | P1: Classificar e reutilizar decks | Execute | Implemented (T7, T13) |
| TWDA-21 | P1: Classificar e reutilizar decks | Execute | Implemented (T10, T12) |
| TWDA-22 | P1: Classificar e reutilizar decks | Execute | Implemented (T11, T15) |
| TWDA-23 | P1: Classificar e reutilizar decks | Execute | Implemented (T11, T15) |
| TWDA-24 | P1: Classificar e reutilizar decks | Execute | Implemented (T15) |

**Coverage:** 24 total, 24 mapped to stories, 0 unmapped.

## Success Criteria

- [ ] A amostra representativa é importada e reimportada sem duplicatas, mantendo eventos, metadados, comentários e referências não resolvidas.
- [ ] Visitantes encontram e consultam decks públicos por critérios combináveis e ordenação estável, com interface pt-BR.
- [ ] Arquétipos repetem o mesmo resultado para os mesmos dados e uma cópia autenticada cria um deck pessoal isolado.
