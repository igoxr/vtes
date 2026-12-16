# Layout Refinements screens

**Verifier**: independent sub-agent (author != verifier) - lrf-Validador-2
**Round**: 2
**Code**: 2dc3871 (HEAD bd958c9, only `.specs/` after it); round 2 was first judged at efcb987, round 1 at f729de5
**Round 2 scope**: only the pictures with a `differs` row were retaken (both card-detail pictures, plus the supporting shots; the chip was retaken too and is unchanged); only those rows were reopened. This is still round 2, not a third round: after the efcb987 judgement the user decided the three remaining rows (accepted verbatim) and, asked whether the card page should stay without navbar and sidebar, chose "Reintroduzir navbar enxuta"; 2dc3871 builds that decision and nothing else. The pictures were retaken at 2dc3871 and the reopened rows re-judged against them. User answers, verbatim: (a) to "Restam 3 diferenças visuais (sem rodada 3). Aceita registrar seu aceite verbatim em screens.md…" - "Aceito as 3 (Recomendado)" (crypt attribute icons, library Tipo icon, library Decks Relacionados below the fold; icon choice goes to the backlog); (b) to "A página da carta ficou sem navbar e sidebar… Mantém assim?" - "Reintroduzir navbar enxuta".
**Pictures**: own, Chrome headless (CDP) at 1344×756, scale 1, server on 127.0.0.1:3998 with disposable DB `vtes_lrf_probe2` loaded from the official VEKN ZIP (sha256 940cd736…); anonymous unless the name says `logged`.

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/card-detail-reference.running.png` (`/cards/201733`, crypt, anonymous) | `captures/card-detail-reference.png` | diverges | 1 row differs, accepted afterwards by the user (to the question on the crypt fold with the slim navbar) - user: "Aceito (Recomendado)": the capture draws the Decks Relacionados sentence "Nenhum deck adicionado ainda. Entre para adicionar a um deck" inside the 756px window; the picture shows the heading at y=693 and the `Bundles e precons` list, and the `Seus decks` sentence falls below the window (logged in, the whole section is below it). The other two differing rows (attribute icons; slim navbar) are accepted by answers (a) and (b), quoted in the inventory |
| `captures/card-detail-library.running.png` (`/cards/100199` Blood Doll, library, anonymous) | `captures/card-detail-reference.png` | diverges | 3 rows differ, all accepted: attribute values without icons and Decks Relacionados below the 756px window - user: "Aceito as 3 (Recomendado)"; slim navbar without sidebar - user: "Reintroduzir navbar enxuta" |
| `captures/discipline-cycle-reference.running.png` (`/cards?kind=crypt`, Animalism chip after 1 and 2 clicks) | `captures/discipline-cycle-reference.png` | matches | no row differs once the approved departures are applied (no suffix: Item 2/Q4; fill and height from the project's `btn-outline-secondary btn-sm` component and tokens: Q1) |

Approved departures applied as `same` (not counted above): Rulings omitted (`## Differences from the source`, y - AD-045); aside keeps the existing deck form instead of the two "Coleção / Decks" buttons (y - AD-047); card image is the design-system placeholder (Q12, Assumptions `y`); no `(superior)`/`[sup]` suffix, superior shown by the icon (Item 2 / Q4); Decks Relacionados holds two lists, precons and the user's decks (Q13); year beside the artist (Q2); Q1 "Só estrutura" with `--bs-*` tokens, app/shared components and project icons, no Google Fonts nor Lucide - covers the serif title face and colour, the Lucide trophy and pencil icons, badge/box/chip colours and chip size.

Supporting pictures (not compared with a capture; evidence for LRF-12 states and LRF-08/09):

- `captures/card-detail-reference--related-anon.running.png` - `/cards/201733` scrolled to Decks Relacionados (round 2, efcb987): Decks Relacionados below Impressões; "Bundles e precons" lists `Sabbat V5 · PPower ×1` linking `/precons/sv5-ppower`; "Seus decks" shows "Nenhum deck adicionado ainda. Entre para adicionar a um deck" linking `/session/new`.
- `captures/card-detail-reference--related-logged.running.png` - same card logged in as the probe user (round 2: the Impressões table and its collection form fit the column, no horizontal scroll; the form wraps on three lines): "Seus decks" lists `Probe Deck Alpha` linking `/decks/1-probe-deck-alpha` (another user's deck with the card and the probe user's empty deck are not listed).
- `captures/card-detail-library--related-logged.running.png` - `/cards/100199` logged in: 55 precon links (`/precons/anarchs-pag` …) and `Probe Deck Alpha`.
- `captures/card-detail-no-precon--related.running.png` - `/cards/100002` (no precon): "Nenhum bundle ou precon contém esta carta." and the sign-in invitation.
- `captures/precon-detail.running.png` - `/precons/sv5-ppower`: name, back link, Expansão/Código/Lançamento, "Cripta (12 cartas)" table with Qtd./Carta/Tipo. No binding capture exists for this page.

