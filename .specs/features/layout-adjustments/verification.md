# Layout Adjustments verification

verified_sha: 1b53c214cd1bbbe0a95e56f104a951154ff8e4d4
**Verdict**: PASS
**Proofs**: `proofs.md` at 37fbae0 (not regenerated for f918b9d, see Notes)
**Verifier**: independent sub-agent (author != verifier)

Scope: slice S50, f918b9d (LAY-124: `git diff 66e3792..HEAD -- app test`, two CSS selectors and one test), with a regression over LAY-103, LAY-104, LAY-111, LAY-113, LAY-114, LAY-121..LAY-123, the library, precon and TWDA. The library fix 37fbae0 was judged in 24be62e (PASS) and is computed again here. This round was asked for by the orchestrator; the "one Verifier per feature" warning of the gate stands.

## Findings

No new finding. The one from 91edc37, still closed:

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| At 1024px and 1440px the owner's library lines on `/decks/:id` did not hold their controls: the 12rem name column of LAY-122 in 19rem columns (LAY-104) | computed again at HEAD: 49px over at 1024px and 53px at 1440px with 19rem; with 26rem, 300px and 119px to spare, and no overflow at any viewport from 320 to 1920px | `.deck-page .deck-detail-boxes` with a 26rem minimum | 37fbae0 |

## Probes

Arithmetic over the stylesheet compiled by `bin/rails dartsass:build` at HEAD, not seen in a browser (AD-014), for every viewport from 320 to 1920px, sidebar open, with an overlay scrollbar and with a classic one of 15px.

- LAY-124: no overflow at any width, so the controls end inside the line's border. Checked with no note, with "Avançada" at 61px (Noto Sans Italic, 14px) and at 69px (DejaVu Sans). Fixed part of the line: 24 capacity + 8 + 8 + note + 8 + 114 controls; the name takes the rest.
- The name does not collapse. Its narrowest column beside the note, above 36rem:

| Scrollbar | 768px | 1024px | 1178px (first width with two columns) | 1440px |
| --- | --- | --- | --- | --- |
| overlay | 189 | 445 | 175 | 266 |
| classic, 15px | 174 | 430 | 584 (one column) | 266 |

  Less about 30px for the preview button, 144px are left at worst. The longest word among the 1822 crypt names of the development catalog, "Jormungandrsson", measures 123px, so words stay whole and long names wrap. Up to 36rem the controls and the note have rows of their own and the name keeps 189px or more.
- Cascade: the new rule is more specific than the base one, so the narrow rule had to name the crypt too; it does, comes later with the same specificity, and wins up to 36rem.
- Regression: the diff changes only `grid-template-columns` of the owner's crypt line. The controls stay last and to the right (LAY-103), below the name up to 36rem (LAY-114). The library keeps its 12rem name and 26rem boxes, with no overflow from 320 to 1920px (LAY-104, LAY-122). The crypt's 26rem columns (LAY-111), the badges (LAY-113), the widths (LAY-121) and the word breaks (LAY-123) are untouched. Precon, TWDA and the visitor's page have no `.deck-line--owner`.
- LAY-124 test, not tautological: its assertions, run over altered copies of the compiled CSS, fail with the rule removed, with the 12rem back in the crypt, with the narrow rule not widened, and with the library losing its 12rem.

## Gate

Gate: fim do incremento / antes do merge | HEAD 1b53c21 | nível exigido N3 | executado N3
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (382 files, no offenses), gem audit, importmap audit, Brakeman, Sass, seeds: pass
- Tests: Rails: 1666 runs, 13731 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after. The tree was clean at the start; the screens sub-agent rewrote pictures in `captures/` meanwhile, no file under `app` or `test`.
Não coberto: navegador (AD-014). Veredito do gate: PASS.

## Notes

- The overflow noted in 24be62e for advanced vampires is fixed by f918b9d.
- The second assertion of the LAY-124 test is a prefix of the first and adds nothing; the other three hold the behavior.
- The second assertion of the "LAY-122 and LAY-104" test compares 26rem with the 12rem alone, without the controls, so it also passes with 19rem or a 20rem name. The first one, and the 12rem pinned by the LAY-103/104 test, hold the behavior.
- LAY-121 also lifts the `72ch` from the author's comment on `/twda/:id`, since `.deck-detail` wraps the whole page. Readability only.
- Only a browser proves: the real width of "Avançada" and of the badges (a longer pair or three types was not measured), the painted position and click area of the controls, line heights (41 and 50px at 1024px), the real width of a classic scrollbar, horizontal scroll of the page, and whole words on TWDA and precon.
- `proofs.md` is at 37fbae0 and has no row for LAY-124. It was not regenerated: the tree was changing under the screens sub-agent, and the script wants it clean. The LAY-124 test ran and passed in the gate above. Run `check_proofs.py` after the pictures are committed.
- `validate_verification.py` exits 1 until then, and while rows of `screens.md` read "diverges". The new pictures are the screens sub-agent's to judge, not covered here.

Carried over from the 8a50228 report, not probed again:

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
