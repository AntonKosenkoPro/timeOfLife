## MODIFIED Requirements

### Requirement: Stop and return actions
Tapping any face outside Stop SHALL link to Track (`lifio://track`). The expanded Island and banner SHALL each offer a Stop link to the main app's supported Track route (`lifio://track?stop=1` with any required run identity), where the app SHALL load the intended active guest or account draft and use the same in-app Stop path. This SHALL work on the first tap after cold open. Compact and minimal faces SHALL remain navigation-only. There SHALL be no independent writer, fallback intent, or external-stop signal; existing dimmed/inert presentation remains.

#### Scenario: Tap returns to Track
- **WHEN** the user taps a face outside Stop
- **THEN** the app opens to Track for the running timer

#### Scenario: Stop from the Island saves
- **WHEN** the user activates Stop in the expanded Island while timing
- **THEN** Track saves the entry with final categories, clears the draft, and ends the activity with the ordinary Saved card

#### Scenario: Stop from the expanded Island with a terminated app opens and stops
- **WHEN** the process is terminated and the user taps Stop on the expanded Island for the active run
- **THEN** the app reloads before saving one entry, shows `✓ Saved <duration>` with the ordinary dismissal, and leaves no ticking orphan or need to tap again

#### Scenario: Island Stop with nothing running is a no-op
- **WHEN** a stale or duplicated Stop links to a run that is no longer active
- **THEN** Track opens without writing anything, stopping another run, or showing an error

#### Scenario: Banner Stop with a terminated app opens and stops
- **WHEN** the process is terminated and the user taps Stop on the banner for the active run
- **THEN** the app reloads and uses the same Stop path, with no ticking orphan or need to tap again

#### Scenario: Stop fails gracefully
- **WHEN** the app cannot safely load the active dataset, for example before the first device unlock
- **THEN** no data is written, no dataset is created, and no Saved card is fabricated

#### Scenario: Dimmed rendering hides the Stop control
- **WHEN** the activity renders outside full color
- **THEN** Stop stays visible but dimmed and inert, and returns to full opacity and interactivity in full color

#### Scenario: Dimmed banner masks the seconds
- **WHEN** the banner renders outside full color
- **THEN** the elapsed system timer keeps ticking without an app-imposed coarse mask

#### Scenario: Stop is link-only
- **WHEN** either shipped Stop control is activated
- **THEN** only the main app can write the entry by handling the link

### Requirement: Active-account only, no extension auth or sync
The extension SHALL only render app-published content and open supported links. It SHALL NOT open tracker databases, authenticate a user, refresh credentials, or run sync. The app SHALL publish only the active dataset's run, whether guest or account. A Stop request SHALL never open a dormant account, recreate a retired guest dataset, or act on another run. Normal foreground sync stays app-owned.

#### Scenario: Dormant account never surfaces
- **WHEN** the active dataset is a guest or a different account
- **THEN** a dormant account's draft is neither shown nor stopped by the guest or that other account

#### Scenario: Signed out shows nothing
- **WHEN** the app is signed out, still on Welcome, and has no active guest dataset
- **THEN** no activity is started and Stop performs no write

#### Scenario: Guest run crosses the handoff
- **WHEN** a guest timer is mirrored while enabling sync
- **THEN** its Live Activity continues without an extra activity or reset, and Stop applies to that same run through the current bound dataset