### `captures/card-detail-reference.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| window: the page fills the browser viewport, no app navigation | differs | final: slim navbar on top (VTES, Biblioteca, Cripta, Precons, Decks Vencedores), no sidebar; the page fills the rest of the viewport - user: "Reintroduzir navbar enxuta" |
| header bar: `← Voltar ao catálogo`, `ID: #201733` on the left, plain text | same | link underlined; same text and order |
| header bar: `Decks vencedores com esta carta` button on the right with a trophy icon | same | same button and copy; no Lucide trophy (Q1) |
| two columns: card image + Artistas + aside on the left, details on the right | same | |
| card image: card art | same | design-system placeholder with the card name (Q12 approved) |
| title: `Aaradhya, The Callous Tyrant` in a gold serif face | same | same text in the project's sans-serif face, white (Q1: no Google Fonts, project tokens) |
| title badges: `Vampire`, `Grupo 6`, `Capacidade` with a red `10` count pill, `Cardinal` (badge colours per Q1 tokens) | same | round 2: `Vampire`, `Grupo 6`, `Capacidade` with a red `10` pill, `Cardinal` |
| ability box: `Sabbat cardinal:` and `+1 bleed.` in bold (box colour per Q1 tokens) | same | round 2: `Sabbat cardinal:` and `+1 bleed` in bold |
| attribute cards: 3 columns, Tipo, Clã, Seita / Título, Capacidade, Grupo / Caminho, Também conhecida como, Características / Banida | same | same cards, same order, same 3-column grid |
| attribute card labels in Title case (`Tipo`) | same | round 2: sentence case (`Tipo`, `Também conhecida como`) |
| attribute card values with icons (Vampire, Ventrue, Sabbat, crown, blood drop, path) | differs | final: only Clã has its icon (`Ventrue`); Tipo, Seita, Título, Capacidade and Caminho have none - user: "Aceito as 3 (Recomendado)" |
| `Título` value `Cardinal` | same | round 2: `Cardinal` |
| empty values `Não informado` muted | same | |
| Disciplinas: heading and 5 chips, each with its discipline icon and `[sup]` | same | 5 chips, each with that discipline's own superior icon (diamond form from the project's icon font), no `[sup]` (Item 2/Q4, Q1) |
| Arbitragens / Rulings section | same | omitted (AD-045 approved) |
| Impressões: heading `Impressões (Printings)`, table Expansão / Data de lançamento / Segmentos / Coleção | same | round 2: heading `Impressões (Printings)`; same columns; header row filled brown (Q1 tokens) |
| Impressões row: `Sabbat V5`, `26/10/2025`, `PPower ×1`, `Adicionar à coleção (Fazer login)` | same | round 2: `Sabbat V5`, `26/10/2025`, `PPower ×1` (link to the precon, LRF-10), `Adicionar à coleção (Fazer login)` |
| Decks Relacionados below Impressões, visible inside the 756px window | differs | final: heading `Decks Relacionados` at y=693 and the `Bundles e precons` list (`Sabbat V5 · PPower ×1`) inside the window; the `Seus decks` sentence the capture draws ("Nenhum deck adicionado ainda. Entre para adicionar a um deck") is below 756px. Not covered by answer (a), which names only the library fold; accepted separately - asked "Última pendência do gate de telas: na cripta (/cards/201733), com a navbar enxuta, 'Decks Relacionados' começa em y=693 e a frase 'Nenhum deck adicionado ainda. Entre para adicionar a um deck' cai abaixo da dobra de 756px (logado, a seção inteira). Aceita essa diferença?", user: "Aceito (Recomendado)". (At efcb987 this row was marked `same` with the same sentence just below the window; that was lenient, and the slim navbar now pushes the section 36px further down.) |
| Decks Relacionados content: `Nenhum deck adicionado ainda. Entre para adicionar a um deck` | same | two lists per Q13: `Bundles e precons` (precon links) and `Seus decks` with that exact sentence and link |
| Artistas: pencil icon, `Noora Hirvonen`, `2025` | same | no Lucide pencil (Q1); `2025` beside the name (Q2) |
| aside `Coleção / Decks` with two buttons | same | box `Decks` with the existing link/form (AD-047 approved) |

### `captures/card-detail-library.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| window without app navigation | differs | final: slim navbar, no sidebar - user: "Reintroduzir navbar enxuta" |
| header bar: back link, `ID: #100199`, Decks vencedores button | same | no Lucide trophy (Q1) |
| two columns, image placeholder on the left | same | placeholder (Q12) |
| title with type badge | same | `Blood Doll` with `Master` badge (face and colours per Q1) |
| ability box | same | text and flavor (`Texto de ambientação: Não informado`) in a bordered box |
| attribute cards grid, 3 columns, `Não informado` for missing values | same | library fields (Custo em pool/sangue/convicção, Requisito, Capacidade (biblioteca)…) |
| attribute labels Title case | same | round 2: sentence case |
| attribute values with icons | differs | final: no icon on any value (Tipo `Master`) - user: "Aceito as 3 (Recomendado)" |
| Disciplinas section | same | `Não informado` |
| Impressões heading `Impressões (Printings)` | same | round 2: `Impressões (Printings)` |
| Decks Relacionados below Impressões, inside the window | differs | final: below the window; Impressões starts at y=691 - user: "Aceito as 3 (Recomendado)" |

### `captures/discipline-cycle-reference.running.png`

Made from two 1344×756 viewport shots of `/cards?kind=crypt`, after the first click (basic) and the second click (superior) on the Animalism chip, each cropped to 130×43 and placed side by side in a 281×43 picture.

| Element | Result | Picture draws |
| --- | --- | --- |
| two rounded pills side by side, thin tan border | same | |
| basic chip: discipline icon + `Animalism` | same | basic glyph + `Animalism` |
| superior chip: superior icon + `Animalism (superior)` | same | superior glyph + `Animalism`, no suffix - Item 2: "quando for superior não exibir o sufixo (superior), alternado apenas o ícone" |
| chip fill: dark maroon (rgb 34,14,17) | same | selected chips filled brown (rgb 61,45,34), the project's `btn-outline-secondary` checked state (Q1 tokens/components) |
| chip height about 25px, type size small | same | chip about 31px high, the project's `btn-sm` (Q1) |
