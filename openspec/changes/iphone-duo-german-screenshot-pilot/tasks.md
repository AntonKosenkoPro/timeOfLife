## 1. Research, repro, and deck pin (gates)

- [x] 1.1 Record the research bundle in preflight (already done by the owner session; cited in `design.md`): Context7 `/websites/developer_apple_xcode-release-notes` — “Xcode 27.2 Device Hub iPhone Duo screenshots screenshots black after boot and inner outer display support and accessibility”; Apple App Store screenshot specifications; Duo HIG “Designing for iPhone Duo”. Pin recorded: Xcode 27.2 (27B52), iOS 27.2 Duo runtime.
- [ ] 1.2 Reconfirm at apply that the cited research is unchanged (re-run the 1.1 queries; host-query the installed Xcode/Duo runtime identities rather than copying preflight strings). If any SDK call must change, fetch the applicable SwiftUI/ActivityKit Context7 docs first and record the queries in `design.md`.
- [x] 1.3 Reproduce the old catalog rejection for `de` and both Duo targets, the missing iOS 27.0 runtime, and the ambiguous default-display export. Record the test-first failures on the pre-change Python runner.
- [x] 1.4 Author the German deck pins: `decks/de.json` (55 entries in fixture order, entry 22 notes `Offline-Modus fertiggestellt`) and `scripts/screenshots/decks/totals-de.json` (today 4500 s, Monday-first Berlin week 12300 s, all-time 198600 s; 27 distinct texts). Any text change requires owner deck re-approval and a totals re-pin.

## 2. Catalog, runtime, and deck integration (runner + Swift mirror)

- [x] 2.1 Add locale `de` to the opt-in Python request catalog and Swift screenshot validation, keeping the default panel matrix and the shipped-locale allowlist untouched.
- [x] 2.2 Wire all 55 approved German sample entries, categories, running draft and Add Entry sample into `ScreenshotFixture`; the timeline, `en-austin-1` deck version, `LocalStore` chokepoint and `SCREENSHOT_CAPTURE` isolation remain unchanged.
- [x] 2.3 Add the two Duo display targets with runtime and panel attestation and explicit-display export. Both were captured using the Xcode 27.2 / iOS 27.2 Duo runtime; the default iOS 27.0 matrix is unchanged.
- [ ] 2.4 Add failing-first tests, then implement: de catalog admission/rejection, German totals pin (today/week/all-time and per-text/per-category), `Kaffee`≠`kaffee` exact-text distinction, draft/Add-entry sample exclusion from totals, Duo geometry and explicit-display attestation (including ambiguous-display rejection), and runtime-pin mismatch. Run the Python runner tests and the Screenshot-config Swift tests; prune temporary omission-only checks before handoff.

## 3. Raw pilot capture (review only)

- [x] 3.1 Capture the four outer portrait frames at 1398×2034 from the owned Duo. The initial attempt failed on `shot-e20` (`entry-invalid: tooLong`); the owner-approved 59-character title was used on a fresh simulator for the successful pass.
- [x] 3.2 Capture the four inner landscape frames at 2853×2007 in a separate pinned session on the same owned Duo. Record both display attestations; no cross-fold state continuity claim.
- [x] 3.3 Verify the native geometry, mounted app surfaces, exact hashes, German totals and both complete cleanup receipts. Package the eight raw frames outside git for review, not as storyboard-complete store panels.
- [ ] 3.4 Present the raw German frames for owner visual inspection (German clipping incl. the long entry, inner wide layout, History top viewport, Add-entry notes visibility). Inspection findings are recorded as findings — captured never implies approved, and no panel/caption decision is taken in this change.

## 4. Live Activity frames (separate pass, only when evidenced)

- [ ] 4.1 Run the separate real-time session per applicable display target with one real activity anchor; record Lock Screen / Island states only where the system demonstrably presents genuine pixels, with the existing ±2 s numeric validation and hash-bound provenance.
- [x] 4.2 Record all Lock Screen and Island states as pending in the review manifest because Duo system-surface capability has not been demonstrated. No SpringBoard probes, app placeholders or N/A claims.

## 5. Scoped proof record and documentation

- [x] 5.1 Record the [pinned review proof](evidence/pinned-review.md), including geometry, timings, evidence status and visual findings.
- [x] 5.2 Update `Design/SCREENSHOTS.md`, `docs/screenshot-capture.md`, and `docs/project-context.md`. Rechecked Common U1/U2/U4/U5, S2/S5/S6, +2; no product requirement changed and baseline specs remain untouched.
- [x] 5.3 Confirm no made panels/captions, App Store Connect upload, inner portrait app capture, default-matrix or shipping-app change, binaries in git, or screenshot approval.
- [ ] 5.4 Finish Swift verification. Strict OpenSpec validation, 542 Python tests (2 skipped), SwiftLint, Screenshot build and unchanged backend checks completed. Screenshot-config iOS tests are blocked at compile time by unchanged `DormantResumeTests.swift` calling a Debug-only `LocalStore` method.
