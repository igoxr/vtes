# Layout Adjustments verification

verified_sha: d73e30edf11cee0f51f66a39e2dc921c442c180b
**Verdict**: PASS
**Proofs**: `proofs.md` at cf42613
**Verifier**: independent sub-agent (author != verifier)

Scope: LAY-109..LAY-120 (slices S44-S48, AD-060 as amended), with a regression over the shared lines, precon, TWDA and authorization. The earlier rounds passed or were closed: LAY-01..LAY-45 at 04d2364, LAY-46..LAY-89 at 8a50228 (report at c998fbb) and LAY-90..LAY-108 at 031a44c (report at 4576502). This is a further report on the feature, asked for by the orchestrator for the new approved scope; the AD-060 amendment authorizes one more pass of pictures and does not mention the Verifier, so the gate's "one Verifier per feature" warning stands.

## Findings

None - throwaway integration probes at d73e30e on a disposable database, outside the repo: owner, other user and visitor deck, empty deck, compact suggestions, precon, TWDA and "Meu estilo" in four states.

## Probes

"Rendered" is the HTML of a real request; "CSS" is read in the source or the compiled stylesheet, not seen in a browser.

- Text (LAY-109): rendered, no element carries `text-secondary` on any probed page; the utility is in no template or Ruby file. Contrast computed from the tokens on the five dark backgrounds: secondary at least 9.16:1, muted 5.08:1, success 9.75:1, accent 5.73:1.
- Search (LAY-110): rendered on the TWDA, a named submit before a labelled field; CSS, the button takes 1px + 2.5rem and the text starts at 3rem.
- Lines (LAY-111..LAY-114): rendered, "Action" and "Combat" share one `.deck-line-types` box on the owner's line, between the name and the controls. A single type is `visually-hidden`, so "Vampire" adds no third row to the crypt. CSS: "−" and "+" are 1.5rem wide and 24px high, 1px subtle border and small corners; crypt columns of at least 26rem only under `.deck-page`; the name uses `break-word`, and the controls drop below it up to 36rem.
- Suggestions (LAY-115, LAY-116): rendered, the active tab keeps `aria-current="page"`. CSS: bordered box, filled active tab at weight 600 without underline, an outline under forced colors; names underlined only on hover.
- Statistics (LAY-117, LAY-118): rendered, same text for owner, other user and visitor, shares without brackets, no control in the boxes, the note ends in "a soma pode passar de 100%.", "Faixa legal 60–90" in its own span; an empty deck renders zeros and "Nenhuma". CSS: 0.5rem rounded bars and legend chips only under `.stat-box`.
- "Meu estilo" (LAY-119, LAY-120): rendered, one panel holding the title, four pills, both boxes and the note; without cards, no panel and no signature. Three parts give two "•" with `aria-hidden="true"`; one part gives none. The title is "Assinatura do jogador" in the HTML, capitals by CSS. A clan named with `<b>` is escaped.
- Precon and TWDA: no stepper and no owner line; "Nx" is still the first element of every line; the types box is `display: contents` there.
- Authorization: another user's PATCH and DELETE of a deck and its suggestions are 404 with nothing changed; a private deck is 404 for another user and a visitor; a visitor to "Meu estilo" is redirected, and `?user_id=` shows nothing of the other user. The owner's 0, 1000 and `abc` are 422 and change nothing; 2 saves.

## Gate

Gate: fim do incremento / antes do merge | HEAD d73e30e | nível exigido N3 | executado N3 (sem modo dual; seleção manual, o projeto não tem `bin/testes-afetados`)
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/ci` -> EXIT=0
- Setup, RuboCop (382 files, no offenses), gem audit, importmap audit, Brakeman, Sass, seeds: pass
- Tests: Rails: 1661 runs, 13696 assertions, 0 failures, 0 errors, 0 skips
- HEAD identical before and after; the only changes in the tree are pictures under `captures/`, from the screens sub-agent working in parallel.
Não coberto: navegador (AD-014), pixels e `forced-colors`; cobertura sem medição no projeto. Veredito do gate: PASS.

## Notes

- Not measured, for lack of a browser: line heights, whether the crypt really falls to one column at 1024px, whether a word breaks between 36rem and the wide layout, the magnifier over the text, and overflow at 320, 768 and 1024px. The pictures decide.
- The stepper's box adds up to about 80px, not 78: 24 + 28 + 24, plus the outer border and the two dividers. LAY-105 says "cerca de", so it holds.
- The subtle border of the stepper has 1.0:1 to 1.2:1 against the dark backgrounds, so its limit is hardly visible at rest; LAY-112 asks for exactly that token. The signs, the number and the focus outline do not depend on it, and forced colors restore it.
- The 22px target noted at 031a44c is settled: both buttons are now 24 x 24px.
- `validate_verification.py` exits 1 on this report, for reasons outside it: `proofs.md` is at cf42613 and tasks.md changed after it; C2, C3, C12, C23 and C25 read "diverges"; and `screens.md` still has six "diverges" rows (precons, twda, twda-admin, deck, meu-estilo, estatisticas) from before S44-S48. They wait for the last pass of pictures and a new `check_proofs.py`.

Carried over from the 8a50228 report, not probed again:

- LAY-89, limit of the 250 ms delay: the panel is fixed at the window's bottom right corner while the card names sit in the centred column. In Node, a pointer that takes 400 ms finds the preview closed, and crossing another card's link on the way swaps the preview by the code of `show`. By keyboard, Tab from the link goes to the "Prévia" button beside it, not to the panel. The "Prévia" button keeps the preview open and is the sure way to the flip button. Not measured in a browser; check C21 by hand from a card at the left edge at 1440px, and raise the delay or place the panel near the card if it fails.
- C13-C22 read "pass (Walked)" in `proofs.md`, but the one `**Walked:**` line in tasks.md is from 2026-12-20, before this increment, and describes none of them. The modal's focus, the frame reloads, the bars at each width, the preview's flip and LAY-89 still need a walk on this code.
- The deck's lists and the suggestions each have their own preview panel in the same corner: one held open by "Prévia" in one list can overlap the one that opens in the other.
- The admin pages were not opened by the probes (404 for a non-admin); there the button rules rest on the search of the templates and on the suite.
- The capture's preview follows the pointer, beside the card; the app keeps the fixed corner of LAY-39, which is what makes the LAY-89 path long.
