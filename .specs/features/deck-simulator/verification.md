# deck-simulator verification

verified_sha: 0593c56c9825fe58f3bc81acfc5f7a0771a5c457
**Verdict**: PASS
**Proofs**: `proofs.md` at a253cd0
**Verifier**: independent sub-agent (author != verifier)

## Findings

None - hypergeometric against brute force (population 1 to 9, 0 mismatches); variant with zeroed quantity plus added lines, card only in the variant, library and crypt zeroed, n = k = section size, deck lines and update time unchanged; blank seed with quantity changes and an added line (one redirect, same result on reload, resubmit of the rendered form in both modes); 100,000 samples, 200-card section, n = 200, with a variant.

## Notes

- N4 / SIM-24: the worst case probed (100,000 samples, 200-card library, n = 200, saved deck plus variant) answered in 4.4 s in the test environment, about 2.2 s per version, against the "about 1 s per version" of the spec's assumption. Bounded; there is no per-user rate limit, as the spec records.
- SIM-24 (read, not probed): the 200 distinct-card limit counts the union of saved and variant rows, so a card zeroed in the variant still counts. A saved deck with exactly 200 distinct cards cannot swap one card. The criterion's "the two together" does not settle the reading.
- SIM-20 (read): `config/deploy.yml` lists none of the four `DECK_SIM_*` variables under `env`; an operator who wants to override a default in production has to add it there.
- SIM-10 (probed): with the library zeroed in the variant the page refuses (422, no result), but both messages read "informe um inteiro de 1 a 0", an impossible range that does not say the variant's section is empty.
