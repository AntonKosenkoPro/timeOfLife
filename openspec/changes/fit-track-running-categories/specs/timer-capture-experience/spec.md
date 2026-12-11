## MODIFIED Requirements

### Requirement: Main action holds one position across states
Track SHALL present the state-specific main action in one main-action region whose frame is identical across the idle, ready, running, saving, saved, and error states at fixed viewport and text size. The slot SHALL be as tall as the tallest of its state titles at the active Dynamic Type size. The below-button slot SHALL preserve the space needed for switching between Recents and the running category presentation without moving the action. When a wrapped error grows the reserved error region, the top adaptive spacing SHALL yield first, then the central separator, keeping the main action stationary; scrolling SHALL begin only when both are exhausted.

#### Scenario: Preparing an Activity preserves the main-action frame
- **WHEN** an Activity is prepared while Track is idle
- **THEN** the preparation row appears in its reserved slot and the main-action frame does not change

#### Scenario: Starting timing preserves the main-action frame
- **WHEN** the user starts timing from ready
- **THEN** Recents yields the reserved below-button slot to the inline selector or the overflow summary and the main-action frame does not change

#### Scenario: Saving preserves the main-action frame
- **WHEN** the user stops and the entry is being saved
- **THEN** Recents reappears in the preserved region and the main-action frame does not change

#### Scenario: Error within the reservation preserves the main-action frame
- **WHEN** a recoverable non-field error fits within the reserved error height
- **THEN** the main-action frame does not change

#### Scenario: Wrapped error keeps the main action stationary
- **WHEN** a recoverable non-field error wraps beyond the reserved height and the top adaptive spacing and central separator can absorb the growth
- **THEN** the main-action frame does not change; only when both are exhausted does the content scroll

### Requirement: Recents present a capped wrapping chip flow
Track SHALL present its most-recently-used exact entry texts as a wrapping chip flow below the name field and main action, ordered by each text's newest committed `started_at` first, and SHALL consider at most the ten newest distinct texts as Recents candidates. Identity SHALL be trimmed exact text (case-sensitive: `Gym` and `GYM` are distinct). There is no activity entity — chips represent entry texts, never activities.

The available Recents chip area SHALL be the finite remaining space above the tab bar after accounting for the main action, section caption, required spacing, border clearance, safe areas, and the active text size. A fitting count SHALL mean the largest newest-first candidate prefix whose wrapping layout fits completely inside that area, with full chip tap targets; it SHALL count chips, not rows, and SHALL NOT skip a newer chip to fit an older one.

If all candidates fit, Recents SHALL show all of them without scrolling, even when fewer than five candidates exist. Otherwise, if five or more candidates fit, Recents SHALL render only that fitting prefix, capped at ten, without internal scrolling. If fewer than five candidates fit, Recents SHALL offer only the newest five candidates, or all available candidates when fewer than five exist, and SHALL enable internal vertical scrolling only when that offered set actually overflows. Names omitted from Recents SHALL remain available through the unchanged, uncapped name picker. Omitted chips SHALL NOT remain invisible interactive or accessibility elements.

The chip area SHALL hug its offered content when it fits and SHALL NOT reserve empty chip rows. It SHALL NOT require horizontal scrolling, and the Track page itself SHALL NOT grow or scroll for Recents overflow except as an accessibility fallback when the core controls plus one usable chip row cannot fit after adaptive spacing yields. When Recents is nonempty, that minimum row SHALL retain its full tap-target height at the active text size plus border clearance; Recents SHALL NOT disappear to avoid this fallback. Additional Recents rows SHALL NOT cause page growth. Changing which Recents chips fit SHALL NOT move the main action merely because timing starts or stops. The Recents fit policy is independent of the running category fit policy.

The Recents viewport SHALL include 1 pt top/bottom content padding and 2 pt in the matching viewport height budget for border clearance. It SHALL carry edge-aware hairline dividers: a divider fades in above the viewport once chips scroll under it and below it while content remains, the bottom divider fades out at the content end, and both stay hidden when everything fits. A single tap on a chip SHALL fill the name plus that recent's full ordered categories without starting timing. Recents SHALL yield the reserved below-button slot to the running category presentation while a timer is running. Returning to Track SHALL reload recents and categories — seeding the starter set first on a fresh install — so History edits and new categories are reflected immediately. Track SHALL also reload recents, the full name list, and the category map when a sync cycle exits (idle or error), so relay-pulled entries and categories converge without requiring a tab switch; a failed cycle MAY have applied partial merges before throwing and still triggers the reload.

#### Scenario: More Activities than the cap
- **WHEN** the user has more than ten distinct exact texts
- **THEN** only the ten with the newest committed entries are eligible for Recents, the fit policy determines which eligible chips are offered, and all other names remain available in the name picker

#### Scenario: Six or fewer Activities
- **WHEN** the user has between one and six distinct exact texts
- **THEN** all are candidates, all appear when they fit, and otherwise the chip-fit policy offers either the fitting prefix of at least five or the newest five (all available when fewer exist), scrolling only an overflowing fallback set

