# Layout Refinements screens

**Verifier**: independent sub-agent (author != verifier) - lrf-Validador-2
**Round**: 2
**Code**: b77bcad (HEAD c21e0d2, only `.specs/` after it); round 2 of this pass was judged at 65ddd45 and 9297371, round 1 at 2a98160
**Pass**: a new pass; this is its round 2 (last). Round 1 (2a98160) left 2 pending rows (ID badge wrapping, fixed footer over the window); 63cbde5 fixed them and 65ddd45 built Item 12 (labels in uppercase, AD-051). Only the two card-detail pictures (the ones with a `differs` row) were retaken and only those rows reopened; the supporting shots and the chip were retaken too. The previous pass ended at 076d28a (round 2, every row `same` or accepted). The user then amended the spec (Items 4-11, Q14-Q26, AD-048..050, LRF-14..27), which changes the card page frame, its header bar and Decks Relacionados; the scope of what the pictures show changed by the user's decisions, so the pictures are judged again from a fresh inventory. After the 65ddd45 judgement the user answered the one pending row - asked "Última pendência: para o ID caber na linha do título, o nome da carta ficou menor (18px; na captura é maior, ~27px vs 35px). Como fechar?", answered "Título maior, ID pode quebrar" - and 9297371 builds that answer and nothing else. This stays round 2 (no third round): the pictures were retaken at 9297371 and only the title rows re-judged. The answer is taken as acceptance of the ID breaking off the title line only; a title still smaller than the capture, or other badges leaving the title line, are not covered by it. After the 9297371 judgement the user was asked "Restam 2 diferenças de título vs captura: (1) o nome da carta está em 22px (maior degrau do design system) e a captura tem ~35px; (2) na cripta (/cards/201733, 1344px) o grupo de badges (Vampire, Grupo 6, Capacidade 10, Cardinal, ID) desce junto para a linha abaixo do nome; na biblioteca ficam ao lado. Aceita para fechar o gate de telas?" and answered "Aceito só o tamanho; quero badges ao lado do nome": the 22px title is accepted, the badges below the name are not; b77bcad builds the badges beside the name (11px badges, smaller paddings, 24px column gap). Pictures retaken at b77bcad; only the title rows re-judged; still round 2.
**Pictures**: own, Chrome headless (CDP) at 1344×756, scale 1, server on 127.0.0.1:3998 with disposable DB `vtes_lrf_probe2` (official VEKN ZIP sha256 940cd736…, KRCG `twda.json`); anonymous unless the name says `logged`. The chip picture is two 1344×756 viewport shots of `/cards?kind=crypt` (Animalism after 1 and 2 clicks) cropped to 130×43 and placed side by side in 281×43.

