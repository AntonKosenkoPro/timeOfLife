## ADDED Requirements

### Requirement: Capture and report the approved locale and display matrix

The local Screenshot workflow SHALL capture real app renders for the owner-approved locale, device, display, orientation, and frame matrix from release-equivalent app sources. The rollout SHALL support the seven new app locales, native iPad portrait and landscape, and distinct iPhone Duo outer and inner display targets. Ordinary iPhone and Duo outer renders SHALL remain portrait-only. Runtime-observed model, display, orientation, and dimensions MUST match the requested target and the intended App Store slot. The workflow SHALL use approved fictional localized fixtures, and preserve the existing isolated capture, Live Activity evidence, and official-art integrity requirements.

#### Scenario: An expanded row matches its intended capture target
- **WHEN** a selected locale runs on iPad landscape or an approved Duo display and the runtime attests the requested target
- **THEN** native app renders use the requested locale and layout, and the package identifies that exact display, orientation, and store slot

#### Scenario: The capture target or evidence cannot be verified
- **WHEN** the runtime exposes the wrong display or orientation, a required genuine frame is unavailable, or matching approved art is missing for a selected template
- **THEN** the affected cell stays pending or blocked with a reason; the runner does not rotate, stretch, substitute, or invent pixels to satisfy it
- **AND** N/A applies only to owner-agreed exclusions or capabilities proven not to apply, not failed capture attempts

### Requirement: Localized panels are separately reviewed and staged

The workflow SHALL deliver a downloadable external package with a status and evidence manifest for every selected or explicitly excluded cell. Localized captions SHALL be independently reviewed under the #241 review process and checked against the exact rendered panels for legibility and meaning. Each deliverable set SHALL require explicit owner approval of its exact revision. If staging is authorized, only approved panels SHALL be staged to their matching App Store slots; the staging outcome MUST be recorded separately and SHALL NOT imply App Review submission or publication.

#### Scenario: A localized panel set is rendered but not approved
- **WHEN** capture and packaging succeed before the owner has approved the rendered set
- **THEN** the downloadable package shows its review status honestly and does not present it as approved or staged

#### Scenario: An approved set cannot be staged
- **WHEN** an authorized staging attempt fails or the intended slot cannot be confirmed
- **THEN** the manifest retains the approval and records staging as pending or blocked, without claiming an upload
