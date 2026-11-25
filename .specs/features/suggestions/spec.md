# Suggestions Specification

**Status:** Execute concluído (T1–T8); aguarda a validação independente. Opções D1–D6 = A conforme `context.md`.

## Problem Statement

O editor da F3 permite montar e validar decks, mas ainda não ajuda a descobrir cartas usadas junto das cartas já escolhidas. A F5 consulta as listas públicas da TWDA e apresenta coocorrência e sinergia condicionadas às cartas do deck pessoal em edição, com evidência que permita avaliar cada sugestão.

## Goals

- [ ] Sugerir cartas de cripta e biblioteca a partir de coocorrência nas listas TWDA que contenham cartas do deck em edição.
- [ ] Explicar a evidência de suporte e mostrar sinergia entre pares de cartas.
- [ ] Permitir filtrar resultados pela seção, legalidade dos grupos da cripta, cartas já presentes e coleção do usuário.
- [ ] Integrar sugestões ao editor do deck em pt-BR sem modificar o deck automaticamente.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Perfil de estilo e ponderação pelo histórico do usuário | F6 (`player-style`) sucede esta fase. |
| Sugestões fora das cartas presentes no deck em edição | A F5 é condicionada ao deck atual; recomendações por perfil ou popularidade geral não fazem parte do roadmap desta fase. |
| Escrita automática das sugestões no deck | O roadmap pede sugestões durante a edição; adicionar cartas continua sendo ação explícita do proprietário. |
| Recomendações por texto, regras semânticas ou embeddings | O escopo desta fase é coocorrência e sinergia observadas na TWDA. |
| Validade histórica por formato, banimentos e legalidade de torneio | A F3 valida apenas regras estruturais atuais; esta F5 não introduz regras de torneio. |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Conjunto de referência da coocorrência | Um deck TWDA dá suporte à carta candidata quando contém ao menos uma carta catalogada presente no deck pessoal; contar no máximo uma vez cada deck de suporte por candidata. | Evita inflar evidência por cópias repetidas ou por várias cartas-semente no mesmo deck; aproveita `twda_deck_cards.card_id` e sua associação não nula (AD-012). | n — recomendação assumida para discussão |
| Pontuação e ordenação | Exibir suporte (número de decks) e frequência (suporte / decks TWDA que contêm ao menos uma carta-semente); ordenar por suporte decrescente, frequência decrescente e nome da carta. Lift pode ser exibido apenas se definido e calculado com denominador documentado. | Suporte e frequência têm interpretação direta; lift depende de uma escolha adicional de base e não deve ocultar evidência pequena. | n — recomendação assumida para discussão |
| Sinergia entre pares | Exibir pares formados por uma carta do deck pessoal e uma candidata, com número de decks TWDA que contêm ambas e denominador de decks que contêm a carta-semente. | Uma relação explícita mantém a explicação ligada às cartas do deck atual sem alegar causalidade. | n — recomendação assumida para discussão |
| Filtro de legalidade da cripta | Opção desligada por padrão; quando ligada, ocultar candidatas de cripta incompatíveis com o conjunto de grupos concretos atual segundo `Deck::Legality` (grupo `ANY` neutro). | O deck pode ser rascunho incompleto ou ilegal; esconder opções sem solicitação seria surpreendente. | n — recomendação assumida para discussão |
| Filtro de coleção | Oferecer opção para destacar cartas que o usuário possui, agregando todas as impressões da carta lógica; não excluir as demais. | A coleção é por impressão (AD-005), enquanto decks e TWDA usam `card_id`; destaque preserva alternativas que ainda podem interessar. | n — recomendação assumida para discussão |
| Escopo de acesso | A tela e consulta de sugestões só são acessíveis ao proprietário autenticado do deck; dados de suporte vêm exclusivamente da TWDA pública e do catálogo. | Reutiliza o escopo `Current.user.decks.find` da F3 e não expõe linhas de decks pessoais privados de terceiros. | n — recomendação assumida para discussão |
| Consulta e materialização | Consultar PostgreSQL por SQL relacional, sem N+1 e sem exigir tabela materializada de coocorrência; medir se índices adicionais ou tabela derivada justificam-se antes de adotá-los. | TWDA já está relacional e indexada por carta/deck; não há evidência de que a carga atual exija manutenção duplicada. | n — recomendação assumida para discussão |
| Open questions | As decisões D1–D6 e opções alternativas estão em `context.md`; os padrões recomendados acima são premissas revisáveis para Design. | A solicitação pede discussão registrada com alternativas, mantendo a spec validável e acionável. | n |

