# Player Style Specification

**Status:** Specify + discuss draft. Product defaults are assumed from `context.md` (Q1–Q4); pending user review.

## Problem Statement

F5 orders card suggestions from TWDA co-occurrence and synergy for the deck currently being edited. It does not account for patterns across the owner's other decks. F6 derives a compact profile from that owner's current decks, shows it to the owner, and uses it as an optional, explainable adjustment to F5 ranking.

## Goals

- [ ] Calculate and display a reproducible profile from the owner's current decks, without persisting derived profile data.
- [ ] Allow the owner to disable profile weighting and explain how it affects suggestion ranking.
- [ ] Preserve F5's evidence and access boundaries while profile weighting only changes suggestion order.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Persisted or periodically refreshed player profiles | The profile is calculated on demand, following F5 D6-A; no derived table or refresh job is required. |
| Editing, importing, sharing, or publishing profiles | F6 only derives and displays a read-only profile to its owner. |
| Machine learning, external data, or profiles inferred from TWDA decks | The profile reflects only the authenticated owner's current decks. |
| Automatic deck edits or suggestions outside F5 | The feature reorders F5 suggestions; adding cards remains an explicit owner action. |
| Fixes for F5 verifier gaps G-01..G-07 | They are existing low-severity F5 follow-ups and are not required to deliver F6. |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Profile dimensions (Q1) | Assumido: Q1-A — show copy-weighted distributions of crypt clans, library card types and library discipline requirements, plus average crypt capacity and section sizes. | Reuses current catalog relations and `Deck::Statistics`; these dimensions are explainable and cover a compact, useful profile. | n — recommended default in context.md |
| Aggregation across owned decks (Q2) | Assumido: Q2-A — combine card copies from all of the owner's current decks before calculating distributions; each copy has equal weight. | Mirrors deck statistics and avoids giving a tiny deck the same influence as a full deck. | n — recommended default in context.md |
| Affinity and ranking (Q3) | Assumido: Q3-A — map candidate affinity to a factor from 0.75 to 1.25, multiply F5 support by that factor for ordering, preserve displayed support/frequency/pair, and use neutral factor 1.0 when no comparable profile dimension exists. | Bounded adjustment keeps F5 evidence visible and relevant while making the impact auditable. | n — recommended default in context.md |
| Weighting control and profile placement (Q4) | Assumido: Q4-A — show the profile on the owner's deck page and provide a checked-by-default “priorizar meu estilo” control in the F5 suggestions panel, with a short explanation and effective factor per suggestion. | Keeps profile context near the feature it affects and makes weighting reversible at the point of use. | n — recommended default in context.md |
| Empty profile | An owner with no usable cards sees an explicit empty state; weighting contributes the neutral factor. | Empty decks and incomplete decks are valid during editing; no fallback to another user's or TWDA profile is permitted. | n — assumed for scope closure |
| Data freshness | Read the owner's persisted deck lines and current catalog relations for each request; a concurrent edit appears on the next request. | Matches F5's on-demand model and avoids cache invalidation or derived-state lifecycle. | n — assumed for scope closure |
| Authorization | Only the authenticated owner may see their profile or use it to weight their F5 suggestions. | Profile data is derived from private decks; F5 already scopes suggestions to `Current.user.decks`. | n — follows existing boundary |

**Open questions:** none blocking specification; Q1–Q4 are directed decisions recorded with recommended defaults in `context.md`.

## User Stories

### P1: Understand my deck-building style ⭐ MVP

**User Story**: Como proprietário, quero ver um resumo dos padrões dos meus decks para entender quais escolhas formam meu estilo.

**Why P1**: O perfil é a base da entrega F6 e deve ser inspecionável antes de influenciar sugestões.

**Acceptance Criteria**:

1. WHEN o proprietário autenticado abre sua área de decks THEN the system SHALL calculate the profile from only that owner's current persisted deck lines and catalog relationships (STY-01).
2. WHEN o profile is calculated THEN the system SHALL aggregate card copies across the owner's decks and report crypt clan, library type, and library discipline-requirement distributions as percentages of their respective section totals (STY-02).
3. WHEN the profile is calculated THEN the system SHALL report crypt and library copy totals and the quantity-weighted average capacity of crypt cards with a capacity, rounded to two decimal places, or no average when none qualify (STY-03).
4. IF the owner has no cataloged cards in any deck THEN the system SHALL show an empty profile state in pt-BR and use neutral affinity for suggestions (STY-04).
5. The system SHALL calculate the profile on demand without requiring a persisted profile table, cache, or refresh job (STY-05).
6. IF a user requests another user's profile THEN the system SHALL deny access using the existing owner-only boundary and SHALL reveal no profile data (STY-06).

**Independent Test**: Criar decks próprios com quantidades e atributos conhecidos, abrir o perfil, conferir distribuições e média; confirmar estado vazio e ausência de dados de terceiros.

### P1: Priorizar sugestões pelo meu estilo ⭐ MVP

**User Story**: Como proprietário editando um deck, quero poder priorizar sugestões alinhadas aos meus decks e entender o efeito dessa preferência.

