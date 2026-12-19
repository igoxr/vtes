# TWDA Strategy Categories Specification

**Approved**: 2026-12-19 - user: "Aprovo"

## Problem Statement

Decks TWDA e decks do usuário precisam de uma categoria estratégica determinística. Administradores devem parametrizar estratégias e regras em uma tabela administrativa, e a mesma configuração deve orientar a classificação nos eventos de importação, salvamento e ação explícita de identificação. A categoria continuará separada do arquétipo TWDA existente e alimentará análises futuras de VtES Intelligence.

## Goals

- [ ] Configurar estratégias e regras completas por CRUD administrativo e usar a configuração vigente para classificar decks TWDA e decks do usuário.
- [ ] Expose the category alongside the existing TWDA archetype without silently changing existing archetype identity or filter behavior.
- [ ] Make the category available to later deck analysis and meta comparison.
- [ ] Let admins persistently correct a computed category and inspect an audit trail of corrections.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Layout refinements | Explicitly deferred to a future demand. |
| My Profile screen changes | Explicitly deferred to a future demand. |
| Card images | Explicitly deferred to a future demand. |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N1 | A strategy category change must not alter the existing clan-and-discipline archetype label or its current exact-match filter contract. | STRAT-04 |
| N2 | A deck with unresolved, insufficient or applicable banned-card evidence must not be presented as automatically classified without the configured fallback rule. | STRAT-02, STRAT-25, STRAT-33 |
| N3 | Reimporting the same TWDA data must not create duplicate or conflicting strategy classifications. | STRAT-05 |
| N4 | A successful reimport must not silently erase a persisted admin correction. | STRAT-09 |
| N5 | A user without the admin role must not create, change or remove a manual category correction. | STRAT-13 |
| N6 | A fixed 60-copy minimum must not exclude a complete 59-card TWDA library list from automatic classification. | STRAT-02 |
| N7 | A rejected or rolled-back import must not partially replace published classifications, corrections or audit history. | STRAT-22 |
| N8 | Changing a parameter must not silently reclassify stored decks outside an explicit classify, save or import event. | STRAT-24 |
| N9 | A non-admin must not change strategy definitions or parameters. | STRAT-23, STRAT-26 |
| N10 | A structurally illegal or currently banned user deck must not be automatically classified. | STRAT-25, STRAT-27, STRAT-33 |
| N11 | A TWDA category correction must not be written by anyone except an admin. | STRAT-29 |

## External behavior

None - classification uses the local card catalog and imported TWDA data; the Codex is used as a taxonomy/reference for this specification, not queried at runtime.

## Assumptions & Open Questions

Q10–Q32 foram respondidas; os valores aprovados compõem o seed idempotente e as regras de validade e banimento estão definidas.

**Open questions:** none - all decisions are resolved in the answers below and acceptance criteria.


## Answers

