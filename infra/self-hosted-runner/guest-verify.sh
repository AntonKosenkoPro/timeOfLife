#!/bin/sh
# Serial guest quality bar for the disposable pilot VM.
#
# Design Decision 5: run the same quality bar as ios.yml against the explicit
# checkout SHA, unconditionally (the manual pilot intentionally exceeds public
# path-filter coverage). Every step below carries a `# parity:` comment
# mapping it to the current hosted step — do not change public workflow
# commands just to share implementation.
#
# Ordering rule: pin/version assertions fail BEFORE project generation, so a
# drifted image can never produce a green-looking generate. No global
# warnings-as-errors CLI overrides: per-target SWIFT_TREAT_WARNINGS_AS_ERRORS
# / GCC_TREAT_WARNINGS_AS_ERRORS already apply, and CLI -suppress-warnings
# overrides conflict with the -suppress-warnings flag Xcode adds to SPM
# targets (GRDB). Explicit guest-only DerivedData keeps the stopped base
# image clean (no cross-job mutable caches).
#
# Environment (all overridable for fakes/tests; no secrets accepted):
#   CHECKOUT_DIR      Lifio checkout under test (default: repo root above infra/)
#   DERIVED_DATA_DIR  explicit guest DerivedData (default under RUNNER_TEMP/tmp)
#   SIM_UDID          owned simulator UDID (required; selected from the pinned
#                     runtime by the host when unset and ALLOW_SIM_RESOLVE=1)
#   PINNED_XCODE      expected Xcode version (default 27.2)
#   PINNED_PILLOW     expected Pillow version (default 13.0.0)
#   XCODEBUILD_BIN / XCODEGEN_BIN / SWIFTLINT_BIN / SIMCTL_BIN / PYTHON3_BIN
#                     tool entry points (default real names; tests fake these)
# Usage: sh guest-verify.sh   (run from anywhere; serial; nonzero on failure)
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
CHECKOUT_DIR="${CHECKOUT_DIR:-$(cd "$HERE/../.." && pwd)}"
APP_DIR="$CHECKOUT_DIR/ios/TimeOfLife"
DERIVED_DATA_DIR="${DERIVED_DATA_DIR:-${RUNNER_TEMP:-/tmp}/lifio-guest-DerivedData}"
SIM_UDID="${SIM_UDID:-}"
ALLOW_SIM_RESOLVE="${ALLOW_SIM_RESOLVE:-0}"
PINNED_XCODE="${PINNED_XCODE:-27.2}"
PINNED_PILLOW="${PINNED_PILLOW:-13.0.0}"
XCODEBUILD_BIN="${XCODEBUILD_BIN:-xcodebuild}"
XCODEGEN_BIN="${XCODEGEN_BIN:-xcodegen}"
SWIFTLINT_BIN="${SWIFTLINT_BIN:-swiftlint}"
SIMCTL_BIN="${SIMCTL_BIN:-xcrun}"
PYTHON3_BIN="${PYTHON3_BIN:-python3}"

step() {
    echo "--- guest-verify: $1"
}

fail() {
    echo "guest-verify: FAILED: $1" >&2
    exit 1
}

# --- 1. Pin assertions (fail before generate) ---
# parity: ios.yml lint-build-test / "Assert Xcode 27.2 toolchain"
step "assert Xcode $PINNED_XCODE toolchain"
GOT_XCODE="$("$XCODEBUILD_BIN" -version 2>/dev/null | head -n1 | awk '{print $2}' || true)"
[ "$GOT_XCODE" = "$PINNED_XCODE" ] \
    || fail "expected Xcode $PINNED_XCODE, got '${GOT_XCODE:-unknown}'"

# parity: ios.yml lint-build-test / "Install pinned xcodegen + swiftlint"
# Pins are read from the Cloud scripts (single source of truth), exactly as
# the hosted lane does — never a floating install.
step "assert pinned xcodegen + swiftlint"
XCODEGEN_PIN="$(grep -m1 '^XCODEGEN_PIN="' "$APP_DIR/ci_scripts/ci_post_clone.sh" | cut -d'"' -f2 || true)"
[ -n "$XCODEGEN_PIN" ] || fail "cannot read XCODEGEN_PIN from ci_post_clone.sh"
SWIFTLINT_PIN="$(grep -m1 '^SWIFTLINT_PIN="' "$APP_DIR/ci_scripts/ci_pre_xcodebuild.sh" | cut -d'"' -f2 || true)"
[ -n "$SWIFTLINT_PIN" ] || fail "cannot read SWIFTLINT_PIN from ci_pre_xcodebuild.sh"
GOT_XCODEGEN="$("$XCODEGEN_BIN" --version 2>/dev/null | grep -m1 -o '[0-9][0-9.]*' | head -n1 || true)"
[ "$GOT_XCODEGEN" = "$XCODEGEN_PIN" ] \
    || fail "xcodegen drift: got '${GOT_XCODEGEN:-unknown}', want $XCODEGEN_PIN"
GOT_SWIFTLINT="$("$SWIFTLINT_BIN" version 2>/dev/null || true)"
[ "$GOT_SWIFTLINT" = "$SWIFTLINT_PIN" ] \
    || fail "swiftlint drift: got '${GOT_SWIFTLINT:-unknown}', want $SWIFTLINT_PIN"

