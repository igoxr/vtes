# Strategy User Decks Specification (C: decks do usuário)

**Approved**: 2026-12-19 - user: "Aprovo as specs"

Feature C de três, na mesma branch e em sequência, depois de **A** `strategy-categories` e **B** `strategy-admin`. IDs da spec aprovada em 2026-12-19, sem renumeração; cada ID vive em uma só feature. Design comum: `.specs/features/strategy-categories/design.md` (seções "Deck::StrategyClassification", "Strategy::Correction", "Leitura da categoria efetiva", "Controllers e rotas", "Must never" N10 e N12).

## Problem Statement

Decks do usuário precisam da mesma categoria de estratégia dos decks TWDA, calculada pelo classificador da feature A com a configuração vigente, apenas quando o deck é completo, legal e sem carta banida, com correção auditada pelo dono.

## Goals

- [ ] Classificar o deck do usuário em toda gravação de linhas e pelo botão "Identificar estratégia".
- [ ] Permitir ao dono corrigir e remover a correção, com auditoria, só em deck elegível.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Classificador, seed, importação, lista, filtro e correção TWDA | Feature A `strategy-categories`, por resposta "3 features". |
| CRUD administrativo da parametrização | Feature B `strategy-admin`, por resposta "3 features". |
| Filtro por categoria na lista de decks do usuário | Q22 "Só no detalhe". |
| Layout refinements, My Profile, card images | Explicitly deferred to a future demand. |

---

## Must never

| # | Must never | Criterion |
| --- | --- | --- |
| N10 | A structurally illegal or currently banned user deck must not be automatically classified. | STRAT-25, STRAT-27 |
| N12 | Anyone other than the deck owner must not create, change or remove a user-deck category correction (partição da N5 aprovada, que na spec original cobria as duas correções). | STRAT-32 |

## External behavior

None - catálogo local e configuração local.

## Assumptions & Open Questions

**Open questions:** none - P5 e P7 respondidos abaixo.

## Answers

- Q: "Quais decks: "TWDA e do usuário" — deck do usuário classifica ao salvar/importar e pelo botão; TWDA ao importar e pelo botão." - criteria STRAT-25, STRAT-27, STRAT-28
- Q: "Reclassificação: "Recalcular sempre" — todo import/salvamento recalcula (correção manual preservada); isso prevalece sobre o "se ainda não estiver definida" do pedido." - criteria STRAT-27, STRAT-28
- Q21/Q26: "Dono do deck" — Dono corrige/remove; auditado como nos decks TWDA. - criteria STRAT-32
- Q22: "Só no detalhe" — Exibe no detalhe do deck, sem filtro. - criteria STRAT-30
- Q25: "No próximo salvar" — Classificam ao salvar/importar ou pelo botão. - criteria STRAT-25, STRAT-27, STRAT-28
- Q27: "Só deck completo" — Classifica apenas decks válidos/completos. - criteria STRAT-25, STRAT-27, STRAT-28
- Q28: "Ocultar ambas" — Limpa a automática e suspende a correção manual até o deck voltar a ser válido. - criteria STRAT-27, STRAT-32
- Q29: "Limpar e mostrar" — Apaga a categoria e lista os problemas. (consistente com Q28: apaga a automática e a manual fica suspensa; escreva assim no critério) - criteria STRAT-28, STRAT-32
- Q30: "Não" (decks com carta banida não são classificados) - criteria STRAT-25
- Q32: "Não" — cards.banned guarda só o ano; exclui apenas se o ano do evento for posterior ao do banimento. Decks do usuário usam a lista atual (qualquer cards.banned não vazio, em cripta ou library). - criteria STRAT-25
- Divisão (feature grande demais para uma janela): "3 features" — A: TWDA de ponta a ponta (S1–S6); B: CRUD admin (S7–S8); C: decks do usuário (S9–S10); mesma branch, em sequência. - criteria STRAT-25, STRAT-27, STRAT-28, STRAT-30, STRAT-31, STRAT-32
- P5 (mensagem do deck legal com carta banida) -> "Lista as cartas" ("Cartas banidas: <nomes>"). - criteria STRAT-28
- P7 (dono corrige deck inelegível) -> primeiro "Sim"; confrontado com a Q28, a resposta final é "Não permitir" — só corrige deck elegível; Q28 mantida. - criteria STRAT-32