**Why P1**: A F6 só completa o objetivo do roadmap quando o perfil afeta as sugestões existentes da F5 de forma controlável e explicável.

**Acceptance Criteria**:

1. WHERE profile weighting is enabled THEN the system SHALL order F5 candidates by `support × affinity_factor` descending, then by the existing F5 ordering as a deterministic tie-breaker (STY-07).
2. WHEN a candidate is displayed with profile weighting enabled THEN the system SHALL show its unchanged F5 support, frequency, and pair evidence plus its affinity factor and a pt-BR explanation of the matching profile dimensions (STY-08).
3. WHERE the owner disables profile weighting THEN the system SHALL return the existing F5 ordering and evidence without applying affinity factors (STY-09).
4. The system SHALL calculate each affinity factor on a bounded scale from 0.75 through 1.25, where 1.0 is neutral and stronger profile match cannot reduce a candidate's score below 0.75 or raise it above 1.25 (STY-10).
5. IF no profile dimension can be compared with a candidate THEN the system SHALL assign that candidate a neutral affinity factor of 1.0 (STY-11).
6. The system SHALL present all new user-facing text through the pt-BR locale while keeping code, routes, tables, columns, and I18n keys in English (STY-12).
7. The system SHALL leave deck lines unchanged when calculating or displaying the profile and weighted suggestions (STY-13).

**Independent Test**: With controlled deck-profile and TWDA fixtures, compare weighted order and displayed evidence, disable weighting and verify the original order, then confirm the deck rows did not change.

## Edge Cases

- IF an owned deck is empty or has no cataloged lines THEN exclude it from profile denominators; if no usable cards remain, apply STY-04.
- IF one card maps to multiple clans, types, or discipline requirements THEN count its copies once in each applicable bucket and document that bucket percentages may sum above 100% (STY-02).
- IF a card has no crypt capacity THEN exclude it from the capacity average denominator (STY-03).
- IF F5 returns no candidates THEN show the F5 empty state without a profile-related error.
- IF two candidates receive equal weighted scores THEN preserve the full deterministic F5 ordering as the tie-breaker (STY-07).
- IF the owner changes deck lines while a profile or suggestion request is in flight THEN the current response may reflect its read snapshot and the next request SHALL use the changed lines (STY-01, STY-05).

## Implicit-requirement sweep

| Dimension | Coverage |
| --------- | -------- |
| Input validation and bounds | Weighting is an explicit boolean; affinity is bounded 0.75–1.25 (STY-09, STY-10). |
| Failure and partial-failure states | Empty profile and no F5 candidates have defined behavior (STY-04; F5 empty states). |
| Idempotency and duplicates | Profile buckets count copies; multi-attribute cards count once per applicable bucket (STY-02). |
| Auth boundaries and rate limits | Owner only (STY-06); rate limit N/A because requests are authenticated read-only local queries and F5 has no rate-limit contract. |
| Concurrency and ordering | Each request uses current persisted lines; deterministic score tie-break (STY-05, STY-07). |
| Data lifecycle | Calculated on demand, no stored derived profile (STY-05). |
| Observability | UI shows factor and matched dimensions (STY-08). |
| External dependency failure | N/A: calculation uses the local PostgreSQL catalog and owned decks; no external service is called. |
| State-transition integrity | Read-only; deck rows do not change (STY-13). |

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| STY-01 | P1: Understand my deck-building style | Execute | Implemented (T1, T3) |
| STY-02 | P1: Understand my deck-building style | Execute | Implemented (T1, T3) |
| STY-03 | P1: Understand my deck-building style | Execute | Implemented (T1, T3) |
| STY-04 | P1: Understand my deck-building style | Execute | Implemented (T1, T2, T3) |
| STY-05 | P1: Understand my deck-building style | Execute | Implemented (T1, T5) |
| STY-06 | P1: Understand my deck-building style | Execute | Implemented (T3) |
| STY-07 | P1: Priorizar sugestões pelo meu estilo | Execute | Implemented (T2) |
| STY-08 | P1: Priorizar sugestões pelo meu estilo | Execute | Implemented (T2, T4) |
| STY-09 | P1: Priorizar sugestões pelo meu estilo | Execute | Implemented (T2, T4) |
| STY-10 | P1: Priorizar sugestões pelo meu estilo | Execute | Implemented (T2) |
| STY-11 | P1: Priorizar sugestões pelo meu estilo | Execute | Implemented (T2) |
| STY-12 | P1: Priorizar sugestões pelo meu estilo | Execute | Implemented (T3, T4) |
| STY-13 | P1: Priorizar sugestões pelo meu estilo | Execute | Implemented (T1, T2, T3) |

**ID format:** `STY-NN`. **Coverage:** 13 requirements, 13 mapped to tasks (T1–T5, tracking none), 13 implemented; validação independente pendente.

## Success Criteria

- [ ] Owner sees a profile whose counts and percentages match known current deck copies and catalog attributes.
- [ ] With weighting enabled, matched candidates can change order within the bounded factor while F5 evidence remains unchanged and visible.
- [ ] With weighting disabled or no comparable profile, ordering is respectively identical to F5 or neutral.
- [ ] No profile or suggestion request changes deck lines or exposes another owner's profile.