- Pedido de ampliação (verbatim): "Crie uma tabela de parametrização para configurar os parâmetros de configuração de cada estratégia. Um CRUD administrativo, que deve ser utilizando durante a classificação da estratégia, ao pressionar a ação para identificar no deck, ou ao importar/salvar se ainda não estiver definida." - criteria STRAT-01..03, STRAT-15..21, STRAT-23..31
- Q: "Quais decks: "TWDA e do usuário" — deck do usuário classifica ao salvar/importar e pelo botão; TWDA ao importar e pelo botão." - criteria STRAT-25, STRAT-27..29
- Q: "Reclassificação: "Recalcular sempre" — todo import/salvamento recalcula (correção manual preservada); isso prevalece sobre o "se ainda não estiver definida" do pedido." - criteria STRAT-24..29
- Q: "Parâmetros: "Regra completa" — sinais (tipo de carta ou texto), peso, limiar, mínimo de pontos, ordem de desempate, ativo/inativo; margem do Toolbox, cobertura e assinaturas de Combo (substitui o arquivo versionado da Q17)." - criteria STRAT-01..03, STRAT-15..21, STRAT-23, STRAT-26
- Q: "Estratégias: "Criar e desativar" — CRUD completo; estratégia em uso é desativada em vez de excluída." - criteria STRAT-23, STRAT-26
- Q21/Q26: "Dono do deck" — Dono corrige/remove; auditado como nos decks TWDA. - criteria STRAT-25, STRAT-26, STRAT-32
- Q22: "Só no detalhe" — Exibe no detalhe do deck, sem filtro. - criteria STRAT-30
- Q23: "Admin" — Só admin grava no deck TWDA. - criteria STRAT-29
- Q24: "Próxima importação" — Ou deck a deck pelo botão. - criteria STRAT-24, STRAT-29
- Q25: "No próximo salvar" — Classificam ao salvar/importar ou pelo botão. - criteria STRAT-25, STRAT-27..28
- Q27: "Só deck completo" — Classifica apenas decks válidos/completos. - criteria STRAT-25, STRAT-27..28
- Q28: "Ocultar ambas" — Limpa a automática e suspende a correção manual até o deck voltar a ser válido. - criteria STRAT-27, STRAT-32
- Q29: "Limpar e mostrar" — Apaga a categoria e lista os problemas. (consistente com Q28: apaga a automática e a manual fica suspensa; escreva assim no critério) - criteria STRAT-28, STRAT-32
- Q30: "Não" (decks com carta banida não são classificados) - criteria STRAT-25, STRAT-33
- Q31 (vale para TWDA?): "TWDA pela data" — Só exclui se a carta já era banida na data do evento. - criteria STRAT-29, STRAT-33
- Q32: "Não" — cards.banned guarda só o ano; exclui apenas se o ano do evento for posterior ao do banimento. Decks do usuário usam a lista atual (qualquer cards.banned não vazio, em cripta ou library). - criteria STRAT-25, STRAT-29, STRAT-33
- Q10 regra: "Texto + tipo (Recommended)" — Pontua texto (+bleed, +vote, +intercept) e tipo das cartas da library, com limiar. Reproduzível; limiares são escolha nossa. (A pergunta avisou: "os números exatos voltam para sua aprovação".) - criteria STRAT-01, STRAT-02, STRAT-03
- Q11: "Uma + Toolbox (Recommended)" - criteria STRAT-03
- Q12: "Lista curada" — Cartas-chave de combo definem a categoria; exige manutenção. - criteria STRAT-15, STRAT-16, STRAT-17, STRAT-18, STRAT-19, STRAT-20, STRAT-21
- Q13: "Campo separado (Recommended)" — coluna e filtro próprios na listagem e no detalhe; rótulo atual intacto. - criteria STRAT-04, STRAT-06
- Q14: "Toda importação (Recommended)" - criteria STRAT-05, STRAT-08
- Q15: "Sim, persistente" — correção manual do admin sobrevive a reimportações; exige tela admin e auditoria. - criteria STRAT-09, STRAT-10, STRAT-11, STRAT-12, STRAT-13, STRAT-14
- Q16: "Limiar mais alto" — "0,20 / 10 pontos / cobertura 90%: 125 sem estratégia." Demais itens da regra como apresentados (sinais, Toolbox até 1,25×, empate Vote, Bleed, Wall, Rush). - criteria STRAT-01, STRAT-02, STRAT-03, STRAT-08
- Q17: "5 + Spirit Marionette" — "Acrescenta Spirit Marionette + Heidelberg Castle: 117 decks (2,5%); o Codex é ambíguo sobre ela." (arquivo versionado no repo; Combo vence os pontos) - criteria STRAT-15, STRAT-16, STRAT-17, STRAT-18, STRAT-19, STRAT-20, STRAT-21
- Q18: "No detalhe (Recommended)" — "Admin corrige/remove na página do deck; audita quem, quando, valores; mantém se o deck sai e volta; público vê selo \"corrigida\", sem nome." - criteria STRAT-09, STRAT-10, STRAT-11, STRAT-12, STRAT-13, STRAT-14
- Q19: "Sim (Recommended)" — "Opção \"Sem estratégia definida\"; sem parâmetro = todos." - criteria STRAT-06
- Q20: "Em inglês (Recommended)" — "Bleed, Vote, Wall, Toolbox, Rush, Combo (jargão do jogo); só \"Sem estratégia definida\" em português." - criteria STRAT-06

## User Stories

### P1: Classify TWDA strategy ⭐ MVP

**User Story**: As a VtES player, I want TWDA decks assigned a strategy category so that I can distinguish how each winning deck applies pressure or controls the table.

