# Layout Adjustments verification

verified_sha: 66e3792a6485ae8f22ebcf94d03db0885e641d89
**Verdict**: PASS
**Proofs**: `proofs.md` at 37fbae0
**Verifier**: independent sub-agent (author != verifier)

Scope: the fix 37fbae0 of the finding in 91edc37 (`git diff c3a725f..HEAD -- app test`: one CSS rule, one test), with a regression over LAY-103, LAY-104, LAY-111, LAY-114 and LAY-121..LAY-123. HEAD 66e3792 changes only `.specs/` after 37fbae0. This round was asked for by the orchestrator; the "one Verifier per feature" warning of the gate stands.

## Findings

No new finding. The one from 91edc37, probed again:

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| At 1024px and 1440px the owner's library lines on `/decks/:id` did not hold their controls: the 12rem name column of LAY-122 in 19rem columns (LAY-104) | computed again at HEAD: 49px over at 1024px and 53px at 1440px with 19rem; with 26rem, 300px and 119px to spare, and no overflow at any viewport from 320 to 1920px | `.deck-page .deck-detail-boxes` with a 26rem minimum | 37fbae0 |

## Probes

Arithmetic over the stylesheet compiled by `bin/rails dartsass:build` at HEAD, not seen in a browser (AD-014). Overlay scrollbar, sidebar open. "Inside" is the content width of a line; both columns are in px.

| Viewport | Section | Library: columns, inside / needed | Crypt: columns, inside / needed |
| --- | --- | --- | --- |
| 320 | 254 | 1, 218 / 114 (controls on their own row) | 1, 236 / 114 (same) |
| 768 | 430 | 1, 394 / 350 | 1, 412 / 354 |
| 1024 | 686 | 1, 650 / 350 | 1, 668 / 354 |
| 1440 | 1022 | 2, 469 / 350 | 2, 489 / 354 |

- Needed: 20 icon (24 capacity) + 8 + 192 name + 8 + 0 note + 8 + 114 controls. An advanced vampire adds its note, "Avançada": about 61px at the 14px base size (Noto Sans Italic), so 415px. It fits at 1024 and 1440px; at 768px it is 3px over, taken by the line's own 9px of padding and border. See Notes.
- LAY-103, LAY-104, LAY-114: the grid of the line, the order and the rule up to 36rem are untouched by the diff. LAY-111: the crypt's rule is untouched. LAY-121, LAY-123: rules untouched. LAY-122: the two badges measured before (113 + 74 + 4 = 191px) fit the 192px column, and the 218px of the line at 320px.
- Scope: the class `deck-page` is only on the root of `decks/show.html.erb`. Precon and TWDA render `DeckDetailComponent`, whose root is `deck-detail` alone, and the compiled base rule keeps 19rem. The deck page's visitor gets the 26rem columns too: one column at 1024px where there were two.
- New test: not tautological. Its two assertions, run over altered copies of the compiled CSS, fail with the rule removed and with 19rem.
- `overflow-wrap: anywhere` on `.card-attribute dd` (precon and TWDA): in the summary cards the rows are `flex-wrap: wrap`, so the value drops below its label before it shrinks; the other rows sit in columns of at least 12rem or a single one. A word splits only when wider than its box, which LAY-123 allows.

## Gate

Gate: fim do incremento / antes do merge | HEAD 66e3792 | nível exigido N3 | executado N3
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (382 files, no offenses), gem audit, importmap audit, Brakeman, Sass, seeds: pass
- Tests: Rails: 1665 runs, 13724 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after, tree clean.
Não coberto: navegador (AD-014). Veredito do gate: PASS.

## Notes

- Advanced vampires, owner's crypt: the 354px of the earlier report left out the note "Avançada". Computed, the controls pass the line's border by up to 8px at viewports from 1178 to about 1192px (two columns), and by up to 9px from 768 to about 776px when a classic 15px scrollbar takes room. They stay inside the section's card and do not reach the next line, so nothing is covered: not Major. A wider font (DejaVu Sans, 69px) takes it to 16px, onto the next line's padding. It departs from the letter of LAY-111 and LAY-114 in those bands. It comes from c3a725f, not from 37fbae0. Smallest fix: `grid-template-columns: auto minmax(0, 1fr) auto auto` on `.deck-detail-section--crypt .deck-line--owner`, before the 36rem rule; the 12rem is for the type badges, which the crypt's lines hide when there is one type.
- The second assertion of the new test compares 26rem with the 12rem alone, without the controls, so it also passes with 19rem or a 20rem name. The first one, and the 12rem pinned by the LAY-103/104 test, hold the behavior.
- LAY-121 also lifts the `72ch` from the author's comment on `/twda/:id`, since `.deck-detail` wraps the whole page. Readability only.
- Only a browser proves: the real width of "Avançada" and of the badges (a longer pair or three types was not measured), the painted position and click area of the controls, line heights (41 and 50px at 1024px), the effect of a classic scrollbar, horizontal scroll of the page, and whole words on TWDA and precon.
- The pictures predate c3a725f (Q23 = A, no new round), so they show neither the overflow nor its fix.
- `validate_verification.py` exits 1 for reasons outside this report: `tasks.md` changed after `proofs.md` was written at 37fbae0, and C12, C23 and C25, with the deck, "Meu estilo" and statistics rows of `screens.md`, still read "diverges" from before S49. Those rows need the user's words quoted or new pictures.

Carried over from the 8a50228 report, not probed again:

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
