## MODIFIED Requirements

### Requirement: Three primary destinations
The app SHALL provide Track, History, and Insights as its primary destinations, with Track for starting and controlling a timer, History for a day-grouped list of committed entries, and Insights for a period breakdown with a hero total when entries exist. History SHALL show its inline title and Profile button at rest and collapse the navigation bar on scroll; the Profile button SHALL also be available on Track and Insights. The same shell and local features, including My Day from Track, SHALL work with either a guest dataset or an account dataset. On a fresh launch without a remembered dataset or restorable account the app SHALL show Welcome immediately, with **Continue without an account** alongside the existing sign-in choices. That action SHALL work offline, select the guest dataset and open Track, and persist the choice across relaunch. The shell SHALL first appear with a ready bound dataset, including required deletion finalization, starter preparation, and a complete Track snapshot. Cached account launch SHALL remain optimistic, verify the session in the background, and display no splash, skeleton, spinner, fade, or empty-state flash; normal account sync SHALL NOT block this reveal. Confirmed authentication failure SHALL return to Welcome with guest use available and the affected account locked; only independently confirmed account deletion SHALL authorize account-scoped cleanup. Explicit sign-out SHALL return to Welcome with no dataset bound, and a fresh guest dataset SHALL be created only when the user chooses Continue without an account.

#### Scenario: Local launch
- **WHEN** a person opens Lifio for the first time offline and chooses Continue without an account
- **THEN** Track opens without asking for identity or connectivity, and History, Insights, My Day and the local creation, search and editing features are available against the guest dataset

#### Scenario: Guest relaunch
- **WHEN** a person who chose guest use next launches Lifio
- **THEN** Track opens with that dataset's complete local snapshot without showing Welcome again

#### Scenario: Switching destinations
- **WHEN** the user selects History or Insights
- **THEN** the selected destination becomes visible without changing the timer or discarding the previous destination's state

#### Scenario: Profile access on History
- **WHEN** the user opens Profile from History at rest
- **THEN** the Profile button is available in the navigation bar

#### Scenario: Insights shows breakdown
- **WHEN** the user opens Insights with committed entries
- **THEN** the period breakdown and hero total replace the empty state

#### Scenario: Auth gate is not a sheet
- **WHEN** the user launches before choosing a dataset and has no restorable account session
- **THEN** initial Welcome is full-screen, with Continue without an account as a direct path to Track

#### Scenario: Restoring session shows splash, not login
- **WHEN** a restorable account session is being validated
- **THEN** the prepared account shell opens optimistically and neither a restoring splash nor Welcome appears

#### Scenario: Cached session launches straight into complete Track
- **WHEN** an account with a cached session launches while validation is in flight
- **THEN** the first visible paint is complete Track with available Recents and categories or the restored timer, without waiting for validation or sync

#### Scenario: Failed background restore cuts to auth
- **WHEN** restore confirms that the session is no longer valid without confirming account deletion
- **THEN** the account becomes inaccessible until re-authentication, its files remain intact, and the user can choose guest use from Welcome

#### Scenario: Explicit sign-out returns to Welcome
- **WHEN** the user signs out from Account
- **THEN** Welcome is shown with no dataset bound and no guest dataset created; Continue without an account starts a fresh guest dataset and re-login resumes the dormant account

#### Scenario: Shell mounts after local ready
- **WHEN** the app binds a dataset that needs cold-launch deletion finalization or starter preparation
- **THEN** the shell appears only after local preparation and the complete first Track snapshot

