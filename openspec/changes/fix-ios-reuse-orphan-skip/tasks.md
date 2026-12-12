## 1. Repro (test-first red check)

- [x] 1.1 Record the PR #321 orphan shape on the current tree: newest candidate `cbd0cfd7` scannable with empty iOS touch vs orphan `9bd3c0bb` absent locally; run a replay proving the current loop sets global `LOOKUP_FAILED=true` and decides `run/lookup-failed` instead of `reuse` (log evidence, no binaries in git). (Done: `/tmp/repro_orphan.sh` + selector replay → `run/lookup-failed` with poisoned flag vs `reuse/verified-equivalent-debug` with fixed maps.)

## 2. Workflow fix

- [x] 2.1 `ios.yml` `debug-decision`: add `git cat-file -e "$PHEAD"` guard with `continue` before touch/provenance/entry (no `N` increment, no global flag); replace per-candidate diff-failure `LOOKUP_FAILED=true` with `continue`; keep global flag only for empty `HEAD_SHA`.
- [x] 2.2 `backend.yml` `debug-decision`: same orphan-skip guard and diff-failure `continue` (identical shape, backend paths).
- [x] 2.3 `actionlint` clean on both workflows (via `.github/actionlint.yaml` if present, else binary). (Done: findings identical to `origin/main` — line shifts only, zero new; exit parity 1→1 pre-existing.)

## 3. Selector tests

- [x] 3.1 `.github/scripts/tests/test_ios_debug_reuse.py`: add orphan-skip regression (missing newest skipped, older reuses; all-orphan fail-opens to `run`); keep existing `lookup_failed → run` as transport/HEAD-empty case; full script green. (Done: 76/76 pass.)
- [x] 3.2 Re-run the §1.1 replay against the fixed loop semantics and confirm `reuse/verified-equivalent-debug` citing the newest scannable run. (Done: fixed-loop sim → `LOOKUP_FAILED=false`, selector → `reuse`.)

## 4. Specs, docs, gates

- [x] 4.1 `docs/ci.md` § Debug result reuse: append orphan-skip sentence (orphan `PHEAD` skips that candidate only; fail-open iff no scannable candidate remains).
- [x] 4.2 `openspec validate --all --strict` green; re-check `Requirements/FURPS/Common.md` S6 rows. (Done: 41/41; S6 mandatory-check coverage unchanged — same gates, same names, fail-open preserved.)
