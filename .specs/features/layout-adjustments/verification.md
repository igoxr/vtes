# Layout Adjustments verification

verified_sha: 7045f90d06d324910a707d0931c1a08a69bf7a81
**Verdict**: PASS
**Proofs**: `proofs.md` at 37fbae0 (regenerated right after this report, see Notes)
**Verifier**: independent sub-agent (author != verifier)

Scope: slice S51, 7045f90 (LAY-121: the author's comment on `/twda/:id` back to `72ch`; one CSS selector, one class in the view, two tests). `git diff 2c92cfe..HEAD -- app test` holds nothing else. S50 was judged in 2c92cfe (PASS); its probes are kept below. The pictures and `screens.md` of c916aab are not judged here. This round was asked for by the orchestrator; the "one Verifier per feature" warning of the gate stands.

## Findings

No new finding. The one from 91edc37, still closed:

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| At 1024px and 1440px the owner's library lines on `/decks/:id` did not hold their controls: the 12rem name column of LAY-122 in 19rem columns (LAY-104) | computed again at HEAD: 49px over at 1024px and 53px at 1440px with 19rem; with 26rem, 300px and 119px to spare, and no overflow at any viewport from 320 to 1920px | `.deck-page .deck-detail-boxes` with a 26rem minimum | 37fbae0 |

## Probes

S51, over the stylesheet compiled at HEAD; the selectors were also matched against a small HTML sample in Nokogiri. Not seen in a browser (AD-014).

- Comment: `p.deck-detail-comment` is left out of the `max-width: none` rule, and no other rule sets a width on it, so the base `72ch` applies.
- Boxes: `p`, `li` and `dd` inside `.deck-detail`, `.stat-box` and `.style-profile-panel` still resolve to `none`.
- Other paragraphs of `.deck-detail`, on the deck, precon and TWDA pages: the class is used only on the comment, so S51 changes no other. All are one-line labels, descriptions, notes or messages; the comment was the only long running text. One lost a limit of its own back in c3a725f: `.deck-page-hint`, see Notes.
- Tests, not tautological: over altered copies of the CSS, the LAY-121 test fails without the exception, without the rule and without the base `72ch`. The view test fails if the class leaves the paragraph. Together they cover both halves.

S50, from 2c92cfe, code unchanged since:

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

Gate: fim do incremento / antes do merge | HEAD 7045f90 | nível exigido N3 | executado N3
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (382 files, no offenses), gem audit, importmap audit, Brakeman, Sass, seeds: pass
- Tests: Rails: 1667 runs, 13732 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after, tree clean.
Não coberto: navegador (AD-014). Veredito do gate: PASS.

## Notes

- The overflow noted in 24be62e for advanced vampires is fixed by f918b9d.
- The second assertion of the LAY-124 test is a prefix of the first and adds nothing; the other three hold the behavior.
- The second assertion of the "LAY-122 and LAY-104" test compares 26rem with the 12rem alone, without the controls, so it also passes with 19rem or a 20rem name. The first one, and the 12rem pinned by the LAY-103/104 test, hold the behavior.
- The owner's hint in the deck's header ("Ajuste quantidades inline...") lost its `max-inline-size: 22rem`: the LAY-121 rule is more specific than `.deck-page-hint`. It dates from c3a725f, not from S51. The pictures at 1024px show it: two lines before, one line of about 371px now, still right-aligned as LAY-107 asks. With 19px more, it drops under the title slightly sooner. Cosmetic; either remove the dead 22rem or raise that selector.
- The same rule lifts the `72ch` of `.alert` on the strategy error of the TWDA admin block. Cosmetic.
- Only a browser proves: the real width of "Avançada" and of the badges (a longer pair or three types was not measured), the painted position and click area of the controls, line heights (41 and 50px at 1024px), the real width of a classic scrollbar, horizontal scroll of the page, and whole words on TWDA and precon.
- `proofs.md` is regenerated in the commit after this one, at this code.
- What keeps `validate_verification.py` at exit 1 is one row of `screens.md`: `captures/deck.running.png` "diverges", because the library has one column at 1024px and the capture draws two (check C12 follows it). That is the effect of 37fbae0: the 12rem name of LAY-122 plus the controls does not fit two columns there. It needs the user's words quoted in the row, or a change of layout.

Carried over from the 8a50228 report, not probed again:

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- (Written before the two walks of 2026-12-25 now in tasks.md, which this report does not judge.) C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