### Requirement: Profile owns secondary destinations
Profile SHALL open as a pushed page on the current tab's independent navigation path with the system back button and no Done or dismissal control. Manage Categories SHALL push for either dataset and the category editor SHALL remain a sheet. For a guest, Profile SHALL offer a dismissible **Enable sync** flow describing automatic addition of local history, categories, and tasks to the account, without a separate import confirmation, plus an explicit **Delete local data** danger row (same list-row geometry, leading trash icon, and danger tint as the account Delete local data row) that permanently erases the active guest dataset file — entries, tasks, categories, drafts, and pending local state — retires the guest choice, and binds nothing afterwards (Welcome returns). The erase SHALL require an explicit confirmation alert naming the consequence (permanent on-device removal with no account involved, so nothing to sync or recover), with Cancel leaving everything untouched; while the erase is in flight conflicting actions SHALL be unavailable, and a dataset mid-adoption SHALL never be erasable. For an account, Profile SHALL keep Account, sync status, and its manual sync action. Account SHALL push on the same path and own sign-out and both account deletion actions. Profile SHALL show the app version and no placeholder integrations, export, appearance, or data-and-privacy rows. No activity catalog exists. Destructive Account actions SHALL share the list-row geometry, leading icon and danger tint.

#### Scenario: Open profile while signed out
- **WHEN** a guest opens Profile from any tab
- **THEN** Categories, Enable sync, Delete local data, and app version are accessible, with no account identity or account-only controls

#### Scenario: Guest deletes local data
- **WHEN** a guest confirms Delete local data
- **THEN** the active guest file is permanently erased, the guest choice is retired, no dataset is bound, and Welcome returns; dormant account files are untouched

#### Scenario: Guest cancels deletion
- **WHEN** a guest dismisses the Delete local data confirmation with Cancel
- **THEN** the guest dataset, its running timer, and all local state are preserved untouched

#### Scenario: Conflicting actions wait out the erase
- **WHEN** a guest erase is in flight
- **THEN** Enable sync and the erase row are unavailable until it settles

#### Scenario: Mid-adoption dataset is not erasable
- **WHEN** a guest dataset is mid-adoption (preparing or claimed for handoff)
- **THEN** the erase is refused and the file is left intact for the handoff to complete

#### Scenario: Enable Sync with a restorable session
- **WHEN** the app launches with a cached account session and no pending guest handoff
- **THEN** restore opens the account shell directly without an enrollment sheet

#### Scenario: Enable Sync without a restorable session
- **WHEN** a guest opens Enable sync without a restorable account session
- **THEN** Profile presents the optional sync sign-in flow over the guest shell

#### Scenario: Dismiss the sheet unsigned
- **WHEN** the user dismisses Enable sync before adoption commits
- **THEN** their guest dataset remains active and unchanged by enrollment; local tracking and any running timer continue

#### Scenario: Sign in from the sheet
- **WHEN** sign-in and adoption complete
- **THEN** the account shell reflects the adopted local state and Profile offers Account and sync status without asking whether to import

#### Scenario: Return from profile
- **WHEN** the user backs out of Profile
- **THEN** the prior tab state is restored and Track reloads once to reflect saved categories

#### Scenario: Profile stays on its tab
- **WHEN** the user visits Profile on Track, navigates back, then switches to History
- **THEN** History shows its own root without Profile pre-pushed

#### Scenario: No placeholder rows
- **WHEN** the user opens Profile
- **THEN** every row is working navigation, an action, live status, or version information

#### Scenario: Sign out row parity
- **WHEN** a signed-in user opens Account
- **THEN** sign-out uses the same row geometry, leading icon and danger tint as Delete local data, keeps `ProfileSignOutButton`, and asks once before signing out

#### Scenario: Profile retains convenient sync
- **WHEN** a signed-in user opens Profile and then Account
- **THEN** the manual sync action and status remain directly reachable from Profile, while sign-out and local erase appear only on Account

## ADDED Requirements

### Requirement: Welcome and enrollment explain optional sync
The app SHALL frame an account as optional for cross-device sync, provide a clearly visible and accessible Welcome choice to continue without one, and localize the new choice and enrollment copy in all five supported locales. Profile enrollment SHALL support the same sign-in methods as Welcome.

#### Scenario: Welcome and enrollment copy
- **WHEN** the user sees Welcome or opens Enable sync in Profile
- **THEN** the localized copy explains what the account enables without implying that sign-in is required for tracking

## REMOVED Requirements

### Requirement: Auth gate copy is required voice
**Reason**: Sign-in is no longer required for local features.
**Migration**: Use the optional-sync and local-use choices defined by `Welcome and enrollment explain optional sync`.