#### Scenario: Seven to twelve Activities
- **WHEN** the user has between seven and twelve distinct exact texts
- **THEN** at most the ten newest become candidates and the chip-fit policy determines the offered prefix and whether the newest-five fallback actually needs internal scrolling

#### Scenario: Five to nine chips fit
- **WHEN** ten candidates exist and the newest seven form the largest prefix fitting completely in the available area
- **THEN** Recents shows exactly those seven without scrolling, omits the remaining three, and does not grow or scroll the Track page

#### Scenario: At least ten chips fit
- **WHEN** the available area could fit more than ten recent chips
- **THEN** Recents shows only the ten newest candidates without scrolling

#### Scenario: Fewer than five chips fit
- **WHEN** ten candidates exist but only the newest four fit completely in the available area
- **THEN** Recents offers only the newest five through an internally scrolling viewport, the sixth through tenth are omitted, and scrolling Recents leaves the page, main action, and below-button slot frames unchanged

#### Scenario: Fewer available candidates still overflow
- **WHEN** only three candidates exist and their wrapping layout overflows the available area
- **THEN** Recents offers all three through internal scrolling without inventing additional items

#### Scenario: A small available set fits completely
- **WHEN** one through four candidates exist and all fit completely in the available area
- **THEN** Recents shows all of them newest-first without scrolling or reserved empty chip rows

#### Scenario: Chips wrap
- **WHEN** chip widths require multiple rows and a newer long chip prevents the next prefix from fitting
- **THEN** fitting uses the actual wrapped chip sizes at the current width and text size, preserves newest-first order, and does not substitute an older shorter chip or use horizontal scrolling

#### Scenario: Overflow scrolls inside the chip area
- **WHEN** fewer than five candidates fit and the offered newest-five set (or all available candidates when fewer exist) overflows its viewport
- **THEN** only that offered set scrolls internally while the page, main-action, and below-button slot frames stay unchanged, except for the explicit one-row accessibility fallback when required content cannot fit

#### Scenario: Geometry or text size changes the fit
- **WHEN** the viewport width, available height, or Dynamic Type size changes
- **THEN** Recents recalculates its fitting prefix and scrolling mode using the new geometry, keeps tap targets at least 44 by 44 points, and does not expose partially clipped chips in the non-scrolling mode

#### Scenario: Core controls require the accessibility fallback
- **WHEN** required core controls plus one usable chip row cannot fit after adaptive spacing yields in a constrained accessibility layout
- **THEN** the existing page-scroll fallback keeps them reachable instead of shrinking tap targets or clipping essential controls; ordinary Recents overflow alone does not activate this fallback

#### Scenario: Less than one usable chip row remains
- **WHEN** required timer and primary controls fit but leave less than one full chip row at the active text size, including border clearance, after adaptive spacing yields
- **THEN** Recents keeps one usable row, offers the newest five candidates or all available candidates when fewer exist, internally scrolls that set only when it overflows, and permits the accessibility page-scroll fallback rather than hiding Recents or shrinking chip tap targets

#### Scenario: Dividers follow the scroll edges
- **WHEN** the Recents chip area is scrolled down from the top
- **THEN** a hairline divider fades in above the viewport, marking content hidden above

#### Scenario: Bottom divider hides at the content end
- **WHEN** the Recents chip area is scrolled to its end
- **THEN** the bottom divider fades out at the content end

#### Scenario: No dividers when everything fits
- **WHEN** the recents fit in the viewport without scrolling
- **THEN** neither divider appears

#### Scenario: Tap a Recents chip
- **WHEN** the user taps a Recents chip
- **THEN** the name field fills with that exact text plus its newest entry's ordered categories, the ready numeric timer appears, and no timer starts and no entry is created

#### Scenario: Typed exact match beyond the cap inherits
- **WHEN** the user types a name that exactly matches a committed entry ranked beyond the ten Recents candidates (suggested by the uncapped name picker, confirmed via the keyboard)
- **THEN** the ready draft inherits that entry's ordered categories, exactly as a chip tap would — the candidate cap limits only chip display, never category inheritance

#### Scenario: Timing hides Recents
- **WHEN** a timer is running
- **THEN** Recents is not presented and the reserved below-button slot keeps the main action from moving

#### Scenario: Return refreshes Recents
- **WHEN** the user returns to Track from another tab or sheet
- **THEN** Recents and the category map reload (seeding first when needed), so entries edited in History are inherited and chip icons stay current

#### Scenario: Sync exit refreshes Track
- **WHEN** a background sync cycle finishes (idle) or fails after partial merges (error) while Track is mounted
- **THEN** Track reloads recents, the full name list, and the category map once, so first-sync data appears without leaving the tab and a transient failure never blanks the last good snapshot

#### Scenario: Fresh reinstall shows categories on first paint
- **WHEN** the user signs in on a reinstall with an empty account file and the shell mounts after seeding
- **THEN** the first Track paint already carries the starter categories and the name picker suggests seeded names, with recents filling in as the first sync lands

