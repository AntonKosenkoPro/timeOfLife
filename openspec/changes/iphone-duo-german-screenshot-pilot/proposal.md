## Why

The German (`de-DE`) App Store listing has no screenshot set, and the iPhone Duo adds two native display geometries the current capture catalog cannot address. A preflight on this tree proved the Duo display mechanics but captured no app content: on a fresh owned Duo simulator (Xcode 27.2, iOS 27.2 Duo runtime), explicit-display `simctl io` screenshots produced native 1398×2034 (closed cover) and 2853×2007 (fully open inner, landscape) PNGs, while the default-display screenshot failed with “Cannot choose between 2 displays” and input validation rejected both `de` and the Duo target keys. The owner approved a narrow German Duo pilot deck following that preflight. This change scopes exactly that pilot — raw app captures first — without panels, captions, upload, or approval being implied by it.

## What Changes

- Add the German capture deck as a text-only adaptation of the shared 55-entry / 21-day timeline: same entry order, durations, and ordered category links; only entry texts, notes, and category names change. The text pin is `decks/de.json` (55 entries in fixture order), and the independent runtime totals are in `scripts/screenshots/decks/totals-de.json` (today 4500 s, Monday-first Berlin week 12300 s, all-time 198600 s, per-text and per-category seconds). Locale `de` (App Store `de-DE`), region `DE`, time zone `Europe/Berlin`; reference clock Tuesday 2026-10-20 09:41 with 12:34 (754 s) elapsed on the separate running draft (`Morgenlauf` · Sport). Fictional Berlin workweek; no names, accounts, or real data.
- Extend the capture catalogs opt-in (Python runner and the Swift fixture mirror together, fail-closed): admit locale `de` and the two Duo display targets — outer closed panel, portrait 1398×2034, and inner fully-open panel, landscape 2853×2007. The default three-device × five-locale matrix, worker ceiling, and iOS 27.0 legacy pin are unchanged; Duo passes pin their own attested Xcode 27.2 / iOS 27.2 Duo runtime provenance instead of substituting the legacy runtime.
- Require an explicit, attested display selection for every Duo screenshot export (`simctl io … screenshot --display=<n>` for the current pose). The runner MUST NOT fall back to a default display, guess an index, or merge displays; an ambiguous or unattested selection fails closed and records the reason.
- Capture raw first, through the existing session machinery (session/run identity, hash-bound frame commands, `LocalStore` fixture path, cleanup-gated finalization — all unchanged): one pinned-clock pass per display target, Track running → Insights → History top → Add entry, at the target's native geometry. Inner portrait is not a pilot target.
- Treat Live Activity frames as a separate pass: genuine Lock Screen / Dynamic Island pixels only where the running system actually presents them, bound to the real-time anchor with the existing numeric tolerance. Unavailable states are recorded pending/blocked/not-applicable with a reason — never fabricated, never counted from SpringBoard probes, and never allowed to inflate the raw app-frame result.
- Keep the pilot's proof scoped and truthful: it proves only the passes, geometries, totals, and cleanup receipts it actually records. Captured frames are review material for the owner; this change grants no panel, caption, bezel, or App Store approval and performs no upload.

### Non-goals

- No App Store Connect upload, no bezel/panel compositing, and no German overlay captions — none are approved by approving this demo deck, and none are in scope here.
- No inner-portrait capture, no additional locales or devices, and no change to the default capture matrix.
- No shipping-app behavior, UI, persistence, sync, backend, or OpenAPI change; fixture code stays inside the simulator-only `Screenshot` configuration.
- No direct edit of baseline specs (`openspec/specs/` stays untouched until archive); no binaries in git (raw PNGs and manifests stay at the external capture root).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `screenshot-capture-workflow`: opt-in German (`de`) locale and iPhone Duo outer/inner display targets with explicit-display capture, Duo runtime provenance, the text-only German deck pins, raw-first scoped proof, and separate only-when-evidenced Live Activity handling. All existing session, isolation, cleanup, and truthful-status requirements remain in force.

## Impact

- Tooling: `scripts/screenshots/` (locale/device catalogs, runtime pin, explicit-display export, totals pin) and its tests; capture-only Swift under `ios/TimeOfLife/TimeOfLife/Core/Capture/` (`ScreenshotFixture` German deck, request validation mirror) and its tests. No `project.yml` change is expected; if one proves necessary it stays Screenshot-scoped via XcodeGen.
- Documentation at apply: `Design/SCREENSHOTS.md`, `docs/screenshot-capture.md`, and the screenshot section of `docs/project-context.md`, recording pilot target vs. proved status. Requirements recheck: `Requirements/FURPS/` Common U1/U2/U4/U5, S2/S5/S6, +2 and the store-listing rows already cited by the screenshot workflow changes; confirm no row conflicts before capture.
- Research (recorded in preflight, reconfirmed at apply — see `design.md`): Context7 `/websites/developer_apple_xcode-release-notes` — “Xcode 27.2 Device Hub iPhone Duo screenshots screenshots black after boot and inner outer display support and accessibility”; Apple App Store screenshot specifications and the Duo HIG “Designing for iPhone Duo”.

## Status: target vs. proved

- **Proved by preflight** (source `d3fd1d4`, external evidence retained by the owner session): Xcode 27.2 built the arm64 `Screenshot` configuration and the app bundle includes `de.lproj` (build smoke only); explicit-display screenshots wrote native 1398×2034 and 2853×2007 SpringBoard PNGs in the two poses; the no-display variant failed as ambiguous; current validation rejects `de` and both Duo keys; existing runner pins iOS 27.0.
- **Target of this change (not yet proved):** any German app capture on either Duo display, Duo app rendering at either geometry in a capture session, genuine Duo Live Activity states, and every task in `tasks.md` beyond the recorded research and deck pins.
