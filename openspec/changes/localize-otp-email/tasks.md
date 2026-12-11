## 1. Research and reproduce

- [x] 1.1 Fetch/rebase on `origin/main` in this worktree before implementing. Re-confirm the [research bundle](design.md#research): HTTP language hints, pinned Foundation bundle API, SES v2 UTF-8, and HIG waiver (no UI changes).
- [x] 1.2 Before implementation, record the failing capture-sender regression for `Accept-Language: ru`: existing status remains `202` but the captured subject and bodies are English. Record a failing iOS request-capture assertion for the missing explicit header without changing the request path, authorization, or JSON. Use mock or local capture only; if a check is infeasible, record the reason and a substitute. Repro and research gate the behavior changes.

## 2. Backend and API contract

- [x] 2.1 Add a read-only built-in catalog for the shipped iOS locale set and review localized subjects and instructions against app auth terminology. Render shared plain-text and HTML layouts, preserving leading zeros and the standalone ASCII code. Add coverage for all shipped locales and use the SES fake to verify explicit UTF-8 for subject, text, and HTML.
- [x] 2.2 Select an exact catalog match from the optional OTP request header per the delta. Cover case, weighted choices, ties, unsupported/script/region cases, zero-weight and wildcard entries, and missing/malformed-header English fallback. Verify that statuses, validation and rate-limit behavior, and review-address no-send behavior stay unchanged. Document the optional header and unchanged JSON/response in `backend/api/openapi.yaml` and update contract coverage.
- [x] 2.3 Remove both env settings, Compose/env-example entries, factory/config wiring, mutable override state, and override-only tests without adding a compatibility branch. Preserve the default rendering, SES construction/validation, and normal sender tests.

## 3. iOS request

- [x] 3.1 Resolve the active app bundle localization at the shared OTP request boundary and set a single explicit `Accept-Language` tag; both first send and resend use it, including Enable Sync. Add deterministic coverage for exact hyphenated tags and English fallback; verify no explicit OTP locale hint is added to a representative non-OTP request and preserve the email-only `otp/request` body and existing auth flags.

## 4. Verification and handoff

- [x] 4.1 Re-run the same red checks and record why they now pass. Drop temporary omission-only checks, then run backend build, `gofmt -l .`, `go vet ./...`, `golangci-lint run`, `go test ./...`, and iOS `swiftlint lint --strict`, simulator build, and `xcodebuild test` per `docs/ios-test-loop.md`, plus `openspec validate --all --strict`. Re-run affected checks after the final pre-PR rebase.
- [ ] 4.2 Verify with an approved test mailbox and real iPhone: app language differs from system language, initial and resend emails show the intended language, non-ASCII content renders uncorrupted, and manual entry, paste, and QuickType AutoFill are checked. Record observed results and any unrun checks without retaining codes or addresses in evidence. Use the backend-first rollout order from the design.
  - Status: NOT run by agent — no approved test mailbox or physical iPhone in this environment. Substitute: automated catalog/fallback/UTF-8/code-line coverage green on both sides; manual steps documented in `docs/manual-testing.md` → "Email OTP language + AutoFill" for the human run (proposed for `/lifio-pr` stage-2).
- [x] 4.3 Re-check `Requirements/FURPS/Sign-up_and_Sign-in.md` (F7, U1, U3, U5) and `Requirements/FURPS/Common.md` (U4, R1, S3), reconcile affected locale/auth/config documentation with `docs/project-context.md`, and add the email-language and AutoFill smoke steps to `docs/manual-testing.md`. Leave unrelated screens, app strings, and baseline specs untouched.