User answers applied (verbatim, from `spec.md` `## Answers` and the coordinator's relay):
- (a) "Aceito as 3 (Recomendado)" - attribute values without icons (crypt and library), library Decks Relacionados below the 756px fold.
- (b) "Reintroduzir navbar enxuta" - the top navbar is present.
- (c) "Aceito (Recomendado)" - crypt Decks Relacionados below the fold under the navbar (asked with the section at y=693 and, logged in, the whole section below it).
- Q18 "Detalhe da carta de cripta e de biblioteca (Recomendado)" and Q19 "Sim, as três seguem o mesmo layout (Recomendado)" - sidebar and frame on the detail pages (`## Differences from the source`, y - AD-049).
- Q21 "Breadcrumb substitui o 'Voltar' (Recomendado)"; Item 11 "Gostei do posicionamento do breadcrumb" - the trail bar replaces the capture's back bar.
- Item 10 "mova o id: # para um chip ao final dos itens ao lado do nome da carta", Q25 "Cripta e biblioteca (Recomendado)", Q26 "Dentro de Decks Relacionados, acima de 'Meus decks' (Recomendado)" - ID badge and the winners link moved.
- Earlier approvals still applied: Rulings omitted (AD-045), aside keeps the existing deck form (AD-047), image placeholder (Q12), no `(superior)`/`[sup]` suffix (Item 2/Q4), two lists in Decks Relacionados (Q13), year beside the artist (Q2), Q1 structure only with project tokens/components/icons. Item 12: "Nos chips que apresentam as informações no visualizar cartas / cripta / precons coloque o texto dos títulos como uppercase e com uma fonte diferente (como a que era utilizada antes de intrudozirmos o chip)" (`## Differences from the source`, y - AD-051) - labels in uppercase.

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/card-detail-reference.running.png` (`/cards/201733`, crypt, anonymous) | `captures/card-detail-reference.png` | diverges | final (b77bcad): the badges are beside the name again (h1 x=616..923, badge group x=927..1296, both at y=116, sidebar expanded; collapsed: h1 488..795, group 799..1168, y=116); the only differing row left is the title size, 22px against the capture's larger title - user: "Aceito só o tamanho; quero badges ao lado do nome". Every other differing row is accepted, quoted in the inventory |
| `captures/card-detail-library.running.png` (`/cards/100199` Blood Doll, library, anonymous) | `captures/card-detail-reference.png` | diverges | final (b77bcad): `Blood Doll` with `Master` and `ID: #100199` beside it; the only differing row left is the title size, 22px - user: "Aceito só o tamanho; quero badges ao lado do nome". Every other differing row is accepted, quoted in the inventory |
| `captures/discipline-cycle-reference.running.png` (`/cards?kind=crypt`, Animalism chip after 1 and 2 clicks) | `captures/discipline-cycle-reference.png` | matches | unchanged since the previous pass: no suffix (Item 2/Q4); fill and height from the project's `btn-outline-secondary btn-sm` (Q1) |

Supporting pictures (no binding capture; evidence for the probes):

- `captures/card-detail-reference--bottom.running.png` - round 2: `/cards/201733` scrolled to the end: Decks Relacionados with `Decks vencedores com esta carta` above `Meus decks`, then the legal footer in the flow (y=695..756) below the content; the sticky sidebar keeps its links, the footer covers only the empty foot of its column.
- `captures/card-detail-reference--collapsed.running.png` - round 2: sidebar collapsed by the menu button at 1344px: trail bar and content take the full width (x=0..1344), `aria-expanded=false`; the state survives a reload; expanding again restores x=240.
- `captures/card-detail-reference--scrolled.running.png` - `/cards/201733` after scrolling 193px: navbar at y=0, trail bar still at y=56 (sticky), only over the content column (x=240..1344), sidebar from y=56.
- `captures/card-detail-reference--related-anon.running.png` - Decks Relacionados: `Bundles e precons` (`Sabbat V5 · PPower ×1` → `/precons/sv5-ppower`), `Decks vencedores com esta carta` (→ `/twda?card_id=201733`), `Meus decks` with "Nenhum deck adicionado ainda. Entre para adicionar a um deck" (→ `/session/new`).
- `captures/card-detail-reference--related-logged.running.png` - logged in: `Meus decks` lists `Probe Deck Alpha` (→ `/decks/1-probe-deck-alpha`); the Impressões collection form fits the column.
- `captures/card-detail-library--related-logged.running.png` - `/cards/100199` logged in: precon links and `Probe Deck Alpha`.
- `captures/card-detail-no-precon--related.running.png` - `/cards/100002`: "Nenhum bundle ou precon contém esta carta.", winners link, sign-in invitation.
- `captures/card-detail-reference--nojs.running.png` - `/cards/201733` with JavaScript disabled: sidebar expanded in its final place, no "Fechar menu" visible, no page or sidebar scrollbar.
- `captures/mobile-card.running.png` and `captures/mobile-card-menu.running.png` - 360×740: trail bar full width (`overflow-x: auto`), sidebar hidden; after the menu button, the sheet opens (x=0, 288px) with "Fechar menu" visible.
- `captures/precon-detail.running.png` - `/precons/sv5-ppower`: trail `Início / Precons / Sabbat V5 · PPower`, badges `Expansão Sabbat V5`, `Código PPower`, `Cripta 12`, `Biblioteca 77`, Lançamento card, lists `Cripta (12 cartas)` / `Biblioteca (77 cartas)` with quantity, link and type badges.
- `captures/twda-detail.running.png` - `/twda/13110`: trail `Início / Decks Vencedores / Gangrel Barons`, `Copiar para meus decks` at the end of the bar, badges `Evento …`, `Jogador Simon Reed`, `Resultado 2 GW · 4.5 VP · final 1.5 VP · vencedor`, `Cripta 12`, `Biblioteca 86`, summary cards, comment, lists.

### `captures/card-detail-reference.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| window: page only, no app navigation | differs | navbar on top (VTES, menu button, Biblioteca, Cripta, Precons, Decks Vencedores) - user: "Reintroduzir navbar enxuta"; sidebar on the left (Início; Cartas: Biblioteca, Cripta; Decks: Precons, Vencedores) - user: "Detalhe da carta de cripta e de biblioteca (Recomendado)", user: "Sim, as três seguem o mesmo layout (Recomendado)" (AD-049) |
| window: nothing fixed over the bottom of the page | same | round 2: the legal footer is in the flow at the end of the page (y=852 at the top of the page, 695..756 only once scrolled to the end, below the content); nothing covers the window or the content |
| header bar: `← Voltar ao catálogo`, `ID: #201733`, `Decks vencedores com esta carta` button | differs | trail bar `⌂ / Cripta / Aaradhya, The Callous Tyrant`, sticky under the navbar over the content column only - user: "Breadcrumb substitui o 'Voltar' (Recomendado)", user: "Gostei do posicionamento do breadcrumb"; ID and winners button moved per Item 10 (rows below) |
| two columns: image + Artistas + aside left, details right, content centred | same | columns at x=272..592 and 624..1312 (65rem content) |
| card image | same | placeholder (Q12) |
| title and badges on one line: `Vampire`, `Grupo 6`, `Capacidade` with red `10` pill, `Cardinal` | differs | final (b77bcad): `Aaradhya, The Callous Tyrant` (22px) with `Vampire`, `Grupo 6`, `Capacidade 10` (red pill), `Cardinal`, `ID: #201733` beside it on one line (badges 11px; 4px between name and first badge, the capture leaves about 12px). Title size accepted - user: "Aceito só o tamanho; quero badges ao lado do nome"; the badges beside the name are what the answer asked for |
| ID badge at the end of the badges (Item 10) | same | `ID: #201733` badge in the same style, last - user: "Cripta e biblioteca (Recomendado)" |
| ability box with bold `Sabbat cardinal:` / `+1 bleed` | same | |
| attribute cards, 3 columns, sentence-case labels, `Não informado` muted | same | |
| attribute values with icons | differs | only Clã has its icon - user: "Aceito as 3 (Recomendado)" |
| Disciplinas: 5 chips | same | each discipline's own superior icon, no suffix (Item 2/Q4) |
| Rulings | same | omitted (AD-045) |
| Impressões (Printings) table and row | same | `Sabbat V5`, `26/10/2025`, `PPower ×1` link, `Adicionar à coleção (Fazer login)` |
| Decks Relacionados below Impressões, visible in the window | differs | the section starts below the window (Impressões table ends at about y=680, the footer covers 695+) - user: "Aceito (Recomendado)" |
| Decks Relacionados content | same | `Bundles e precons`, `Decks vencedores com esta carta` link, `Meus decks` with the capture's sentence and link - user: "Dentro de Decks Relacionados, acima de 'Meus decks' (Recomendado)"; two lists (Q13) |
| Artistas: `Noora Hirvonen 2025` | same | (Q1, Q2) |
| aside | same | `Decks` box with the existing link (AD-047) |

### `captures/card-detail-library.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| window: page only, no app navigation | differs | navbar - user: "Reintroduzir navbar enxuta"; sidebar - user: "Detalhe da carta de cripta e de biblioteca (Recomendado)" (AD-049) |
| window: nothing fixed over the bottom of the page | same | round 2: footer in the flow at the end of the page (y=3411), not over the window |
| header bar: back link, ID, winners button | differs | trail bar `⌂ / Biblioteca / Blood Doll` - user: "Breadcrumb substitui o 'Voltar' (Recomendado)", user: "Gostei do posicionamento do breadcrumb" |
| title with type badge and ID badge on one line | differs | final (b77bcad): `Blood Doll` (22px) with `Master` and `ID: #100199` beside it on one line. Title size accepted - user: "Aceito só o tamanho; quero badges ao lado do nome" |
| ability box, flavor | same | |
| attribute cards, sentence-case labels | same | |
| attribute values with icons | differs | no icons - user: "Aceito as 3 (Recomendado)" |
| Disciplinas | same | `Não informado` |
| Impressões (Printings) | same | |
| Decks Relacionados below Impressões, inside the window | differs | below the window - user: "Aceito as 3 (Recomendado)" |

### `captures/discipline-cycle-reference.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| two rounded pills side by side, thin tan border | same | |
| basic chip: icon + `Animalism` | same | basic glyph + `Animalism` |
| superior chip: icon + `Animalism (superior)` | same | superior glyph + `Animalism`, no suffix (Item 2/Q4) |
| chip fill and height | same | project `btn-outline-secondary btn-sm` (Q1) |