**Why P1**: Demand C is a prerequisite for I6's deck analysis (DIQ-08) and I7's archetype meta comparison (META-02).

**Acceptance Criteria**:

1. **STRAT-01** WHEN the classifier evaluates a deck THEN it SHALL load active strategy records and their persisted rule parameters for that classification operation; rules SHALL represent text or card-type signals, each signal's weight, per-strategy threshold and minimum points, deterministic tie-break order, Toolbox margin, minimum resolved-library coverage, and Combo signatures including card IDs, minimum quantities, and crypt requirements. Seed signals SHALL be: Bleed text regex `bleed` (+1); Vote type substring `political action` (+1) and text regex `referendum` (+1); Wall text regex `intercept` (+1) and type substring `reaction` (+1); Rush type substring `combat` (+1) and text regex `enter combat|rush` (+1). Text matching SHALL use case-insensitive Ruby-compatible regex substring semantics (`i` flag), with no implicit anchors or word boundaries; card type matching SHALL be case-insensitive substring matching. Each matching signal contributes its configured weight per copy; repeated copies count individually.
2. **STRAT-02** WHEN the classifier calculates automatic categories THEN it SHALL divide each strategy's integer weighted points by all library copies including unresolved copies, require that strategy's configured minimum points and ratio threshold, and return “Sem estratégia definida” if no active named strategy qualifies, library total is zero, or resolved-library coverage is below configured coverage; it SHALL NOT apply a hard-coded 60-copy floor. Seed values SHALL be minimum points 10 and ratio threshold 0.20 for Bleed, Vote, Wall and Rush, and resolved coverage 0.90. A Combo signature match SHALL bypass score and coverage thresholds.
3. **STRAT-03** WHEN multiple active score strategies qualify THEN the system SHALL select the highest points; exact ties SHALL follow the configured order, seeded Vote, Bleed, Wall, Rush. A non-tied leading score SHALL become Toolbox when the second-best score exists and `top_points <= second_points * 1.25`; this margin SHALL be configurable. Combo signatures take precedence over score categories, and Toolbox SHALL be disabled when inactive.
4. **STRAT-04** WHEN the strategy category is stored or displayed THEN the system SHALL preserve the existing clan-and-discipline archetype label and its exact-match filter behavior.
5. **STRAT-05** WHEN the same TWDA data and catalog are imported again THEN the system SHALL produce the same automatic category state for every deck and SHALL NOT create duplicate correction or audit records.
6. **STRAT-06** WHEN a user views or filters the TWDA list or deck detail THEN the system SHALL show the strategy category separately from the existing archetype; `strategy=none` SHALL select decks whose effective category is empty, while an absent strategy parameter SHALL apply no strategy filter. The available public labels SHALL be Bleed, Vote, Wall, Toolbox, Rush, Combo and “Sem estratégia definida”.
7. **STRAT-07** WHEN later deck-analysis or meta-analysis code reads a TWDA archetype THEN the system SHALL expose the effective strategy category separately from the clan-and-discipline archetype.
8. **STRAT-08** WHEN a successful full TWDA import completes THEN the system SHALL recompute the automatic category for every deck in the imported source, including existing deck identities, from the current catalog; existing stored decks receive the new value on the next successful full import.
9. **STRAT-09** WHEN an admin correction is active and a successful TWDA import recomputes the deck THEN the system SHALL retain the correction as the effective category while refreshing the automatic category.
10. **STRAT-10** WHEN an admin views a TWDA deck detail THEN the system SHALL allow the admin to select any named strategy category or “Sem estratégia definida” as the effective manual correction and to remove the correction; removing it SHALL restore the latest automatic value. The persisted correction-presence state SHALL distinguish “no correction” from an explicit correction to “Sem estratégia definida”.
11. **STRAT-11** WHEN an admin creates, changes or removes a correction THEN the system SHALL append an audit record with the actor user ID, deck external ID, timestamp, action, prior automatic value, prior effective value and resulting effective value.
12. **STRAT-12** WHEN a corrected deck leaves the imported TWDA source and later returns with the same external ID THEN the system SHALL retain and reapply its correction and audit history.
13. **STRAT-13** IF a user without the admin role attempts to create, change or remove a correction THEN the system SHALL deny the operation without changing category or audit history; unauthenticated requests SHALL follow the existing sign-in flow and authenticated non-admin requests SHALL return HTTP 404.
14. **STRAT-14** WHEN a non-admin views a deck with an active correction THEN the system SHALL show the effective category and the pt-BR badge “corrigida” without exposing the admin's name or audit details.
15. **STRAT-15** WHEN an active Combo rule signature matches THEN the system SHALL assign that rule’s configured strategy before score thresholds and coverage; the six user-approved Combo signatures and their full requirements below SHALL be installed as idempotent seed records in the strategy-parameter table, not kept only in a repository file.
16. **STRAT-16** WHEN a deck contains at least one copy of Chameleon (VEKN ID 100320) and at least one resolved crypt vampire whose catalog title attribute is `baron` THEN the system SHALL match the Chameleon Combo signature; its signature, required card IDs, minimum quantities and crypt conditions SHALL be persisted as editable parameter-table fields initialized with the user-approved seed values.
17. **STRAT-17** WHEN a deck contains at least one copy of Baltimore Purge (100128) and at least one resolved crypt vampire THEN the system SHALL match the Baltimore Purge Combo signature; its signature, required card IDs, minimum quantities and crypt conditions SHALL be persisted as editable parameter-table fields initialized with the user-approved seed values.
18. **STRAT-18** WHEN a deck contains at least one Call the Great Beast (100280) and at least one resolved Nergal (crypt ID 201048 or 201049) THEN the system SHALL match the Nergal Beast Combo signature; its signature, required card IDs, minimum quantities and crypt conditions SHALL be persisted as editable parameter-table fields initialized with the user-approved seed values.
19. **STRAT-19** WHEN a deck contains at least one each of Call the Great Beast (100280), Magic of the Smith (101143), Soul Gem of Etrius (101832), Truth of a Thousand Lies (102044), and any one capacity-increasing Master: Discipline card that Cybele can legally receive (100114 Auspex, 100312 Celerity, 100342 Chimerstry, 100521 Dementation, 100572 Dominate, 100774 Fortitude, 101267 Necromancy, 101312 Obtenebration, 101424 Potence, 101498 Protean, 101534 Quietus, 102116 Vicissitude or 102277 Oblivion), plus at least one resolved Cybele (crypt ID 200305), THEN the system SHALL match the Cybelotron Combo signature; its signature, required card IDs, minimum quantities and crypt conditions SHALL be persisted as editable parameter-table fields initialized with the user-approved seed values.
20. **STRAT-20** WHEN a deck contains at least one Madness Network (101139), at least one Reversal of Fortunes (101629), and at least one resolved Malkavian crypt vampire THEN the seeded Combo signature SHALL match; these IDs and minimum quantities SHALL be persisted as configurable rule data.
21. **STRAT-21** WHEN a deck contains at least one Spirit Marionette (101848), at least one Heidelberg Castle, Germany (100908), and at least one resolved crypt vampire with Dominate (`dom`) or Obeah (`obe`) THEN the seeded Combo signature SHALL match; these IDs and minimum quantities SHALL be persisted as configurable rule data.

