# Deck Simulator Specification (I3)

Issue igoxr/vtes#36. Herda SIM-01..06 de `vtes-intelligence/spec.md`. Rascunho: os critérios seguem a recomendação de cada pergunta aberta (Q1–Q11) e mudam com a resposta.

## Problem Statement

O jogador não tem como saber a chance de comprar certas cartas na mão inicial, nem quanto essa chance muda ao trocar o número de cópias. A contagem de cópias do deck salvo não responde isso.

## Goals

- [ ] Probabilidade de comprar pelo menos k cartas de um conjunto em n compras, por Monte Carlo reproduzível e pelo valor hipergeométrico exato.
- [ ] Comparação do deck salvo com uma variante editada, sem persistir.
- [ ] Distribuição de capacidade na compra inicial da cripta.
- [ ] Entrega como 0.3.0 (minor), com entrada sem data no topo do `CHANGELOG.md` (`docs/versioning.md`, AD-064, AD-065).

## Out of Scope

| Feature | Reason |
| --- | --- |
| Simulador de partidas, turnos, combate, decisões, chance de vitória | F9, AD-006 |
| Versões salvas de deck (`deck_versions`) | I6 (DIQ-03, DIQ-07) |
| Persistir simulações ou variantes; tabela ou migração | Design guarda-chuva: GET sem persistência |
| Infraestrutura de avaliação (EVAL-01..05) | I4/I8; aqui só os testes SIM no `bin/ci`, sem rede |
| Combinações de dois ou mais conjuntos e mão sorteada de exemplo | Q5 |
| Atalhos de seleção por tipo ou disciplina | Q4 |
| Decks da TWDA e precons | Q6 |
| Mulligan e substituição de cartas | Regra de partida, AD-006 |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | A simulação alterar o deck salvo ou gravar a variante | SIM-07 |
| N2 | Um usuário ver o deck privado de outro pela simulação | SIM-08 |
| N3 | O resultado sugerir chance de vitória ou de partida | SIM-05 |
| N4 | Um pedido grande prender o servidor | SIM-04 |

## External behavior

None - nenhum terceiro é chamado; o cálculo é local e sem rede.

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1 Amostras e tolerância | Padrão 10.000, mínimo 1.000, máximo 100.000 (configuração); diferença para o exato ≤ 2 pontos percentuais com 10.000 | Erro padrão máximo de 0,5 ponto; 200.000 sorteios de 7 em 90 cartas levaram 0,1 s em Ruby local | n |
| Q2 Sentido do SIM-06 | Por capacidade: média de vampiros entre os 4 comprados e chance de pelo menos um | É a leitura que ajuda a montar a cripta | n |
| Q3 Edição da variante | Quantidade de cada linha (0 retira) e acréscimo de cartas por linhas "2x Nome" | Sem acréscimo não dá para testar uma carta nova no conjunto | n |
| Q4 Escolha do conjunto | Cartas marcadas à mão, todas da mesma seção | Cripta e biblioteca são compras separadas | n |
| Q5 Combinações e mão de exemplo | Fora | Os SIM não pedem; a proposta §5.4 cita combinações | n |
| Q6 Quem simula | Usuário logado, em deck próprio ou público | CPU por pedido; variante não grava nada | n |
| Q7 Seed | Campo opcional; vazio gera um, sempre mostrado e presente no endereço | Reproduzir por link | n |
| Q8 Compras n | Padrão 7 (biblioteca) e 4 (cripta), editável de 1 até o tamanho da seção | Representa cartas vistas depois da mão inicial | n |
| Q9 Deck ilegal ou incompleto | Simula e avisa que o deck não é legal | Simular serve para ajustar o rascunho | n |
| Q10 Onde fica | Página própria `/decks/:id/simulation`, botão "Simular" no cabeçalho do deck | A página do deck já é longa (AD-059) | n |
| Q11 O que nunca pode acontecer | A lista N1–N4 | Lista proposta pelo agente | n |

**Open questions:** Q1–Q11 sem resposta.

## Answers

Pendente: nenhuma pergunta respondida.

## Decisões propostas (viram AD em `.specs/STATE.md` após a aprovação)

- AD-068 Reprodutibilidade: a amostragem usa `Random` com seed sobre as cartas em ordem canônica (por `card_id`); o resultado é igual para o mesmo conteúdo, seed, amostras e versão do Ruby.
- AD-069 A variante vive só no endereço (GET, apenas as diferenças para o deck salvo); versões salvas chegam na I6.

