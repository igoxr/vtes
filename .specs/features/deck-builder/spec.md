# Deck Builder Specification

## Problem Statement

Jogadores precisam montar decks VTES e conferir legalidade, composição e disponibilidade das cartas que possuem. A F3 entrega decks pessoais editáveis, compartilhamento público opcional e troca de listas em texto, reutilizando o catálogo da F1 e a coleção por impressão da F2.

## Goals

- [ ] Permitir criar, consultar, editar e remover decks próprios com listas distintas de cripta e biblioteca.
- [ ] Validar os limites de construção VTES e apresentar estatísticas calculadas a partir do catálogo.
- [ ] Importar e exportar listas em texto comum de VTES e comparar as quantidades do deck com a coleção do usuário por impressão.
- [ ] Permitir que o proprietário torne um deck público e que visitantes consultem decks públicos.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Sugestões de cartas por sinergia ou TWDA | F5 (`suggestions`) depende desta fase e da F4. |
| Importação e navegação da TWDA | F4 (`twda-ingest`) tem uma fonte e um fluxo próprios. |
| Perfil de estilo e recomendações personalizadas | F6 (`player-style`) depende de sugestões. |
| Regras de jogo, partidas e resultados | Reservados a F7–F9 no roadmap. |
| Compatibilidade de impressão legal, banimento ou formato de torneio específico | O roadmap pede legalidade estrutural do deck; regras de torneio e validade por formato exigem escopo próprio. |
| Impressão de proxies, compra/troca e valores financeiros | Não fazem parte das entregas da F3. |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Identidade das cartas no deck e comparação com a coleção | Itens do deck referenciam a carta lógica do catálogo; a comparação agrega cópias dessa carta em todas as impressões e também permite ver a disponibilidade discriminada por impressão. | Decklists comuns listam cartas pelo nome, enquanto AD-005 e F2 preservam posse por impressão; essa separação evita exigir edição específica para montar o deck sem perder o detalhe da coleção. | n — padrão adotado; registrar eventual revisão no context.md |
| Persistência de decks que ainda não são legais | Salvar decks incompletos ou ilegais como rascunhos e mostrar erros de legalidade; validar novamente a cada alteração. | A edição incremental exige estados intermediários abaixo dos mínimos ou com grupos incompatíveis. | n — padrão adotado; registrar eventual revisão no context.md |
| Entrada e saída de texto | Importar linhas `quantidade x nome` em seções Crypt/Library, tolerando cabeçalhos/metadados de TWDA conhecidos; exportar uma versão canônica com essas duas seções e totais. | Formato simples é aceito em submissões à TWDA e ferramentas VTES documentam parser/conversores para TWDA, Lackey e Amaranth; escopo interoperável sem prometer fidelidade de metadados externos. | n — padrão adotado; registrar eventual revisão no context.md |
| Correspondência de cartas em texto | Resolver nome completo dentro da seção correspondente; rejeitar nomes ausentes ou ambíguos com linha e valor, sem importar parcialmente até revisão da lista. | O catálogo possui IDs estáveis e cartas homônimas/variantes de cripta; correspondência silenciosa poderia trocar a carta. | n — padrão adotado; registrar eventual revisão no context.md |
| Cartas de cripta com grupo `ANY` | Tratar `ANY` como neutro ao calcular os grupos concretos; os demais grupos concretos ainda devem ser um único grupo ou dois consecutivos. | F1 armazena `ANY` como valor próprio em `crypt_group`, e a regra oficial limita os grupos de vampiros a um grupo ou dois consecutivos; a fonte não define como a ferramenta deve apresentar esse valor especial. | n — padrão adotado; registrar eventual revisão no context.md |
| Visibilidade e autorização | Decks são privados por padrão; somente o proprietário autenticado pode criar, editar, remover ou mudar visibilidade. Deck público pode ser lido por qualquer visitante sem autenticação. | Segue o isolamento da F2 para dados pessoais e torna “decks públicos” uma opção explícita do proprietário. | n — padrão adotado; registrar eventual revisão no context.md |

