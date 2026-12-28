# LESSONS - auto-maintained by scripts/lessons.py

> Machine-owned. Do NOT hand-edit. Changes are overwritten on the next `lessons.py` write.
> Canonical state lives in `.specs/lessons.json`. Edit lessons only via the script.
> promote_threshold=2 distinct features · window_days=45 · quarantine_threshold=2

## Confirmed (load these at Plan/Checks)

Corroborated across multiple features. Safe to apply as guidance.

_none_

## Candidates (under observation - do NOT load as guidance yet)

Seen once or not yet corroborated. Tracked, not trusted.

### L-001 - Test concurrent writes with real threads and commits whenever derived state is computed from several rows of the same parent, and lock the parent before reading them.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `models/deck` · harmful: 0
- features: strategy-user-decks
- evidence: app/models/deck_card.rb (verification.md: corrida update x update) (models/deck)
- last seen: 2026-12-20T00:50:58Z

### L-002 - When changing a row's minimum column width, compute it against every container that renders the row before committing; CSS tests alone miss overflow into the neighbouring box.
- signal: `spec_deviation` · recurrence: 1 feature(s) · scope: `assets/stylesheets` · harmful: 0
- features: layout-adjustments
- evidence: LAY-122/LAY-104 (verification.md 91edc37) (assets/stylesheets)
- last seen: 2026-12-26T19:51:17Z

### L-003 - Regra que recusa texto por regex: testar variantes com dois-pontos, por extenso e dominios com caminho, nao so os exemplos da spec.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `test/test_helpers` · harmful: 0
- features: version-routine
- evidence: CHG-10 (test/test_helpers)
- last seen: 2026-12-28T10:26:01Z

## Quarantined (failed when applied - ignore)

A confirmed lesson that recurred alongside failure. Kept for the maintainer to review.

_none_
