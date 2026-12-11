# Dutch (nl) implementer checkpoint — 2026-12-07 (prep only, gate closed)

Branch `opsx/add-dutch-localization`, PR #303 (draft, base `main`, reused — no new PR).
Progress after this checkpoint: **2/15 tasks complete** (1.1, 1.2). Everything else is
documented prep; shared wiring/shipment stays deferred per the spec follow-up gate.

## 1. Gating verification (task 1.1 — complete)

- `git fetch origin` 2026-12-07: `origin/main` tip `9f978e8f` (same as main checkout).
  No German shared policy on `origin/main` (baseline `localization` spec still reads
  "exactly five locales"; no `de` anywhere in baseline).
- Pilot branch `origin/opsx/add-german-localization` exists, unmerged. German tasks
  3.5 (flagged-key review), 5.1 (test widening), 6.1 (smoke QA) still open there.
- Verdict: **gate CLOSED**. No shared wiring (`project.yml`, `LocalizationTests`,
  U4 wording, docs locale totals), no `nl.lproj` creation/registration, no shipment,
  no `/review`, no ready request. Locale-specific prep only, branch-local.

## 2. Context7 bundle confirmation (task 1.2 — complete)

- Proposal `Research` + design `§Context` already record the shared verified bundle
  from parent #241 (no rerun): `/unicode-org/icu`, HIG
  (`/websites/developer_apple_design_human-interface-guidelines`), SwiftUI iOS 18 SDK
  (`/websites/developer_apple_swiftui`), ActivityKit iOS 18 SDK
  (`/websites/developer_apple_activitykit`).
- Direct sources cited by name where helpful (no URLs): CLDR `nl` plural rules
  (one: `i = 1 and v = 0`; other: everything else — integer and decimal `1.0` both
  `other`), Apple HIG Localization (text length, date/number formats, Dynamic Type),
  SwiftUI locale-aware formatting, ActivityKit Lock Screen / Dynamic Island layout.
- Formatter identity/type pins + model-family identities resolve from the landed
  pilot policy at follow-up (design §Open Questions) — not invented here.

## 3. Parity re-verification (fresh script run, current tree)

- EN source `en.lproj/Localizable.strings`: **316 keys**; Family-A candidates: **316/316**,
  0 missing, 0 extra, 0 empty/key-echo.
- Placeholder parity: **0 mismatches** (`%@`/`%d`/`%ds`/`%1$d`/`%2$d`/`%lld`, escapes).
- Qualifier keywords intact in all `history.search.*` keys (`in:`, `started:`, `ended:`,
  `duration:`, `has:`, `AND`/`OR`/`-has:`, `name`/`categories`/`notes`, `HH:MM(:SS)`,
  `d/h/m/s`, `YYYY-MM-DD…`, `Voorbeeld:` prefix + English example body).
- Formality scan: **0 `u`/`uw`/`gij`/`ge` forms** in all 316 candidates (27/27 `je`).
- Length triage: **98 keys > 1.3× EN** (top: `planner.add` 2.67×, `profile.enableSync` /
  `syncEnrollment.title` 2.36×) — flagged for review, not rejected, per spec.
- BT blindness: opaque packet body carries no real key names (spot-verified).

## 4. Format validation (no repo impact, `/tmp` only)

- `plutil -lint` on candidates-as-`.strings`: **OK**.
- Planned `nl` stringsdict (`history.search.summary`, one/other, en-shaped) written to
  `/tmp` and `plutil -lint`: **OK**. Generation from frozen candidates is mechanical
  post-gate work (plural branches already recorded in candidates-file footer comment).

## 5. Formatter analysis, read-only (tasks 3.1/3.2 prep; runtime verification deferred)

- Display dates: `HistoryViewModel.dayLabel` — `DateFormatter`, `.medium`/none, ambient
  locale, no `dateFormat` string. Older-day labels inherit `nl-NL` automatically.
- Relative time: `RunningStartEditor` — `RelativeDateTimeFormatter` (system, locale-driven).
- Durations: `DurationFormatting.natural/unit/syncQuantity` — `DateComponentsFormatter`
  with caller locale (abbreviated/full); clock readout is locale-free digits by design
  (matches `Text(timerInterval:)`); sync-age glue via `L10n` (`profile.lastSynced.*`).
