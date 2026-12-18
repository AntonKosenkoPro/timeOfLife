## MODIFIED Requirements

### Requirement: Capture work is scheduled by device

The workflow SHALL create exactly one capture worker per selected supported device, process the selected locales sequentially in the requested order on that worker with a SINGLE automated pass per locale, and run at most five capture workers concurrently. A worker SHALL use only its own simulator and SHALL reuse that simulator and app installation across its locales. The workflow MUST validate non-empty, unique device and locale selections against supported catalogs before expensive macOS work, without evaluating input values as executable source. Its build, capture, and packaging stages SHALL share the five-macOS-job ceiling rather than treat each stage as having a separate quota. The German iPhone Duo pilot SHALL extend the supported catalogs opt-in only — the `de` locale and the Duo outer/inner display targets — without changing the default three-device, five-locale matrix, the worker ceiling, or the legacy runtime pin; unselected pilot entries SHALL NOT be scheduled, and unknown entries SHALL still be rejected fail-closed.

#### Scenario: Default matrix uses three device workers
- **WHEN** the operator selects `iphone69`, `iphone63`, and `ipad13` with all five locales
- **THEN** three workers each process five locales with one automated pass per locale without creating separate locale jobs
- **AND** each worker creates, boots, installs on, and eventually deletes only its own simulator

#### Scenario: More devices or less capacity are available
- **WHEN** the supported device catalog grows beyond five entries or fewer runner slots are available
- **THEN** device workers queue without exceeding the concurrency limit or duplicating work for a device
- **AND** the timing report records the actual delays and workload rather than promising the default workload's runtime

#### Scenario: Unsupported or duplicate input is rejected
- **WHEN** a device or locale selection is empty, unsupported, duplicated, or malformed
- **THEN** the workflow rejects the selection before building or booting a simulator

#### Scenario: Build and packaging use the same constrained runner pool
- **WHEN** a default run executes its build, device workers, and packaging stage
- **THEN** those stages respect their dependencies and the shared macOS capacity ceiling
- **AND** waiting for a slot in any stage contributes to the end-to-end timing report

#### Scenario: Pilot entries are opt-in only
- **WHEN** the operator does not select the German locale or a Duo display target
- **THEN** no German or Duo work is scheduled and the default matrix runs exactly as before
- **AND** selecting a Duo target or `de` without the pilot's attested runtime and explicit display SHALL fail closed before capture

## ADDED Requirements

### Requirement: German iPhone Duo pilot capture (de-DE, raw first)

The pilot SHALL capture the German deck on a fresh owned iPhone Duo simulator through the existing session machinery (session/run identity, hash-bound frame commands, isolated fixture store, cleanup-gated finalization), targeting exactly two displays: the outer closed panel in portrait at native 1398×2034 and the inner fully-open panel in landscape at native 2853×2007. Inner portrait SHALL NOT be a pilot target. Each display pass SHALL be a single-geometry pinned-clock session capturing Track running, Insights, History top, and Add entry in story order as raw native PNGs; geometry and pose MUST be attested from the live simulator at run time, and every screenshot export MUST select its display explicitly. The pilot SHALL pin its own attested Xcode 27.2 / iOS 27.2 Duo runtime provenance (queried from the host at run time, recorded in run provenance) and SHALL NOT substitute the legacy iOS 27.0 runtime or another single-display device. Live Activity states SHALL be attempted only in a separate real-time pass and recorded only where the running system demonstrably presents genuine pixels bound to the real activity anchor within the existing numeric tolerance; unavailable states SHALL remain pending, blocked, or not-applicable with a recorded reason. The pilot SHALL NOT composite panels, render bezels or German overlay captions, upload to App Store Connect, or record any frame as approved; captured, complete, and approved SHALL remain distinct in every pilot artifact. SpringBoard probe PNGs, geometry matches without the mounted app surface, and preflight observations SHALL NOT count as German app captures.

#### Scenario: Outer portrait raw pass
- **WHEN** the Duo is in the closed pose with the outer display attested
- **THEN** the four pinned app frames export at exactly 1398×2034 through the existing session machinery
- **AND** each frame's request-bound state and German totals validate before export, with raw PNGs and hashes retained outside git

