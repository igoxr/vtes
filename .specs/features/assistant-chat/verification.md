# Assistant Chat verification

verified_sha: 2fd56dbb18eb395d99797d90257156447c58fcf2
**Verdict**: FAIL
**Proofs**: `proofs.md` at d8added
**Verifier**: independent sub-agent (author != verifier)

## Findings

| Finding | Probe | Fix | Closed |
| --- | --- | --- | --- |
| V1. A rules or ruling question shows as "fato" a part that cites only a deck datum (AST-16 drops every part without L1 or L2 there and gives no deck exemption). `app/models/assistant/guard.rb:34` | intents `rules_question` and `ruling_question`, one L1 passage retrieved, part "A mão tem 9 cartas." kind fato, rule false, sources [D1]: shown as fato, refusal false (expected: dropped, refusal of AST-18) | remove `&& !datum` from the RULES line | |
| V2. A part marked as rule and resting on a datum of the linked deck is dropped, though AST-15 exempts the deck datum, so the user gets a wrong refusal. `app/models/assistant/guard.rb:32` | `deck_analysis`, part "Sua cripta tem 0 cartas, abaixo do mínimo de 12." kind fato, rule true, sources [D1]: parts empty, "Não há evidência suficiente" on the page (expected: part shown) | add `&& !datum` to the rule line; the AST-15 test in `guard_test.rb` ("regra do deck") asserts the opposite and must follow the spec | |
| V3. When no part remains but the model returned changes, the refusal is not shown, even in a rules question (AST-17, AST-18). `app/models/assistant/answerer.rb:66` | `rules_question`, only part a fato without source, plus a change add 1: parts empty, refusal false, no refusal text, "Aplicar" shown; same with `deck_building` and empty parts (expected: refusal) | keep the guard's refusal whatever the proposal is; if a change-only answer is wanted outside strict intents, that needs the owner's answer, since AST-17 has no exception | |
| V4. An answer that arrives after the total time of the question is stored as completed instead of failed (AST-48), and its quota unit is not returned (AST-51). `app/models/assistant/answerer.rb:101`, `app/models/ai/chat/http.rb:47` | scripted second call ending 700 s after the start, limit 600: status completed (expected: failed, timeout). Real Ollama adapter against a loopback server sending one byte each 0.5 s, timeout 1: returned a response after 4.0 s | in `Answerer#complete` raise `:timeout` when `@deadline` has passed after the call; bound the whole exchange in `Http#perform`, whose open, write and read limits count separately and per read | |
| V5. A question that fails because the output was cut records neither the tokens nor the cost of that call, which the user's provider charges (AST-53 covers failures too). `app/models/ai/chat/anthropic.rb:12`, `app/models/ai/chat/openai_compatible.rb:20`, `app/models/assistant/answerer.rb:102` | real Anthropic and OpenAI adapters over a stubbed transport, prices 5 and 25 per million, usage 1000/100 then 5000/16000 with `max_tokens` / `length`: recorded 1000/100 and 0.0075 (expected 6000/16100 and 0.4325) | carry the usage of the reply out with the error, or judge the stop reason after the tokens are added | |

## Notes

- `ASSISTANT_LIMIT_TIME_ZONE` with an invalid name raises `ArgumentError: Invalid Timezone` on every question instead of using the default and logging, as the parameters section says (probed). `app/models/assistant/settings.rb:35`. `ASSISTANT_PURGE_SCHEDULE` has no validation either (read, not probed).
- V1 and V2 look like one slip: the deck datum exemption sits on the AST-16 line (`guard.rb:34`) instead of the AST-15 line (`guard.rb:32`). In a rules question AST-16 still drops a part resting only on the deck.
- `User` has no association to conversations and questions, and the foreign keys to users do not cascade: destroying a user who used the assistant should fail. No screen or task destroys users today (read, not probed).
- A question whose worker died blocks new ones in every conversation until its own page is opened or the daily purge runs; this is what AST-50 says. `/assistant` does not expire it.
- `faithfulness` in `assistant:evaluate` counts parts with any source; it does not measure whether the passage supports the sentence, which the spec's Riscos expects from AST-60.
- One worker thread serves local and remote questions, so a local answer of minutes holds users with their own key.
- `Net::HTTPBadResponse` is not among the errors `Http#call` maps; in the key registration it would be a server error (read, not probed).
- Checked by reading, with no defect found: ownership and 404s, quota consume and release, apply (lock, fingerprint, repeat, rollback), key handling, delimiters, provider choice without fallback, purge, provider and model administration (a model cannot be moved to another provider). Encryption keys from the environment are effective (probed).
- The proofs were taken at d8added. 2fd56db changed no code but edited `tasks.md`, so the gate asks for `check_proofs.py` again. The Verifier did not rerun the suite. No real provider was called.
