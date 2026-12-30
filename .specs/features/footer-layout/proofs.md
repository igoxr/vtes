# footer-layout proofs

**HEAD**: 780e265
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 6 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| FTR-01 | `run footer` | pass |
| FTR-02 | `run footer` | pass |
| FTR-03 | `run footer` | pass |
| FTR-04 | `run footer` | pass |
| FTR-05 | `run footer` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vte` | pass |

## Output

`Run footer` - exit 0

```

# Running:

VersionIndicatorTest# VER-02 a missing or malformed VERSION stops the read that runs at boot = 0.87 s = .
VersionIndicatorTest# VER-01 the running version is the content of VERSION, held in a constant read at boot = 0.00 s = .
VersionIndicatorTest# VER-04 the footer keeps the seal, the notice and the credits beside an in-flow indicator = 1.20 s = .
FooterLayoutTest# FTR-04 the closed footer keeps the seal height from 48rem and reserves two rows below it = 0.07 s = .
VersionIndicatorTest# VER-03 every page shows the version once in the footer, linked to the history, with and without session = 0.50 s = .
FooterLayoutTest# FTR-02 closed, the two-line notice has the credits button on its right, before the version = 0.16 s = .
FooterLayoutTest# FTR-01 the version is a filled, one-line badge that still links to the history = 0.07 s = .
FooterLayoutTest# FTR-03 open, the panel flows in two columns below the notice and the button = 0.16 s = .
FooterLayoutTest# FTR-05 the credits control is a filled wine button with a chevron that turns down when open = 0.15 s = .

Finished in 1.918741s, 4.6906 runs/s, 56.2869 assertions/s.
9 runs, 108 assertions, 0 failures, 0 errors, 0 skips
```
