## 1. Pilot alignment and gating

- [x] 1.1 Verify this proposal is approved, then proceed with locale-specific preparation in parallel; defer all shared wiring and shipment until `origin/main` contains the landed German shared policy (#287) — never rebase onto the pilot feature branch
- [x] 1.2 Confirm the shared verified Context7 bundle from parent #241 is recorded in proposal/design (ICU/CLDR, HIG, SwiftUI iOS 18 SDK, ActivityKit iOS 18 SDK); cite current direct Apple/CLDR where helpful

## 2. Dutch string bundle and plurals

- [x] 2.1 Add `nl.lproj/Localizable.strings` covering 100% of `L10n` keys plus catalog icon names; wire into app + `LifioLiveActivities` targets (`project.yml` edit + `xcodegen generate`, never hand-edit the `.pbxproj`) alongside all currently registered locales (now incl. German), preserving siblings
- [x] 2.2 Add plural `stringsdict` for count-sensitive `nl` strings covering the CLDR `nl` plural categories (`one`: i=1 and v=0; `other`: everything else); verify variant selection at runtime
- [x] 2.3 Apply Netherlands voice pass (`je` default, `u` only for explicitly formal source; compound labels)

## 3. Format identity, type, and coverage

- [x] 3.1 Route all `nl` dates/time/count/duration through system formatters of the pilot-specified identity/type; remove any hardcoded date/time/number patterns
- [x] 3.2 Verify formatter coverage per surface (Track, Recents, History, Insights, Live Activities) against `nl-NL` conventions

## 4. Starter names and language-switch neutrality

- [x] 4.1 Ship fresh `nl` guest/account starter names for newly created content (no English verbatim, no Flemish usage)
- [x] 4.2 Verify language switch to/from `nl` performs no rename, no reseed, no stored-data change (marker-gated `seedStarterCategoriesIfNeeded` — proven byte-identical at runtime)

## 5. Packet, runtime QA, and evidence

- [x] 5.1 Produce the independent LLM three-family adjudication packet/report per #241 (per-key confidence, je/u choice, risk list) applying the German 1.3× review flag (flag for review; truncation or unresolved blockers fail, ratio alone does not) — DONE: family-C 278 PASS / 40 REVISE / 0 BLOCK integrated (§8), 90-flag recount in §9–§10, sign-off in §14, zero unresolved blockers
- [x] 5.2 Run runtime QA under the `nl` locale across full app + extension including guest/sync surfaces and app locale/fallback behavior
- [x] 5.3 Record accessibility-size QA on iPad and compact iPhone plus a VoiceOver pass; record genuine Live Activity evidence (live session pixels, not widget previews)

## 6. Requirements, docs, suites, and sign-off (implementation only)

- [x] 6.1 Re-check the relevant `Requirements/FURPS/*.md` rows; update `docs/project-context.md` and locale docs for `nl` without hardcoding locale totals
- [x] 6.2 Run both lint suites (`swiftlint lint --strict`, `golangci-lint run` + `gofmt`/`go vet` as applicable) and both test suites (`xcodebuild test`, `go test ./...`) green per S5
- [x] 6.3 Run `openspec validate --all --strict` green; confirm shipment rides on the landed pilot policy on `origin/main` (gate OPEN since #306 — rebase done, no pilot-branch dependency)
