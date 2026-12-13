## 1. Research, release baseline, and scope

- [x] 1.1 Reconfirm the Context7 App Store Connect research and Apple Duo guidance cited in `design.md`, including field limits, new-localization requirements, screenshot slots, and current SDK/date gates. Record actual Xcode/runtime versions and applicability of the HIG and app SDK waivers.
- [ ] 1.2 Confirm the App Store version/build/commit and prior live release with the owner. Verify the app-to-store locale map and exact existing copy from App Store Connect or an authorized export; record missing values rather than using fallback text.
- [ ] 1.3 Agree on the screenshot locale/device/display/orientation/frame matrix and ordering with the owner before expanding capture. Reconcile #285 with the portrait-only regular iPhone and Duo outer policy, exclude deferred Arabic (#291) from the matrix and release gates, record Traditional Chinese separately as out of scope, and identify the staging operator and required approval.
- [x] 1.4 Before capture-tool edits, record targeted red checks for accepting a new locale and supported landscape/Duo targets; verify existing rejects and define wrong-display/orientation, locale fallback, and artwork mismatch regressions. For non-automatable gates, record the reason and the substitute runtime/owner verification.

## 2. Listing copy and repository snapshot

- [ ] 2.1 Preserve the exact existing Promotional Text and Description in all five locales. Produce the seven localized pairs from the approved English fields and check localized Keywords and other required fields for each new listing.
- [ ] 2.2 Draft What's New in all twelve locales from the verified release delta. Check claim parity, terminology, field limits, character/line-break integrity, and coverage; do not mention unshipped changes.
- [ ] 2.3 Obtain explicit metadata approval and create the versioned UTF-8 field files and manifest under `docs/app-store/metadata/ios/`. Compare all ten preserved values against the verified source and validate the approved revision and hashes. Do not edit the live listing or publish.

## 3. Local capture expansion

- [ ] 3.1 Extend locale parsing, Screenshot-only fixtures and deterministic totals, runner pairings, and panel input support for the seven new locales. Use approved fictional demo decks and test locale/region/time zone, stable expected content, and wrong-locale rejection.
- [ ] 3.2 Extend device discovery, display/orientation control and attestation, request validation, and packaging for iPad landscape and the distinct Duo displays. Pin matching licensed originals in the private art channel for approved framed templates; version templates and verify geometry, identity, and hashes.
- [ ] 3.3 Prove the English device/orientation and German locale pilots, including wide Track and Insights and actual supported Live Activity surfaces. Check CJK typography early. Confirm unsupported states with probes, preserve the existing one-pass and cleanup rules, and report unavailable required evidence as blocked.
- [ ] 3.4 Localize and review the overlays using #241's translation, blind back-translation, and independent judgment process. Record model IDs, verdicts and resolved issues; verify terminology against approved listing copy and in-app wording without claiming native review.

## 4. Verification and handoff

- [ ] 4.1 Run the selected local matrix, inspect every candidate at delivered resolution for correct language/content, clipping, contrast, CJK glyphs and wrapping, and verify native geometry and genuine system evidence. Re-run only affected cells when needed with fresh run identities.
- [ ] 4.2 Deliver the external ZIP and complete status/evidence manifest. Obtain owner approval of the exact reviewed sets. Stage approved screenshots only if explicitly authorized and verify the saved slots, or hand off with staging marked pending/blocked; do not submit or release.
- [ ] 4.3 Re-run the red checks against the final implementation, screenshot runner/panel tests, and strict OpenSpec validation. Run S5 linters, warning-free iOS build, and backend/iOS tests. Recheck FURPS Common U4 and +2 against the actual bundle/device scope (including the existing Italian locale), update relevant storyboard/runbook/project context, and record evidence without committing binaries.
