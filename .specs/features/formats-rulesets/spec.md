# I2 formats-rulesets Specification

## Problem Statement

`Deck::Legality` valida cripta, biblioteca e grupos com constantes no código, ignora a banlist e cartas retiradas, e não diz com qual versão das regras validou. A I2 (issue igoxr/vtes#35) põe as regras em um ruleset versionado, com banlist única, erros separados de avisos e formato no deck.

## Goals

- [ ] 100% dos casos do conjunto de referência com o resultado esperado.
- [ ] Nenhum limite de formato nem lista de banidas escrito em código.
- [ ] Uma única banlist, lida por todo consumidor.
- [ ] Um formato novo com os parâmetros suportados entra só com dados.

## Out of Scope

| Feature | Reason |
| --- | --- |
| V5, Restricted, Sealed, Restricted Trade e Drafts (Booster, Table, Mixed) | Uma issue por formato, em `issues-propostas.md`; a I2 entrega a estrutura e o Standard |
| Pool de cartas e parâmetros por número de boosters | Entram nas issues que os usam |
| Multi-deck (§3.1.5) e recursion (§7.2.2) | Regras de torneio e de jogo, não de construção |
| Tela admin de rulesets e banlist | A banlist muda por commit |
| Escrever no GitHub | As issues são propostas para o dono |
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
| A banlist vale para todos os torneios V:EKN, portanto é uma só, comum aos formatos | sandbox | 2026-12-27: Tournament Rules, "The following cards are banned in all V:EKN tournaments"; no catálogo, só as 3 cartas de ante já banidas citam "ante" |
| Formatos: Standard (§6.1) e V5 (§6.4); Restricted (§7.9); Sealed (§7.3), Restricted Trade (§7.4), Booster (§7.6), Table (§7.7) e Mixed Draft (§7.8). §6.1 diz haver um só constructed, mas §6.4 e §7.1 descrevem outros | sandbox | 2026-12-27: GET https://www.vekn.net/tournament-rules |

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Q12 Decomposição por formato | I2 = estrutura genérica + Standard; uma issue-base Limited e uma issue por formato (`issues-propostas.md`) | Sealed e Drafts compartilham a §7.2.1 | n |
| Q13 Fonte da banlist | Arquivo versionado no repositório; a coluna `Banned` do CSV só confere (FMT-22) | Mudança revisada por commit; alternativa: o CSV alimentar a tabela | n |
| Q14 Remover `cards.banned` | Remover na I2, junto com o trait derivado do CSV | Mantida a coluna, a duplicidade continua | n |
| Q15 Carta desbanida e TWDA antiga | A entrada guarda ano do banimento e, se houver, ano da liberação; a TWDA julga banida no intervalo | Hoje não há desbanimento nos dados; a alternativa é só o ano do banimento | n |

**Open questions:** Q12, Q13, Q14, Q15.

## Answers

Decisão do dono de 2026-12-27, repassada pelo coordenador (task_5dd762446d9f).

- Q1 Formatos: "cobrir TODOS os formatos VEKN, não só V:EKN Standard. Estruture a I2 como a estrutura genérica de rulesets mais uma fatia por formato, para que cada formato possa virar uma issue própria e seguirmos item a item. Levante os formatos pelas regras oficiais da VEKN (incluindo o V5 e o pool reduzido) e proponha a decomposição: o que fica na I2 e o que sai em issue/feature por formato. Não escreva no GitHub; entregue a lista proposta de issues para eu levar ao dono." - criteria FMT-30, FMT-07; Out of Scope; Assumptions Q12
- Q2 Banlist: "pense em uma forma de unificar a banlist: deve existir uma única fonte da verdade para banlists. Reavalie cards.banned, a banlist do ruleset e o uso na TWDA e na classificação de estratégia; proponha o desenho (por exemplo, derivar ou migrar cards.banned para o ruleset e eliminar a duplicidade, mantendo a regra do ano para a TWDA) e traga as decisões em aberto como perguntas." - criteria FMT-01, FMT-09, FMT-23, FMT-24, FMT-25, FMT-28, FMT-29; Assumptions Q13, Q14, Q15
- Q3 Ano do banimento na TWDA: "aceita todas as recomendações Q1 a Q11, com duas ressalvas." - criteria FMT-24
- Q4 Registro da validação: "aceita todas as recomendações Q1 a Q11" - criteria FMT-17, FMT-18, FMT-06, FMT-21
- Q5 Carta retirada: "aceita todas as recomendações Q1 a Q11" - criteria FMT-26
- Q6 Ruleset novo: "aceita todas as recomendações Q1 a Q11" - criteria FMT-27
- Q7 Avisos: "aceita todas as recomendações Q1 a Q11" - criteria FMT-03, FMT-06, FMT-19
- Q8 Versão: "aceita todas as recomendações Q1 a Q11" - criteria FMT-03, FMT-15, FMT-20
- Q9 Seletor: "aceita todas as recomendações Q1 a Q11" - criteria FMT-16
- Q10 Divergência do CSV: "aceita todas as recomendações Q1 a Q11" - criteria FMT-22
- Q11 Must never: "aceita todas as recomendações Q1 a Q11" - criteria FMT-13, FMT-09, FMT-04, FMT-15, FMT-21

## Decisões propostas

Entram em `.specs/STATE.md` só após a aprovação; atualizam `design.md:147` e a tabela da I2 do guarda-chuva.

**Banlist única.** Duas cópias hoje: `cards.banned` (ano, vindo do CSV) e o trait `banned` de `card_attributes` (derivado dele, usado no filtro de busca). O design guarda-chuva criaria uma terceira, `banlist_entries` por ruleset.

- `banlists` (versão, data de vigência, URL) e `banlist_entries` (`banlist_id`, `card_id`, `banned_year`, `lifted_year`), carregadas de arquivo versionado.
- `rulesets` aponta para uma versão da banlist; banlist nova gera versão nova dos rulesets que a usam, e o aviso de desatualizada continua valendo.
- Validador e estratégia de deck usam a banlist do ruleset do deck; TWDA, página da carta e filtro usam a corrente.
- `cards.banned` sai; o trait `banned` passa a ser resolvido pela banlist.
- `rulesets.crypt_group_span` aceita vazio (sem limite de grupo), o que cobre a §7.2.1 sem mudar o esquema. Pool e boosters ficam para as issues próprias.

---

## User Stories

### P1: Validar o deck contra o ruleset do formato ⭐ MVP

**User Story**: Como jogador, quero validar meu deck contra o formato escolhido, com banlist e versão das regras, para saber se ele é legal num torneio.

**Why P1**: Toda sugestão de deck das fases seguintes passa por este validador.

**Acceptance Criteria**:

1. **FMT-01** The system SHALL read the crypt minimum, library minimum, library maximum, crypt group span and banned cards from the selected format's ruleset and the banlist it references, with none of those values written in application code.
2. **FMT-02** WHEN a deck is validated THEN the system SHALL report one error for a crypt below the ruleset minimum, stating the count and the minimum.
3. **FMT-08** WHEN a deck is validated THEN the system SHALL report one error for a library below the ruleset minimum or above the ruleset maximum, stating the count and the limit.
4. **FMT-09** WHEN a deck holds cards on the banlist of its ruleset THEN the system SHALL report one error for each banned card, naming it.
5. **FMT-10** WHEN the concrete crypt groups are neither one group nor groups within the ruleset span THEN the system SHALL report one error stating the groups, with `ANY` ignored.
6. **FMT-04** IF a deck or import preview line references a card absent from the catalog or retired THEN the system SHALL report an error naming that card.
7. **FMT-03** WHEN a validation runs THEN the system SHALL return `valid`, the blocking errors, the non-blocking warnings, the ruleset version and the validation time.
8. **FMT-05** WHERE a deck has a format selected the system SHALL validate it against that format's current ruleset.
9. **FMT-11** WHERE a deck has no format selected the system SHALL validate it, its import preview and its line in the deck list against the current V:EKN Standard Constructed ruleset.
10. **FMT-12** WHEN the deck page, the deck list, the import preview, the strategy classification or the suggestions judge a deck THEN the system SHALL apply the same ruleset.
11. **FMT-13** IF the format has no current ruleset loaded THEN the system SHALL show that the deck could not be validated and SHALL NOT show it as legal.
12. **FMT-07** The validator SHALL produce the expected result for every case of the versioned reference set (minimum and maximum library, minimum crypt, banned card, non-consecutive groups as the Standard format restriction, nonexistent card, retired card, outdated ruleset, valid deck).
13. **FMT-30** WHEN a ruleset file declares a new format using only the supported parameters THEN the system SHALL offer and validate that format with no change to application code.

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
10. **FMT-22** WHEN the `Banned` column of an imported catalog CSV diverges from the current banlist THEN the system SHALL record a warning naming the cards on the import run.

11. **FMT-27** WHEN the seed makes a new ruleset version current THEN the system SHALL reclassify the strategy of that format's decks.

**Independent Test**: Carregar uma versão 2 com uma carta a mais na banlist, abrir o deck, ver o erro e o aviso, revalidar e ver o aviso sumir.

---

### P1: Uma única banlist ⭐ MVP

**User Story**: Como jogador, quero que toda tela e classificação concordem sobre o que está banido.

**Why P1**: O dono exige uma única fonte da verdade.

**Acceptance Criteria**:

1. **FMT-23** WHEN the system classifies a deck's strategy THEN it SHALL mark as ineligible a deck with a card on the banlist of its ruleset.
2. **FMT-24** WHEN the system classifies a TWDA deck THEN it SHALL treat a card as banned only if its banlist ban year is earlier than the event year and it was not lifted by that year.
3. **FMT-25** WHEN the card page or the banned trait filter shows a ban THEN the system SHALL read it from the current banlist.
4. **FMT-26** WHEN a deck holds a retired card THEN the system SHALL mark it as ineligible for strategy classification.
5. **FMT-28** IF no banlist is loaded THEN the system SHALL fail the TWDA import and the strategy classification with an explicit error.
6. **FMT-29** The system SHALL persist card bans only in the banlist tables.

**Independent Test**: Banir uma carta só no arquivo da banlist e ver validador, estratégia, TWDA, página da carta e filtro mudarem juntos.

---

## Implicit-requirement dimensions

| Dimension | Coverage |
| --- | --- |
| Input validation & bounds | FMT-04, FMT-16 |
| Failure / partial-failure states | FMT-13, FMT-28 |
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
- https://www.vekn.net/tournament-rules - formatos, limites e banlist
- `issues-propostas.md` - decomposição por formato
- https://www.vekn.net/rulebook - grupos da cripta
