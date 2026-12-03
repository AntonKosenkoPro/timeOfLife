## ADDED Requirements

### Requirement: Launch settling preserves tab selection

Track SHALL remain the default on ordinary cold launch. Background initialization and refresh SHALL preserve the user's tab selection once the shell is visible. A pending Live Activity link SHALL be handled once when the shell is ready and SHALL NOT be replayed on a subsequent update or subscription.

#### Scenario: Leave Track during launch settling
- **WHEN** the user switches to History or Insights as soon as the shell appears
- **THEN** any subsequent startup or sync updates preserve the chosen tab

#### Scenario: A handled cold-open link is not replayed
- **WHEN** the user cold-opens a Live Activity link and switches away from Track after the link is handled
- **THEN** later shell subscriptions leave the user on the selected tab and do not repeat any Stop action
