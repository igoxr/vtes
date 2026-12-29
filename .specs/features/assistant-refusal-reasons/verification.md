# Assistant Refusal Reasons verification

verified_sha: 9824ca54898368d6254e1e6902336cbcdd9c3826
**Verdict**: PASS
**Proofs**: `proofs.md` at 15c6115
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - probes run: refusal with valid, unknown-card and junk proposals (only the validated one is drawn); malformed model shapes; queue and run expiry with the admin list; cut, refused, 401, 429 and 500 replies through the three adapters; migration down and up.

## Notes

- A question that expires in the queue (`queue_timeout`) gets `cut_or_timeout`, so the page says the answer was cut or late although it never started. RSN-04 ("exceeds its time") and RSN-05 ("queue") both could claim it; the admin list still shows `queue` and `queue_timeout`.
- A question expired by the retention sweep while running records `timeout` and its category but no stage; the list shows "-".
- A model or content-filter refusal (`model_refused`) shows the `no_citations` text, "fora do formato". The code keeps the difference for the admin.
- A reply whose `parts` is missing or is not a list is `no_citations` without the `malformed` code (`Reply.strict`).
- Existing before this change (by reading the job at fa2ba7d, not probed there): a NUL character in the model's search query makes both the write and `fail!` raise, so the question stays pending, with no category, until the sweep expires it.
- The Ollama adapter now fails any reply with `done_reason: "length"`, even if its JSON happened to be complete. That is what RSN-04 asks; not checked against a real Ollama.
- `proofs.md` was taken at 15c6115; the only commit after it adds `proofs.md` itself.
- With a linked deck, its data counts as evidence: a deck question with no passage found recorded hits 0, evidence 4. The admin column "Trechos (achados / enviados)" then reads `0 / 4`, and uncited parts give `no_citations`, not `no_source`. RSN-02 and RSN-03 hold literally.