---

## User Stories

### P1: Probabilidade de compra ⭐ MVP

**User Story**: Como jogador, quero a chance de comprar certas cartas, para decidir quantas cópias usar.

**Acceptance Criteria**:

1. **SIM-01** WHEN a simulation runs twice with the same deck contents, seed and sample count THEN the system SHALL return identical results, regardless of the order in which the database returns the lines.
2. **SIM-02** WHEN the user asks the probability of drawing at least k cards of a chosen set in n draws THEN the system SHALL return the Monte Carlo estimate together with the exact hypergeometric value.
3. **SIM-09** WHEN a simulation runs with 10,000 samples THEN the system SHALL return a Monte Carlo estimate within 2 percentage points of the exact value for the reference cases in the tests.
4. **SIM-04** IF the requested sample count is above 100,000 THEN the system SHALL reject the simulation with a pt-BR message stating the maximum.
5. **SIM-10** IF the sample count is not an integer of at least 1,000, the seed is not a non-negative integer, n is outside 1 to the section size, k is outside 1 to n, no card is chosen, or the chosen cards span crypt and library THEN the system SHALL show a pt-BR message naming the invalid field and SHALL show no result.
6. **SIM-11** IF k is greater than the copies of the chosen set THEN the system SHALL return 0% for both values.
7. **SIM-12** WHEN the user leaves the seed blank THEN the system SHALL generate one and show it with the result and in the page address.
8. **SIM-05** WHEN a simulation result is shown THEN the system SHALL state in pt-BR that it does not simulate turns, combat, player decisions or win probability.
9. **SIM-13** WHILE the deck is not legal under its format the system SHALL run the simulation and show a pt-BR warning that the deck is not legal.
10. **SIM-07** The system SHALL leave the deck, its lines and its update time unchanged after any simulation.
11. **SIM-08** IF a simulation is requested for a private deck of another user THEN the system SHALL respond not found.
12. **SIM-14** IF a visitor who is not signed in requests a simulation THEN the system SHALL redirect to sign-in.
13. **SIM-15** WHEN a signed-in user uses "Simular" in the deck header THEN the system SHALL show the simulation form of that deck.

**Independent Test**: Simular um conjunto com seed fixa duas vezes e conferir resultado igual e próximo do exato.

### P2: Comparação com variante

**Acceptance Criteria**:

1. **SIM-03** WHEN the user compares the saved deck with an edited variant THEN the system SHALL show both estimates and both exact values side by side, computed with the same seed and sample count.
2. **SIM-16** WHEN the user sets a line quantity to 0 or adds a card by a "2x Name" line THEN the system SHALL apply the change only to the variant.
3. **SIM-17** IF a variant quantity is outside 0 to 999 or an added line names no known active card THEN the system SHALL show a pt-BR message naming the line and SHALL show no result.

**Independent Test**: Comparar 12 contra 16 cópias de um conjunto com seed fixa.

### P2: Capacidade da cripta

**Acceptance Criteria**:

1. **SIM-06** WHEN the user simulates the crypt THEN the system SHALL return, for each capacity present, the average number of vampires of that capacity among the 4 drawn and the chance of drawing at least one, each as estimate and exact value.
2. **SIM-18** WHEN a crypt card has no capacity THEN the system SHALL count it in a row labelled "Sem capacidade".
3. **SIM-19** IF the crypt has fewer than 4 cards THEN the system SHALL show a pt-BR message and SHALL show no crypt distribution.

**Independent Test**: Cripta de referência com capacidades conhecidas, conferida contra o cálculo manual.

---

## Implicit-requirement dimensions

| Dimension | Coverage |
| --- | --- |
| Input validation & bounds | SIM-04, SIM-10, SIM-11, SIM-17, SIM-19 |
| Failure / partial-failure states | SIM-10 (sem resultado parcial) |
| Idempotency / retry / duplicate handling | SIM-01 |
| Auth boundaries & rate limits | SIM-08, SIM-14, SIM-04; sem limite por usuário |
| Concurrency / ordering | SIM-01 (ordem canônica) |
| Data lifecycle / expiry | N/A: nada é gravado |
| Observability | N/A: cálculo local, sem job |
| External-dependency failure | N/A: sem terceiros |
| State-transition integrity | SIM-07 |

## Sources

- Issue igoxr/vtes#36 - escopo e critérios de aceite
- `.specs/features/vtes-intelligence/spec.md` e `design.md` (Deck::Simulator) - SIM-01..06 e interfaces
