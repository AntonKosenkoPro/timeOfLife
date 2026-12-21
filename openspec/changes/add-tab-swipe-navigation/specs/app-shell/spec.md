## ADDED Requirements

### Requirement: A horizontal swipe selects one adjacent tab

With the tab bar visible, the shell SHALL accept a deliberate horizontal swipe on eligible content of the selected root in both guest and signed-in use. A completed left swipe SHALL select the next tab in Track → History → Insights order, and a completed right swipe SHALL select the previous tab. Each swipe SHALL change selection at most once, on release, without wrapping. The native tab bar SHALL remain the primary, directly tappable control with its existing appearance and labels.

#### Scenario: Traverse the three roots
- **WHEN** a user starts on Track and swipes left twice, then right twice, on unobstructed content
- **THEN** the successive destinations are History, Insights, History and Track
- **AND** a single long swipe from Track ends on History

#### Scenario: Outward swipes at the ends
- **WHEN** a user swipes right on Track or left on Insights
- **THEN** the current tab stays selected without a selection-triggered refresh
- **AND** tapping any other tab still selects it directly

#### Scenario: Swipe and tap produce the same state
- **WHEN** a user switches tabs by swipe while tracking time, changes the Insights period, and returns through History to Track
- **THEN** the same run continues with its original start time, each tab retains its navigation path and view state, and the period remains selected on revisiting Insights
- **AND** History and Insights refresh on appearance as for taps, and returning to Track triggers the same single Track and Today refresh as a tab tap

#### Scenario: Interrupted or superseded gesture
- **WHEN** a swipe is cancelled, the layout changes between compact and wide, or a Live Activity request takes over navigation before release
- **THEN** the unfinished swipe causes no selection or refresh and cannot override or replay the request

### Requirement: Tab swipes yield to local interactions

The shortcut SHALL be confined to exposed root content. A drag that starts in a protected region or while navigation is ineligible SHALL remain ineligible through release. The shell SHALL preserve native scrolling, controls, text editing, system edge gestures and presentation dismissal.

#### Scenario: Scrolling and controls keep their gestures
- **WHEN** a user scrolls vertically, pulls History to refresh, makes a short or ambiguous diagonal drag, scrolls chips or tags, manipulates a segmented picker, or pans horizontal content even at its limit
- **THEN** the tab stays selected and the original interaction remains available

#### Scenario: A populated History list remains a swipe surface
- **WHEN** a user swipes horizontally across an entry in unfiltered, unfocused History
- **THEN** the shell selects the adjacent tab without opening the entry or offering a row action
- **AND** a tap still opens the form and a long press still offers the context menu without switching tabs

#### Scenario: Editing and filtering
- **WHEN** a text field has focus, the editing keyboard is present, or a nonblank History search hides the tab bar even after keyboard dismissal
- **THEN** swiping does not change tabs or discard input, including when the focused search field is blank
- **AND** clearing the filter and ending editing restores swipe navigation at the exposed root

#### Scenario: A destination or presentation owns navigation
- **WHEN** a user completes or cancels an edge-back gesture on a pushed screen, interacts with a sheet, menu or alert, or swipes on navigation or tab bar controls
- **THEN** the shortcut does not select another tab, including during dismissal
- **AND** a fresh swipe can switch tabs after returning to an eligible root

#### Scenario: Wide panes and Duo
- **WHEN** wide Track shows Today beside the timer
- **THEN** a left swipe on eligible timer content opens History, while drags starting anywhere in Today stay with the planner, including task actions, reorder and suggestion scrolling
- **AND** a right swipe on eligible content in either wide Insights column opens History

### Requirement: Assistive navigation keeps the native tab controls

The shell SHALL suspend its swipe shortcut while VoiceOver or Switch Control is active. Tab controls SHALL retain their localized labels, identities and standard accessibility behavior. Switching SHALL respect Reduce Motion.

#### Scenario: Explore and activate a tab with assistive technology
- **WHEN** a user explores with VoiceOver or scans with Switch Control
- **THEN** exploration alone leaves the tab unchanged and activating a tab through the tab bar selects it as before
