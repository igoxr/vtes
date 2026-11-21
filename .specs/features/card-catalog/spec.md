# Card Catalog Specification

**Status:** Approved.

## Problem Statement

A aplicação ainda não possui catálogo de cartas. Jogadores precisam consultar as cartas de cripta e biblioteca, encontrar cartas por seus atributos e comparar as expansões em que cada carta foi impressa. A F1 importa a fonte canônica VEKN e entrega busca, filtros e páginas de carta para sustentar coleção e deckbuilder nas fases seguintes.

## Goals

- [ ] Importar de forma reexecutável os dados oficiais de cartas, requisitos, expansões e artistas do arquivo VEKN UTF-8, mantendo identificadores e relações do catálogo.
- [ ] Permitir que visitantes e usuários encontrem cartas de cripta e biblioteca usando nome, texto e os filtros específicos de cada tipo.
- [ ] Exibir os dados de uma carta e todas as suas impressões por expansão.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Coleção pessoal, quantidades e condição | F2 (`collection`) associa itens do usuário às impressões. |
| Criação, edição, validação e exportação de decks | F3 (`deck-builder`) depende do catálogo. |
| Importação de decks vencedores e sugestões | F4/F5 têm fontes e comportamentos próprios. |
| Regras de jogo, rulings e motor de partidas | Reservados às fases posteriores do roadmap. |
| Tradução de nomes e textos das cartas | Os arquivos VEKN consultados fornecem os dados oficiais em inglês; interface e navegação da aplicação seguem AD-007. |
| Administração manual de cartas ou interface de edição do catálogo | Esta fase sincroniza a fonte oficial e não define fluxo editorial. |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Conjunto de arquivos do arquivo oficial | Tratar `vtescrypt.csv`, `vteslib.csv`, `vteslibmeta.csv` e o arquivo de relações de impressão (`vtesartist.csv`, quando presente) como entradas relacionadas; validar cabeçalhos antes de importar. | Q1 aprovada: formato VEKN documenta arquivos distintos de cripta/biblioteca, meta de requisitos e relações de impressão. O ZIP pode evoluir e arquivos/colunas podem variar. | y |
| Semântica de dados oficiais | Preservar textos e valores oficiais em inglês, incluindo marcadores do CSV; mostrar traduções apenas se a fonte trouxer dados traduzidos. | Q4 aprovada; evita alterar conteúdo de regras e segue AD-007. | y |
| Importação repetida e falha | Reimportar deve atualizar os mesmos registros identificados pelos IDs oficiais; falha de validação/leitura deve deixar o catálogo anterior íntegro e informar o erro ao operador. | Q2 aprovada: IDs permitem sincronização; uma carga parcial não deve publicar catálogo inconsistente. | y |
| Busca textual | Correspondência sem distinção entre maiúsculas/minúsculas e acentos, por trecho, em nome e texto; filtros simultâneos são combinados por AND e valores múltiplos dentro do mesmo filtro por OR. | Decisão Q3 aprovada; comportamento previsível para nomes com diacríticos e refinamento incremental. | y |
| Acesso ao catálogo | Busca e páginas de carta públicas, sem exigir autenticação. | Decisão Q4 aprovada; catálogo é conteúdo de referência e a F1 não introduz capacidades pessoais. | y |
| Ordenação e paginação | Resultados por nome em ordem alfabética, com paginação; manter filtros e termo ao navegar páginas. | Decisão Q4 aprovada; evita uma listagem sem limite e torna resultados repetíveis. Tamanho visual/página fica para design. | y |
| Valores ausentes ou não estruturados | Campos inexistentes ou vazios na fonte não viram valores inventados; traits limitam-se a dados estruturados disponíveis e filtros não retornam cartas sem o atributo. | Q7 aprovada; fonte pode não preencher todos os campos e esta fase não cria taxonomia editorial derivada. | y |
| Rota de detalhe | Identificar a carta pela chave oficial estável, com URL legível opcionalmente contendo o nome. | Decisão Q4 aprovada; nomes podem se repetir ou mudar de apresentação; o ID é a referência canônica nas relações do CSV. | y |

**Open questions:** none - all resolved or logged above.

## User Stories

### P1: Importar catálogo oficial ⭐ MVP

**User Story**: Como operador da aplicação, quero importar os arquivos oficiais VEKN para que as buscas usem um catálogo consistente de cartas e impressões.

**Why P1**: Busca e detalhe dependem de dados canônicos compartilhados com F2 e F3.

**Acceptance Criteria**:

1. WHEN uma importação recebe um arquivo oficial UTF-8 válido THEN the system SHALL carregar cartas de cripta e biblioteca em conjuntos distintos, mantendo o ID oficial, nome, texto e atributos presentes na fonte (CAT-01).
2. WHEN uma importação recebe `vteslibmeta.csv` com requisitos THEN the system SHALL associar cada requisito à carta de biblioteca pelo ID oficial (CAT-02).
3. WHEN uma importação recebe relações de impressão válidas THEN the system SHALL associar cada impressão à carta pelo ID oficial e preservar expansão, quantidade e artista quando fornecidos (CAT-03).
4. WHEN a mesma versão de entrada é importada novamente THEN the system SHALL atualizar ou manter os registros existentes sem criar cartas ou impressões duplicadas (CAT-04).
5. IF qualquer arquivo obrigatório estiver ausente, malformado ou tiver cabeçalho incompatível THEN the system SHALL rejeitar a importação e manter os dados publicados antes da tentativa (CAT-05).
6. IF um arquivo de entrada contiver referência de carta sem ID correspondente THEN the system SHALL rejeitar a importação e identificar o arquivo e o ID inválido no resultado operacional (CAT-06).
7. The system SHALL manter os dados de catálogo e suas relações em PostgreSQL relacional, sem armazenar atributos do domínio em colunas JSON (CAT-07).

**Independent Test**: Importar uma amostra válida com cartas de ambos os tipos, requisitos e mais de uma impressão; repetir a importação e verificar IDs, relações e ausência de duplicatas. Uma entrada inválida não pode alterar o catálogo publicado.

### P1: Buscar e filtrar cartas ⭐ MVP

**User Story**: Como visitante ou usuário, quero buscar cartas de cripta e biblioteca por texto e atributos para localizar cartas relevantes.

**Why P1**: Consulta do catálogo é a capacidade central desta fase e alimenta todas as fases dependentes.

**Acceptance Criteria**:

1. WHEN uma pessoa abre a busca sem informar termo ou filtro THEN the system SHALL oferecer resultados separados ou selecionáveis para cripta e biblioteca, sem misturar os tipos (CAT-08).
2. WHEN uma pessoa informa um termo de busca THEN the system SHALL procurar por trecho no nome e no texto da carta sem distinguir maiúsculas/minúsculas ou acentos (CAT-09).
3. WHEN uma pessoa escolhe limitar o escopo do termo THEN the system SHALL permitir buscar somente em nome ou somente em texto, além de buscar nos dois campos (CAT-22).
4. WHEN uma pessoa aplica filtros de atributos THEN the system SHALL oferecer para cripta clã, disciplina e nível, capacidade, grupo, seita, título e traits estruturadas, e para biblioteca tipo, disciplina, clã, seita, título, custos e traits estruturadas, além de filtros de impressão para ambos (CAT-10).
5. WHEN uma pessoa combina termo e filtros de categorias diferentes THEN the system SHALL retornar apenas cartas que satisfaçam o termo e todos os filtros selecionados (CAT-11).
6. WHEN um filtro aceita múltiplos valores da mesma categoria THEN the system SHALL retornar cartas que correspondam a pelo menos um dos valores selecionados naquela categoria (CAT-12).
7. WHEN uma pessoa navega entre páginas de resultado THEN the system SHALL preservar termo, tipo e filtros ativos (CAT-13).
8. WHEN uma busca não encontra correspondências THEN the system SHALL exibir estado vazio em português brasileiro e permitir alterar ou limpar os critérios (CAT-14).
9. The system SHALL permitir a busca e os filtros do catálogo sem autenticação (CAT-15).
10. WHEN uma pessoa ativa o modo Regex THEN the system SHALL interpretar o termo como expressão regular sobre o escopo de nome/texto selecionado e aplicar a busca sem distinção de caixa ou acentos (CAT-23).
11. IF uma pessoa ativa Regex com padrão inválido THEN the system SHALL informar em pt-BR que o padrão é inválido, não executar a busca por esse padrão e preservar os demais filtros selecionados (CAT-24).
12. WHEN uma pessoa filtra impressões THEN the system SHALL oferecer artista, precon, primeira impressão ou reimpressão e critérios de set (qualquer, somente neste set, sets mais novos, mais antigos, não mais novos ou não mais antigos), além de expansão (CAT-25).
13. The system SHALL aplicar filtros de traits somente a atributos estruturados disponíveis no catálogo, sem inferir ou criar traits a partir do texto das cartas (CAT-26).

**Independent Test**: Buscar por trecho em nome e texto, repetir com escopo limitado e Regex válido/inválido; aplicar filtros de atributos e impressão nos dois tipos, combinar categorias e múltiplos valores, e verificar resultados, paginação e estado sem resultados.

### P1: Consultar carta e impressões ⭐ MVP

**User Story**: Como visitante ou usuário, quero abrir uma carta e ver suas características e impressões para distinguir suas edições.

**Why P1**: O vínculo entre carta lógica e impressão é necessário para a coleção futura e para conferir expansões.

**Acceptance Criteria**:

1. WHEN uma pessoa abre a página de uma carta existente THEN the system SHALL mostrar nome, texto e todos os atributos disponíveis da cripta ou biblioteca (CAT-16).
2. WHEN uma carta possui impressões importadas THEN the system SHALL listar cada expansão e os dados de impressão fornecidos pela fonte, incluindo artista e quantidade quando disponíveis (CAT-17).
3. IF uma pessoa abre um identificador de carta inexistente THEN the system SHALL responder como recurso não encontrado e apresentar uma página de erro em português brasileiro (CAT-18).
4. The system SHALL obter todo texto de interface e navegação do locale `pt-BR`, mantendo nomes e textos de carta como conteúdo oficial da fonte (CAT-19).

