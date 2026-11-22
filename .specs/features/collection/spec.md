# Collection Specification

**Status:** Approved (Q1–Q9; Q4 emendada por D1:B e COL-10 por D2:A em 2026-11-22)

## Problem Statement

Jogadores precisam registrar quais exemplares físicos possuem, distinguindo impressões da mesma carta e características de cada exemplar. A F2 entrega uma coleção privada ligada ao catálogo da F1, com quantidade, condição e idioma, além de importação e exportação para transporte e cópia de segurança.

## Goals

- [x] Permitir que uma pessoa autenticada registre e consulte exemplares por impressão (carta × expansão), quantidade, condição e idioma.
- [x] Permitir importar e exportar a coleção em CSV com dados suficientes para reconstruir a coleção por impressão.
- [x] Manter cada coleção isolada por usuário e preservar dados existentes diante de uma importação inválida.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Coleções públicas, compartilhadas ou trocas | A F2 trata do inventário pessoal; exposição e negociação são capacidades distintas. |
| Preços, avaliação financeira ou histórico de preço | Não fazem parte do escopo do roadmap F2. |
| Scanner, OCR ou identificação por imagem | A entrada desta fase é manual ou via CSV. |
| Importadores específicos de serviços terceiros | A fase define CSV próprio; conversores por fornecedor podem ser adicionados depois. |
| Integração de quantidade disponível em decks | A integração “tenho × falta” pertence à F3 (`deck-builder`). |
| Criação ou edição de cartas e impressões | F1 é a fonte do catálogo e AD-005 fixa coleção na impressão. |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Condições aceitas (Q1:A) | Cinco níveis: Near Mint, Lightly Played, Moderately Played, Heavily Played e Damaged; condição pode ficar vazia. | Escala aprovada pelo usuário; valores consistentes para edição e CSV. | y |
| Idiomas aceitos (Q2:A) | Lista fechada: inglês, português, espanhol, francês, alemão e italiano; idioma pode ficar vazio. | Lista aprovada pelo usuário para a coleção inicial. | y |
| Modelo do item (Q3:A) | Uma linha por usuário, impressão, condição e idioma; `quantity` é inteiro positivo. | Permite quantificar exemplares equivalentes sem armazenar uma linha por cópia e mantém atributos por grupo. | y |
| CSV (Q4:A, emendada por D1:B) | UTF-8 com cabeçalho, delimitador vírgula, colunas obrigatórias `set_abbrev`, `card_name`, `quantity`, `condition`, `language` e 6ª coluna opcional `card_id` (ID VEKN da carta); a exportação usa o mesmo formato e sempre preenche `card_id`. | CSV portátil e round-trip por impressão, inclusive para cartas homônimas na mesma expansão (26 pares nome × expansão, 52 impressões no catálogo real). | y |
| Correspondência da impressão no CSV (Q4:A emendada por D1:B, Q8:C) | Com `card_id` preenchido, resolver a impressão por `card_id` + `set_abbrev`; sem `card_id`, por `set_abbrev` + `card_name`; classificar linhas não resolvidas ou ambíguas como rejeitadas na prévia, sem associá-las a outra impressão. | AD-005 exige precisão por impressão; nome sozinho não é chave suficiente. | y |
| Importação repetida e duplicatas (Q5:A, Q9:A) | Mostrar prévia; após confirmação, substituir a coleção inteira pelas linhas válidas, somando linhas duplicadas com mesma impressão/condição/idioma. Cancelar preserva a coleção anterior; entregar relatório das linhas rejeitadas. | Reimportar um export recompõe o estado válido e a confirmação evita alteração não revisada. | y |
| Acesso e visibilidade (Q6:A) | Somente usuários autenticados acessam e alteram a própria coleção; dados não são públicos. | Coleção representa posse pessoal e F0 fornece contas e sessões. | y |
| Limites (Q7:A, D2:A) | Quantidade entre 1 e 9.999 por linha e por item (a soma de duplicatas ou de uma adição manual não pode passar de 9.999); arquivo CSV limitado a 5 MiB e 10.000 linhas de dados. | Limites concretos aprovados para validação e processamento. | y |
| Importação parcial (Q8:C, Q9:A) | Para CSV estruturalmente válido, pré-visualizar linhas válidas/rejeitadas; confirmação substitui a coleção pelas válidas e fornece relatório das rejeitadas; cancelamento mantém a coleção anterior. Erro estrutural ou limite excedido rejeita o arquivo inteiro. | Concilia a importação parcial escolhida em Q8 com a substituição integral aprovada em Q5. | y |

**Open questions:** none - Q1–Q9 are approved and recorded in `context.md`.

## User Stories

### P1: Manter a coleção pessoal ⭐ MVP

**User Story**: Como usuário autenticado, quero registrar exemplares que possuo por impressão, condição e idioma para consultar meu inventário real.

**Why P1**: Esta é a entrega central da F2 e a base para “tenho × falta” da F3.

**Acceptance Criteria**:

1. WHEN um usuário autenticado adiciona uma impressão à coleção THEN the system SHALL criar ou atualizar uma entrada somente desse usuário, ligada à impressão (carta × expansão), com quantidade inteira de 1 a 9.999, condição vazia ou um dos cinco níveis aprovados e idioma vazio ou um dos seis idiomas aprovados (COL-01).
2. IF uma entrada tem quantidade não inteira ou menor que 1 THEN the system SHALL rejeitá-la sem alterar a coleção (COL-02).
3. WHEN um usuário consulta sua coleção THEN the system SHALL exibir apenas entradas de sua propriedade, identificando carta, expansão, quantidade, condição e idioma (COL-03).
4. WHEN um usuário altera ou remove uma entrada própria THEN the system SHALL persistir a alteração ou remoção sem modificar entradas de outros usuários (COL-04).
5. IF uma pessoa não autenticada solicita uma operação da coleção THEN the system SHALL exigir autenticação antes de ler ou alterar dados da coleção (COL-05).
6. The system SHALL armazenar cada entrada associada a uma impressão existente, sem referenciar a carta diretamente no lugar da impressão (COL-06).

