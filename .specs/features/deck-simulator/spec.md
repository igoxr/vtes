# Deck Simulator Specification (I3)

**Approved**: 2026-12-29 - user: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais."

Issue igoxr/vtes#36. Herda SIM-01..06 de `vtes-intelligence/spec.md`.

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
| N4 | Um pedido grande prender o servidor | SIM-04, SIM-24, SIM-26, SIM-27 |

## External behavior

None - nenhum terceiro é chamado; o cálculo é local e sem rede.

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Nomes das variáveis | `DECK_SIM_SAMPLES_DEFAULT`, `DECK_SIM_SAMPLES_MIN`, `DECK_SIM_SAMPLES_MAX`, `DECK_SIM_TOLERANCE_POINTS` | O dono mandou nomeá-las | y - Q1 delegated |
| Uso da tolerância em execução | A tela mostra a tolerância e avisa quando a diferença para o exato a ultrapassa | Sem um leitor a variável não teria efeito. Confirmado pelo dono em 2026-12-29 (Answers, Fechamento), com o valor em variável de ambiente. | y - Q1 delegated |
| Teto de tamanho da seção | Seção com mais de 200 cartas, ou mais de 200 cartas distintas no total, não é simulada | Sem teto, n = tamanho da seção com o máximo de amostras prende o servidor (N4); medido: 1,07 s nas duas versões (Ruby direto, 200 cartas, 100.000 amostras) e 4,4 s no pior pedido completo no ambiente de teste (Verifier); o endereço GET tem limite de 10 KB; um deck legal tem até 90 na biblioteca. Confirmado pelo dono em 2026-12-29 (Answers, Fechamento), com o valor em variável de ambiente. | y - Q11 delegated |
| Cripta com variante (SIM-19, SIM-25) | Compara as duas versões; qualquer uma com menos de 4 cartas recusa | Decorre do SIM-03. Confirmado pelo dono em 2026-12-29 (Answers, Fechamento), com o valor em variável de ambiente. | y - Q3 delegated |

**Open questions:** none - Q1–Q11 respondidas.

## Answers

Decisão do dono de 2026-12-29, repassada pelo coordenador (task_765ea5f9aea6).

- Q1 Amostras e tolerância: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-04, SIM-09, SIM-10, SIM-20, SIM-21, SIM-22
- Q2 Distribuição de capacidade: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-06, SIM-18, SIM-19
- Q3 Edição da variante: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-16, SIM-17, AD-069
- Q4 Conjunto marcado à mão: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-02, SIM-10 / Out of Scope
- Q5 Combinações e mão de exemplo: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria Out of Scope
- Q6 Quem simula: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-08, SIM-14 / Out of Scope
- Q7 Seed: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-12
- Q8 Número de compras: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-10, SIM-23
- Q9 Deck ilegal: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-13
- Q10 Lugar na UI: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-15
- Fechamento (2026-12-29), limite de cartas, aviso de tolerância e mínimo de 4 na cripta: o dono "confirma as 3 decisões (limite de 200 cartas, aviso de tolerância, cripta com mínimo de 4), \"mas mantenha em variáveis\"; corrigir as duas ressalvas; merge, push e tag v0.3.0 aprovados." - criteria SIM-19, SIM-23, SIM-24, SIM-26, SIM-27, SIM-28, SIM-29, SIM-30
- Q11 O que nunca pode acontecer: "aprovo as recomendações Q1 a Q11, com a ressalva de que para Q1 quero variáveis de ambiente para padrão, mínimo, máximo e percentuais." - criteria SIM-04, SIM-05, SIM-07, SIM-08, SIM-24

## Decisões

AD-068 e AD-069 em `.specs/STATE.md`.

---

## User Stories

### P1: Probabilidade de compra ⭐ MVP

**User Story**: Como jogador, quero a chance de comprar certas cartas, para decidir quantas cópias usar.

**Acceptance Criteria**:

1. **SIM-01** WHEN a simulation runs twice with the same deck contents, seed and sample count THEN the system SHALL return identical results, regardless of the order in which the database returns the lines.
2. **SIM-02** WHEN the user asks the probability of drawing at least k cards of a chosen set in n draws THEN the system SHALL return the Monte Carlo estimate together with the exact hypergeometric value.
3. **SIM-09** WHEN a simulation runs with the default sample count THEN the system SHALL return a Monte Carlo estimate within the configured tolerance (default 2 percentage points) of the exact value for the reference cases in the tests.
4. **SIM-04** IF the requested sample count is above the configured maximum (default 100,000) THEN the system SHALL reject the simulation with a pt-BR message stating the maximum.
5. **SIM-10** IF the sample count is not an integer of at least the configured minimum (default 1,000), the seed is not a non-negative integer of at most 18 digits, n is outside 1 to the section size, k is outside 1 to n, no card is chosen, or the chosen cards span crypt and library THEN the system SHALL show a pt-BR message naming the invalid field and SHALL show no result.
6. **SIM-11** IF k is greater than the copies of the chosen set THEN the system SHALL return 0% for both values.
7. **SIM-12** WHEN the user leaves the seed blank THEN the system SHALL generate one and show it with the result and in the page address.
8. **SIM-05** WHEN a simulation result is shown THEN the system SHALL state in pt-BR that it does not simulate turns, combat, player decisions or win probability.
9. **SIM-13** WHILE the deck is not legal under its format the system SHALL run the simulation and show a pt-BR warning that the deck is not legal.
10. **SIM-07** The system SHALL leave the deck, its lines and its update time unchanged after any simulation.
11. **SIM-08** IF a simulation is requested for a private deck of another user THEN the system SHALL respond not found.
12. **SIM-14** IF a visitor who is not signed in requests a simulation THEN the system SHALL redirect to sign-in.
13. **SIM-15** WHEN a signed-in user uses "Simular" in the deck header THEN the system SHALL show the simulation form of that deck.

