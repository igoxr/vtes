# footer-layout proofs

**HEAD**: b2400d9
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

VersionIndicatorTest# VER-02 a missing or malformed VERSION stops the read that runs at boot = 1.14 s = .
VersionIndicatorTest# VER-04 the footer keeps the seal, the notice and the credits beside an in-flow indicator = 0.35 s = .
VersionIndicatorTest# VER-03 every page shows the version once in the footer, linked to the history, with and without session = 1.52 s = .
VersionIndicatorTest# VER-01 the running version is the content of VERSION, held in a constant read at boot = 0.04 s = .
FooterLayoutTest# FTR-02 closed, the two-line notice has the credits button on its right, before the version = 0.16 s = .
FooterLayoutTest# FTR-03 open, the panel flows in two columns below the notice and the button = 0.10 s = .
FooterLayoutTest# FTR-04 the closed footer keeps the seal height from 48rem and reserves two rows below it = 0.29 s = .
FooterLayoutTest# FTR-01 the version is a one-line badge styled like the credits button, still linking to the history = 0.13 s = .
FooterLayoutTest# FTR-05 the credits control is a filled wine button with a chevron that turns down when open = 0.24 s = .

Finished in 2.308317s, 3.8989 runs/s, 54.5852 assertions/s.
9 runs, 126 assertions, 0 failures, 0 errors, 0 skips
```
