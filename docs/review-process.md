# Two-Stage Review Process

Every PR passes two review stages: **stage 1 — AI review** (automated, advisory) and **stage 2 — human review** (self-review against a checklist). The design follows evidence-based review practice: small diffs (~<400 changed lines; defect detection collapses above ~400 LOC per sitting), AI delegated mechanical findings while humans keep intent/architecture judgment, and AI findings are advisory so they can never silently gate a merge.

## Stage 1 — AI review (automated)

**Workflow:** `.github/workflows/ai-review.yml` — **OpenCodeReview** (`alibaba/open-code-review`, pinned `v1.12.9`), Alibaba's review-specialized agent: deterministic file selection/bundling + a review agent with tool use, posting inline comments with line precision plus one sticky summary comment. Model — `hy4-flash` on OpenCode Go (OpenAI-compatible endpoint `https://opencode.ai/inference/go/openai/v1`, `OPENCODE_GO_API_KEY` secret, `llm_protocol: openai`), thinking via `llm_reasoning_effort` (mapped from the `think=` param: max→max, medium→medium, off→minimal; verified live — max yields ~3x the reasoning tokens of minimal), review effort `low`, concurrency `60` (hy4-flash measured clean to 100 concurrent heavy gens, wall flat ~26-29s, so 60 leaves headroom). Default moved from Ollama Cloud on measured evidence ~1.9× aggregate throughput (20 slots × ~80 tok/s vs 3 exec + 10 queue × ~65 tok/s), zero 429s to 20-way vs first 429s at ~14-way; `hy4-flash` held 100/100 heavy concurrent at ~26s wall vs deepseek's cap-20/stalls; `glm-5.3-flash` remains one comment away via `model=`. The workflow sends a run-scoped `x-opencode-session` header (required by Go for routing).