22. **STRAT-22** WHEN an import fails validation or rolls back THEN the system SHALL preserve the previously stored automatic category, manual correction and audit history.
23. **STRAT-23** WHEN an admin opens the strategy configuration THEN the system SHALL provide create, read, update and deactivate operations for strategies and their complete rule parameters; a strategy referenced by classifications or rules in use SHALL be deactivated and not physically deleted. The initial seed SHALL idempotently create Bleed, Vote, Wall, Toolbox, Rush and Combo and the Q16/Q17 approved parameters/signatures without duplicating or overwriting subsequent admin edits.
24. **STRAT-24** WHEN an admin changes strategy parameters or active state THEN the system SHALL apply them to future classify/save/import actions only; stored decks SHALL not be reprocessed solely because configuration changed.
25. **STRAT-25** WHEN the system classifies a user-owned deck THEN it SHALL classify only if `Deck::Legality#legal?` is true: crypt has at least 12 cards; library has 60–90 cards inclusive; and distinct concrete crypt groups are either zero/one group or exactly two consecutive group numbers, with blank and `ANY` groups excluded. It SHALL also require that no card in either crypt or library has a nonempty `cards.banned` value. It SHALL then evaluate current lines against active rules, using all library copies as denominator and resolved crypt/library evidence for signatures. Otherwise the deck is ineligible for automatic classification.
26. **STRAT-26** WHEN an admin creates or edits a strategy or rule THEN the system SHALL validate required names, unique strategy identity, supported strategy kind, nonnegative integer weights/points/quantities, ratios and margins within 0..1, valid regex syntax, resolvable card IDs of the required kind, and a deterministic tie-break order without duplicate positions; invalid submissions SHALL be rejected atomically with field errors. Create/update/deactivate operations SHALL append audit records with actor ID, timestamp, operation, and before/after values.
27. **STRAT-27** WHEN the deck owner saves or confirms a text import THEN the system SHALL recompute the automatic category using the active configuration after card lines are persisted only when the resulting deck satisfies STRAT-25; otherwise it SHALL clear the automatic category and hide the effective category while suspending, but retaining, any manual correction. When the deck again satisfies STRAT-25, the system SHALL recompute its automatic category and resume any retained manual correction.
28. **STRAT-28** WHEN the owner presses “Identificar estratégia” on a user-owned deck THEN the system SHALL recompute and persist its automatic category if the deck satisfies STRAT-25; if it does not, the system SHALL clear the automatic category, suspend any retained manual correction, hide the effective category, and show the `Deck::Legality` violations. Non-owner access SHALL follow the existing not-found behavior.
29. **STRAT-29** WHEN a TWDA import completes successfully THEN the system SHALL recompute automatic categories for imported TWDA decks using active configuration while preserving manual corrections; the deck-detail “Identificar estratégia” action SHALL be available only to an admin. A failed/rolled-back import SHALL preserve prior category and audit state. Changed parameters apply to existing TWDA decks on the next full import or an admin-triggered deck-by-deck action.
30. **STRAT-30** WHEN a deck detail displays a category THEN the system SHALL display it separately from the existing TWDA archetype; for user-owned decks it SHALL appear only on the detail and SHALL have no category filter. Readers SHALL match the existing `Deck#show` visibility rule: the owner may read any own deck, and any viewer including a visitor may read a public deck. The TWDA list SHALL filter by named category and “Sem estratégia definida”, with no filter selecting all.
31. **STRAT-31** WHEN a user-deck text import or direct card-line save succeeds THEN the system SHALL classify within the same transaction as the card-line write, after the lines are persisted; if classification fails, it SHALL roll back the card-line write and the category update together.
32. **STRAT-32** WHEN the owner manually changes or removes a user-deck category correction THEN the system SHALL allow only that deck owner, preserve audit fields equivalent to STRAT-11, retain the correction while the deck remains eligible, and restore the current automatic category when correction is removed. If the deck becomes ineligible under STRAT-25, its manual correction SHALL be suspended and hidden; it SHALL resume only when the deck is eligible again.
33. **STRAT-33** WHEN a TWDA deck is classified THEN the system SHALL first compare the `banned` year on every crypt and library card with the year of the event date; if any card's banned year is earlier than the event year, its automatic category SHALL be “Sem estratégia definida” regardless of Combo signature or score. A TWDA admin correction remains the effective category despite this automatic exclusion. A card banned in the same event year SHALL NOT trigger exclusion because `cards.banned` stores only a year. User-owned decks instead SHALL be ineligible under STRAT-25 for any card with a nonempty banned value, regardless of year. The catalog value is the source CSV `Banned` field, persisted as a year string in `cards.banned`.