#### Scenario: Inner landscape raw pass
- **WHEN** the Duo is fully open with the inner display attested and the device in Portrait (inner UI landscape)
- **THEN** the four pinned app frames export at exactly 2853×2007 in a fresh single-geometry session
- **AND** no continuity of app state across the fold is claimed from the two independent passes

#### Scenario: Explicit display is missing or unattested
- **WHEN** a Duo export would rely on a default display, a guessed index, or an index not attested for the current pose
- **THEN** the export fails closed without capturing, retrying against another display, or merging displays
- **AND** the failure and its reason are recorded in the pilot record

#### Scenario: Runtime or model does not match the Duo pin
- **WHEN** the host-queried Xcode, Duo runtime, or simulator model differs from the attested pilot provenance
- **THEN** the pass is rejected or recorded blocked with the mismatch
- **AND** the legacy iOS 27.0 runtime is never substituted to force the pass through

#### Scenario: A frame shows SpringBoard instead of the app
- **WHEN** an exported PNG has the correct geometry but the requested app surface is not mounted and settled
- **THEN** the frame fails validation as a capture failure
- **AND** it contributes neither to a complete raw pass nor to Live Activity evidence

#### Scenario: Live states are unavailable in a pose
- **WHEN** the separate real-time pass cannot produce a genuine Lock Screen or Island state for a display target
- **THEN** that state is recorded pending, blocked, or not-applicable with its reason, in the live record only
- **AND** the raw app-frame result for that target is reported unchanged, neither promoted nor invalidated by the live outcome

#### Scenario: Pilot artifacts are mistaken for approval
- **WHEN** raw German frames complete validation on one or both displays
- **THEN** they are reported as captured review material tied to their hashes
- **AND** no panel, caption, bezel, upload, or App Store approval is recorded or implied

### Requirement: German demo deck (de-DE) is a text-only adaptation

The German deck SHALL adapt the shared 55-entry, 21-day timeline text-only: entry order, durations, stable identities, and ordered category links SHALL be identical to the existing timeline, and only entry texts, the single notes sample, and category names SHALL change. The deck identity SHALL be locale `de` (App Store `de-DE`), region `DE`, time zone `Europe/Berlin`, with the Monday-first week rule; the reference clock SHALL remain Tuesday 2026-10-20 09:41 local with 12:34 (754 s) elapsed on the separate running draft, which SHALL never contribute to totals. Independently pinned totals SHALL be today 4500 s, week 12300 s, and all-time 198600 s, with per-text seconds summing to the all-time total and per-category seconds matching the shared timeline. Category names SHALL be the shipped German seed names (Arbeit, Hobby, Sport, Bildung, Entspannung, Schlaf, Unterhaltung, Essen). The fixture edge cases SHALL be preserved: `Kaffee` and `kaffee` remain distinct exact texts, the long entry `Quartalsplanung mit dem Plattformteam und den Fachbereichen` (59 characters; owner-approved replacement for the original 71-character title) is retained verbatim, and `Konzert im Kiez` and `Fußballabend` keep their existing multiple categories. The running draft SHALL be `Morgenlauf` with the Sport category; the unsaved Log Time sample SHALL be `Konzentriertes Arbeiten` (08:00–09:00, Arbeit) with notes `Offline-Modus fertiggestellt`, which SHALL also be the notes on the corresponding History entry; entering Add entry SHALL NOT commit an entry or alter totals. Deck approval SHALL authorize only this demo content — it SHALL NOT approve German captions, panels, bezels, or any upload.

#### Scenario: German totals validate against the independent pin
- **WHEN** a German frame validates its fixture totals at capture time
- **THEN** today is 4500 s, the Monday-first Berlin week is 12300 s, and all-time is 198600 s
- **AND** any mismatch fails the frame instead of exporting it as successful

#### Scenario: Exact-text case distinction survives adaptation
- **WHEN** the By-text lens or Recents grouping reads the German fixture
- **THEN** `Kaffee` and `kaffee` appear as separate exact texts with their own pinned seconds
- **AND** no case-folding merge is introduced by the German deck

#### Scenario: Draft and Log Time sample stay uncommitted
- **WHEN** the Track running frame and the Add-entry frame are captured
- **THEN** the draft shows `Morgenlauf` · Sport and the Log Time sheet shows its sample with a visible notes value
- **AND** the committed fixture still holds exactly 55 entries with unchanged totals afterward
