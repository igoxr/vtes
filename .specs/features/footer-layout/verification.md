# footer-layout verification

verified_sha: 00d4ceec5587883606615971d844e880ff195b1f
**Verdict**: PASS
**Proofs**: `proofs.md` at 00d4cee
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - probes: stylesheet compiled at HEAD outside the repo (identical to `app/assets/builds/application.css`; the footer declarations read from it match FTR-01 to FTR-03; closed height computed 16.5 + 24 = 40.5px of the 44px seal) and the partial rendered by the real app (badge links to `/changelog` with its accessible name).

## Notes

- The owner has not approved this spec. Its `**Approved**` line quotes the coordinator and says the owner answered neither Q1 (panel below, inside the footer) nor Q2 (filled primary badge). PASS means the code matches the spec as written, not that the owner accepted those two choices; both still need the owner's word.
- Q2 is the likelier one to be changed: the owner asked for a theme "parecidos com o botão direitos", and "Créditos e direitos" is plain secondary text in the footer, while the badge is filled in the primary colour.
- Consequence of Q1: on card, precon and TWDA details the footer is not sticky (`data-page-frame="lean"`), so the open panel now extends the page downwards and may need a scroll to be seen; before, it opened upwards over the page. FTR-03 asks for this. Read from the CSS, not seen in a browser.
- The owner's sketch is not in the spec, only described, so the layout was judged against the criteria and not against the sketch.
- Nothing here was seen in a browser (out of scope in the spec). The heights are arithmetic from the CSS, and the FTR tests match declarations in the compiled CSS, not a rendered page.
- The passing `proofs.md` is not committed: the version in HEAD still records 0 pass, 5 fail at abf1e80.
