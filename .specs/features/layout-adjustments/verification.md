# Layout Adjustments verification

verified_sha: 031a44ceb331a6c4fc155b47a0f9d55bc8d5a3b7
**Verdict**: PASS
**Proofs**: `proofs.md` at df7411e
**Verifier**: independent sub-agent (author != verifier)

Scope: the increment LAY-90..LAY-96, LAY-98 and LAY-99..LAY-108 (slices S35-S43, AD-060; LAY-97 is out, E5 = B), with a regression over S19-S34. The earlier rounds passed or were closed: LAY-01..LAY-45 at 04d2364, and LAY-46..LAY-89 at 8a50228 (report in git at c998fbb). This is a third report on the feature, asked for by the orchestrator for the new approved scope; AD-060 counts rounds per increment for the screens and does not mention the Verifier, so the gate's "3 Verifiers" warning stands.

## Findings

None - throwaway integration probes at 031a44c on a disposable database, outside the repo: style profile, deck statistics, owner and visitor lines, precon and TWDA lists, compact suggestions, delete modal and badges.

## Probes

- Style profile (LAY-90..LAY-93, LAY-96, LAY-98): trail "Início > Perfil > Meu estilo", the last one `aria-current="page"`; a visitor goes to sign-in, and `?user_id=` of another user shows none of that user's cards. Without decks, or with an empty deck, only the empty text. Two clans tied at 3 copies both show and a third with 1 does not; with only "Sem disciplina" the disciplines part is omitted, and with it as the largest bucket it stays in the bars (82,4%) and out of the signature. Crypt only drops "Top tipo"; library only drops the capacity. Two-type cards give "18 ocorrências · 128,6%". No "Mid-Cap".
- Deck statistics (LAY-94, LAY-95, LAY-96): the same text for owner, other user and visitor; no brackets in the box, while "Cripta [4]" and "Biblioteca [1009]" stay. Empty deck: zeros, "Não informada" twice, "Nenhuma", no leader tiles. Without capacity: "Não informada". "Grupos 5-6", "Grupo 6", and nothing for a crypt of "ANY" only.
- Escaping: clan and deck names with `<b>`, `<i>` and `&` are escaped in the header, statistics, modal and signature.
- Lines (LAY-63, LAY-103..LAY-105): the name comes before the controls in the DOM; "−" is disabled at 1 and "+" at 999; 0, 1000 and `abc` give 422 with the message and keep 3; 2 saves. Visitor and other user get no stepper, modal or suggestions; a foreign PATCH and DELETE of the deck are 404 and an anonymous PATCH redirects, with nothing changed.
- Precon and TWDA (LAY-99, LAY-100): signed in or not, no stepper and "Nx" is the first element of every line; the preview button is a sibling after the name, in its own flex slot, and the search button is a named submit, 1px inside the field by the CSS.
- Suggestions (LAY-101, LAY-106): trophy, chips and the add button present; the active tab has `aria-current="page"`, and in the compiled CSS the `--selected-bg`/`--accent-primary` rule comes after Bootstrap's of the same weight. No `:hover` rule on the statistics boxes or bars (E5 = B).
- Header and modal (LAY-61, LAY-107, LAY-108): lock only on "Deck privado", check only on "Deck legal", clans in bold; the modal has the trash tile and holds the deck's only DELETE form.

## Gate

Gate: fim do incremento / antes do merge | HEAD 031a44c | nível exigido N3 | executado N3 (sem modo dual; seleção manual, o projeto não tem `bin/testes-afetados`)
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (382 files, no offenses), gem audit, importmap audit, Brakeman (0 warnings), Sass, seeds: pass
- Tests: Rails: 1635 runs, 13470 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after; the only changes in the tree are pictures under `captures/`, from the screens sub-agent working in parallel.
Não coberto: navegador (AD-014), pixels e `forced-colors`; cobertura sem medição no projeto. Veredito do gate: PASS.

## Notes

- Touch target: "−" and "+" are 22px wide (1.375rem) and 24px high inside the pill, under the 24px that C26 and the risk table of design.md ask for, while `proofs.md` reads C26 as "pass (Walked)" on the strength of the 2026-12-20 walk, which predates this pill; LAY-105 fixes the pill at about 74px (22 + 28 + 22 + borders). The two cannot both hold with a 28px field: a 24px field, or a pill of about 78px, would settle it. The typed field stays as another way to set the quantity.
- Not measured, for lack of a browser: line heights (about 50px and 41px), the preview button and the magnifier not covering anything, and overflow at 320, 768 and 1024px. The probes and the CSS support them; the pictures decide.
- `validate_verification.py` still depends on the orchestrator and the screens sub-agent: `proofs.md` is at df7411e and tasks.md changed after it, C2, C3 and C12 read "diverges", C23 and C25 have no judged picture, and `screens.md` keeps the four old "diverges" rows.
- Regression of S19-S34: authorization, quantities, removal, suggestions and precon/TWDA were probed again; strategy, deck edit, the preview's timing and the collection rest on the suite.

Carried over from the 8a50228 report, not probed again:

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
