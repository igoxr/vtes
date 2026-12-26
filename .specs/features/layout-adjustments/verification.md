# Layout Adjustments verification

verified_sha: 8edc706a3d246126158d4d9f90b3ec52bc7e6dfe
**Verdict**: PASS
**Proofs**: `proofs.md` at d12b3f1 (regenerated right after this report)
**Verifier**: independent sub-agent (author != verifier)

Scope: slice S57, 8edc706 (LAY-127, LAY-128, LAY-132, LAY-134; `git diff d04564d..HEAD -- app config test`: three CSS rules and four tests). Phase 12, S52 to S56, was judged in d12b3f1 (PASS); its probes are kept below. This round was asked for by the orchestrator; the "one Verifier per feature" warning of the gate stands.

## Findings

No new finding. The one from 91edc37, closed; S52 and S53 later replaced its 26rem rule by the wrapping line, probed below:

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| At 1024px and 1440px the owner's library lines on `/decks/:id` did not hold their controls: the 12rem name column of LAY-122 in 19rem columns (LAY-104) | computed again at HEAD: 49px over at 1024px and 53px at 1440px with 19rem; with 26rem, 300px and 119px to spare, and no overflow at any viewport from 320 to 1920px | `.deck-page .deck-detail-boxes` with a 26rem minimum | 37fbae0 |

## Probes

S57, arithmetic over the stylesheet compiled at HEAD, not seen in a browser (AD-014) nor in new pictures:

- One type (LAY-127): the hidden badge is out of the flow, so its box has no height, and with `row-gap: 0` and no margin it adds nothing: 26 controls + 14 padding + 2 border = 42px, evenly above and below, the height the capture has. "Faixas" has its own padding: 44px.
- Two types: `:has(.badge:not(.visually-hidden))` gives the badges 4px above. The same holds for a single type without an icon, whose badge shows.
- `:has()` not supported: only that rule is dropped, and the badges sit right under the row, 0px apart, with no overlap. The app already uses `:has()` elsewhere.
- Controls that drop (LAY-128): a row of their own under the name, no overlap. The widths did not change: no leak from 320 to 1920px, with or without a classic scrollbar, in any mode.
- Mode selector (LAY-132): 16px below. The selector reaches only the direct child of `.deck-page`; the type pills, the crypt, precon and TWDA are untouched.
- Tests, not tautological: the LAY-127 test fails with the 4px gap back or without the `:has()` rule, the LAY-132 one without the margin, and the 422 one of LAY-134 now fails when the page loses the type filter. The LAY-128 test starts with its ID and keeps every assertion it had.

S52 to S56, from d12b3f1:

Layout: arithmetic over the stylesheet compiled at HEAD, viewports from 320 to 1920px, sidebar open, with an overlay scrollbar and with a classic one of 15px. Behavior: a throwaway request test against the real controllers, outside the repository. No browser of its own (AD-014).

- Columns (LAY-125, LAY-126): a column is at least the larger of 19rem and half the box, so a third never fits. Two equal ones from 958px of viewport (973px with a classic scrollbar), one below; `auto-fit` gives a single group the whole width. One selector for the three pages.
- Owner's library line (LAY-104, LAY-122, LAY-127, LAY-128):

| Viewport | Columns | Room inside a line | In "Faixas" |
| --- | --- | --- | --- |
| 320 | 1 | 218 | 207 |
| 768 | 1 | 394 | 383 |
| 1024 | 2 | 301 | 290 |
| 1440 | 2 | 469 | 458 |

  The controls take 114px. At 1024px that leaves about 121px for the longest word beside the preview button; of the 2390 library names in the development catalog only "Excommunication" (122px) needs more, and there the controls drop to the next row. Even that word fits a row of its own at 320px, so nothing passes the border at any width, in any mode. The catalog has no card of three types; the widest pair, "Action Modifier" and "Reaction", is about 197px and fits its row.
- Order (LAY-129): fixed list, a type outside it last; pills, bar and groups agree.
- TWDA line (LAY-130): one type with an icon is hidden visually, a type without an icon stays as text; the crypt keeps its type.
- Modes (LAY-131, LAY-132): `tactical`, another case, an array and a hash all give the default with 200. User row and cookies unchanged after the three modes. Search and type kept.
- Access (LAY-133): visitor and another user get no control in any mode; another's private deck is 404 in the three modes; another's deck, or a line of another deck through one's own, is 404 on PATCH and nothing changes. The owner gets one set of controls per card and no repeated `id`, in each mode.
- Injection: a `type` with markup, `&view=` and `//evil.example` comes back escaped in the page and encoded in the redirect, which stays on the deck's own address; `host` and `only_path` in the request are ignored.
- Return (LAY-134): redirect and 422 keep mode and type; 0, 1000, empty and "abc" show the error and the previous quantity.
- Last card of the filtered type removed: 200, "Nenhuma carta encontrada.", the crypt and "Todos" still there. The type's pill is gone, so no pill is checked.
- Regression: the crypt keeps its grid, 26rem columns and `minmax(0, 1fr)` (LAY-103, LAY-111, LAY-124); LAY-100, LAY-113, LAY-114, LAY-121 and LAY-123 rules untouched. Statistics and "Meu estilo" are outside the diff.
- Rewritten tests: LAY-103/104, LAY-122 and LAY-124 swap the 12rem and 26rem for the new rules, and the TWDA ones swap order and labels, as the approved criteria ask. None dropped without a replacement.
- New tests, not tautological: with the code altered in memory, the LAY-129 to LAY-134 tests fail when the mode and type are not sent back, when unknown modes are accepted, when the mode is ignored, when the order is by copies, and when the owner check is removed. The one that passed then, the 422 without its type filter, fails since S57.

## Gate

Gate: fim do incremento / antes do merge | HEAD 8edc706 | nível exigido N3 | executado N3
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop, gem audit, importmap audit, Brakeman, Sass, seeds: pass
- Tests: Rails: 1688 runs, 13968 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after, tree clean.
Não coberto: navegador (AD-014). Veredito do gate: PASS.

## Notes

- The 46px line and the mode selector touching the crypt, both in `screens.md`, are fixed by 8edc706, by calculation. No picture shows it yet.
- Controls that drop sit 0px under the name's row; it was 4px. tasks.md planned a margin for them too, and only the badges got one. At 320px most names drop their controls, so it shows there. Cosmetic: nothing overlaps.
- The "last card" test of LAY-134 checks only the status and the count.
- The LAY-124 test still says "only the crypt line drops the name floor"; the library dropped it too.
- Adding a card, from a suggestion too, returns to the default mode. LAY-134 covers only changing and removing.
- The owner's hint in the deck's header ("Ajuste quantidades inline...") lost its `max-inline-size: 22rem`: the LAY-121 rule is more specific than `.deck-page-hint`. It dates from c3a725f, not from S51. The pictures at 1024px show it: two lines before, one line of about 371px now, still right-aligned as LAY-107 asks. With 19px more, it drops under the title slightly sooner. Cosmetic; either remove the dead 22rem or raise that selector.
- The same rule lifts the `72ch` of `.alert` on the strategy error of the TWDA admin block. Cosmetic.
- Only a browser proves: painted heights and click areas, when the controls really drop, the real width of the badges, and the look of "Faixas" and of the owner's modes at 320px.

Carried over from the 8a50228 report, not probed again:

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- (Written before the two walks of 2026-12-25 now in tasks.md, which this report does not judge.) C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