- Codebase grep: **zero hardcoded display `dateFormat`** (sole hit is a
  screenshot-request filename stamp, not user-facing copy).
- Live Activities (`LifioLiveActivityCore/LiveActivityStrings.swift`) read the shared
  bundle keys `timer.stop/compactStop/compactRunning`, `activity.savedWithDuration` —
  all covered by nl candidates; extension rendering deferred to post-gate genuine-pixel QA.
- Conclusion: no hardcoded patterns to remove; `nl` inherits `nl-NL` conventions
  (24-hour time, day-month-year, comma decimals) through system formatters once wired.
  Per-surface runtime check (Track/Recents/History/Insights/Live Activities) needs a
  wired build + simulator → post-gate (task 5.2/5.3).

## 6. Seed neutrality analysis, read-only (tasks 4.1/4.2 prep)

- `LocalStore.seedStarterCategoriesIfNeeded(names:now:)` (`LocalStore.swift:981`):
  marker-gated (`category_starters_seeded`), one transaction, eight names in
  `starterCategoryIcons` order materialized once. Doc comment states records are
  **not renamed when the locale changes**.
- Fresh nl names ship in the bundle (`category.seed.*` → Werk/Hobby/Sport/Opleiding/
  Ontspanning/Slaap/Amusement/Eten); language switch on a seeded file takes the
  `.alreadySeeded` path → no rename, no reseed, byte-identical content by construction.
  Runtime proof (fresh guest/account seeding + switch invariance) needs a wired build →
  post-gate (German 4.1 pattern).

## 7. Author self-check observations (for the reviewer family — NOT verdicts)

Family-A inputs are **frozen** (candidates + both packets + sealed map unchanged this
checkpoint, so the blind baseline stays valid). Reviewer to arbitrate:

- `syncEnrollment.error.inProgress` ("De synchronisatie-instelling is al bezig.") —
  "instelling" leans settings-screen; consider "De synchronisatie wordt al ingesteld."
- `planner.add` ("Voeg toe", 2.67×) — confirm vs "Toevoegen" against button width.
- `tab.track` ("Track") — loanword kept per glossary; confirm (tight tab surface).
- `entry.confirmAddLabel` ("Registratie toevoegen", 2.33×) — confirm against button.
- `history.day`/`insights.period` "Vandaag" shared across keys — consistent, keep.
- Wiring checklist for post-gate (shared, pilot-pattern): `project.yml` nl paths,
  `LocalizationTests.expectedLocales + ["nl"]`, `historySearchHint` prefixes
  `+ ["nl": "Voorbeeld:"]`, `nl.lproj` + stringsdict files, appex bundle check.

## 8. FURPS re-check (task 6.1 prep)

- `Common.md` U4 (five named locales), `Activity_Catalog_and_Categories.md` U9
  (five locales), `Timetracking.md` F16/F17 ("five locales") — no conflict with an
  additive `nl` delta; the pilot owns the cumulative-allowlist rewording. Doc updates
  (`docs/project-context.md`, locale docs, no hardcoded totals) deferred to follow-up
  so wording lands once on the pilot contract.

## 9. Suites run this checkpoint

- `openspec validate --all --strict`: **37 passed, 0 failed**.
- Backend (`backend/`): `gofmt -l .` empty, `go vet ./...` clean,
  `go test ./...` all packages ok, `golangci-lint run` 0 issues.
- `swiftlint lint --strict` (ios/TimeOfLife): 0 violations, 330 files.
- `xcodebuild` NOT run: another session holds the single-xcodebuild lock, and with
  zero build-input changes (docs/review-only diff) a suite run adds no signal for the
  unwired locale. Full iOS suite + runtime QA matrix are post-gate tasks (5.2/5.3/6.2).

## 10. Deferred until the pilot lands on `origin/main` (resume order)

1. Fetch, confirm landed policy, rebase (never onto the pilot branch), re-run checks.
2. Adopt pilot formatter identity/type + pinned model families; run blind-BT family
   (withhold sealed map) + reviewer/judge; record verdicts; author sign-off, zero
   unresolved blockers.
3. Generate + wire `nl.lproj` (app + appex targets), `LocalizationTests` updates.
4. Runtime QA matrix (guest/sync surfaces, locale/fallback, a11y sizes iPad + compact
   iPhone, VoiceOver, genuine Live Activity pixels). Then tasks 6.x fully.