**Independent Test**: Autenticar dois usuários, registrar impressões e confirmar que cada um vê e altera somente seus próprios exemplares.

### P1: Importar e exportar coleção em CSV ⭐ MVP

**User Story**: Como usuário autenticado, quero transferir minha coleção por CSV para inserir vários itens e manter uma cópia portátil.

**Why P1**: Importar e exportar fazem parte explícita da entrega da F2 e permitem povoar coleções extensas.

**Acceptance Criteria**:

1. WHEN um usuário envia um CSV UTF-8 com cabeçalho e colunas definidos THEN the system SHALL validar a estrutura e os limites do arquivo e classificar cada linha conforme quantidade inteira de 1 a 9.999, condição aprovada ou vazia, idioma aprovado ou vazio, e referência da impressão por `card_id` e código da expansão quando `card_id` estiver preenchido, ou por código da expansão e nome da carta quando estiver vazio ou ausente (COL-07).
2. IF o CSV exceder os limites ou tiver encoding, cabeçalho ou estrutura inválidos THEN the system SHALL rejeitar o arquivo inteiro sem alterar a coleção e informar o erro (COL-08).
3. WHEN um CSV estruturalmente válido contém linhas válidas e linhas com dados ou impressão inválidos THEN the system SHALL apresentar, antes da aplicação, as linhas importáveis e as rejeitadas com seus erros, sem alterar a coleção até confirmação (COL-12).
4. WHEN o usuário confirma a prévia de importação THEN the system SHALL substituir a coleção pelas linhas válidas, somar duplicatas e disponibilizar relatório das linhas rejeitadas para revisão (COL-13).
5. WHEN um usuário exporta sua coleção THEN the system SHALL gerar um CSV UTF-8 com cabeçalho e as colunas `set_abbrev`, `card_name`, `quantity`, `condition`, `language` e `card_id` (sempre preenchida), preservando dados suficientes para reimportar as mesmas impressões e quantidades (COL-09).
6. WHEN um CSV contém mais de uma linha para a mesma chave de item THEN the system SHALL somar as quantidades das linhas com mesma impressão, condição e idioma e, se a soma exceder 9.999, rejeitar todas as linhas dessa chave com o erro de total excedido (COL-10).
7. IF uma pessoa não autenticada solicita importação ou exportação THEN the system SHALL exigir autenticação sem revelar dados da coleção (COL-11).

**Independent Test**: Importar CSV com mais de uma impressão, exportar o resultado e reimportar o arquivo para verificar equivalência dos itens.

## Edge Cases

- IF a impressão indicada no CSV não existir ou for ambígua THEN the system SHALL marcar a linha como rejeitada, informar a linha e a referência, e não associá-la a outra impressão (COL-12).
- IF um CSV estruturalmente válido não contém linhas de dados THEN the system SHALL mostrar uma prévia vazia e não substituir a coleção sem confirmação explícita (COL-12).
- IF o usuário cancela uma prévia de importação THEN the system SHALL preservar a coleção anterior sem aplicar nenhuma linha (COL-12).
- IF um usuário tenta alterar uma entrada pertencente a outro usuário THEN the system SHALL negar a operação sem revelar seus dados (COL-05).
- WHEN a coleção não contém entradas THEN the system SHALL exibir um estado vazio em pt-BR com acesso às ações de adicionar e importar.

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| COL-01 | P1: Manter a coleção pessoal | T1, T5 | Implemented |
| COL-02 | P1: Manter a coleção pessoal | T1, T5, T6 | Implemented |
| COL-03 | P1: Manter a coleção pessoal | T4 | Implemented |
| COL-04 | P1: Manter a coleção pessoal | T6 | Implemented |
| COL-05 | P1: Manter a coleção pessoal / importar-exportar | T4, T5, T6 | Implemented |
| COL-06 | P1: Manter a coleção pessoal | T1, T2 | Implemented |
| COL-07 | P1: Importar e exportar coleção em CSV | T3, T8, T10 | Implemented |
| COL-08 | P1: Importar e exportar coleção em CSV | T8, T10 | Implemented |
| COL-09 | P1: Importar e exportar coleção em CSV | T3, T7, T12 | Implemented |
| COL-10 | P1: Importar e exportar coleção em CSV | T8, T9 | Implemented |
| COL-11 | P1: Importar e exportar coleção em CSV | T10, T12 | Implemented |
| COL-12 | P1: Importar e exportar coleção em CSV | T8, T9, T10, T11 | Implemented |
| COL-13 | P1: Importar e exportar coleção em CSV | T9, T11 | Implemented |

**ID format:** `COL-NN`. **Coverage:** 13 total, 13 mapped to tasks (T1–T12), 0 unmapped.

## Success Criteria

- [x] Um usuário autenticado registra, consulta, edita e remove seus itens por impressão, com quantidade, condição e idioma.
- [x] Uma coleção exportada em CSV pode ser reimportada sem perda de impressão ou quantidade.
- [x] CSV estruturalmente inválido não altera a coleção; CSV estruturalmente válido substitui a coleção pelas linhas válidas somente após confirmação da prévia e oferece relatório das rejeitadas.
