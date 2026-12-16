# Lifio App Store copy

This is the copy deck for the iOS App Store **1.1.0** draft. What's New compares the shipped `release/v0.3.2` code with `release/v0.4.2` (`713c618c`, build 162). Build 162 was valid and App Store eligible when checked, but was not attached to the draft.

Each locale directory uses the app's bundle locale. Copy the raw contents of `name.md` and `subtitle.md` into **App Information**, and `description.md`, `promotional-text.md`, and `keywords.md` into the **iOS version**.

Each `changelog.md` lists releases newest first. The heading gives the App Store version and the source version range. For **What's New**, copy only the bullets under the matching heading, not the heading itself.

| Directory | App Store Connect locale | Listing copy |
| --- | --- | --- |
| [`en`](en/) | English (U.S.), `en-US` | Existing |
| [`ru`](ru/) | Russian, `ru` | Existing |
| [`zh-Hans`](zh-Hans/) | Chinese (Simplified), `zh-Hans` | Existing |
| [`es-419`](es-419/) | Spanish (Mexico), `es-MX` | Existing |
| [`pt-BR`](pt-BR/) | Portuguese (Brazil), `pt-BR` | Existing |
| [`de`](de/) | German, `de-DE` | New draft |
| [`el`](el/) | Greek, `el` | New draft |
| [`fr`](fr/) | French, `fr-FR` | New draft |
| [`it`](it/) | Italian, `it` | New draft |
| [`ja`](ja/) | Japanese, `ja` | New draft |
| [`ko`](ko/) | Korean, `ko` | New draft |
| [`nl`](nl/) | Dutch, `nl-NL` | New draft |

The five existing listings preserve the values read from the 1.1.0 App Store Connect draft, including the English name and subtitle shared by those locales. The What's New copy is a draft in all 12 locales. Nothing in this deck has been uploaded or submitted by this change.

The existing Russian keyword list is 109 UTF-8 bytes, above Apple's documented 100-byte limit. It is preserved as stored; don't re-upload it unchanged. If App Store Connect requires editing it, dropping `работа` and its separator brings it to 96 bytes.

Shared public URLs:

- Support: `https://lifio.antonkosenko.pro/#support`
- Marketing: `https://lifio.antonkosenko.pro/`
- Privacy policy: `https://lifio.antonkosenko.pro/privacy/`

See Apple's [platform version fields](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) for field limits. Screenshot coverage is tracked separately in [#285](https://github.com/AntonKosenkoPro/timeOfLife/issues/285).