14. **SIM-20** WHERE `DECK_SIM_SAMPLES_DEFAULT`, `DECK_SIM_SAMPLES_MIN`, `DECK_SIM_SAMPLES_MAX` or `DECK_SIM_TOLERANCE_POINTS` is set the system SHALL use its value in place of 10,000, 1,000, 100,000 and 2.
15. **SIM-21** IF one of those variables is not a positive integer THEN the system SHALL use its default and log a warning naming it, without failing.
16. **SIM-22** IF the resulting minimum, default and maximum do not satisfy minimum <= default <= maximum THEN the system SHALL use the three defaults and log a warning.
17. **SIM-23** WHEN a probability result is shown THEN the system SHALL show the tolerance and, IF the estimate differs from the exact value by more than it, a pt-BR notice.
18. **SIM-24** IF the crypt or the library of the saved deck or of the variant has more cards than the configured section maximum (default 200), or the two together have more distinct cards than the configured maximum (default 200), THEN the system SHALL show a pt-BR message stating the limits, without the form when the saved deck alone is over them, and SHALL show no result.
19. **SIM-26** WHERE `DECK_SIM_MAX_SECTION_CARDS` is set to a positive integer the system SHALL use it as the section maximum, and IF it is not one THEN the system SHALL use 200 and log a warning naming it.
20. **SIM-27** WHERE `DECK_SIM_MAX_DISTINCT_CARDS` is set to a positive integer the system SHALL use it as the distinct cards maximum, and IF it is not one THEN the system SHALL use 200 and log a warning naming it.
21. **SIM-28** WHERE `DECK_SIM_CRYPT_MIN_CARDS` is set to an integer of at least 4 the system SHALL use it as the crypt minimum, and IF it is not one THEN the system SHALL use 4 and log a warning naming it.
22. **SIM-29** IF the section of the chosen cards has no cards in the saved deck or in the variant THEN the system SHALL show a pt-BR message saying so and no range message.
23. **SIM-30** The deploy configuration SHALL pass every `DECK_SIM_*` variable to the application.

**Independent Test**: Simular um conjunto com seed fixa duas vezes e conferir resultado igual e próximo do exato.

### P2: Comparação com variante

**Acceptance Criteria**:

1. **SIM-03** WHEN the user compares the saved deck with an edited variant THEN the system SHALL show both estimates and both exact values side by side, computed with the same seed and sample count.
2. **SIM-16** WHEN the user sets a line quantity to 0 or adds a card by a "2x Name" line THEN the system SHALL apply the change only to the variant.
3. **SIM-17** IF a variant quantity is outside 0 to 999, an added line is not "<1 to 999>x <name>" or names no single known active card, the added text has more than 50 lines, or a card total exceeds 999 THEN the system SHALL show a pt-BR message naming the line and SHALL show no result.

**Independent Test**: Comparar 12 contra 16 cópias de um conjunto com seed fixa.

### P2: Capacidade da cripta

**Acceptance Criteria**:

1. **SIM-06** WHEN the user simulates the crypt THEN the system SHALL return, for each capacity present, the average number of vampires of that capacity among the 4 drawn and the chance of drawing at least one, each as estimate and exact value.
2. **SIM-18** WHEN a crypt card has no capacity THEN the system SHALL count it in a row labelled "Sem capacidade".
3. **SIM-19** IF the crypt of the saved deck or of the variant has fewer cards than the configured minimum (default 4) THEN the system SHALL show a pt-BR message and SHALL show no crypt distribution.

4. **SIM-25** WHEN the user simulates the crypt with an edited variant THEN the system SHALL show both distributions side by side, a capacity absent from one side showing 0 there.

**Independent Test**: Cripta de referência com capacidades conhecidas, conferida contra o cálculo manual.

---

## Implicit-requirement dimensions

| Dimension | Coverage |
| --- | --- |
| Input validation & bounds | SIM-04, SIM-10, SIM-11, SIM-17, SIM-19, SIM-21, SIM-22, SIM-24 |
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
