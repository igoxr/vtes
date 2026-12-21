# Layout Adjustments verification

verified_sha: 04d23641a2165afaf7063ee3cc02aed803344e25
**Verdict**: FAIL
**Proofs**: `proofs.md` at 34a3bc2
**Verifier**: independent sub-agent (author != verifier)

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| The library type filter drops the capture's "Limpar filtro de tipo" control and adds a "Todos" pill the capture does not draw; LAY-23 (and LAY-43 by reference) prescribes "pílulas 'Todos' e uma por tipo" and no `## Differences from the source` row records the departure. | Capture comparison: `captures/precons.html:539-545` draws `button#btnClearTypeFilter` "Limpar filtro de tipo" beside "Distribuição por Tipo de Carta", shown only while a type is selected (script at :807, :972), and its pills (:784) are one per type with no "Todos"; `app/shared/components/deck_detail_component.html.erb:92-93` renders the radio `deck-type-all` labelled `deck_detail.library.all` ("Todos") and no clear control. | Needs the user. Recommended: accept "Todos" as the clear control (works without JS, same result: no type filter) by a `## Differences from the source` row with their words; otherwise add "Limpar filtro de tipo" as a link to the address without `type`, shown only with a type selected, with a test named after a new requirement ID. || user: "Q11. A; Q12. A; Q13. A" (Q11 = A: manter “Todos”; spec Differences, AD-056) |
| The `/decks` header drops the "Standard" mark the capture draws on the "Legalidade" card; no criterion builds it and no `## Differences from the source` row records its removal (LAY-14 binds `decks-header.png`). | Capture comparison: `captures/decks-header.png` shows "Standard" at the right of "LEGALIDADE" (as "Ativos", "/ 12" and "60–90" on the other three cards); `app/views/decks/index.html.erb:17` passes `nil` as the Legalidade detail, so the card has no right-hand mark, while the other three render theirs ("Públicos", "Mín. 12", "60–90"). | Needs the user. Recommended: render the format name in the Legalidade detail (e.g. "Padrão"/"Standard", matching "formato padrão" in the description) through a new requirement with its test; or record the omission as an approved difference in their words. || 4f60953; user: "Q11. A; Q12. A; Q13. A" (Q12 = A: exibir o formato; LAY-15, AD-056) |

Behavior probes at 04d2364 (throwaway integration tests outside the repo, removed; none showed wrong behavior): stepper with steps `2`, `-2`, `+1`, `1.0`, `abc` -> 422 and quantity unchanged; `+1` keeps every other column of the item; `+1` on another user's item -> 404 and its quantity unchanged (LAY-37, LAY-41, N1); `POST /decks` without `public` -> private, with `public=true` -> public and owned by the signer, invalid name -> 422 with "Público" still checked and no deck; another user on that private deck -> 404 (LAY-18, LAY-20, LAY-21, N2); admin on `/twda/:id` with `{}`, `view=banner`, `q=zzzz`, `type=Master` and all three together -> "Salvar correção" and the history present every time, non-admin with filters -> absent (LAY-08, LAY-26, N3). Read-only query on `vtes_development`: the 312 resolved TWDA lines carry the same types as the catalog and every `cards.card_type` equals its `card_types` names, so the type pills, boxes and filter agree (LAY-07, LAY-23, LAY-25, LAY-43).

## Gate

Gate: fim de fase / antes do merge | base 6475a86 | HEAD 04d2364 | nível exigido N3 | executado N3 (sem modo dual)
Seleção manual: o projeto não tem skill de testes nem `bin/testes-afetados`; rodada a suíte completa por `bin/ci`.
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (369 files, no offenses), bundler-audit, importmap audit, Brakeman (no warnings), Sass, seeds replant: pass
- Tests: Rails: 1468 runs, 12015 assertions, 0 failures, 0 errors, 0 skips
- sha and `git status --short` identical before and after (clean).
Cobertura: sem medição no projeto (nenhum SimpleCov). Not covered: pixels and the walk (screens.md, `**Walked:**`), browser behavior of the Stimulus controllers (AD-014 forbids system tests). Veredito do gate: PASS.

## Notes

- `validate_verification.py` at 04d2364 exits 1 on orchestration items besides the findings: tasks.md changed after `proofs.md` (04d2364, `**Dispatched:**` line) so `check_proofs.py` must run again; C1-C6 not judged and no screens.md yet. At `HEAD`, `decks-new.running.png` is 1013x572 against the capture's 1009x572 (`decks-header.running.png` matches, 999x354); the working tree held retakes by the screens sub-agent while this ran.
- Captures checked against the criteria: `menu.html`, `precons.html`, `twda.html`, `collection.html`, `decks-header.png`, `decks-new.png`. Other departures are covered by approved rows or answers: TWDA library labels "Tipo Principal"/"Suporte & Defesa"/"Distribuição por Categoria" -> precon labels (Q8 = A); "Archon VEKN" -> "Evento" (Q20); "Ativos" -> "Públicos" (Q9); "/ 12" -> "Mín. 12" (verified); "100% Legal" -> "N de M legais" (Q11); collection CSV modal -> own route (Q21); the precon row toggle "Lista Tática/Faixas Ilustradas" sits in the capture's "Protótipo Interativo" toolbar (out of scope).
- In grouped mode a multi-type card sits only in its first type's box (Q17, one line per card), so a box's copies/share can be lower than the pill of the same type.
- `CollectionItemQuantitiesController` answers a step other than `-1`/`1` with a bare 422 and no message; only a crafted request sends one.
- `Catalog::CardImage` lists `public/card-images` once per process (`LISTINGS`): images added by `catalog:card_images` while the app runs show in the preview only after a restart.
- `app/assets/fonts/ankha2.otf` and its `@font-face` were removed in df6d3f0; nothing references "Ankha VTES" any more, and the clan font stays (AD-054).
- `public/card-images` holds 4212 JPEGs (all start with `FFD8FF`, all named `[a-z0-9]+.jpg`) plus `NOTICE.md`, 311 MB in the repository, as chosen in B1 = B.
- `auto_submit_controller.js` now submits `event.target.form` when present; the one older use (`deck_suggestions/show`, controller on the form itself) submits the same form.
