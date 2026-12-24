# Layout Adjustments verification

verified_sha: 8a502289e8b7e148adc54f3fe81c258e30cd844a
**Verdict**: PASS
**Proofs**: `proofs.md` at aac2db1
**Verifier**: independent sub-agent (author != verifier)

Scope: the increment LAY-46..LAY-89 (slices S19-S34, AD-057..AD-059), over the LAY-01..LAY-45 already judged at 04d2364. That round's two findings are closed (user: "Q11. A; Q12. A; Q13. A"; 4f60953; AD-056); its report is in git at 8a50228. This second report was asked for by the orchestrator for the increment.

## Findings

None - throwaway integration probes at 8a50228 on a disposable database, outside the repo: authorization on every deck route, line quantities at the bounds, suggestions, edit failure, type filter, style profile and preview markup; the preview controller's timing in Node with stubbed targets.

## Probes

- Foreign deck (LAY-60, LAY-64, LAY-73, N2, N5): as another signed-in user, line PATCH and DELETE, card add, compact suggestions, edit, update and destroy all answer 404 with nothing changed; a private deck is 404 to others and to a visitor, and the body another user gets does not carry its name; an anonymous PATCH redirects and changes nothing. On a public deck, visitor and other user get no stepper, modal, strategy controls, "Editar" or suggestions; "Comparar com minha coleção" shows only when signed in; "Meu estilo" shows to nobody, owner included (LAY-81).
- Lines (LAY-63, LAY-84): "−" disabled at 1 and "+" at 999; 0, 1000 and `abc` give 422 with the line's error and the old quantity both saved and shown; 2 saves with "Quantidade atualizada."; every danger button carries an icon, a trash can on the deck and line removals.
- Removal (LAY-61, N6): the page's only DELETE form for the deck is inside the modal; it leads to `/decks`.
- Suggestions (LAY-68..LAY-72): with 10 candidates, `[10]` with 6 shown, `[1]` crypt, `[9]` library; "2x no deck" on a card already there; "+ Adicionar" sums one copy; past 999 it answers 422 on the card page and the line stays at 999; a deck without cards shows its text.
- Edit (LAY-76..LAY-78): no name chips, "Cancelar" goes to the deck; an empty name gives 422, keeps the chosen visibility and saves nothing.
- Bars (LAY-66, LAY-80, LAY-82, LAY-83): a two-type card counts in both (75% + 75% + 25%), segments fill 100 of the bar, the legend has no controls; `?type=Combat` narrows the library and checks its pill.
- Preview (LAY-85..LAY-89): image first with the flip button; without a local file, text only with no `<img>` and no button. In Node: card to panel in 150 ms stays open, flip and flip back with `aria-pressed`, reopening starts on the image, leaving both closes, Esc closes, the "Prévia" button's preview stays.
- Buttons (LAY-46, LAY-49): no `btn-outline-*` in `app`; the only `btn-link` is the account menu; at most one `.btn-primary` in `main` on `/`, `/cards`, `/cards/:id`, `/twda`, `/twda/:id`, `/precons`, `/decks`, `/decks/new`, the deck page, suggestions, deck and collection import, `/collection`, `/account` and `/style_profile`.

## Gate

Gate: fim do incremento / antes do merge | HEAD 8a50228 | nível exigido N3 | executado N3 (sem modo dual; seleção manual, o projeto não tem `bin/testes-afetados`)
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (379 files, no offenses), gem audit, importmap audit, Brakeman (0 warnings), Sass, seeds: pass
- Tests: Rails: 1585 runs, 13170 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after; the tree was clean at the start and the only later changes are screenshots under `captures/`, from the screens sub-agent.
Não coberto: navegador (AD-014), pixels e `forced-colors`; cobertura sem medição no projeto. Veredito do gate: PASS.

## Notes

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- `validate_verification.py` items that belong to the orchestrator: `proofs.md` is at aac2db1 and tasks.md changed after it, so `check_proofs.py` must run again; C12 has no judged picture until the screens sub-agent delivers `deck.running.png`.
- `arrow-repeat.svg` has the same paths as `bootstrap-icons` 1.11.3 (local yarn cache); only `width`, `height`, `class` and white space differ.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- `captures/deck.html` against the criteria, script-drawn rows included: no product control is left unbuilt ("Modo de exibição da lista" is the prototype bar's "Modo Edição/Modo Leitura", out of scope). Texts that differ and what sets them: "4 vampiros únicos · Mínimo 12" and "18 cartas únicas · Faixa legal 60–90" -> the precon/TWDA descriptions (LAY-65, LAY-66, D3 = B); "Baseado em decks vencedores Nosferatu G6–G7" -> the current context text (LAY-68); "Atenção: Cripta (N/12)" -> the legality messages (LAY-59). The capture also shows "N únicas" per library type and the disciplines of a suggested vampire; LAY-62 and LAY-68 list neither and no Differences row names them.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
- Regression in precon, TWDA and collection: read in the diff, not probed on `/precons/:id` or on a filled collection (probed: `/twda/:id`). The move of the lists to `DeckSectionComponent`, `DistributionComponent` and `CardPreviewComponent` keeps the search, view modes, type pills, group order, Esc and preview wiring; the collection changes only button classes and the badge. The suite covers those pages.
