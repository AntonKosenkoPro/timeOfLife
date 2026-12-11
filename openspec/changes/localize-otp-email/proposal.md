## Why

Lifio can display sign-in in 12 shipped locales, but the one-time code email uses English by default even when the app displays another language. [Issue #203](https://github.com/AntonKosenkoPro/timeOfLife/issues/203) follows up on the gap identified in `expand-localizations-zh-es-pt` task 5.2.

## What Changes

- Send one app language tag as `Accept-Language` on `POST /api/v1/auth/otp/request` for both the initial request and resend, including Enable Sync. The backend uses it only to choose email copy and falls back to English when there is no usable match.
- Localize the subject and both body formats for the current shipped set: `en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`, `de`, `el`, `fr`, `it`, `ja`, `ko`, and `nl`. Keep the unchanged six-digit code prominent and alone on its own plain-text line for reading, copying, and iOS AutoFill.
- **BREAKING (operator configuration only):** remove `OTP_EMAIL_TEMPLATE` and `OTP_EMAIL_HTML_TEMPLATE` without replacement. A presence-only check of the running production backend on 2026-12-11 confirmed both were unset or empty; no values were printed and no OTP was sent.
- No account locale storage, new settings or UI strings, additional app locales, website or App Store localization, or change to the JSON request, verification, rate limits, or enumeration-closed response.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `email-otp-auth`: add request-scoped email language selection, English fallback, and localized message guarantees; preserve the existing email validation and OTP behavior.

## Impact

- `backend/api/openapi.yaml`: document the optional request header. The Go request handler, email renderer and SES sender implement the contract; config, startup wiring, Compose, and the env example drop the old overrides.
- iOS auth/networking adds the header at the shared OTP request boundary; the settings, forms, and extension remain unchanged.
- Reconcile affected references in `docs/project-context.md`, `docs/manual-testing.md`, and the relevant sign-in requirements. See [research and decisions](design.md#research) for pinned sources and the UI-guidance waiver.