### Requirement: Running timer hosts the category TagSelector
While a timer runs, Track SHALL show the complete ordered category selector below Stop when all available category chips and **Add category** fit in the finite space left by the core controls, required spacing, and safe areas at the active width and text size. The fit SHALL include full tap targets and border clearance. Otherwise, Track SHALL present only a localized selected-count summary (including zero) and an **All categories** action in the same slot. That action SHALL push a dedicated picker on the Track stack with the full uncapped catalog and **Add category**, using its own vertical scroll only when needed. There SHALL be one live selection and no separate confirmation; Back returns to Track without undoing selections. The launcher and selection controls SHALL be reachable with VoiceOver and have 44 × 44 pt minimum targets.

At unchanged geometry and core content, the display of inline chips or the summary SHALL preserve the timer, name, and Stop frames and avoid tab-bar overlap. Category overflow SHALL be handled by the picker, not by growing Track. If the core controls and the minimum usable categories action cannot fit even after adaptive spacing yields, the existing page-scroll accessibility fallback SHALL keep them reachable at full size. The picker's draft actions SHALL apply only while they still belong to the originating run and dataset.

The name SHALL be locked while running. The locked name card SHALL align its text to the leading edge, matching the idle/ready name-row grammar (icon + text pushed leading, never centered). Tags SHALL stay live until Stop; the inline and full selectors SHALL render checkmarks and ordinals as defined by `category-management`. Toggling categories SHALL persist the ordered running draft snapshot through the existing running-category update, including explicit linked-planner convergence when applicable, and SHALL never change existing history. Notes edits SHALL rewrite only the running draft notes snapshot. Start-time edits SHALL rewrite only the running draft `started_at` field (text, categories, and notes untouched). Stop SHALL save the entry with the final ordered categories, the final draft notes, the final draft start, and derived duration, plus a single entry-create outbox row; completion of a linked planner task has its own outbox row when it changes the task.

#### Scenario: Complete selector fits inline
- **WHEN** all categories plus the creation action fit fully at the current width, height, and text size
- **THEN** each category is directly tappable on Track and the trailing creation chip remains reachable, even in an empty catalog

#### Scenario: Complete selector does not fit
- **WHEN** the complete selector overflows the available space, even if only the creation chip would overflow, and the minimum usable categories action fits
- **THEN** Track shows the current selected count and **All categories** instead of a partial selector, the action opens all categories and the creation action, and category overflow does not shift Stop or engage page scroll

#### Scenario: Layout change preserves selection
- **WHEN** viewport size, Dynamic Type, localized text width, or the catalog changes which presentation fits
- **THEN** Track recomputes the presentation without changing the ordered running selection or exposing clipped category controls

#### Scenario: Minimum controls need the accessibility fallback
- **WHEN** the core controls and the minimum usable categories action cannot fit after adaptive spacing yields
- **THEN** Track keeps those controls reachable through the existing page accessibility scroll, with full-size targets

#### Scenario: Toggle tags mid-run
- **WHEN** the user toggles a category in either selector while the timer runs
- **THEN** the draft and persisted snapshot update without changing an entry or history row, and returning from the picker leaves the changes in place

#### Scenario: Selection order is visible mid-run
- **WHEN** the user selects a second category while the timer runs
- **THEN** selected chips show their 1-based ordinals with a fade and Stop retains its frame on Track

#### Scenario: Name locked while running
- **WHEN** the timer is running
- **THEN** the name field is non-editable until Stop

#### Scenario: Locked name aligns leading
- **WHEN** the timer is running and the locked name card is shown
- **THEN** the text renders leading-aligned inside the card, matching the idle/ready name row, regardless of live elapsed-time ticks

#### Scenario: Category-less run allowed
- **WHEN** the user deselects every category mid-run
- **THEN** the run stays valid and Stop saves a category-less entry

#### Scenario: Stop saves final tags
- **WHEN** the user activates Stop
- **THEN** the entry is created with the trimmed locked text, the final ordered categories, the final draft notes, and derived duration, plus a single entry-create outbox row

#### Scenario: Create a category mid-run
- **WHEN** the user saves a unique valid category from either running selector
- **THEN** the editor returns to its origin and appends the category to the same running draft, with the persisted snapshot updated

#### Scenario: Duplicate name mid-run keeps the editor open
- **WHEN** the user attempts to save a duplicate category name while running
- **THEN** the editor stays open with the draft intact and a localized duplicate-name error, and the running timer and its draft are unaffected

#### Scenario: Picker loses its originating run
- **WHEN** the timer stops or Track changes to a different dataset while the picker or its editor is open
- **THEN** the invalid running selection route is dismissed and its actions cannot mutate another draft

#### Scenario: Backdate rewrites only the start field
- **WHEN** the user confirms a new start time while running
- **THEN** only the draft `started_at` field updates in the same chokepoint transaction (text, categories, notes, and any planner link are untouched), and the ticker restarts from the new anchor
