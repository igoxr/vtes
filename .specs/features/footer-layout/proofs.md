# footer-layout proofs

**HEAD**: 787146a
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 5 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| FTR-01 | `run footer` | pass |
| FTR-02 | `run footer` | pass |
| FTR-03 | `run footer` | pass |
| FTR-04 | `run footer` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vte` | pass |

## Output

`Run footer` - exit 0

```
Run options: -v --seed 11060

# Running:

VersionIndicatorTest# VER-04 the footer keeps the seal, the notice and the credits beside an in-flow indicator = 0.57 s = .
VersionIndicatorTest# VER-01 the running version is the content of VERSION, held in a constant read at boot = 0.00 s = .
VersionIndicatorTest# VER-02 a missing or malformed VERSION stops the read that runs at boot = 0.01 s = .
VersionIndicatorTest# VER-03 every page shows the version once in the footer, linked to the history, with and without session = 0.63 s = .
FooterLayoutTest# FTR-04 closed, the two lines fit inside the seal height = 0.02 s = .
FooterLayoutTest# FTR-03 open, the panel flows below the notice and the version = 0.07 s = .
FooterLayoutTest# FTR-01 the version is a filled, one-line badge that still links to the history = 0.03 s = .
FooterLayoutTest# FTR-02 closed, the credits sit under the one-line notice and the version spans both rows = 0.06 s = .

Finished in 0.902720s, 8.8621 runs/s, 85.2978 assertions/s.
8 runs, 77 assertions, 0 failures, 0 errors, 0 skips
```