**Open questions:** none — as alternativas de D1–D6 estão registradas em `context.md`; as recomendações marcadas são os padrões assumidos até decisão do usuário.

## User Stories

### P1: Descobrir cartas por coocorrência ⭐ MVP

**User Story**: Como proprietário de um deck em edição, quero encontrar cartas presentes em decks TWDA que também usam minhas cartas para avaliar opções de construção.

**Why P1**: É a entrega central da F5 no roadmap e conecta F3 a F4.

**Acceptance Criteria**:

1. WHEN o proprietário abre as sugestões de um deck THEN o sistema SHALL usar as cartas atualmente presentes nesse deck como sementes e consultar somente decks TWDA públicos com ao menos uma dessas cartas resolvidas no catálogo (SUG-01).
2. WHEN a consulta identifica uma carta candidata THEN o sistema SHALL contar cada deck TWDA de suporte uma única vez para essa candidata, independentemente de cópias ou do número de sementes coincidentes (SUG-02).
3. WHEN os resultados são apresentados THEN o sistema SHALL mostrar para cada candidata o número de decks de suporte e a frequência sobre o total de decks TWDA que contêm ao menos uma semente, além de ordenar por suporte decrescente, frequência decrescente e nome normalizado da carta (SUG-03).
4. WHEN a candidata coocorre com uma ou mais sementes THEN o sistema SHALL apresentar pelo menos o par semente-candidata com maior suporte, incluindo nome da semente e número de decks TWDA que contêm ambas (SUG-04).
5. WHERE o filtro de seção está disponível, o sistema SHALL permitir restringir candidatas à cripta, à biblioteca ou a ambas (SUG-05).
6. WHERE a opção de excluir cartas já presentes está ativa, o sistema SHALL omitir todas as cartas catalogadas que já estão no deck pessoal consultado (SUG-06).
7. WHERE o filtro de grupos legais está ativo, o sistema SHALL omitir cartas de cripta cujo grupo concreto resulte em combinação ilegal com os grupos concretos atuais do deck segundo `Deck::Legality`, tratando `ANY` como neutro (SUG-07).
8. WHERE o destaque de coleção está ativo, o sistema SHALL indicar quais candidatas o proprietário possui em uma ou mais impressões, agregando quantidade pela carta lógica sem alterar os resultados de coocorrência (SUG-08).
9. WHEN o proprietário abre sugestões de um deck sem cartas-semente resolvidas THEN o sistema SHALL apresentar estado vazio em pt-BR explicando que é preciso adicionar cartas para gerar sugestões (SUG-09).
10. The system SHALL apresentar nomes, filtros, contagens, explicações e estados da interface em pt-BR, sem adicionar automaticamente cartas sugeridas ao deck (SUG-10).

**Independent Test**: Abrir sugestões de um deck próprio com cartas controladas e verificar candidatas, suporte, frequência, pares, filtros, coleção e estado vazio sem que nenhuma linha do deck seja alterada.

### P1: Restringir sugestões ao proprietário e consultar sem explosão de consultas ⭐ MVP

**User Story**: Como proprietário, quero ver sugestões sem revelar decks privados de outros usuários e sem degradar a edição por consultas repetidas por carta.

**Why P1**: A tela opera sobre dados pessoais e pode agregar evidência de milhares de decks TWDA.

**Acceptance Criteria**:

1. WHEN um usuário autenticado solicita sugestões THEN o sistema SHALL carregar o deck por `Current.user.decks` e responder 404 para deck inexistente ou pertencente a outra pessoa (SUG-11).
2. The system SHALL calcular suporte, frequência, pares e presença na coleção por consultas SQL relacionais em PostgreSQL, sem uma consulta por candidata ou por deck de suporte (SUG-12).
3. The system SHALL usar somente `twda_decks` e suas linhas TWDA públicas como corpus de evidência, sem consultar `decks` ou `deck_cards` de outros usuários (SUG-13).
4. The system SHALL produzir resultados reproduzíveis para o mesmo conjunto de linhas TWDA, deck de referência e filtros, com desempate determinístico (SUG-14).
5. IF uma linha TWDA não estiver resolvida (`card_id` nulo) THEN o sistema SHALL ignorá-la no cálculo de coocorrência sem descartar outras linhas resolvidas daquele deck (SUG-15).
6. The system SHALL executar a análise sobre dados relacionais existentes sem exigir persistência ou atualização obrigatória de uma tabela materializada de coocorrência (SUG-16).

