## MODIFIED Requirements

### Requirement: Sign in with Apple and Continue with Email are equal-weight choices on Welcome

The Welcome screen SHALL present Sign in with Apple and Continue with Email with the same button weight and size (same full-width 54 pt filled geometry and emphasis), Sign in with Apple first in order and Continue with Email second, followed by the unchanged Continue without an account path. Tapping the Apple button SHALL run the Apple authorization; on success the app SHALL exchange the obtained Apple identity token for a session and the app shell (Track) SHALL remain the root view. Tapping Continue with Email SHALL push the email entry. Dismissing the Apple sheet SHALL produce no error message; any other failure SHALL surface a localized error banner.

#### Scenario: Successful Apple sign-in

- **WHEN** the user taps the Sign in with Apple button and completes Apple's authorization sheet
- **THEN** the app sends the Apple identity token to `POST /api/v1/auth/apple`, receives the standard access + refresh token pair, persists the session, and the user lands in the app shell as signed-in

#### Scenario: Continue with Email keeps its order and style

- **WHEN** the user sees the Welcome screen
- **THEN** Continue with Email renders as a full-width 54 pt filled button with the same emphasis as the Apple button, ordered immediately after it and before Continue without an account

#### Scenario: User cancels the Apple sheet

- **WHEN** the user dismisses Apple's authorization sheet
- **THEN** the app returns to the Welcome screen with no error message

#### Scenario: Offline

- **WHEN** the device is offline and the user taps the Sign in with Apple button
- **THEN** the button is disabled (dimmed) and does not start the flow
