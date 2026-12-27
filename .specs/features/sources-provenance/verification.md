# sources-provenance verification

verified_sha: 54be8db820eb6b5486cb8c7f03ce9bd823de8dc8
**Verdict**: PASS
**Proofs**: `proofs.md` at 98ccf74
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - probes on the test database with the files downloaded on 2026-12-27 from the three registry URLs: `Sources::SyncJob` with the real downloader imported 4212 cards, 5486 rulings, 3642 translations and 4736 decks; a second run recorded three `skipped` runs; a forced reimport of the three files created no new version; a ruling removed from `vtes.json` and restored was retired and republished with both rows kept.

## Notes

- `Catalog::CardImageDownload` rewrites `public/card-images/NOTICE.md` with the current date, and the daily synchronization now calls it, also when no image is copied.
- `twda_deck_copies/new` does not mark retired cards; the copied deck's page does. Q3 names import previews, not the copy screen.
- `Sources::KrcgCards` rejects the whole `vtes.json` if one card lacks `rulings` or `i18n`; all 4212 cards of the current file have both.
- Images copied at runtime into `public/card-images` are outside the `vtes_storage` volume of `config/deploy.yml` (read, not probed).
- The throwaway probe did not trigger a real regex timeout. SRC-23 and SRC-26 were judged by reading the code (only `score_rules` hold matchers, so the retry ends), with their existing tests raising the timeout by stub.
