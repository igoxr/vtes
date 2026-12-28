# I2 formats-rulesets Specification

## Problem Statement

`Deck::Legality` valida cripta, biblioteca e grupos com constantes no código, ignora a banlist e cartas retiradas, e não diz com qual versão das regras validou. A I2 (issue igoxr/vtes#35) põe as regras em um ruleset versionado, com banlist única, erros separados de avisos e formato no deck.

## Goals

- [ ] 100% dos casos do conjunto de referência com o resultado esperado.
- [ ] Nenhum limite de formato nem lista de banidas escrito em código.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Tela admin de rulesets e banlist | design guarda-chuva: a banlist muda por commit |
| Limited, draft e restrição de coleções por torneio | §6.1.1 e §7 do Tournament Rules; fora da proposta do MVP |
| Formato V5 | Q1 pendente |
| Simulador, sugestões novas e geração de deck | I3 e I6 |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | Um deck ser apresentado como legal sem ter passado pelo validador contra um ruleset carregado | FMT-13 |
| N2 | Um deck com carta banida ou retirada ser apresentado como legal | FMT-09, FMT-04 |
| N3 | A carga de um ruleset apagar ou alterar uma versão anterior | FMT-15 |
| N4 | Um usuário revalidar ou trocar o formato do deck de outro | FMT-21 |

## External behavior

| Behavior relied on | Verified by | Evidence |
| --- | --- | --- |
| Standard Constructed: biblioteca de 60 a 90, cripta de no mínimo 12 | sandbox | 2026-12-27: GET https://www.vekn.net/tournament-rules §6.2 "The library must contain a minimum of sixty cards and a maximum of ninety cards. The crypt must contain a minimum of twelve cards." |
| Cripta de um grupo ou de dois grupos consecutivos | sandbox | 2026-12-27: GET https://www.vekn.net/rulebook "A Methuselah's crypt must be built using vampires from a single group or from two consecutive groups." |
| Banlist V:EKN: 17 cartas nomeadas mais as de ante (Cunctator Motion, High Stakes, Playing for Keeps) | sandbox | 2026-12-27: GET https://www.vekn.net/tournament-rules "Banned List"; os 20 nomes são os 20 registros com `cards.banned` em `vtes_development` |
| A VEKN não publica identificador de versão nem datas de banimento nessa página; o ano vem da coluna `Banned` do CSV VEKN | sandbox | 2026-12-27: mesma página; coluna `Banned` de `vtescrypt.csv`/`vteslib.csv` com anos 1995–2020 |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q1 Formatos | Só V:EKN Standard Constructed; o caso "restrição de formato" do FMT-07 é a cripta com grupos não consecutivos; V5 vira outra feature | V5 exige card pool, sem tabela no design | n |
| Q2 Banlist na classificação de estratégia | `Deck::StrategyClassification` passa a ler a banlist do ruleset do deck | "Fonte canônica única" (issue) | n |
| Q3 Banlist histórica da TWDA | A entrada da banlist guarda o ano do banimento; a TWDA lê o ruleset e mantém a regra "ano do banimento < ano do evento" | Uma fonte só, sem mudar o resultado atual | n |
| Q4 Registro da validação | Gravar em toda escrita de linhas ou de formato; botão "Revalidar" para o dono; visitante vê resultado e aviso sem botão; deck sem registro não mostra aviso | Sem registro separado, a validação nunca fica desatualizada | n |
| Q5 Carta retirada e estratégia | Deck com carta retirada fica inelegível para estratégia | Uma só definição de deck legal | n |
| Q6 Ruleset novo e estratégia gravada | A carga de uma versão nova reclassifica os decks do formato | `strategy_state` é persistido e ficaria velho | n |
| Q7 Avisos não bloqueantes | Só "validação desatualizada" | Nenhuma outra regra pede aviso | n |
| Q8 Identificador de versão | Inteiro sequencial por formato, com data de vigência e URL da fonte; v1 vigente desde 2026-12-27 (data da coleta) | A VEKN não publica versão | n |
| Q9 Seletor de formato com um só formato | Mostrar o seletor no formulário do deck | A issue pede "formato no deck" | n |
| Q10 Divergência CSV × banlist | A importação do catálogo registra aviso na execução quando `cards.banned` e a banlist corrente divergem | design.md:147 da I2 | n |
| Q11 Must never | N1–N4 acima | Falta a confirmação do dono | n |

**Open questions:** Q1, Q2, Q3, Q4, Q5, Q6, Q7, Q8, Q9, Q10, Q11.

## Answers

none - perguntas Q1–Q11 enviadas em 2026-12-27 (msg_daa2bfd460f0). O coordenador parou sem responder e mandou o worker decidir: valem provisoriamente os defaults da tabela acima. Nenhum é resposta do dono, e a spec não está aprovada.

---

## User Stories

### P1: Validar o deck contra o ruleset do formato ⭐ MVP

**User Story**: Como jogador, quero validar meu deck contra o formato escolhido, com banlist e versão das regras, para saber se ele é legal num torneio.

**Why P1**: Toda sugestão de deck das fases seguintes passa por este validador.

**Acceptance Criteria**:

1. **FMT-01** The system SHALL read the crypt minimum, library minimum, library maximum, crypt group span and banned cards from the selected format's ruleset, with none of those values written in application code.
2. **FMT-02** WHEN a deck is validated THEN the system SHALL report one error for a crypt below the ruleset minimum, stating the count and the minimum.
3. **FMT-08** WHEN a deck is validated THEN the system SHALL report one error for a library below the ruleset minimum or above the ruleset maximum, stating the count and the limit.
4. **FMT-09** WHEN a deck holds cards on the ruleset banlist THEN the system SHALL report one error for each banned card, naming it.
5. **FMT-10** WHEN the concrete crypt groups are neither one group nor groups within the ruleset span THEN the system SHALL report one error stating the groups, with `ANY` ignored.
6. **FMT-04** IF a deck or import preview line references a card absent from the catalog or retired THEN the system SHALL report an error naming that card.
7. **FMT-03** WHEN a validation runs THEN the system SHALL return `valid`, the blocking errors, the non-blocking warnings, the ruleset version and the validation time.
8. **FMT-05** WHERE a deck has a format selected the system SHALL validate it against that format's current ruleset.
9. **FMT-11** WHERE no format is selected, including an import preview and the deck list, the system SHALL validate against the current V:EKN Standard Constructed ruleset.
10. **FMT-12** WHEN the deck page, the deck list, the import preview, the strategy classification or the suggestions judge a deck THEN the system SHALL apply the same ruleset.
11. **FMT-13** IF the format has no current ruleset loaded THEN the system SHALL show that the deck could not be validated and SHALL NOT show it as legal.
12. **FMT-07** The validator SHALL produce the expected result for every case of the versioned reference set (minimum and maximum library, minimum crypt, banned card, non-consecutive groups, nonexistent card, retired card, outdated ruleset, valid deck).

**Independent Test**: Rodar o conjunto de referência e comparar cada resultado com o esperado.

---

### P1: Versões do ruleset e formato no deck ⭐ MVP

**User Story**: Como jogador, quero saber com qual versão das regras o deck foi validado, para não confiar numa validação velha.

**Why P1**: A banlist muda com o tempo.

**Acceptance Criteria**:

1. **FMT-14** WHEN the ruleset seed runs again with unchanged files THEN the system SHALL create no new format, ruleset or banlist entry.
2. **FMT-15** WHEN the ruleset seed finds a new version in the files THEN the system SHALL make it current and SHALL keep every previous version unchanged.
3. **FMT-16** WHEN the owner creates or edits a deck THEN the system SHALL offer the format in a select on the deck form and save the choice.
4. **FMT-17** WHEN the owner changes a deck's lines or format THEN the system SHALL record the ruleset version and time of that validation on the deck.
5. **FMT-06** IF the current ruleset of the deck's format is newer than the one recorded on the deck THEN the deck page SHALL show a warning that the validation is outdated.
6. **FMT-18** WHEN the owner uses the filled button "Revalidar" on the deck page THEN the system SHALL record the current ruleset version and time and remove the outdated warning.
7. **FMT-19** WHEN the deck page shows a validation THEN the system SHALL list blocking errors and non-blocking warnings in separate blocks.
8. **FMT-20** WHEN the deck page shows a validation THEN the system SHALL show the format name and ruleset version.
9. **FMT-21** IF a user who does not own the deck requests its revalidation THEN the system SHALL respond not found and change nothing.
10. **FMT-22** WHEN a catalog import leaves `cards.banned` diverging from the current banlist THEN the system SHALL record a warning naming the cards on the import run.

**Independent Test**: Carregar uma versão 2 com uma carta a mais na banlist, abrir o deck, ver o erro e o aviso, revalidar e ver o aviso sumir.

---

## Implicit-requirement dimensions

| Dimension | Coverage |
| --- | --- |
| Input validation & bounds | FMT-04, FMT-16 |
| Failure / partial-failure states | FMT-13 |
| Idempotency / retry / duplicate handling | FMT-14 |
| Auth boundaries & rate limits | FMT-21; rate limit N/A, ação síncrona do dono |
| Concurrency / ordering | FMT-17 usa o lock do deck já existente (`with_lock`) |
| Data lifecycle / expiry | FMT-15 |
| Observability | FMT-22 |
| External-dependency failure | N/A, o ruleset é arquivo do repositório |
| State-transition integrity | FMT-15, FMT-06, FMT-18 |

## Sources

- https://github.com/igoxr/vtes/issues/35 - escopo e critérios de aceite da I2
- `.specs/features/vtes-intelligence/spec.md` - FMT-01..07 e N1
- `.specs/features/vtes-intelligence/design.md` - componentes e tabelas da I2
- https://www.vekn.net/tournament-rules - limites e banlist
- https://www.vekn.net/rulebook - grupos da cripta
