## Why

Lifio's public 1.0.0 listing has five localizations; the app now has twelve, plus wide layouts the current portrait-only screenshot workflow cannot capture. Prepare the next submission with reviewed metadata and real screenshots while preserving the existing listings' copy.

## What Changes

- For [#285](https://github.com/AntonKosenkoPro/timeOfLife/issues/285), agree on a locale × device × orientation × frame matrix, then extend the local capture workflow for the seven new locales, iPad landscape, and the separate Duo outer and inner displays. Keep regular iPhone and Duo outer coverage portrait-only, as shipped.
- Keep the existing five Promotional Text and Description fields verbatim. Use the approved English fields as the source for German, Greek, French, Italian, Japanese, Korean, and Dutch. Write What's New for all twelve target store localizations against the selected App Store build. Check the additional required fields when adding a localization, including Keywords.
- Store the exact owner-approved listing copy as versioned plain text in the repo. Review metadata and screenshots separately; deliver screenshot binaries and their manifest outside git. Verify any screenshot staging separately from approval and publication.

## Capabilities

### New Capabilities

- `app-store-listing-metadata`: locale and field coverage, unchanged existing copy, build-accurate release notes, and versioned owner-approved text.

### Modified Capabilities

- `screenshot-capture-workflow`: localized and wide-device capture coverage, display/orientation validation, and review and staging evidence.

## Impact

- Affects screenshot-only iOS fixtures, the local screenshot runner and panel renderer, `Design/SCREENSHOTS.md`, `docs/screenshot-capture.md`, and the new `docs/app-store/metadata/ios/` tree. Existing `localization`, `app-shell`, and `release-versioning` contracts are inputs; no shipping app behavior, backend, OpenAPI, or release automation changes.
- Confirm the target App Store version/build and matrix with the owner before final wording, capture expansion, or staging. Arabic ([#291](https://github.com/AntonKosenkoPro/timeOfLife/issues/291)) is deferred from this submission and is not a release blocker. Traditional Chinese, Spain Spanish, and Canadian French are outside this batch. No CI capture, listing publication, or submission to App Review.
- Research: Context7 `/websites/developer_apple_help_app-store-connect`, queries for “Platform version information: Promotional Text, Description, and What’s New”, “App Store localizations … and how metadata and screenshots fall back”, and “Screenshot specifications … iPhone Dynamic Island medium display, iPad 13-inch, and iPhone Duo inner and outer display.” See `design.md` for sources, runtime pin and applicability.