- **Manual trigger: comment `/review` on the PR.** Nothing runs on push — you decide when the AI looks. A comment that *contains* `/review` (e.g. "/review focus on SyncController") starts a run; bot comments are ignored; a running review is cancelled and restarted if you comment again. Per-run params (below) are optional `key=value` tokens — bare `/review` keeps today's behavior exactly.
- **Per-run params (trusted roles only; anyone else's `/review` runs at CI defaults):** `/review [effort=low|medium|high] [budget=<n>[k|m]] [model=<go-model-id>] [think=max|medium|off] [full=true|false]`. Defaults: `effort=low`, `think=max`, incremental range. The **budget default auto-scales with the reviewed diff**: `clamp(ceil(changedLines × 2500 / 10M) × 10M, 1M–100M)` where `changedLines` = PR additions + deletions (merge-base..head) — the exact range of a full review and a safe upper bound for a checkpoint run. 2500 tokens/line is ~2× the ~1200 t/line observed when a ~17k-line diff exhausted the old fixed 20M default (PR #260, 2026-12-01: 20.65M tokens spent, status partial, Post skipped); 10M buckets keep the value stable across small pushes so the checkpoint fingerprint (which hashes the budget) usually survives (a push crossing a 4000-line bucket boundary still forces one fail-closed full re-review). If the sizing API call itself fails, the step falls back to the old fixed 20M default and says so honestly instead of blocking the review. Model default `hy4-flash` (any OpenCode Go model ID works, e.g. `glm-5.3-flash`). `full=true` re-reviews merge-base..head and records a new checkpoint. Only the `/review` line is read (first occurrence of a key wins; ignored tokens get a notice, not silence); all other text is ignored, so free-form notes keep working. A bad value fails the run with usage text. Any param use invalidates the checkpoint by design (fail-closed full review; the summary shows the reason). An explicit `budget=` always wins over the auto-scaled default.
- **Checks observability:** every run attaches a first-class `ai-review` entry to the PR Checks tab via the Checks API — `in_progress` while the model works, then completed with the findings summary (params used, reviewed range + reason, finding counts, sticky-summary link, checkpoint). The entry stays advisory-green — green tells you the review ran, the summary tells you what it did; superseded runs (rapid re-comment) show `cancelled`. The job summary on the run page (Details link) plus live `[ocr]` progress streamed into the log remain the deep-dive surface. (Background: `issue_comment` runs anchor their automatic check runs to the default-branch HEAD, so without this bridge the review was invisible on the PR — the bridge posts explicitly to the PR head.)
- **Partial runs still publish:** when a run exhausts its token budget, the action exits 1 with status `partial` and skips its Post step — without a backstop zero findings would reach the PR (precedent: PR #260, 27 computed findings lost). The workflow's Publish-partial step republishes the computed findings as an advisory `COMMENT` review (same `ocr-review-run:<runId>-<attempt>-partial` round marker; findings that can't post inline move to a listing comment), keeps the job advisory-green, and records the partial status honestly in the job summary + `ai-review` check output. The checkpoint does NOT advance on a partial run, so the next `/review` re-covers the range instead of skipping it. Only `partial` results are republished — any other status fails loudly rather than being relabeled as a budget overrun. Genuine errors (zero computed findings, or nothing reaching the PR) still fail loudly.
- **Why this engine:** its published benchmark (AACR-Bench, 200 real PRs) shows the same-model quality of a general-purpose agent at **~1/9 of the tokens** and faster wall-clock — precision-favored by design (lower recall, near-zero noise). That trade fits this process: stage 1 is a cheap pre-clean, stage 2 (human + OpenSpec reasoning) catches the gaps.
- **Advisory by design:** the job never blocks merge — findings are review comments only. The human decides what to fix and what to waive.
- **What it checks:** repo-specific rules from `.opencodereview/rule.json` (committed, per-path): LocalStore chokepoint, OpenAPI contract sync, Theme colors / L10n en+ru / XcodeGen, Keychain-only tokens, test validity, CI hygiene — plus OCR's built-in language rules for Go/Swift/YAML. Note: unlike the opencode-agent stage 1 it replaces, OCR reviews diffs per file with targeted rules, not the whole OpenSpec change — OpenSpec compliance stays a stage-2 responsibility (PR template + `openspec.yml` gate).
- **What it skips:** style/formatting (golangci-lint + swiftlint already gate it); `openspec/changes/archive/**` and `.pbxproj` are excluded in `rule.json`.
- **Behavior across runs:** each `/review` reviews the PR diff; the first run covers `merge-base..head` in full and records a **checkpoint**; a later `/review` (after more commits) covers only `<checkpoint>..<head>` (fail-closed: any doubt → full review; this cutover invalidates pre-existing checkpoints once, forcing one full re-review). The sticky summary comment is updated in place; **all** findings post inline (`route_severity_below` empty — no severity routing). Rapid re-comments: the concurrency group cancels the in-flight run and restarts.
- **Tuning:** rules live in `.opencodereview/rule.json` (path-scoped `rule` strings + `exclude` globs); knobs are action inputs (`review_concurrency`, `effort` low/medium/high, `max_tokens_budget`, `route_categories`); model/endpoint are `llm_model` / `llm_url` (any OpenAI-compatible endpoint works).
- **Anti-rubber-stamping rule:** a quiet AI review is *not* validation. Stage 2 runs regardless of how clean stage 1 looks.

## Stage 2 — Human review (you)

Runs after stage 1 findings are addressed or consciously waived. Use the checklist in the PR template (`.github/pull_request_template.md`) — it encodes the S5 iteration rules and the repo non-negotiables. Principles behind it:

1. **Review as a reader, not the author** — read the whole diff top-to-bottom once with fresh eyes before approving; self-review catches most issues before any reviewer.
2. **Humans keep what AI is weak at:** intent/spec fit, architecture fit (LocalStore chokepoint, OpenAPI contract), concurrency, product behavior, and whether a cited test protects an in-scope guarantee. A file-scoped AI review cannot certify chronology, deleted-file coverage, or paths it did not review — check test-first red/green evidence (or the recorded exception) in the PR itself. **Verify UI changes by running the app**, not by reading code.
3. **Tests must be valid, not just present** — would they fail if the code broke? Watch for deleted/skipped tests, especially in AI-written chunks. For intentional removals, expect omission-only tests/code to be pruned before handoff; ask for deletion when the diff keeps them, and ask for added coverage only when a surviving guarantee lost it. For a removal PR, ensure a full-range review under the applicable rules before handoff when only narrower checkpoint coverage exists.
4. **Optimize for the reader in 6 months:** names communicate, comments explain *why* not *what*; `git log` + PR description are the historical record (what + why + linked OpenSpec change).
5. **Code health over perfection:** approve when the change definitely improves the codebase; mark non-blocking remarks as nits and defer or do them explicitly.
6. **Size discipline:** ≤ ~400 changed lines per PR; split refactors from features; tests ride with the code they test.

## Flow

```
implement on branch
  → open PR as DRAFT
  → comment /review (stage 1): AI posts inline findings + sticky summary
  → fix 🔴 findings, push, /review again if needed
  → mark ready
  → stage 2: self-review with the PR-template checklist,
    verify behavior by running the app where it matters
  → all CI checks green (backend/ios/openspec) → merge
  → update OpenSpec tasks.md / advance the change as part of the merge commit's context
```

Draft PRs are the sequencing mechanism; `/review` is the switch — AI sweeps the diff when you ask, so pushes mid-development stay un-reviewed.

## Durable handoff pilot (opt-in, `LIFIO_PR_DURABLE=1`)

`/lifio-pr` can enroll each CI/review/verify wait in `scripts/pr_handoff/` before
yielding: ledger outside the checkout (owner-only, atomic, one writer/lease per
repo + PR), deadline + next action, trigger intents recorded before submission.
A launchd-supervised reconciler discovers pending work from disk every 60s and
admits a queued session prompt on a real transition or deadline; admission is
delivery, never advancement, with bounded redelivery and no duplicate effects.
Evidence binds to PR head + run/attempt (`in_progress` without advancing steps is
`unknown`; wrapper exit never overrides the verifier exit; review runs resolve
via trigger + PR-head markers, never timestamps). The handoff gate is a fresh
deterministic check (mandatory gates green on current HEAD, zero unresolved
threads, reconciled ledger); stale/superseded/ambiguous evidence blocks. The
pilot reports the verified head and asks the owner to mark the draft ready — it
never runs `gh pr ready`, never merges, and archive still needs explicit human
approval. Rollback: disable enrollment, stop the watcher after outstanding
records are cancelled or handed over; never silently drop pending work.

## Supporting checks

- **`openspec.yml`** — spec-integrity gate: `openspec validate --all --strict` (CLI pinned `@1.8.0`) on every PR and push to `main`. Fails broken OpenSpec structure; protects the spec-driven contract.
- **PR template** — OpenSpec linkage + S5 + non-negotiables + stage-2 checklist checkboxes.
- **Existing mandatory checks** — `backend.yml` (gofmt/vet/golangci-lint/race tests/coverage floor 45%/OpenAPI contract gate) and `ios.yml` (xcodegen/swiftlint --strict/warnings-as-errors build/tests). See `docs/ci.md`.

## Metrics (lightweight, optional)

- **AI-finding acceptance rate** — share of inline findings actually fixed (grep PR review threads); the core quality signal for tuning `.opencodereview/rule.json`.
- **Noise trend** — inline comments per review; if it grows, tighten rules or set `effort: low`.
- **Defect escape** — post-merge bugs the diff introduced; note them in the OpenSpec change when archived; quarterly skim of `openspec/changes/archive/` gives the rate with no tooling.

## Cost

OCR is the low-cost engine: deterministic file bundling means each review is a few single-shot LLM rounds per file group, not a long agent loop. On OpenCode Go `deepseek-v4.1-flash` a typical diff costs cents per run against the Go allowance (re-measure post-cutover; the Ollama-era figure was ~$0.09 at think-max + effort low); checkpoint mode keeps follow-up pushes proportionally small. The `max_tokens_budget` default auto-scales with diff size (changed lines × ~2500 tokens, 10M buckets, 1M–100M clamp — see the stage-1 params bullet) as runaway protection; diffs past ~40k changed lines exceed even the 100M cap, so split those PRs instead of raising the budget. The concurrency group cancels superseded runs on rapid pushes. Test files are included via `rule.json` `include` (otherwise the test-validity rules could never fire); project rules merge with built-in language rules (`merge_system_rule`).

## References

- OpenCodeReview: https://github.com/alibaba/open-code-review (config: https://open-codereview.ai/docs/configuration, rules: https://open-codereview.ai/docs/review-rules)
- Google eng-practices (reviewer standard, small CLs): https://google.github.io/eng-practices/review/
- SmartBear/Cisco review best practices (~400 LOC rule, checklists): https://smartbear.com/learn/code-review/best-practices-for-peer-code-review/
- GitHub on reviewing AI-generated code: https://docs.github.com/en/copilot/tutorials/review-ai-generated-code
- OpenSpec review workflow: `openspec/README.md`, https://github.com/Fission-AI/OpenSpec
