## Why

GitHub #286 (child of epic #241) adds French (`fr`) to Lifio's iOS locales so France-region users get fully localized app and Live Activity copy. The current `localization` baseline ships five locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`); French is the next Tier-1 locale and follows the shared per-locale rollout gates defined in #241.

## What Changes

- Ship `fr` (France French) resources for the app target and the `LifioLiveActivities` extension via XcodeGen: new `fr.lproj` `Localizable.strings` + `Localizable.stringsdict`, wired into `project.yml` resources for both targets (via `xcodegen generate`).
- Translate every `L10n` key into France French with a consistent form of address, correct French punctuation / non-breaking spaces / apostrophes, and a single shared translation for product terms across auth and tracking surfaces.
- Cover all app-owned copy on current main: Welcome/guest mode, email-OTP sign-in, Enable-sync enrollment sheet, Track, My Day planner, History + search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, and running/saved Live Activity copy.
- Apply locale-aware formatting for France French: time, duration, relative-date, and count wording verified against system formatters (12/24-hour as appropriate, intervals, durations, plurals via `stringsdict`).
- Run the #241 review gates for `fr`: three distinct LLM families (translation, blind back-translation, independent calibrated judge), per-key verdicts with re-review of flagged keys, no unresolved blockers. Result is reported as LLM-reviewed, never as native-verified.
- Extend automated coverage for `fr`: bundle/key parity, no raw-key or English fallback, icon accessibility names, format-argument identity/type (valid positional reordering allowed), and locale-specific plurals.
- Seed new guest/account datasets with localized French starter categories; changing app language never renames/reseeds existing categories, rewrites user text, or alters timer, planner, or sync behavior.
- Smoke-test on a compact iPhone and iPad at default and accessibility text sizes (device checks per #286 acceptance), plus VoiceOver labels; record build, devices, locales, and results in the PR.

## Capabilities

### New Capabilities

(none — this change adds locale-specific requirements to the existing contract, not a new capability.)

### Modified Capabilities

- `localization`: ADDED France-French (`fr`) locale-specific requirements only (resources, copy coverage, `fr` formatting rules, `fr` QA/acceptance). The shared baseline transition (supported-locale rule wording, order-independent placeholder policy, three-family/calibrated-judge rule, length-gate replacement with flag-after-pilot) is owned by the parallel German change (#287); this change declares a dependency on that common contract and duplicates none of its modifications. Gating: preparation and other non-shipping locale-specific verification may run in parallel after French proposal approval; shared wiring/shipment waits for the German policy to land, followed by rebase onto `origin/main` (never onto the German feature branch), preserving all registered locales. All requirements below are ADDED; no existing baseline requirement is MODIFIED or REMOVED.

## Impact

- Affected: `ios/TimeOfLife/TimeOfLife/Localization/fr.lproj/` (new), `ios/TimeOfLife/project.yml` (resource lists, app + extension), `LocalizationTests` (+ `fr` parity/format cases), `docs/project-context.md` locale mentions if architecture text names the locale set, OpenSpec `localization` delta for `fr`.
- No backend, API (`openapi.yaml`), sync-protocol, or on-disk format changes. No new dependencies.
- Non-goals (explicitly out of scope, NOT this change): App Store screenshots/listing assets (#285), backend OTP email localization, website translation, Traditional Chinese (`zh-Hant`), Spain Spanish, Canadian French (`fr-CA`), guest/account enrollment redesign (covered as-is on current main), any behavior or schema change.

## Research bundle (ctx7)

- Shared Context7 bundle (Apple localization/testing/formatters docs + CLDR French rules) is fetched once by the parent (#241) and audited there; this change reuses it at apply time and records the exact library IDs/queries/pins in design/tasks. No separate per-locale bundle fetch here to avoid six duplicate fetches racing each other.
- Waiver with reason: no independent ctx7 fetch in this proposal phase — evidence: parent #241 owns the single shared bundle and audits it across #284/#286–#292; per-locale deltas cite it rather than duplicating it. Re-confirmation at apply time is required (rebase onto `origin/main` carrying the landed common contract first — never onto the German feature branch — preserving all registered locales, not just the original five).
- Locales rule note: `AGENTS.md` U4 still names five locales; the wording update to the supported-locale set rides with the German-owned shared transition (#287). This change does not edit that rule to avoid conflicting edits across parallel locale branches. FURPS/U4 documentation reconciliation (requirements rows + U4 wording, describing the registered locale set with no exact-count policy) happens at implementation — see tasks.
