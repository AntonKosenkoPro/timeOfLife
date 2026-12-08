## Why

GitHub #287 asks for complete German app localization as the suggested first left-to-right pilot for the shared rollout in #241 (epic covering Japanese #284, French #286, German #287, Italian #288, Korean #289, Dutch #290, Arabic #291, Greek #292). The current `localization` baseline ships exactly five locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`); adding `de` without a pilot risks dropping shipped locales, uncalibrated LLM review, and untested long-compound truncation. This change pilots the reusable German path — glossary, review packet/report shape, and judge calibration — so later locales reuse proven gates.

## What Changes

- Add ONE locale: German (`de`, product profile Germany region) to the shipped set; retain all five current locales (this pilot adds `de` to the required five; the allowlist is cumulative — later locales extend the registration, shipped locales are never removed).
- Ship `de` resources in the app target and the `LifioLiveActivities` extension via XcodeGen; language selected through iOS Settings; unsupported-language fallback unchanged; no English or raw-key echo in `de`.
- Cover the whole app in `de`: Welcome/guest mode, email-OTP + Sign in with Apple, sync enrollment (Enable sync), Track, My Day/day-planner, History/search, Insights, Categories/catalog incl. icons' accessibility names, Profile, editors, empty/error states, accessibility labels, running + saved Live Activity copy.
- Require consistent German register (one `du`/`Sie` choice declared in the glossary, applied everywhere) and appropriate noun capitalization; prefer accurate short labels or reflow over clipping on long compounds (Recents, History pinned headers, Insights footnote, auth/destructive actions).
- Extend automated coverage: bundle + key parity across every registered locale, icon accessibility names, order-independent format-argument identity/type check per key (positional reordering allowed, identity/type changes rejected), locale-specific plurals (`Localizable.stringsdict`), dates, 12/24-hour times, intervals, durations, counts.
- Run the #241 three-family LLM review as the pilot: three independent families (translator → separate blind back-translation packet without source/rationale → independent judge), default judge `openai/gpt-6.2-sol#high` only when independent of the other two roles; calibrate the judge on seeded Arabic + Japanese blockers (wrong action, placeholder, plural, bidi ambiguity) before the full pass; record per-key provenance (source, candidate, back-translation), risk, and verdict (pass/revise/block); re-review fixes; no unresolved blockers; result is LLM-reviewed, never native-verified. Release gates on semantic accuracy + rendered fit at default and accessibility text sizes (compact iPhone + iPad smoke); the 1.3× length flag routes to review, it does not alone block once the approved delta governs.
- Seed localized German starter categories for new guest/account datasets only; changing app language must not rename/reseed existing categories, rewrite user text, or alter timer, planner, or sync behavior.
- Existing culture-adapted screenshot/demo decks stay as-is; this change explicitly defines the distinction: product starter-category names ship in-app, screenshot persona decks live in #285 and are not modified here.

## Capabilities

### New Capabilities

(none — no new capability; this change widens the existing locale set and pilots the shared gates.)

### Modified Capabilities

- `localization`: widen the shipped locale registration to include `de` (cumulative: this pilot adds `de` to the required five, never a fixed cap); extend the U4, length-gate, review, parity, and deck-distinction requirements to every registered locale with German-only product profile (de/Germany).

## Impact

- Affected: `ios/TimeOfLife/TimeOfLife/Localization/` (new `de.lproj`), `L10n` enum + `LocalizationTests` (parity across every registered locale, format-argument identity/type, plurals), `project.yml` resources (app + appex via `xcodegen generate`), `docs/project-context.md` + `AGENTS.md` U4 wording (cumulative-allowlist rule: one registration per locale, additions never remove shipped locales), OpenSpec `localization` delta.
- No backend, API, sync-protocol, or on-disk format changes. No new dependencies.
- Non-goals (explicitly out of scope): any other locale (#284, #286, #288–#292); App Store screenshots/listings (#285); backend OTP email localization; website translation; committed binary evidence (captures stay in `/tmp` or attached, never in git per no-binaries rule).

## Research bundle (ctx7 — parent-owned shared fetch; recorded here for audit)

- Parent session fetches the shared Context7 bundle and audits; this proposal records the required queries so the audit can verify: Apple localization/internationalization testing (`/websites/developer_apple_design_human-interface-guidelines` — "localization internationalization"; pin: iOS 18 SDK via Xcode 16+), Apple formatters/dates/plurals (Foundation `Locale`/`DateFormatter`/`ListFormatter` + `Localizable.stringsdict` plural rules), Unicode CLDR German plural/labelling data (CLDR `de` plural categories + likely-subtags `de` → `de_Latn_DE`).
- Waiver: no separate implementer-side ctx7 fetch in this proposal-only change — reason: proposal artifacts only, zero code; evidence: `git status --porcelain` shows only `openspec/changes/add-german-localization/` paths. Implementer re-confirms the bundle at apply time per project-context step 2.
