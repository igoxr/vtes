# Rodapé verification

verified_sha: 780e265f6ea85eda02a91a39e1df52a27bcff6c0
**Verdict**: PASS
**Proofs**: `proofs.md` at 780e265
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - one probe run: the real partial rendered at HEAD (bold first sentence, summary with chevron, two-paragraph panel, version link with its accessible name); everything else was judged by reading the diff and the CSS, not in a browser.

## Notes

- The open print contradicts FTR-03: in `/tmp/lt-footer-aberto.png` the panel ends with the notice (x = 1371) and does not go under the button (x = 1386 to 1531). The code follows FTR-03 and the owner's words in item 85 ("ocupasse o espaço também abaixo do botão"), and the prints are not bound as captures. Item 85 complains of exactly what the print draws (panel aligned only to the paragraph), so the explicit words support FTR-03; Q3 also asks for "igual nos prints", so the owner should be told. Not blocking.
- "Largura máxima centralizada dos prints" is left out by the author's reasoning (it would move the version); no quoted answer confirms it.
- Version element: its declarations are the same as at the approved c09209d except the grid column (3 to 4), needed for the new button column; markup unchanged.
- N2 by arithmetic, not measured: from 48rem the row is max(44 seal, 33 notice, 34 button) = 44px, plus 17px of padding and border = 61px = 3.8125rem. Below 48rem the content needs about 88px of the 92px reserved, if the button stays on one line.
- `.rd-legal__panel` is content-box (existing rule in `_base.scss`), so its outer height can reach 50vh + 34px.
- The panel's placement depends on `::details-content` and on `display: contents` on `<details>`; a browser without them was not checked.
- The tests assert CSS declarations, not rendered geometry; the look was not compared with the prints in a browser.
