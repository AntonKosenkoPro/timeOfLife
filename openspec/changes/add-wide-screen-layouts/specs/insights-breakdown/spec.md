## MODIFIED Requirements

### Requirement: Category and text lenses with full-credit attribution
The single-column breakdown SHALL offer a lens toggle (`By category | By text`, default `By category`). When both lenses fit as readable columns in the usable window, Insights SHALL display both together in one shared scroll with one period picker and one hero total. Both columns SHALL reflect the same selected period and committed entries. The compact lens selection SHALL be retained across layout changes. The text lens SHALL group committed entries by trimmed exact text (`Gym` and `GYM` are distinct rows) and attribute each entry's full duration to its text row (rows sum to the hero). The category lens SHALL attribute each committed entry's full duration to **every** category stored on that entry; category rows MAY therefore sum above the hero, which is correct behavior, not an error. Entries with no categories SHALL aggregate into a localized "Without category" row that sorts by its own total like any other row. No edit on one entry SHALL reclassify any other entry. There is no activity entity — the former "activity lens" name is retired; the lens is the text lens.

#### Scenario: Category lens default
- **WHEN** the user opens Insights in the single-column presentation
- **THEN** the category lens is selected by default, showing one row per category with committed time in the period plus the "Without category" row when applicable, ordered biggest-first

#### Scenario: Multi-category entry counts fully toward each
- **WHEN** an entry carries two categories
- **THEN** the entry's full duration contributes to both category rows in the selected period

#### Scenario: Text lens sums to hero
- **WHEN** the user selects the text lens or views it alongside the category lens
- **THEN** rows show one row per exact text with committed time, and the row durations sum to the hero total

#### Scenario: Recategorization reclassifies history
- **WHEN** the user changes one entry's categories and reopens Insights (retags are per-entry; no other entry reclassifies)
- **THEN** only that entry contributes to the updated category set; same-text entries are unchanged

#### Scenario: One period controls both columns
- **WHEN** the user changes the period while both lenses are visible
- **THEN** both columns and the single hero total reflect the new period, each column scales its bars within its own lens, and the full-credit footnote stays with By category
- **AND** both columns scroll together and the existing period empty state appears once if there are no matching entries

#### Scenario: Resizing restores the compact selection
- **WHEN** the user switches to By text in the single-column presentation, widens Insights until both lenses fit, and then narrows it again
- **THEN** By text is selected again in the single column and the currently selected period is unchanged by layout transitions
