## Context

See proposal.md (Why) for motivation. Current state on `origin/main`: `ios.yml` and `backend.yml` `debug-decision` loops scan up to 5 prior runs and compute per-candidate ancestor/policy/touch bindings from local git objects. Any per-candidate `git diff --name-only "$PHEAD" "$HEAD_SHA"` failure sets the global `LOOKUP_FAILED=true`, and `ios_debug_reuse.py evaluate()` returns `run/lookup-failed` before the candidate loop. A rebased-away `PHEAD` (orphaned, absent from a fresh `fetch-depth: 0` clone) therefore poisons a valid newest candidate (PR #321: valid `cbd0cfd7` + orphan `9bd3c0bb`).

## Goals / Non-Goals

Goals: orphan `PHEAD` skips that candidate only; valid newest proof still reuses with no runner queue; all-orphan/empty still fails open to `run`; identical fix in both workflows.

Non-goals: changing selector scoring (ancestor/policy/touch/input-change semantics unchanged), changing TTL/policy/steps/lineage bindings, cross-PR reuse, touching product code or required-check names.

## Decisions

1. **Skip-before-append in the shell loop (not selector):** add `git cat-file -e "$PHEAD"` guard with `continue` before touch/provenance/entry construction. Rationale: the shell owns object availability; the selector only sees JSON maps. Alternative (fetch each `PHEAD` explicitly) rejected: extra API/fetch cost per candidate for objects that are definitionally superseded; skip preserves the 5-slot budget for scannable candidates.
2. **Demote per-candidate diff failure to skip:** replace `else TOUCH_*=""; LOOKUP_FAILED=true` with `else continue`. Rationale: a single unverifiable diff must not veto siblings. Alternative (keep global flag + per-candidate override in selector) rejected: splits one concept across two layers. Global `LOOKUP_FAILED` remains only for empty `HEAD_SHA` (nothing evaluable).
3. **No `N` increment on skip:** skipped orphans do not consume the 5-candidate budget, so the loop still collects up to 5 scannable candidates (bounded by `per_page=10`). Alternative (count skips) rejected: a rebase-heavy PR could exhaust the budget on orphans and fail open unnecessarily.

## Risks / Trade-offs

- [Risk] Skipping hides a genuinely broken local clone (all diffs fail) → Mitigation: all-orphan still yields empty candidates → `run/no-prior-proof` fail-open; plus explicit empty-`HEAD_SHA` global flag.
- [Risk] `continue` before `N` increment scans more than 5 RIDs on orphan-heavy branches → Mitigation: bounded by `per_page=10` API page; each skip is one cheap `cat-file`, no extra API calls beyond the existing per-RID set.

## Migration Plan

Land workflows + tests + spec delta + `docs/ci.md` note together (single PR, no gate renames). Rollback: revert the two loop guards; prior fail-open behavior returns (more `run`, never false `reuse`).

## Open Questions

None.