## Measured Snapshot Results

The initial strategy-parameter seed uses the final rule and signatures below. The rule was evaluated on all 4,736 snapshot decks using `card.text`, `card.card_type`, `cards.banned`, crypt clans/titles/disciplines and card IDs from the local `vtes_development` catalog. The source CSV field is named `Banned`; `Catalog::DatasetBuilder` stores it as `cards.banned`, a nullable string containing a year (observed values include `1995`, `2005`, `2008`, `2016`, `2020`). Exclusion compares integer event year strictly greater than this banned year; same-year events are not excluded. No snapshot deck matched that condition, so excluded = 0 and all 4,736 were included. Final distribution after the ban rule: Bleed 1,011; Vote 749; Wall 1,140; Toolbox 853 (18.0%); Rush 754; Combo 112 (2.4%); Sem estratégia definida 117 (2.5%). The 117 without a category comprise 99 decks below the score threshold and 18 below the 10-point minimum; none fail coverage. The seeded Combo signature matches respectively Chameleon 17, Baltimore Purge 21, Nergal Beast 25, Cybelotron 8, Madness Reversal 3 and Spirit Marionette + Heidelberg Castle 42 decks; they overlap, with 112 decks in their union. The answer's 117-deck estimate preceded the complete crypt requirements: Chameleon requires a resolved Baron (17 of its 22 candidate lists qualify), and Cybelotron requires a capacity-increasing Master: Discipline card usable by Cybele. After these catalog-verified requirements, the union is 112. The three complete 59/59-library decks remain classified (Vote, Rush and Bleed); no absolute 60-copy floor is applied.