**Open questions:** none unrecorded; os padrões ainda não confirmados estão detalhados em `context.md` e são adotados enquanto não forem revisados.

---

## User Stories

### P1: Manter decks pessoais ⭐ MVP

**User Story**: Como usuário autenticado, quero criar e editar meus decks para organizar listas de cripta e biblioteca.

**Why P1**: CRUD e composição das listas são a base da F3 e das fases de sugestões.

**Acceptance Criteria**:

1. WHEN um usuário autenticado cria um deck THEN the system SHALL criar um deck privado pertencente somente a esse usuário (DECK-01).
2. WHEN o proprietário adiciona, altera ou remove uma carta THEN the system SHALL persistir a quantidade inteira positiva na seção correspondente, cripta ou biblioteca, sem modificar outro deck (DECK-02).
3. WHEN o proprietário consulta ou edita seus decks THEN the system SHALL listar e carregar somente decks de sua propriedade (DECK-03).
4. WHEN o proprietário remove um deck THEN the system SHALL remover o deck e suas linhas sem alterar outros decks ou itens da coleção (DECK-04).
5. IF uma pessoa não autenticada tenta criar, editar ou remover um deck THEN the system SHALL exigir autenticação antes de alterar qualquer dado (DECK-05).
6. IF um usuário tenta editar ou remover o deck privado de outra pessoa THEN the system SHALL negar a operação sem revelar o conteúdo privado (DECK-06).

**Independent Test**: Com dois usuários, criar decks separados, editar/remover o próprio deck e confirmar que nenhum deles consulta ou altera o deck privado do outro.

### P1: Validar legalidade e consultar estatísticas ⭐ MVP

**User Story**: Como usuário, quero saber se meu deck atende às regras estruturais de VTES e entender sua composição.

**Why P1**: A checagem de legalidade e as estatísticas tornam a lista útil enquanto é montada.

**Acceptance Criteria**:

1. WHEN a lista de cripta é avaliada THEN the system SHALL consider legal a quantidade total de pelo menos 12 cartas, sem limite máximo de cripta (DECK-07).
2. WHEN a lista de biblioteca é avaliada THEN the system SHALL consider legal somente uma quantidade total entre 60 e 90 cartas, inclusive (DECK-08).
3. WHEN a lista de cripta contém grupos concretos THEN the system SHALL consider legais somente cartas de um único grupo ou de dois grupos consecutivos, aplicando a interpretação aprovada para `ANY` (DECK-09).
4. WHEN o deck é salvo ou alterado THEN the system SHALL mostrar, em pt-BR, o estado de legalidade e cada regra estrutural violada, permitindo manter o rascunho (DECK-10).
5. WHEN o proprietário consulta um deck THEN the system SHALL calcular estatísticas da cripta com totais, capacidade mínima, máxima e média, distribuição por clã e grupos (DECK-11).
6. WHEN o proprietário consulta um deck THEN the system SHALL calcular estatísticas da biblioteca com total e distribuição por tipo de carta e disciplina exigida conforme os dados estruturados do catálogo (DECK-12).

**Independent Test**: Montar listas nos limites mínimo/máximo, testar grupos iguais, consecutivos e não consecutivos, e conferir as estatísticas usando cartas com clãs, grupos, capacidades, tipos e disciplinas conhecidas.

### P1: Importar e exportar deck em texto ⭐ MVP

**User Story**: Como usuário autenticado, quero colar ou copiar uma lista em texto para reutilizar decks entre ferramentas VTES.

**Why P1**: A interoperabilidade textual permite começar de listas comuns e transportar o resultado sem digitar carta a carta.

**Acceptance Criteria**:

1. WHEN um usuário importa texto com cabeçalhos `Crypt` e `Library`, linhas `quantidade x nome` e cabeçalhos opcionais `Deck Name:` e totais das seções THEN the system SHALL resolver as linhas pelo nome completo na seção correspondente e criar uma prévia sem alterar o deck até a confirmação (DECK-13).
2. IF uma linha importada não corresponder a uma carta ou corresponder a mais de uma carta THEN the system SHALL apontar seção, linha, texto e cartas candidatas quando houver ambiguidade, exigindo resolução explícita antes de aplicar a importação (DECK-14).
3. IF o texto importado tiver quantidade inválida, seção ausente ou estrutura que não possa ser interpretada THEN the system SHALL apresentar erro em pt-BR e preservar o deck existente (DECK-15).
4. WHEN o proprietário exporta um deck THEN the system SHALL produzir texto UTF-8 com seções `Crypt` e `Library`, uma linha por carta no formato `quantidade x nome` e totais de cada seção (DECK-16).
5. WHEN um texto canônico exportado é importado novamente THEN the system SHALL reconstruir as mesmas cartas e quantidades sem duplicar linhas (DECK-17).

**Independent Test**: Importar texto com cartas das duas seções, resolver e revisar a prévia, exportar e reimportar; comparar IDs de carta e quantidades.

### P1: Compartilhar decks públicos e conferir coleção ⭐ MVP

**User Story**: Como proprietário, quero publicar decks e comparar o que preciso com minhas cartas para compartilhar e planejar aquisições.

**Why P1**: Publicação está explícita no roadmap e o cruzamento com F2 fecha o fluxo do jogador.

**Acceptance Criteria**:

1. WHEN o proprietário marca um deck como público THEN the system SHALL permitir sua consulta por visitantes sem autenticação (DECK-18).
2. WHEN o proprietário torna privado um deck público THEN the system SHALL impedir novas consultas por visitantes e preservar o acesso do proprietário (DECK-19).
3. IF uma pessoa não autenticada solicita um deck privado ou inexistente THEN the system SHALL responder como recurso não encontrado sem revelar se existe um deck privado (DECK-20).
4. WHEN um usuário autenticado compara um deck com sua coleção THEN the system SHALL exibir por carta a quantidade requerida, a quantidade possuída agregada entre impressões e a quantidade faltante, nunca abaixo de zero (DECK-21).
5. WHEN o sistema apresenta a quantidade possuída para uma carta THEN the system SHALL permitir discriminar a soma por impressão, usando a associação da F2 entre item e impressão (DECK-22).
6. IF uma pessoa não autenticada solicita a comparação com coleção THEN the system SHALL exigir autenticação sem revelar itens da coleção (DECK-23).

**Independent Test**: Publicar e tornar privado um deck com duas cartas; conferir acesso público e depois validar, com itens em impressões diferentes, os totais possuídos, faltantes e o detalhamento por impressão para o proprietário autenticado.

## Edge Cases

- IF uma lista está vazia ou abaixo do mínimo THEN the system SHALL manter o rascunho e exibir a regra correspondente como não atendida (DECK-07, DECK-08, DECK-10).
- IF quantidades repetidas da mesma carta aparecem em linhas distintas THEN the system SHALL consolidar a quantidade da carta na seção correspondente sem trocar sua identidade (DECK-02, DECK-17).
- IF dois cards do catálogo compartilham o mesmo nome dentro da seção THEN the system SHALL exigir resolução inequívoca antes de aplicar texto importado (DECK-14).
- IF um deck público deixa de ser público THEN the system SHALL negar o acesso público nas requisições posteriores (DECK-19).
- WHEN o proprietário não possui uma carta THEN the system SHALL exibir zero possuída e a quantidade total requerida como faltante (DECK-21).

## Implicit-requirement sweep

