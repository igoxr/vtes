# layout-0-6-3 proofs

**HEAD**: b653a5b
**Tree**: clean
**Shell**: /usr/bin/bash -o pipefail
**Result**: 32 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| LY3-01 | `run footer` | pass |
| LY3-02 | `run footer` | pass |
| LY3-03 | `run footer` | pass |
| LY3-04 | `run footer` | pass |
| LY3-05 | `run footer` | pass |
| LY3-06 | `run footer` | pass |
| LY3-07 | `run footer` | pass |
| LY3-08 | `run footer` | pass |
| LY3-09 | `run footer` | pass |
| LY3-10 | `run footer` | pass |
| LY3-11 | `run footer` | pass |
| LY3-12 | `run footer` | pass |
| LY3-13 | `run footer` | pass |
| LY3-14 | `run footer` | pass |
| LY3-15 | `run footer` | pass |
| LY3-16 | `run footer` | pass |
| LY3-17 | `run footer` | pass |
| LY3-18 | `run footer` | pass |
| LY3-19 | `run footer` | pass |
| LY3-20 | `run footer` | pass |
| LY3-21 | `run footer` | pass |
| LY3-22 | `run footer` | pass |
| LY3-23 | `run footer` | pass |
| LY3-24 | `run footer` | pass |
| LY3-25 | `run footer` | pass |
| LY3-26 | `run footer` | pass |
| LY3-27 | `run footer` | pass |
| LY3-28 | `run footer` | pass |
| LY3-29 | `run footer` | pass |
| LY3-30 | `run footer` | pass |
| LY3-31 | `run footer` | pass |
| Build | `flock /tmp/vtes-test-db.lock env PGHOST=127.0.0.1 PGPORT=5433 PGUSER=postgres PGPASSWORD="$(docker inspect vte` | pass |

## Output

`Run footer` - exit 0

```
Layout063AssistantTest# LY3-30 discipline marks have no border or background anywhere and keep the superior colour = 0.07 s = .
Layout063AssistantTest# LY3-24 the chat card has its own header: avatar, context, actions and a menu = 0.23 s = .
Layout063AssistantTest# LY3-23 only the user's own action writes the deck, and editing by hand spends no quota = 0.33 s = .
Layout063AssistantTest# LY3-22 the panel changes and removes cards and returns to the same conversation = 0.31 s = .
Layout063AssistantTest# LY3-22 another user's conversation is not a return address = 0.12 s = .
Layout063AssistantTest# LY3-19 the history starts closed, excludes the deck list and follows the deck context = 0.45 s = .
Layout063AssistantTest# LY3-08 a conversation with a deck has the chat first and the deck panel beside it = 0.20 s = .
Layout063AssistantTest# LY3-20 narrow screens have the Assistente and Deck tabs, chat first and open by default = 0.29 s = .
Layout063AssistantTest# LY3-26 the deck panel keeps its header and scrolls crypt and library in their own box = 0.23 s = .
Layout063AssistantTest# LY3-17 the themes are two-column cards with title and description, above the messages = 0.22 s = .
Layout063AssistantTest# LY3-14 the sources are folded under their count, unofficial ones told in the closed title = 0.07 s = .
Layout063AssistantTest# LY3-11 the panel lists crypt and library in one column with the line controls, and nothing else = 0.23 s = .

Finished in 6.379003s, 6.1138 runs/s, 48.9105 assertions/s.
39 runs, 312 assertions, 0 failures, 0 errors, 0 skips
```