**Independent Test**: Import a TWDA fixture with known library evidence and verify the resulting category, ambiguity outcome, display/filter behavior and idempotent reimport against the approved rule.

---

## Risks

- `cards.banned` tem resolução apenas anual; a regra TWDA deliberadamente não distingue eventos ocorridos antes e depois do dia exato do banimento dentro do mesmo ano.
- Decks TWDA com cartas banidas após o ano do evento mantêm eventual correção manual efetiva, embora a categoria automática seja “Sem estratégia definida”.
- A classificação no salvamento precisa acompanhar gravações diretas de carta e importação de texto para que nenhuma dessas rotas deixe categoria desatualizada.

## Sources

- `.specs/features/usability-adjustments/context.md` — Item 4 e perguntas UA-Q10–UA-Q13; escopo da demanda C e pesquisa de tags vtesdecks.
- `app/models/catalog/dataset_builder.rb`, `db/schema.rb`, `test/fixtures/files/vekn/vtescrypt.csv` e `test/fixtures/files/vekn/vteslib.csv` — `Banned` é importado em `cards.banned` como texto anual (CSV e banco dev conferidos); `app/models/deck/legality.rb` — regras estruturais de completude.
- `/tmp/claude-1831212669/s/190424297085/scratchpad/dl2/twda.json` — snapshot KRCG com 4.736 decks, parseado como dados JSON; o catálogo local de tipos/textos foi lido de `vtes_development` somente por SELECT.
- `.specs/features/twda-ingest/spec.md` — TWDA-19/20: arquétipo atual por clã dominante e disciplinas da cripta.
- `.specs/features/vtes-intelligence/roadmap-proposto.md` — demanda C como pré-requisito de I6.
- `.specs/features/vtes-intelligence/spec.md` — DIQ-08 requer categoria em análise de deck; META-02 requer comparação de arquétipos por ano.
- `.specs/features/vtes-intelligence/design.md` — I6/I7 leem a categoria de estratégia de C.
- `.specs/features/vtes-intelligence/gap-map.md` — modelo atual de arquétipo e limite de escopo da demanda C.
- `app/models/twda/archetype.rb`, `app/models/twda/importer.rb`, `app/models/twda/deck_search.rb`, `app/views/twda_decks/index.html.erb`, `app/views/twda_decks/show.html.erb`, `db/schema.rb` — comportamento e persistência existentes.
- `test/models/twda/archetype_test.rb`, `test/fixtures/files/twda_sample.json` — regras de arquétipo existentes e fixture TWDA local.
- [Codex of the Damned — Archetype Categories](https://codex-of-the-damned.org/en/strategy/archetype-categories.html) — definições e exemplos qualitativos de Bleed, Vote, Wall, Toolbox, Rush e Combo; consultado em 2026-12-19. Não publica limiares numéricos nem uma regra automática computável.
- [Codex — Spirit Marionette](https://codex-of-the-damned.org/en/archetypes/archive/spirit-marionette.html), [Cybelotron](https://codex-of-the-damned.org/en/archetypes/archive/cybelotron.html) e [Madness Reversal](https://codex-of-the-damned.org/en/archetypes/archive/madness-reversal.html) — peças nomeadas das assinaturas candidatas; o artigo Spirit Marionette descreve a lista como Toolbox, divergindo da categoria geral.
- [vtesdecks — deck archetypes](https://www.vtesdecks.com/) — referência citada na pesquisa local para tags contáveis; nesta rodada não foi possível confirmar fonte e licença diretamente.