| Dimensão | Cobertura |
| -------- | --------- |
| Validação e limites | DECK-02, DECK-07..09 e DECK-13..15: quantidades positivas, faixas de legalidade, formato e resolução de nomes. Limites de corpo/linhas para texto serão definidos no Design. |
| Falha / falha parcial | DECK-14..15 preservam o deck ao rejeitar texto inválido; prévia antes da aplicação evita alteração parcial. |
| Idempotência / duplicados | DECK-17 consolida linhas repetidas e define round-trip sem duplicação. |
| Autenticação e limites | DECK-03..06, DECK-18..20 e DECK-23 cobrem propriedade, leitura pública e coleção privada; rate limit N/A para operações autenticadas comuns sem endpoint anônimo de escrita. |
| Concorrência / ordenação | Proteção contra atualizações concorrentes será definida no Design; nenhuma ordem das cartas é requisito, pois contagem e seção definem a lista. |
| Ciclo de vida dos dados | DECK-04 define remoção em cascata do deck e linhas; cartões do catálogo e itens de coleção não são removidos pelo CRUD. |
| Observabilidade | Exibição de erros de importação ao usuário está em DECK-14..15; telemetria adicional N/A para a fase. |
| Falha de dependência externa | Importação textual recebe conteúdo local; rede e integração automática com serviços terceiros ficam fora do escopo. |
| Integridade de estado | DECK-01..06 e DECK-13..17 cobrem propriedade, associação a cartas existentes, e preservação ao falhar a importação. |

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| DECK-01 | P1: Manter decks pessoais | Specify | Validated |
| DECK-02 | P1: Manter decks pessoais | Specify | Validated |
| DECK-03 | P1: Manter decks pessoais | Specify | Validated |
| DECK-04 | P1: Manter decks pessoais | Specify | Validated |
| DECK-05 | P1: Manter decks pessoais | Specify | Validated |
| DECK-06 | P1: Manter decks pessoais | Specify | Implemented |
| DECK-07 | P1: Validar legalidade e consultar estatísticas | Specify | Validated |
| DECK-08 | P1: Validar legalidade e consultar estatísticas | Specify | Validated |
| DECK-09 | P1: Validar legalidade e consultar estatísticas | Specify | Validated |
| DECK-10 | P1: Validar legalidade e consultar estatísticas | Specify | Validated |
| DECK-11 | P1: Validar legalidade e consultar estatísticas | Specify | Implemented |
| DECK-12 | P1: Validar legalidade e consultar estatísticas | Specify | Validated |
| DECK-13 | P1: Importar e exportar deck em texto | Specify | Implemented |
| DECK-14 | P1: Importar e exportar deck em texto | Specify | Validated |
| DECK-15 | P1: Importar e exportar deck em texto | Specify | Validated |
| DECK-16 | P1: Importar e exportar deck em texto | Specify | Validated |
| DECK-17 | P1: Importar e exportar deck em texto | Specify | Validated |
| DECK-18 | P1: Compartilhar decks públicos e conferir coleção | Specify | Validated |
| DECK-19 | P1: Compartilhar decks públicos e conferir coleção | Specify | Validated |
| DECK-20 | P1: Compartilhar decks públicos e conferir coleção | Specify | Validated |
| DECK-21 | P1: Compartilhar decks públicos e conferir coleção | Specify | Validated |
| DECK-22 | P1: Compartilhar decks públicos e conferir coleção | Specify | Validated |
| DECK-23 | P1: Compartilhar decks públicos e conferir coleção | Specify | Validated |

**ID format:** `DECK-NN`. **Coverage:** 23 requisitos especificados; tarefas e validação pendentes.

## Success Criteria

- [ ] Um usuário cria, mantém e remove decks sem ler ou alterar decks privados de terceiros.
- [ ] As listas e alertas refletem os mínimos/máximos do rulebook, grupos legais e dados estatísticos calculados do catálogo.
- [ ] Uma lista canônica exportada volta por importação com as mesmas cartas e quantidades.
- [ ] Visitantes consultam somente decks públicos; proprietários veem o cruzamento correto entre quantidades do deck e a coleção por impressão.
