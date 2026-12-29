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

### L-004 - When a shared input of a stored classification changes, enumerate every table that stores that classification (Deck and Twda::Deck), not only the one the design names.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `models/reclassification` · harmful: 0
- features: formats-rulesets
- evidence: FMT-27 verification F1 (models/reclassification)
- last seen: 2026-12-28T14:50:56Z

### L-005 - A new rule over stored state needs a one-time deploy step that re-judges existing rows; event-driven recalculation only sees later changes.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `db/migrate` · harmful: 0
- features: formats-rulesets
- evidence: FMT-26 verification F2 (db/migrate)
- last seen: 2026-12-28T14:50:56Z

### L-006 - When two job types write the same rows, test them running together, not only each against itself.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `jobs` · harmful: 0
- features: knowledge-base
- evidence: app/models/knowledge/sync.rb (jobs)
- last seen: 2026-12-28T20:02:22Z

### L-007 - A guard comparing counts must count the same unit on both sides, tested with repeated input values.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `validation` · harmful: 0
- features: knowledge-base
- evidence: app/models/knowledge/ingestion.rb (validation)
- last seen: 2026-12-28T20:02:22Z

### L-008 - A ranking guarantee must be tested with more competing rows than the candidate limit.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `search` · harmful: 0
- features: knowledge-base
- evidence: app/models/retrieval/hybrid_search.rb (search)
- last seen: 2026-12-28T20:02:22Z

### L-009 - Test each exemption of a filtering rule under every intent or role where the neighbouring rule still applies, asserting the outcome the criterion states
- signal: `weak_test` · recurrence: 1 feature(s) · harmful: 0
- features: assistant-chat
- evidence: app/models/assistant/guard.rb:34
- last seen: 2026-12-29T04:45:28Z

### L-010 - Test a mandatory fallback message together with every optional output that can coexist with it
- signal: `weak_test` · recurrence: 1 feature(s) · harmful: 0
- features: assistant-chat
- evidence: app/models/assistant/answerer.rb:66
- last seen: 2026-12-29T04:45:28Z

### L-011 - Test a total time limit with a reply that arrives after the deadline, not only with a call refused before it starts
- signal: `weak_test` · recurrence: 1 feature(s) · harmful: 0
- features: assistant-chat
- evidence: app/models/assistant/answerer.rb:101
- last seen: 2026-12-29T04:45:28Z

### L-012 - Assert cost and usage records on failed external calls that the provider still charges
- signal: `weak_test` · recurrence: 1 feature(s) · harmful: 0
- features: assistant-chat
- evidence: app/models/ai/chat/anthropic.rb:12
- last seen: 2026-12-29T04:45:28Z

## Quarantined (failed when applied - ignore)

A confirmed lesson that recurred alongside failure. Kept for the maintainer to review.

_none_
