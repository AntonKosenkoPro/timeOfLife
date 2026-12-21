# Lifio

A personal time-tracking app for iOS — minimal-effort tracking of where your time goes. **Local-first with optional accounts:** track without an account, or sign in to sync; your device is the source of truth and the Go backend is the identity + sync relay.

Status: **pre-release** — try the beta via [TestFlight](https://testflight.apple.com/join/zy7fZuEy), or read how it works at [lifio.antonkosenko.pro](https://lifio.antonkosenko.pro) ([privacy policy](https://lifio.antonkosenko.pro/privacy)).

Current scope: **auth** (passwordless email-OTP or Sign in with Apple, per-device sessions, reusable from the guest Enable sync sheet) and the **Track experience** — a three-tab shell (Track/History/Insights) with a centered numeric timer, a plain-text name field with exact-text Recents chips, a Today day-planner checklist (toolbar progress → pushed page: inline composer, one-tap Start linking the task to the run, Stop completing it atomically), a live tag selector while running, a Profile destination, and no in-app timer outside Track. History adds an always-visible inline native search field (name-and-category-default text, `in:` field unions, uppercase `AND`/`OR` groups, `has:` presence with `-has:` negation, quoted phrases, `started:`/`ended:` date/time/clock ranges over local days, absolute timestamps, or wall-clock times, `duration:` length ranges over `d`/`h`/`m`/`s`) that filters committed entries offline while keeping day groups, hiding the tab bar while a query is active, with a scrolling result summary (pluralized count + known-duration total), matching totals, scoped highlights, and conditional notes excerpts with a distinct notes treatment. There is no activity entity: entries own their text, ordered categories, and notes.

## The app in one minute

1. **Track** — the app launches into Welcome: sign in (email OTP or Sign in with Apple) or Continue without an account. Either way you land in Track.
2. **Name it** — type a name or tap a recent chip (exact match inherits that entry's categories; typing never starts timing).
3. **Start** — the centered numeric timer counts up while the device stays awake.
4. **Stop** — saves the entry on your device; it syncs to the relay on foreground/connectivity/manual "Sync now" when signed in, and everything works fully offline. Enable sync in Profile appends your on-device history to your account.
5. **Switch tabs freely** — a running timer stays visible above the tab bar on History and Insights with return-to-Track and in-place Stop.

## Contribute

Start here: [`CONTRIBUTING.md`](CONTRIBUTING.md) (quickstart, environment, driving AI agents, checks & CI, releases). Manual device checklists (Sign in with Apple, Live Activities, database suspension safety): [`docs/manual-testing.md`](docs/manual-testing.md).

| Doc | What it's for |
|---|---|
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Human contributor guide |
| [`docs/project-context.md`](docs/project-context.md) | Canonical architecture + repo context (for AI agents, S7) |
| [`AGENTS.md`](AGENTS.md) | Concise AI-agent entrypoint |
| [`docs/manual-testing.md`](docs/manual-testing.md) | Device smoke checklists |
| [`Requirements/FURPS/`](Requirements/FURPS/) | Requirements (FURPS+ table + use cases) |
| [`Design/`](Design/) | Text-based design system (colors, components, screens) |
| [`docs/screenshot-capture.md`](docs/screenshot-capture.md) | App Store screenshot capture runbook — single-pass session pipeline (validate → verified build → device workers → panels/ZIP); draft pre-release tooling, no CI runtime claim yet (see also `Design/SCREENSHOTS.md`) |
| [`infra/self-hosted-runner/RUNBOOK.md`](infra/self-hosted-runner/RUNBOOK.md) | Self-hosted iOS pilot host runbook (advisory Tart-VM experiment, proposal #257; public checks unchanged) |
| [`backend/api/openapi.yaml`](backend/api/openapi.yaml) | Authoritative API contract (OpenAPI 3.0, S10) |
| [`docs/app-review-access.md`](docs/app-review-access.md) | App Review access runbook (disabled-by-default reusable review code: enable/rotate/disable, session revocation, Review Notes) |
