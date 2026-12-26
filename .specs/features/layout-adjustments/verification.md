# Layout Adjustments verification

verified_sha: 2ad097b1809817f6a75353ee63dee185ee2fb0b6
**Verdict**: FAIL
**Proofs**: `proofs.md` at c3a725f
**Verifier**: independent sub-agent (author != verifier)

Scope: LAY-121..LAY-123 (slice S49, fix c3a725f), with a regression over LAY-100, LAY-103, LAY-104, LAY-111..LAY-114 and the deck, "Meu estilo", statistics, precon and TWDA screens. HEAD 2ad097b changes only `.specs/` after c3a725f. Earlier reports: 04d2364, c998fbb, 4576502 and f48419d (PASS at d73e30e for LAY-109..LAY-120). This further report was asked for by the orchestrator; the "one Verifier per feature" warning of the gate stands.

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| At 1024px and 1440px the owner's library lines on `/decks/:id` no longer hold their controls: the 12rem name column of LAY-122 does not fit the library's 19rem columns, so stepper and trash leave the line and its box. Every library line is hit, not only the two-type ones. Regresses LAY-104; breaks LAY-122 at two widths it names | Track sizes computed from the compiled CSS, not seen in a browser. A line needs 20 icon + 8 + 192 + 8 + 0 + 8 + 114 controls = 350px. 1024px: 686px of room, 2 columns of 337px, 301px inside the line: 49px over. 1440px: 1022px, 3 columns of 332.7px, 296.7px inside: 53px over. Nothing clips or shrinks it. At 1024px the controls end 31px past their box, and about 10px of the 26px trash button falls in the area of the next box's line, later in the DOM. With `minmax(0, 1fr)`, before c3a725f, the overflow is 0. The model reproduces the browser measures in `screens.md`: 273px beside the icon, and 143 + 8 = 151px for the badges | On `.deck-page` only, give `.deck-detail-boxes` a 26rem minimum, as LAY-111 did for the crypt: 380px inside the line for the 350 needed; the library becomes one column at 1024px. Keeping two columns means going back to `minmax(0, 1fr)` with the badges on `2 / -1` (273px free), which departs from the text of LAY-122 and needs the user. Test the line's need against the column's minimum | |

## Probes

"CSS" is the stylesheet compiled by `bin/rails dartsass:build` at HEAD; "computed" is arithmetic over it. No browser (AD-014).

- Width (LAY-121): CSS, `max-width: none` for `p, li, dd` under `.deck-detail`, `.stat-box` and `.style-profile-panel`, more specific than and after the base rule. `72ch` stays on `p, li, dd` elsewhere, on `.alert` and on the legal page. Templates: the deck, precon and TWDA pages, the statistics boxes and the "Meu estilo" panel carry those classes.
- Badges (LAY-122, LAY-113): CSS, name column at least 12rem above 36rem of viewport, `nowrap`, own row under the name; up to 36rem the name column is `minmax(0, 1fr)` and the badges take the whole line. Computed: the overflow above exists while the library has 620 to 783px of room, or 936px and more; with one column it fits.
- Crypt (LAY-103, LAY-111): computed, a 26rem column leaves 398px for the 354px a line needs. No overflow.
- Words (LAY-123): CSS, no `word-break: break-all`; names use `break-word`, and `min-inline-size: min-content` keeps the longest word whole up to 100% of the line.
- `overflow-wrap: anywhere` remains only on `.card-attribute dd` and `.stat-tile dd`. The first reaches precon and TWDA (summary, header cards, archetype); the second is only in the deck's statistics. Their columns have fixed minimums or are single, and the rows wrap, so a word splits only when wider than its box: the last resort LAY-123 allows.
- Rewritten tests: LAY-100 (`anywhere` to `break-word`), LAY-103/104 (`0` to `12rem`) and LAY-113 (`wrap` to `nowrap`) follow the new criteria with no assertion removed.

## Gate

Gate: fim do incremento / antes do merge | HEAD 2ad097b | nível exigido N3 | executado N3 (sem modo dual; seleção manual)
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (382 files, no offenses), gem audit, importmap audit, Brakeman, Sass, seeds: pass
- Tests: Rails: 1664 runs, 13720 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after, tree clean.
Não coberto: navegador (AD-014). Veredito do gate: PASS; o veredito do relatório é FAIL pelo achado acima, que a suíte não detecta.

## Notes

- The suite is green over the finding because the CSS tests match declarations: LAY-122 checks the 192px minimum, and none compares it with the 19rem column that holds the line.
- LAY-121 reaches further than the boxes: `.deck-detail` wraps the whole page, so the author's comment on `/twda/:id`, running text in the page's footer slot, also loses `72ch` and can run the full 66rem. The spec keeps the limit on running text outside the boxes; tasks.md names `.deck-detail`, so the slice did what it was told. Readability only.
- Only a browser proves: the painted overlap of the trash button and its click area, any horizontal scroll of the page, the real width of the badges (113 and 74px were measured for one pair; a longer pair or three types was not) at 320px, line heights, and whole words on TWDA and precon.
- The pictures predate c3a725f (Q23 = A, no new round), so they do not show the overflow.
- `validate_verification.py` exits 1: the finding is open; `proofs.md` is at c3a725f and tasks.md changed after it; C12, C23 and C25, and the deck, "Meu estilo" and statistics rows of `screens.md`, still read "diverges" from before S49. The last ones need the user's words quoted in the row or new pictures.

Carried over from the 8a50228 report, not probed again:

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
