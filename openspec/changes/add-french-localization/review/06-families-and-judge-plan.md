# Three-family review plan (inputs prepared; execution post-proposal-approval, pre-shipment)

Gates: #241 review gates + spec `French LLM three-family review record`. No paid/external calls executed in this prep session (no unapproved spending); the two machine-readable inputs are ready and parity-checked.

## Families (three truly independent — distinct vendors)

- **Family A — translation (candidate author):** this session (`opencode-go/muse-spark-1.3-contributor`) drafted `02-fr-candidates.*` v1 from `en` + glossary. Recorded as candidate, not verdict.
- **Family B — blind back-translation:** separate session, `04-blind-backtranslation-input.json` ONLY (opaque `FR-<hash>` IDs, candidate + neutral surface context + placeholder/fixtures; no source, no key names, no rationale). Output contract: `[{id, back_translation}]`.
- **Family C — independent calibrated judge:** different vendor from A and B; receives `03-contextual-packet.json` (stable keys, source/candidate, screen+purpose, glossary/register, placeholder notes + fixtures, tight-surface flags) + family-B back-translations keyed by opaque ID. Judge is calibrated per the #241 procedure (owned alongside the common contract — calibration reruns against the LANDED German-owned rules at resume, never against this prep's assumptions).

## Judge verdict contract (per key)

`pass` / `revise` (reason + proposed fix) / `block` (must-fix before shipment). Flagged keys get fixes + re-review; zero unresolved blockers at shipment. Result reported as **LLM-reviewed, never native-verified**. Canadian French, screenshots, and backend email stay out of scope regardless of verdicts.

## Resume trigger (binding)

Execute B + C only after (a) French proposal approval and (b) task 1.1: German common contract landed on `origin/main`, branch rebased onto it (union of locales), placeholder/judge/length-flag rules adopted verbatim. Re-run parity + format checks after the rebase before the judge pass.
