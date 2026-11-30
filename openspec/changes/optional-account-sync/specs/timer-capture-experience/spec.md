## ADDED Requirements

### Requirement: Local run continues when sync is enabled
If a guest enables sync during a run, the same device-local draft SHALL continue with the original start time, locked name, notes, ordered categories and My Day task link. The app SHALL NOT interrupt, stop, restart, or upload the run. Track and any presented Live Activity SHALL retain the elapsed anchor. Only the normal Stop path SHALL commit one finished entry and, for an eligible linked task, its normal completion.

#### Scenario: Stop after enabling sync
- **WHEN** the user stops the continued timer after the guest-to-account handoff commits
- **THEN** the account receives one completed entry with the run's original start and actual stop time, and the open linked task, if any, completes under the planner's existing rules

#### Scenario: Stop while enable-sync is still preparing
- **WHEN** the user stops before the handoff commits
- **THEN** Stop saves to the guest dataset and successful adoption includes that completed entry and any resulting task completion once, without restoring the stopped draft

#### Scenario: Destination already holds a dormant draft
- **WHEN** the destination account has an earlier unfinished run on the same device and a guest run is active at adoption
- **THEN** the guest run continues as the sole active run, the earlier draft is retained privately in the account without being stopped or saved, and the user can explicitly resume it after the active run ends
