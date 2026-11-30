# Player Style Context

**Gathered:** 2026-11-25  
**Spec:** `.specs/features/player-style/spec.md`  
**Status:** Ready for design after owner review of defaults

---

## Feature Boundary

F6 calculates a read-only style profile on demand from the authenticated owner's current decks, displays it to that owner, and optionally uses it to adjust ordering of F5 suggestions. It adds no profile persistence, deck editing, external data, or suggestion source beyond F5.

## Implementation Decisions

These are recommended defaults adopted in the spec so implementation can proceed without blocking; each remains a directed question for product confirmation.

### Q1 — Which profile signals should the owner see?

- **A — Recommended (assumido: Q1-A):** copy-weighted crypt clan distribution, library card-type distribution, library discipline-requirement distribution, crypt/library copy totals, and weighted mean crypt capacity. Multi-attribute cards count in each applicable bucket.
  - Consequence: compact and grounded in existing `Deck::Statistics` and catalog associations; multi-attribute bucket percentages can total over 100%.
- **B:** show only the dominant crypt archetype (clan plus discipline tags) and deck sizes.
  - Consequence: simpler presentation, but loses library style and distribution detail.
- **C:** include every catalog attribute (group, sect, title, traits, cost, and more).
  - Consequence: broader profile with more noise, UI density, and matching rules than the short F6 scope needs.

### Q2 — How should separate decks influence the profile?

- **A — Recommended (assumido: Q2-A):** pool card copies across all current owned decks; each copy has equal weight.
  - Consequence: larger decks have proportionate influence; consistent with existing deck statistics.
- **B:** calculate a profile per deck, then average each deck equally.
  - Consequence: small and large decks weigh the same, and the product must choose which deck profile drives suggestions.
- **C:** choose only the owner's most recently updated deck as the profile source.
  - Consequence: clearer recency, but discards the roadmap's broader player style derived from their decks.

### Q3 — How should affinity change suggestion ranking?

- **A — Recommended (assumido: Q3-A):** compute a comparable-dimension match from the candidate's profile buckets, map it to a bounded 0.75–1.25 factor centered at 1.0, and sort by `F5 support × factor`; retain F5 evidence and tie-break ordering. No comparable dimension means 1.0.
  - Consequence: bounded, inspectable reordering that cannot hide support/frequency/pair evidence; requires documenting the exact normalization in Design.
- **B:** use profile match only as a tie-break after F5 support.
  - Consequence: safest to preserve F5 ranking, but produces weaker personalization.
- **C:** replace F5 support ordering with profile match as the primary score.
  - Consequence: strongest personalization, but can demote well-supported cards and obscure F5's evidence ordering.

### Q4 — Where should profile and weighting controls appear?

- **A — Recommended (assumido: Q4-A):** show the profile on the owner's deck page and put a checked-by-default “priorizar meu estilo” checkbox plus a concise explanation and per-candidate factor in the existing suggestions panel.
  - Consequence: profile and effect are visible together; the owner can turn weighting off where it matters.
- **B:** show a profile-only page and put a weighting checkbox in F5 without per-candidate factors.
  - Consequence: less UI detail, but weaker explanation of individual ranking changes.
- **C:** show the profile only inside the F5 panel.
  - Consequence: one location, but profile visibility depends on loading suggestions and can make the panel dense.

### Assumptions carried into the specification

- Authenticated owner only, following F5's `Current.user.decks` authorization boundary.
- Every profile request reads current deck lines; edits appear on the next request. No persisted profile, cache, or refresh job.
- Empty profile applies neutral affinity; no profile falls back to TWDA or another user's data.
- New user-facing text is pt-BR; code, routes, schema names, and I18n keys are English (AD-007).
- F5 G-01..G-07 are recorded as low residual gaps in `.specs/features/suggestions/validation.md`; they are not F6 acceptance criteria and remain separate follow-up work.
- Detailed formula and normalization for Q3-A remain a Design item; the spec fixes the externally observable factor bounds, unchanged evidence, neutral fallback, and ordering contract.

### Agent's Discretion

- No user-granted discretion yet. Design may choose implementation details that satisfy the selected defaults and acceptance criteria.

### Declined / Undiscussed Gray Areas → Assumptions

- The user requested no interactive questions; all four gray areas are therefore included as Q1–Q4 with recommended defaults already applied in `spec.md`.

---

## Specific References

- `.specs/ROADMAP.md`: F6 player-style goal and dependency on F5.
- `.specs/STATE.md`: AD-003 relational storage, AD-007 English code / pt-BR UI, AD-010 deck lines by logical card, and F5 on-demand/no-derived-table decision D6-A.
- `app/models/deck/statistics.rb`: existing copy-based tallies for clans, groups, types, disciplines and crypt capacity average.
- `app/models/deck/suggestions.rb`: F5 evidence, current ranking, filters, and read-only calculation contract.
- `.specs/features/suggestions/validation.md`: seven low-severity follow-up gaps G-01..G-07.

## Deferred Ideas

- Richer signals such as sect, title, traits, discipline levels, group preference, cost curves, and per-deck profiles.
- Affinity tuning based on telemetry or learned behavior.
- Fixing F5 gaps G-01..G-07.

## Ratificação na revisão (2026-11-29)

Resposta do usuário em questionário no Orquestrador principal. Demanda das mudanças: `.specs/features/usability-adjustments/`.

- Ratificadas sem mudança: as demais decisões (Q1–Q3 e o restante da Q4).
- Mudança em Q4: "priorizar meu estilo" passa a ser preferência salva por usuário, válida para todos os decks, começando ligada.