**Independent Test**: Abrir uma carta de cada tipo, conferir atributos e impressões de mais de uma expansão, e verificar o comportamento para ID inexistente.

## Edge Cases

- IF uma carta não tiver valor para um atributo THEN the system SHALL indicar a ausência sem exibir valor fabricado e não deverá incluí-la em filtro daquele atributo (CAT-20).
- WHEN o termo de busca contém caracteres acentuados ou diferença de caixa THEN the system SHALL aplicar a mesma regra de correspondência usada para texto sem acento (CAT-09).
- IF uma expressão regular for inválida THEN the system SHALL manter o termo e os demais filtros editáveis, sem retornar resultado como se o padrão tivesse sido aplicado (CAT-24).
- IF uma carta tiver mais de uma impressão na mesma expansão THEN the system SHALL preservar cada registro distinto conforme os IDs/relações fornecidos, sem colapsar impressões diferentes (CAT-21).
- IF ocorrer falha durante a validação ou aplicação de uma importação THEN the system SHALL manter visível integralmente o catálogo da importação anterior (CAT-05).

## Implicit-requirement sweep

| Dimensão | Cobertura |
| -------- | --------- |
| Validação e limites | CAT-05..06 e CAT-24: formato, cabeçalhos, IDs relacionados e padrão Regex inválido; os limites de paginação serão definidos no design. |
| Falha / falha parcial | CAT-05..06 e CAT-20..21. |
| Idempotência / duplicados | CAT-04 e CAT-21. |
| Autenticação e limites | CAT-15: catálogo público; rate limit N/A porque não há escrita pública nem operação de usuário autenticado. |
| Concorrência / ordenação | CAT-04 define repetição; exclusão mútua/ordenação de importações simultâneas será definida no design. |
| Ciclo de vida dos dados | CAT-04/05: cada sincronização reconcilia catálogo; retenção de versões históricas N/A para esta fase. |
| Observabilidade | CAT-06 exige identificação operacional do arquivo e ID inválido; telemetria adicional N/A para o catálogo. |
| Falha de dependência externa | A importação recebe arquivos como entrada; download automático e fallback de rede ficam fora do escopo desta fase. |
| Integridade de estado | CAT-02..07: referências válidas e substituição atômica do catálogo publicado. |

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| CAT-01 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-02 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-03 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-04 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-05 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-06 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-07 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-08 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-09 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-10 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-11 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-12 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-13 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-14 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-15 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-16 | P1: Consultar carta e impressões | Tasks | Pending |
| CAT-17 | P1: Consultar carta e impressões | Tasks | Pending |
| CAT-18 | P1: Consultar carta e impressões | Tasks | Pending |
| CAT-19 | P1: Consultar carta e impressões | Tasks | Pending |
| CAT-20 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-21 | P1: Importar catálogo oficial | Tasks | Pending |
| CAT-22 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-23 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-24 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-25 | P1: Buscar e filtrar cartas | Tasks | Pending |
| CAT-26 | P1: Buscar e filtrar cartas | Tasks | Pending |

**Coverage:** 26 total, 26 mapped to tasks, 0 unmapped.

## Success Criteria

- [ ] Uma importação válida publica cartas de cripta e biblioteca com requisitos e impressões relacionais, sem duplicatas em reexecução.
- [ ] Visitantes conseguem localizar cartas pelos critérios do roadmap e ver os dados e impressões de cada carta.
- [ ] A busca aceita Regex com mensagem para padrão inválido e oferece filtros de impressão aprovados.
- [ ] Uma carga inválida não altera o catálogo previamente publicado e informa a referência inválida.
- [ ] Todo texto de interface da feature é obtido de `config/locales/pt-BR.yml`.

## Source Format Evidence

- O arquivo oficial UTF-8 é `vtescsv_utf8.zip`; a especificação publicada pelo VEKN descreve UTF-8 sem BOM, fim de linha Unix, aspas duplas e vírgula como separador: [anúncio oficial do formato UTF-8](https://www.vekn.net/forum-es/generic-v-tes-discussion/66286-vtes-utilities-the-unaligned?start=24).
- O formato mantém arquivos distintos `vtescrypt.csv` e `vteslib.csv`; mudança oficial posterior registra `vteslibmeta.csv` com `Id`, `Name` e `Requirement`, e separa `vtesartist.csv` para relação de ID, set/quantidade e artista: [mudança oficial do formato CSV](https://www.vekn.net/forum/v-tes-inventory-deckbuilding-programs/78781-official-csv-file-format-change?start=6).
- A fonte oficial alterou campos ao longo do tempo (disciplinas individuais removidas em favor de `Disciplines`; `Draft` removido; requisito movido para arquivo meta). Por isso a spec exige validação de cabeçalho e trata o ZIP como conjunto versionável, sem presumir uma única lista imutável de colunas.