## User Stories

### P1: Categoria de estratégia no deck do usuário

**User Story**: As a deck owner, I want my complete decks classified with the same rule as the TWDA so that I can compare my deck's strategy.

**Acceptance Criteria**:

1. **STRAT-25** WHEN the system classifies a user-owned deck THEN it SHALL classify only if `Deck::Legality#legal?` is true: crypt has at least 12 cards; library has 60–90 cards inclusive; and distinct concrete crypt groups are either zero/one group or exactly two consecutive group numbers, with blank and `ANY` groups excluded. It SHALL also require that no card in either crypt or library has a nonempty `cards.banned` value, regardless of year. It SHALL then evaluate current lines against active rules with the feature A classifier, using all library copies as denominator and resolved crypt/library evidence for signatures. Otherwise the deck is ineligible for automatic classification.
2. **STRAT-27** WHEN the deck owner saves or confirms a text import THEN the system SHALL recompute the automatic category using the active configuration after card lines are persisted only when the resulting deck satisfies STRAT-25; otherwise it SHALL clear the automatic category and hide the effective category while suspending, but retaining, any manual correction. When the deck again satisfies STRAT-25, the system SHALL recompute its automatic category and resume any retained manual correction. Every path that writes user-deck card lines SHALL do this: adding a card, changing a quantity, removing a line, confirming a text import and copying a TWDA deck.
3. **STRAT-28** WHEN the owner presses “Identificar estratégia” on a user-owned deck THEN the system SHALL recompute and persist its automatic category if the deck satisfies STRAT-25; if it does not, the system SHALL clear the automatic category, suspend any retained manual correction, hide the effective category, and show the `Deck::Legality` violations and, when any card is banned, the pt-BR message “Cartas banidas: <nomes>”. Non-owner access SHALL follow the existing not-found behavior.
4. **STRAT-30** WHEN a user-owned deck detail displays a category THEN the system SHALL display it separately from any archetype, only on the detail, with no category filter on the deck list. Readers SHALL match the existing `Deck#show` visibility rule: the owner may read any own deck, and any viewer including a visitor may read a public deck. A deck never classified since this feature shipped SHALL show no category and offer the owner the “Identificar estratégia” action. (The TWDA detail and list parts of the approved STRAT-30 are covered by STRAT-04 and STRAT-06 in feature A.)
5. **STRAT-31** WHEN a user-deck text import or direct card-line save succeeds THEN the system SHALL classify within the same transaction as the card-line write, after the lines are persisted; if classification fails, it SHALL roll back the card-line write and the category update together.
6. **STRAT-32** WHEN the owner manually changes or removes a user-deck category correction THEN the system SHALL allow only that deck owner and only while the deck satisfies STRAT-25 (otherwise HTTP 422 with the violations and nothing written), preserve audit fields equivalent to STRAT-11 (deck ID in place of the external ID), retain the correction while the deck remains eligible, and restore the current automatic category when the correction is removed. If the deck becomes ineligible under STRAT-25, its manual correction SHALL be suspended and hidden; it SHALL resume only when the deck is eligible again.

**Independent Test**: Montar um deck legal de Bleed pela página da carta e pela importação de texto; conferir a categoria no detalhe, tornar o deck ilegal, ver a categoria e a correção ocultas, e torná-lo legal de novo.

## Sources

- `.specs/features/strategy-categories/spec.md` e `design.md` — classificador e correção (feature A).
- `app/models/deck/legality.rb`, `app/models/deck.rb`, `app/models/deck_card.rb`, `app/controllers/deck_cards_controller.rb`, `app/controllers/deck_imports_controller.rb`, `app/models/twda/deck_copy.rb` — caminhos que escrevem linhas.
