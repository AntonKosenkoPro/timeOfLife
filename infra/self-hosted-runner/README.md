# Self-hosted runner (pilot only)

Pilot-only tooling for the advisory self-hosted macOS CI experiment
(openspec change `self-hosted-ios-runner`; see
`openspec/changes/self-hosted-ios-runner/proposal.md` and `design.md`
Decisions 2–3). Public `ios.yml`, hosted required checks, docs, and product
code are untouched by everything in this directory.

## What lives here

| File | Purpose |
|---|---|
| `image-recipe.sh` | Versioned image recipe: documents and validates every image input. Dry-run by default; `--execute` only with explicit owner confirmation. |
| `prepare-image.sh` | Bounded preparation driver for the owned image name: idempotent checks, 40 GiB free-space reserve, journal. Never touches unowned VMs/files. |
| `lock.schema.json` | JSON Schema for the complete image lock (OS/IPSW, Xcode, simulator, tools, digests, recipe revision, post-build image identity). |
| `lock.example.json` | Pre-build example lock with reviewed pins; digests/identity are `null` until recorded post-build. Contains no credentials. |
| `tests/test_image_recipe.sh` | POSIX-sh test suite, runnable via `sh <file>` with no dependencies (python3 used only if available). |

## Pilot-only status — no live setup happens here

These scripts alone perform **no** live setup. They validate inputs, print
plans, and (only under `--execute` + owner confirmation) record a lock or
prepare an owned directory. The following still require explicit,
separately-approved owner actions before any live pilot (task 1.3):

- creating/confirming the private pilot repository and its access rules;
- creating the dedicated local CI account and Keychain entries;
- granting credential permissions (the host-only pilot token placeholder
  is `PILOT_REPO_TOKEN_FROM_KEYCHAIN` — never a real value in git);
- installing Tart/Softnet/helpers and approving licensing/storage;
- supplying the owner-held Apple inputs (IPSW path, Xcode archive path).

The recipe **never downloads Apple software itself** — IPSW and Xcode
arrive only as explicit owner-provided local paths — and refuses personal
Apple ID / iCloud / signing-identity presence.

## Pin sources (single sources of truth, read dynamically)

| Pin | Source file (repo) |
|---|---|
| `XCODEGEN_PIN` | `ios/TimeOfLife/ci_scripts/ci_post_clone.sh` |
| `SWIFTLINT_PIN` | `ios/TimeOfLife/ci_scripts/ci_pre_xcodebuild.sh` |
| `XCODEGEN_ZIP_SHA256` | `.github/workflows/ios.yml` |
| `SWIFTLINT_PKG_SHA256` | `.github/workflows/ios.yml` |
| `Pillow` | `.github/workflows/ios.yml` (panels step) |
| Tart / Softnet / runner / macOS / Xcode / simulator targets | reviewed pilot pins in `design.md` Decision 2, re-verified at build time |

Bump rule: pins + digests move together by reviewed change; a drift fails
the recipe loudly instead of building with the wrong toolchain.

## Running the tests

```sh
sh infra/self-hosted-runner/tests/test_image_recipe.sh
```
