# Strategy Admin verification

verified_sha: afc279294d92d3017e9febf7c8262aa6a979e8bf
**Verdict**: PASS
**Proofs**: `proofs.md` at c3ca0c4
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - probes run at HEAD (throwaway Minitest outside the repo, test DB under the lock): admin PATCH of Bleed with type signals `action modifier|reaction` and `(` -> 302, saved, `Strategy::Config.load` and `points_for` run without exception and both patterns match literally (0 hits); admin PATCH of Bleed with `min_points=99999999999` -> `ActiveModel::RangeError`, `min_points` kept at 10, 0 audits.

## Notes

- Type signals are not compiled as regex. STRAT-26 and design.md (line 85) ask for regex syntax validation over card "texts and types", but the approved STRAT-01 fixes type matching as "case-insensitive substring matching", and `Strategy::Config::Matcher` does `card_type.downcase.include?(pattern)`. Validating a type pattern as a regex would refuse valid substrings such as `(`; skipping it keeps the R6 purpose, because a substring can neither raise `RegexpError` nor time out during an import (probe above). The form labels the source "Tipo da carta (trecho)". A pattern written with regex syntax in a type signal saves and silently matches nothing. Recommend aligning the STRAT-26 wording and design.md line 85 with STRAT-01 in a later spec edit. This is not a finding.
- An integer past 4 bytes (`min_points`, `tie_break_position`, `position`, `alternative_group`, `min_quantity`) raises `ActiveModel::RangeError` (500) instead of a 422 with a field error. Nothing is written and no audit is appended, so the rejection stays atomic.
- Swapping the `card_id` of two existing rows of one signature in a single submission passes `cards_are_distinct` but hits the unique index `(combo_signature_id, card_id)` row by row: 500 with rollback. Not probed (not Major).
- An update that changes nothing appends no audit record (`ConfigAudit.record!` writes only when a field differs). Reactivation (false -> true) is recorded as `update`.
- Strategy deactivation keeps decks displayed (STRAT-24/P6): `Strategy::Correction` and the correction select use `Strategy.active` only for new choices; stored decks are not touched by any admin controller.

## Gate (dimensionar-gate-de-testes)

Gate: feature strategy-admin | base f01bc5d | required N3 | executed N3 (no dual mode)
`flock /tmp/vtes-test-db.lock env PGHOST=/var/run/postgresql PGUSER=postgres PGPASSWORD=root RAILS_ENV=test PARALLEL_WORKERS=2 bin/rails test` at afc2792: 1352 runs, 10855 assertions, 0 failures, 0 errors, 0 skips, EXIT=0. Tree clean before and after.
Not covered by this run: the other `bin/ci` steps (rubocop, bundler-audit, importmap audit, brakeman, seed replant), which `proofs.md` shows green as the Build at c3ca0c4 (HEAD differs only in `.specs/`); browser checks (none required, no binding capture).
