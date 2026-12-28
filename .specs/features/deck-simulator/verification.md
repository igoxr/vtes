# deck-simulator verification

verified_sha: 4282f525ecf103c54ff15dbdfa4676cc9cfee630
**Verdict**: PASS
**Proofs**: `proofs.md` at 7200163
**Verifier**: independent sub-agent (author != verifier)

Second verification, authorized by the owner because behaviour changed after the report on 0593c56; it replaces that report. Range a54f279..HEAD, focus on cec10e7..HEAD.

## Findings

None - real requests with configured limits (at the section and distinct maximum; one past it in the variant and in the saved deck); crypt minimum 6 with 5 and 6 cards, saved and variant; minimum 3, 0 and `abc` falling back to 4 with a warning; empty section (library or crypt zeroed in the variant, card only added by the variant, invalid n and k); `config/deploy.yml` rendered with the seven variables unset and set, then read by `SimulationSettings`.

## Notes

- SIM-26, SIM-27 (read): the section and distinct maximums have no upper cap, so an operator can raise the cost of each request (N4). This follows the criteria ("set to a positive integer").
- SIM-28 (read): a crypt minimum above the section maximum is accepted and makes the crypt mode refuse every deck.
- SIM-30 (read in kamal 2.13.0, `Kamal::Utils.argumentize`): a variable unset on the deploying machine renders blank and becomes `--env NAME` without a value, so Docker would forward a variable of that name already set in the server's shell. With none there, the app default applies.
- SIM-23 (computed, not requested through the page): the comparison is in floating point, so a difference of exactly the tolerance can show the notice (`(0.52 - 0.50).abs * 100` is 2.0000000000000018).
- SIM-24 (read): the distinct limit counts the union of saved and variant rows, so a card zeroed in the variant still counts.
