## MODIFIED Requirements

### Requirement: Profile owns category management
The system SHALL provide Categories from Profile in either guest or account use, regardless of connectivity. Manage Categories SHALL list categories alphabetically by localized name and provide add and edit. Deletion SHALL be initiated only from the editor, not via list swipe or context menu. Category creation SHALL also be available from the unified entry form and the running timer's tags row, while Profile remains the catalog's browsing, editing and deletion destination. Empty catalogs SHALL guide creation without blocking entry creation or timing.

#### Scenario: Open categories while offline
- **WHEN** a guest or an account user opens Categories from Profile without connectivity
- **THEN** the active dataset's catalog opens with create and edit available and Delete in the editor

#### Scenario: Edit an existing category
- **WHEN** the user selects an existing category
- **THEN** the editor shows the saved name, icon, Save and Delete

#### Scenario: Add a category
- **WHEN** the user activates Add
- **THEN** the editor has an empty name and `tag` icon with no Delete

#### Scenario: Catalog is empty
- **WHEN** no categories exist
- **THEN** localized guidance points to Add and other features continue to work

#### Scenario: List offers no direct deletion
- **WHEN** the user swipes or long-presses a category row
- **THEN** the list offers no deletion action

#### Scenario: Creation entry points
- **WHEN** the user needs a category while logging or timing
- **THEN** they can create it from the entry form or running tags without leaving that context

## ADDED Requirements

### Requirement: Adoption gives same-name account categories precedence over untouched guest starters
An untouched seeded guest category SHALL map to the existing account category with the same name under the catalog's case-insensitive rule; the account category's identity and presentation SHALL be retained. The app SHALL NOT infer equivalence across translations, renamed categories or icons. Unmatched and customized guest categories, including unused ones, SHALL be preserved; conflicting custom names SHALL be made distinct under the catalog's uniqueness rules. All imported entries, My Day tasks and the active timer SHALL retain their ordered category references through the mapping. A sync retry or concurrent name conflict SHALL NOT silently merge or drop a custom category.

#### Scenario: Remote catalog takes precedence for a match
- **WHEN** the guest has an untouched `Work` starter and the account already has `work` with a different icon
- **THEN** imported references use the account category and its icon, with no second `Work` row

#### Scenario: Ambiguous and customized categories are preserved
- **WHEN** an untouched starter has no same-name counterpart, or an edited starter or custom category has a matching name
- **THEN** the category is kept independently, with a distinct name if required, rather than merged or discarded