**Independent Test**: Comparar resultados com corpus TWDA conhecido; verificar 404 para deck de terceiro, ausência de leitura de listas privadas e limite de consultas que não cresça com candidatas.

## Edge Cases

- IF o deck pessoal ainda não tem cartas THEN mostrar o estado vazio definido em SUG-09.
- IF não houver deck TWDA com uma semente resolvida THEN mostrar estado vazio sem erro.
- IF uma candidata aparecer em várias linhas ou com várias sementes no mesmo deck TWDA THEN contar aquele deck uma vez no suporte da candidata (SUG-02).
- IF uma carta de suporte da TWDA tiver `card_id` nulo THEN ignorá-la apenas para relações que dependam dessa carta (SUG-15).
- IF nenhum grupo concreto existir no deck atual, ou houver grupos que já tornem o deck ilegal, THEN aplicar a regra selecionada de compatibilidade de grupos sem falhar a consulta; a combinação candidata deve ser avaliada pela regra de `Deck::Legality`.
- IF o proprietário não possui itens da carta candidata na coleção THEN mostrar a candidata sem indicador de posse.

## Implicit-requirement sweep

| Dimensão | Cobertura |
| -------- | --------- |
| Entrada, validação e limites | Filtros são opções enumeradas de seção e booleanos; inválidos retornam ao padrão seguro (SUG-05..08). |
| Falha e estado vazio | Deck sem sementes e corpus sem suporte têm estado vazio em pt-BR (SUG-09). |
| Idempotência / duplicidade | Deck TWDA conta uma vez por candidata, independentemente de cópias ou sementes repetidas (SUG-02). |
| Autenticação e fronteiras | Somente proprietário autenticado; corpus somente TWDA pública (SUG-11, SUG-13). |
| Concorrência e ordenação | A consulta lê o estado persistido do deck no início da requisição e usa desempate determinístico (SUG-14); alterações simultâneas são refletidas na próxima consulta. |
| Ciclo de vida | Resultados são calculados sob demanda sobre TWDA atual; sem cache obrigatório (SUG-16). |
| Observabilidade | Suporte, frequência e par de maior suporte explicam cada resultado (SUG-03, SUG-04). |
| Dependência externa | N/A: a consulta usa somente PostgreSQL local; a importação externa da TWDA pertence à F4. |
| Integridade de estado | A tela não grava sugestões ou altera linhas do deck (SUG-10). |

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| SUG-01 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T2) |
| SUG-02 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T2) |
| SUG-03 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T2, T6) |
| SUG-04 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T3, T6) |
| SUG-05 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T2, T6) |
| SUG-06 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T2, T6) |
| SUG-07 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T1, T4, T6) |
| SUG-08 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T5, T6) |
| SUG-09 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T2, T6) |
| SUG-10 | P1: Descobrir cartas por coocorrência | Execute | Implemented (T6, T7) |
| SUG-11 | P1: Restringir sugestões ao proprietário e consultar sem explosão de consultas | Execute | Implemented (T6, T7) |
| SUG-12 | P1: Restringir sugestões ao proprietário e consultar sem explosão de consultas | Execute | Implemented (T2, T3, T5, T8) |
| SUG-13 | P1: Restringir sugestões ao proprietário e consultar sem explosão de consultas | Execute | Implemented (T2) |
| SUG-14 | P1: Restringir sugestões ao proprietário e consultar sem explosão de consultas | Execute | Implemented (T2, T3) |
| SUG-15 | P1: Restringir sugestões ao proprietário e consultar sem explosão de consultas | Execute | Implemented (T2) |
| SUG-16 | P1: Restringir sugestões ao proprietário e consultar sem explosão de consultas | Execute | Implemented (T2, T8) |

**ID format:** `SUG-NN`. **Coverage:** 16 total, 16 mapeados a tarefas e testes (`tasks.md`), 0 sem mapeamento; validação independente pendente.

## Success Criteria

- [ ] Um proprietário vê sugestões apoiadas por decks TWDA, com frequência, contagem e par explicativo reproduzíveis.
- [ ] Filtros de seção, presença no deck, compatibilidade de grupo e coleção alteram a apresentação conforme especificado sem escrita automática.
- [ ] Um usuário não lê sugestões de deck privado alheio nem dados derivados de listas pessoais de terceiros.
- [ ] Consulta mantém número de queries independente da quantidade de candidatas e funciona sem tabela materializada obrigatória.