# parity: ios.yml panels-tests / "Panels Python suites" (Pillow pin + macOS font)
step "assert Pillow $PINNED_PILLOW and panel font"
GOT_PILLOW="$("$PYTHON3_BIN" -c 'import PIL; print(PIL.__version__)' 2>/dev/null || true)"
[ "$GOT_PILLOW" = "$PINNED_PILLOW" ] \
    || fail "Pillow drift: got '${GOT_PILLOW:-unknown}', want $PINNED_PILLOW"
[ -f "/System/Library/Fonts/Helvetica.ttc" ] \
    || fail "panel font /System/Library/Fonts/Helvetica.ttc missing on guest"
"$PYTHON3_BIN" -c 'import sys; print(sys.version)' | head -n1
"$SIMCTL_BIN" simctl list runtimes | head -n20 || fail "no simulator runtimes on guest"

# --- 2. Project generation ---
# parity: ios.yml lint-build-test / "Generate Xcode project"
step "xcodegen generate"
(cd "$APP_DIR" && "$XCODEGEN_BIN" generate) || fail "xcodegen generate failed"

# --- 3. Lint ---
# parity: ios.yml lint-build-test / "SwiftLint"
step "swiftlint lint --strict"
(cd "$APP_DIR" && "$SWIFTLINT_BIN" lint --strict) || fail "swiftlint failed"

# --- 4. Stamp harness ---
# parity: ios.yml lint-build-test / "Release stamp harness"
step "release stamp harness"
(cd "$APP_DIR" && sh ci_scripts/tests/stamp_test.sh) || fail "stamp harness failed"

# --- 5. Owned simulator ---
# parity: ios.yml lint-build-test / "Resolve simulator destination"
# The simulator is owned by this session and addressed by UDID. Deferred boot
# (boot after package resolution) mirrors the hosted lane's timing finding.
step "resolve owned simulator"
if [ -z "$SIM_UDID" ]; then
    [ "$ALLOW_SIM_RESOLVE" = "1" ] \
        || fail "SIM_UDID unset — refusing to pick an unowned device (set SIM_UDID or ALLOW_SIM_RESOLVE=1)"
    SIM_UDID="$("$SIMCTL_BIN" simctl list devices available -j 2>/dev/null \
        | "$PYTHON3_BIN" -c 'import json,sys,re; ds=json.load(sys.stdin)["devices"]; cands=[(1 if re.search(r"iOS-27", rt) else 0, d) for rt in ds for d in ds[rt] if "iPhone" in d.get("name","") and d.get("isAvailable")]; print(max(cands)[1]["udid"] if cands else "")' \
        || true)"
    [ -n "$SIM_UDID" ] || fail "no available iPhone simulator on guest"
fi
echo "guest-verify: using simulator $SIM_UDID"

# --- 6. Debug build + tests (unsigned, guest DerivedData) ---
# parity: ios.yml lint-build-test / "Build and test with warnings as errors"
# Single serial `test` invocation per configuration; per-target warnings-as-
# errors only (no CLI overrides — see header). Unsigned Debug configuration.
step "Debug build and test (unsigned)"
mkdir -p "$DERIVED_DATA_DIR"
(cd "$APP_DIR" && "$XCODEBUILD_BIN" -scheme TimeOfLife \
    -destination "platform=iOS Simulator,id=$SIM_UDID" \
    -derivedDataPath "$DERIVED_DATA_DIR" \
    COMPILATION_CACHE_ENABLE_CACHING=YES \
    test) || fail "Debug build/test failed"

# --- 7. Screenshot build + tests (unsigned) ---
# parity: screenshot-verify.yml / "Build Screenshot configuration" +
#   "Test Screenshot configuration" (moved out of ios.yml by
#   speed-up-pr-checks; the pilot still runs both configurations).
step "Screenshot build and test (unsigned)"
(cd "$APP_DIR" && "$XCODEBUILD_BIN" -scheme TimeOfLife \
    -destination "platform=iOS Simulator,id=$SIM_UDID" \
    -derivedDataPath "$DERIVED_DATA_DIR" \
    COMPILATION_CACHE_ENABLE_CACHING=YES \
    -configuration Screenshot \
    test) || fail "Screenshot build/test failed"

# --- 8. Panels suites ---
# parity: ios.yml panels-tests / "Panels Python suites"
step "panels Python suites"
for t in "$CHECKOUT_DIR"/scripts/panels/tests/test_*.py; do
    "$PYTHON3_BIN" "$t" || fail "panels suite failed: $t"
done

# --- 9. Stdlib tooling suites + deny-install guard ---
# parity: ios.yml tooling-tests / "Screenshot runner Python suites" +
#   "Screenshot install guard matrix"
step "stdlib tooling suites"
for t in "$CHECKOUT_DIR"/scripts/screenshots/tests/test_*.py; do
    "$PYTHON3_BIN" "$t" || fail "tooling suite failed: $t"
done
for t in "$CHECKOUT_DIR"/scripts/pr_handoff/tests/test_*.py; do
    "$PYTHON3_BIN" "$t" || fail "tooling suite failed: $t"
done
step "deny-screenshot install guard matrix"
sh "$APP_DIR/scripts/deny-screenshot-install.test.sh" \
    || fail "deny-screenshot install guard failed"

# --- 10. Guest identity record (paired hosted/pilot evidence) ---
step "record guest identity"
echo "guest-verify: os=$(sw_vers -productVersion 2>/dev/null || echo unknown)"
echo "guest-verify: xcode=$GOT_XCODE xcodegen=$GOT_XCODEGEN swiftlint=$GOT_SWIFTLINT pillow=$GOT_PILLOW sim=$SIM_UDID"
echo "guest-verify: ALL CHECKS PASSED"
