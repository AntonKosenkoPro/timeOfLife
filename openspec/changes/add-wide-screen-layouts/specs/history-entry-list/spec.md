## MODIFIED Requirements

### Requirement: Day groups use relative-then-absolute labels with static total sublines
Day group headers SHALL use relative labels ("Today", "Yesterday") for the two most recent days and the regional-standard absolute date for older days. Each header SHALL show the day label on its first line and a total as a subheader second line, following the Calendar Agenda week-number pattern. For a blank query the total SHALL be the day's full tracked time ("8h 30m tracked": total formatted in the device locale's natural language with a localized "tracked" suffix). For a valid non-empty query the total SHALL count only matching entries and use a localized "matching" suffix instead. The total subline SHALL be visible in every header position — in-list and pinned alike, with no scroll-state gating. On compact width, the day label SHALL be left-aligned to the `EntryRow` icon column's leading edge (both at `Theme.spacingMedium`). On regular width, History SHALL remain a single readable column with the day label aligned to the entry icon column, including when pinned or searching. Day group headers SHALL render as bare two-line blocks with no background fill or material. Pinned headers do NOT occlude scrolled rows — row text may visibly cross beneath a pinned header on every OS (accepted bleed); the day label and total subline remain readable. Under Reduce Transparency / Increase Contrast nothing changes (there is no material to fall back from; the page background is opaque).

#### Scenario: Today's entries
- **WHEN** entries exist for the current calendar day with a blank query
- **THEN** their day group header reads "Today" (localized) with the day's full tracked time as its subline

#### Scenario: Yesterday's entries
- **WHEN** entries exist for the previous calendar day with a blank query
- **THEN** their day group header reads "Yesterday" (localized) with the day's full tracked time as its subline

#### Scenario: Older entries
- **WHEN** entries exist for a day before yesterday with a blank query
- **THEN** their day group header reads the absolute date formatted using the device's regional settings, with the day's full tracked time as its subline

#### Scenario: In-list headers show the full two lines
- **WHEN** a day group header sits in its in-list scroll position (not pinned at the top)
- **THEN** the header shows the day label on its first line together with the applicable tracked/matching total subline on its second line — in-list and pinned headers render identically

#### Scenario: Day with in-progress entries
- **WHEN** a day group contains an entry with no end time
- **THEN** the total counts only entries with a known `durationSeconds`; in-progress entries contribute zero to the total

#### Scenario: Total follows the device locale
- **WHEN** the device locale is Russian
- **THEN** the day total renders with Russian unit abbreviations followed by the applicable localized "tracked" suffix

#### Scenario: Pinned header bleed is accepted
- **WHEN** the user scrolls a day group so its header pins at the top of the list
- **THEN** scrolled row text may remain visible crossing beneath the pinned header, while the day label and total subline stay readable

#### Scenario: Reduce Transparency changes nothing
- **WHEN** Reduce Transparency (or Increase Contrast requiring opacity) is enabled
- **THEN** day group headers render exactly as otherwise (bare text over the opaque page; no material involved)

#### Scenario: Search totals are not full-day totals
- **WHEN** a query matches 30 minutes within a day containing 8 hours of entries
- **THEN** its header shows the original day label and 30 minutes with the localized "matching" suffix
- **AND** clearing the query restores the 8-hour total with the localized "tracked" suffix

#### Scenario: Headings and rows align after a resize
- **WHEN** the user widens History while a list or search result is visible
- **THEN** entries remain in a single readable column and the day labels align to its entry icons in both the in-list and pinned positions
