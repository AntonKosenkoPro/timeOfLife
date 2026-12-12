## Context

See [proposal.md](proposal.md) for motivation and the [OTP delta](specs/email-otp-auth/spec.md) for the contract. Initial send and resend already share the auth service and repository. The backend issues the code before calling the email renderer; the console and SES senders consume the rendered message. SES currently sets no charset on these message parts.

## Goals / Non-Goals

**Goals:** Match the signed-out app's displayed language, keep one rendering path for both transports, and preserve the existing authentication and code-entry behavior.

**Non-goals:** No new preferences, global locale middleware, user-data migration, magic links, expiry wording in email, or replacement configuration for custom templates.

## Decisions

1. **Resolve one bundle language at the shared iOS OTP request boundary.** Use the main bundle's first preferred localization with `en` as the default. Inject the resolver at the auth/repository boundary for deterministic tests and set the header explicitly on this endpoint. Reuse the bundle selection precedent in `LiveActivityService`; do not read the device's formatting locale, transmit the full preference list, rely on incidental transport defaults, or persist the request choice to the account. A first-time user need not have an account.
2. **Treat the header as a best-effort hint, not response negotiation.** Consider the standard comma-separated ranges and weights, including combined field values, but resolve only exact case-insensitive keys in the shipped catalog. Break equal weights in input order. Ignore wildcard, zero-weight and unsupported entries; a malformed field or no eligible exact match gives English, not a new HTTP error. No region or script inference: `zh-Hant` does not become `zh-Hans`, and `pt-PT` does not become `pt-BR`. This deliberate policy avoids a fuzzy matcher choosing the wrong writing system or regional wording; iOS already has the exact selected tag. Keep this logic local to the OTP request and forward only the selected catalog key to rendering. Never reflect, log, or store the raw header.
3. **Keep one built-in catalog and shared layouts.** Store the subject and instruction together per locale and use one shared plain-text layout and one shared HTML layout. The code stays an opaque six-character ASCII string, including leading zeros. Use explicit `UTF-8` for the SES subject, text, and HTML `Content` fields; the console and SES senders do not choose a language. Avoid per-language layout copies and process-wide mutable template overrides. Remove both override knobs end to end, including their startup error path and tests exclusive to the removed behavior; preserve sender setup checks and surviving content/delivery tests.
4. **Keep security and compatibility at the existing seam.** Choose the message only where normal code delivery already occurs. `email-otp-auth` validation, `demo-account-access` delivery suppression, the generic `202`, existing `400`/`429` conditions, verification, and R1 secrecy rules remain in force. The OpenAPI delta at implementation time is limited to documenting the optional delivery hint; the response payload does not negotiate a language.

## Risks / Trade-offs

- [Copy or regional wording drifts] → Check the backend catalog against the shipped iOS locale contract and review both pieces of copy per locale against the app's auth vocabulary. Exact matching intentionally gives English to old or external callers that do not supply a supported tag.
- [Non-ASCII subject or body is corrupted] → Pin UTF-8 in the fake SES request and verify non-ASCII delivery in an approved test mailbox.
- [Localized wording affects QuickType recognition] → Preserve the standalone ASCII code and test a real iPhone with the app language different from the system language. Record observed AutoFill and manual copy/paste; an isolated code-line test alone is not AutoFill evidence.

## Test-first and final verification

Before production edits, extend the existing handler capture-sender test to send a valid test address with `Accept-Language: ru` and expect `202` and a Russian subject/body. It must fail on today's English copy, not on a signature change or dependency failure. Capture the existing iOS-generated OTP request before transport and add a check that fails because no explicit language tag is set; after wiring, use an injected resolver to pin the exact tag without depending on the simulator's language. Neither check sends mail. Re-run both checks after implementation, cover the full catalog and fallback/invariant cases, prune temporary omission-only checks, and run final backend and iOS suites.

## Migration Plan

No data migration. Release the backend first; requests without an eligible hint continue to work in English. Updating iOS then sends the resolved hint on the same endpoint; the older backend tolerates the header if rolled back. Remove the stale knobs from documented deploy/config surfaces; roll back by deploying the previous backend image, not by introducing a new override.

## Research

Context7 sources verified at proposal time; re-confirm at apply:

- Topic: `/mdn/content` — `HTTP Accept-Language BCP 47 language ranges quality weights wildcard and fallback`; see [MDN](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Accept-Language), [HTTP Semantics §12.5.4](https://www.rfc-editor.org/rfc/rfc9110.html#section-12.5.4), and [RFC 4647 §3.4](https://www.rfc-editor.org/rfc/rfc4647.html#section-3.4). The exact-tag policy is Lifio-specific, not an implementation of RFC 4647's progressive lookup.
- Apple API: `/websites/developer_apple_foundation` — `iOS 18 SDK via Xcode 16+ Bundle preferredLocalizations instance property localizations used by the main bundle`; see [Apple Foundation](https://developer.apple.com/documentation/foundation/bundle/preferredlocalizations).
- Delivery: `/websites/aws_amazon_ses` — `SES API v2 API_Content Charset UTF-8 default 7-bit ASCII subject text HTML body`; see [SES API v2: Content](https://docs.aws.amazon.com/ses/latest/APIReference-V2/API_Content.html).
- HIG not applicable: the iOS change is request metadata only; the existing auth screens, OTP field, and AutoFill interaction are unchanged.
