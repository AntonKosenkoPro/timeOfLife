#!/bin/sh
# image-recipe.sh — versioned Tart image recipe for the self-hosted pilot.
#
# Change: self-hosted-ios-runner, tasks 2.1/2.2 (design.md Decisions 2-3).
# Pilot only: validates and documents EVERY image input, never downloads
# Apple software itself, and mutates nothing unless --execute is passed
# together with PILOT_OWNER_CONFIRM=YES.
#
# Usage:
#   sh image-recipe.sh --ipsw PATH --xcode-archive PATH --tart-home DIR \
#       [--repo-root DIR] [--expect-xcodegen V] [--expect-swiftlint V] \
#       [--expect-xcodegen-sha HEX] [--expect-swiftlint-sha HEX] \
#       [--expect-pillow V] [--lock-out PATH] [--execute]
#
# Pin sources (single sources of truth, read dynamically — never copied):
#   XCODEGEN_PIN  <- ios/TimeOfLife/ci_scripts/ci_post_clone.sh
#   SWIFTLINT_PIN <- ios/TimeOfLife/ci_scripts/ci_pre_xcodebuild.sh
#   *_SHA256 digests + Pillow <- .github/workflows/ios.yml
# Reviewed pilot targets (design.md Decision 2) are constants below and are
# re-verified at build time; bump only by reviewed change.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEFAULT_REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Reviewed pilot pins (design.md Decision 2). Runner digest is observed
# metadata — re-download and re-verify before use, never trust on sight.
REVIEWED_TART="2.42.0"
REVIEWED_SOFTNET="0.26.0"
REVIEWED_RUNNER="2.338.2"
REVIEWED_RUNNER_PLATFORM="osx-arm64"
REVIEWED_RUNNER_SHA256="25a065af409ffa317ad4d5b3b614dd15fc9c40f2172bc1b35a1b1258e919a388"
REVIEWED_MACOS="27.2.1"
REVIEWED_XCODE="27.2"
REVIEWED_XCODE_BUILD="27B52"
REVIEWED_SIM_RUNTIME="27.0"
RESERVE_GIB=40
RECIPE_REVISION="1"

usage() {
  sed -n '2,/^set -eu$/p' "$0" | sed 's/^# \{0,1\}//'
}

IPSW=""
XCODE_ARCHIVE=""
TART_HOME_ARG=""
REPO_ROOT=""
LOCK_OUT=""
EXECUTE=0
EXPECT_XCODEGEN=""
EXPECT_SWIFTLINT=""
EXPECT_XCODEGEN_SHA=""
EXPECT_SWIFTLINT_SHA=""
EXPECT_PILLOW=""

while [ $# -gt 0 ]; do
  case "$1" in
    --ipsw) [ $# -ge 2 ] || { echo "error: --ipsw needs a value"; exit 2; }; IPSW="$2"; shift 2 ;;
    --xcode-archive) [ $# -ge 2 ] || { echo "error: --xcode-archive needs a value"; exit 2; }; XCODE_ARCHIVE="$2"; shift 2 ;;
    --tart-home) [ $# -ge 2 ] || { echo "error: --tart-home needs a value"; exit 2; }; TART_HOME_ARG="$2"; shift 2 ;;
    --repo-root) [ $# -ge 2 ] || { echo "error: --repo-root needs a value"; exit 2; }; REPO_ROOT="$2"; shift 2 ;;
    --lock-out) [ $# -ge 2 ] || { echo "error: --lock-out needs a value"; exit 2; }; LOCK_OUT="$2"; shift 2 ;;
    --expect-xcodegen) [ $# -ge 2 ] || { echo "error: --expect-xcodegen needs a value"; exit 2; }; EXPECT_XCODEGEN="$2"; shift 2 ;;
    --expect-swiftlint) [ $# -ge 2 ] || { echo "error: --expect-swiftlint needs a value"; exit 2; }; EXPECT_SWIFTLINT="$2"; shift 2 ;;
    --expect-xcodegen-sha) [ $# -ge 2 ] || { echo "error: --expect-xcodegen-sha needs a value"; exit 2; }; EXPECT_XCODEGEN_SHA="$2"; shift 2 ;;
    --expect-swiftlint-sha) [ $# -ge 2 ] || { echo "error: --expect-swiftlint-sha needs a value"; exit 2; }; EXPECT_SWIFTLINT_SHA="$2"; shift 2 ;;
    --expect-pillow) [ $# -ge 2 ] || { echo "error: --expect-pillow needs a value"; exit 2; }; EXPECT_PILLOW="$2"; shift 2 ;;
    --execute) EXECUTE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown argument '$1'"; exit 2 ;;
  esac
done

fail() { echo "error: $1" >&2; exit 1; }
note() { echo "$1"; }

is_hex64() {
  [ "${#1}" -eq 64 ] || return 1
  case "$1" in *[!0-9a-fA-F]*) return 1 ;; *) return 0 ;; esac
}

existing_dir_of() {
  d="$1"
  while [ ! -e "$d" ] && [ "$d" != "/" ] && [ "$d" != "." ]; do d="$(dirname "$d")"; done
  printf '%s' "$d"
}

# --- 1. Owner-provided Apple inputs: explicit paths only, never downloads. ---
[ -n "$IPSW" ] || fail "missing owner-provided --ipsw PATH (the recipe never downloads Apple software itself)"
[ -n "$XCODE_ARCHIVE" ] || fail "missing owner-provided --xcode-archive PATH (the recipe never downloads Apple software itself)"
[ -f "$IPSW" ] || fail "IPSW not found or unreadable: $IPSW"
[ -f "$XCODE_ARCHIVE" ] || fail "Xcode archive not found or unreadable: $XCODE_ARCHIVE"
case "$IPSW$XCODE_ARCHIVE" in *\"*) fail "input paths must not contain double quotes" ;; esac

# --- 2. Isolated TART_HOME: explicit, absolute, never the shared default. ---
if [ -n "$TART_HOME_ARG" ]; then
  TART_HOME="$TART_HOME_ARG"
elif [ -n "${PILOT_TART_HOME:-}" ]; then
  TART_HOME="$PILOT_TART_HOME"
else
  fail "no isolated TART_HOME: pass --tart-home DIR or set PILOT_TART_HOME (never the shared default)"
fi
case "$TART_HOME" in /*) ;; *) fail "TART_HOME must be absolute: $TART_HOME" ;; esac
[ "$TART_HOME" != "$HOME/.tart" ] || fail "TART_HOME must not be the shared default ~/.tart (isolation)"
if [ -z "$REPO_ROOT" ]; then REPO_ROOT="$DEFAULT_REPO_ROOT"; fi
case "$TART_HOME" in "$REPO_ROOT"/*) fail "TART_HOME must live outside the repo checkout (no image state in git): $TART_HOME" ;; esac

# --- 3. Repo pin sources: read dynamically, fail loudly on drift/absence. ---
POST_CLONE="$REPO_ROOT/ios/TimeOfLife/ci_scripts/ci_post_clone.sh"
PRE_BUILD="$REPO_ROOT/ios/TimeOfLife/ci_scripts/ci_pre_xcodebuild.sh"
IOS_YML="$REPO_ROOT/.github/workflows/ios.yml"
[ -f "$POST_CLONE" ] || fail "pin source missing: $POST_CLONE"
[ -f "$PRE_BUILD" ] || fail "pin source missing: $PRE_BUILD"
[ -f "$IOS_YML" ] || fail "pin source missing: $IOS_YML"

XCODEGEN_PIN="$(grep -m1 '^XCODEGEN_PIN="' "$POST_CLONE" | cut -d'"' -f2 || true)"
SWIFTLINT_PIN="$(grep -m1 '^SWIFTLINT_PIN="' "$PRE_BUILD" | cut -d'"' -f2 || true)"
XCODEGEN_ZIP_SHA256="$(grep -m1 'XCODEGEN_ZIP_SHA256=' "$IOS_YML" | cut -d'"' -f2 || true)"
SWIFTLINT_PKG_SHA256="$(grep -m1 'SWIFTLINT_PKG_SHA256=' "$IOS_YML" | cut -d'"' -f2 || true)"
PILLOW_PIN="$(grep -m1 'Pillow==' "$IOS_YML" | sed 's/.*Pillow==//;s/[^0-9.].*$//' || true)"
[ -n "$XCODEGEN_PIN" ] || fail "cannot read XCODEGEN_PIN from ci_post_clone.sh — refusing unpinned xcodegen"
[ -n "$SWIFTLINT_PIN" ] || fail "cannot read SWIFTLINT_PIN from ci_pre_xcodebuild.sh — refusing unpinned swiftlint"
[ -n "$XCODEGEN_ZIP_SHA256" ] || fail "cannot read XCODEGEN_ZIP_SHA256 from ios.yml — refusing unverified xcodegen"
[ -n "$SWIFTLINT_PKG_SHA256" ] || fail "cannot read SWIFTLINT_PKG_SHA256 from ios.yml — refusing unverified swiftlint"
[ -n "$PILLOW_PIN" ] || fail "cannot read Pillow pin from ios.yml — refusing unpinned Pillow"
is_hex64 "$XCODEGEN_ZIP_SHA256" || fail "XCODEGEN_ZIP_SHA256 malformed in ios.yml — refusing unverified xcodegen"
is_hex64 "$SWIFTLINT_PKG_SHA256" || fail "SWIFTLINT_PKG_SHA256 malformed in ios.yml — refusing unverified swiftlint"
is_hex64 "$REVIEWED_RUNNER_SHA256" || fail "reviewed runner digest malformed — refusing unverified runner"

# Optional caller expectations: any mismatch fails loudly (pin-drift gate).
[ -z "$EXPECT_XCODEGEN" ] || [ "$EXPECT_XCODEGEN" = "$XCODEGEN_PIN" ] \
  || fail "xcodegen version drift — expected $EXPECT_XCODEGEN, repo pin source says $XCODEGEN_PIN"
[ -z "$EXPECT_SWIFTLINT" ] || [ "$EXPECT_SWIFTLINT" = "$SWIFTLINT_PIN" ] \
  || fail "swiftlint version drift — expected $EXPECT_SWIFTLINT, repo pin source says $SWIFTLINT_PIN"
[ -z "$EXPECT_XCODEGEN_SHA" ] || [ "$EXPECT_XCODEGEN_SHA" = "$XCODEGEN_ZIP_SHA256" ] \
  || fail "xcodegen digest drift — expected $EXPECT_XCODEGEN_SHA, ios.yml says $XCODEGEN_ZIP_SHA256"
[ -z "$EXPECT_SWIFTLINT_SHA" ] || [ "$EXPECT_SWIFTLINT_SHA" = "$SWIFTLINT_PKG_SHA256" ] \
  || fail "swiftlint digest drift — expected $EXPECT_SWIFTLINT_SHA, ios.yml says $SWIFTLINT_PKG_SHA256"
[ -z "$EXPECT_PILLOW" ] || [ "$EXPECT_PILLOW" = "$PILLOW_PIN" ] \
  || fail "Pillow version drift — expected $EXPECT_PILLOW, ios.yml says $PILLOW_PIN"

note "pins: xcodegen=$XCODEGEN_PIN swiftlint=$SWIFTLINT_PIN pillow=$PILLOW_PIN"
note "pins: tart=$REVIEWED_TART softnet=$REVIEWED_SOFTNET runner=$REVIEWED_RUNNER ($REVIEWED_RUNNER_PLATFORM)"
note "targets: macOS $REVIEWED_MACOS, Xcode $REVIEWED_XCODE ($REVIEWED_XCODE_BUILD), simulator $REVIEWED_SIM_RUNTIME"

# --- 4. Free-space reserve: 40 GiB on the TART_HOME filesystem. ---
if [ -n "${LIFIO_FAKE_AVAILABLE_KB:-}" ]; then
  AVAIL_KB="$LIFIO_FAKE_AVAILABLE_KB"
else
  ANCHOR="$(existing_dir_of "$TART_HOME")"
  AVAIL_KB="$(df -k "$ANCHOR" 2>/dev/null | awk 'NR==2 {print $4}' || true)"
fi
[ -n "$AVAIL_KB" ] && [ "$AVAIL_KB" -eq "$AVAIL_KB" ] 2>/dev/null \
  || fail "cannot determine free space for $TART_HOME — refusing over-budget work"
NEED_KB=$((RESERVE_GIB * 1024 * 1024))
[ "$AVAIL_KB" -ge "$NEED_KB" ] \
  || fail "free-space reserve violated: ${AVAIL_KB}KB available, need ${NEED_KB}KB (${RESERVE_GIB} GiB) on $TART_HOME"
note "disk: ${AVAIL_KB}KB available, ${NEED_KB}KB reserve OK"

# --- 5. No personal Apple ID / iCloud / signing-identity material. ---
LEAKED=""
for v in APPLE_ID APPLEID APPLE_PASSWORD APPLE_APP_SPECIFIC_PASSWORD FASTLANE_USER FASTLANE_PASSWORD MATCH_PASSWORD; do
  if [ -n "$(printenv "$v" 2>/dev/null || true)" ]; then LEAKED="$LEAKED $v"; fi
done
[ -z "$LEAKED" ] || fail "personal/signing material in environment:$LEAKED — unset before image work"

if [ "$EXECUTE" = "1" ]; then
  # --- Execute path: real validation + lock recording only. No VM is
  # --- created here (that is task 2.4); no Apple software is downloaded.
  [ "${PILOT_OWNER_CONFIRM:-}" = "YES" ] \
    || fail "--execute requires explicit owner confirmation: PILOT_OWNER_CONFIRM=YES (no live work without approval)"
  [ -n "$LOCK_OUT" ] || fail "--execute requires --lock-out PATH to record the lock"
  command -v shasum >/dev/null 2>&1 || fail "shasum unavailable — cannot record input digests"
  command -v tart >/dev/null 2>&1 || fail "tart not installed — install pinned Tart $REVIEWED_TART via the owner-approved setup first"
  TART_VER="$(tart --version 2>/dev/null | grep -m1 -o '[0-9][0-9.]*' | head -n1 || true)"
  [ "$TART_VER" = "$REVIEWED_TART" ] \
    || fail "tart version drift — have '${TART_VER:-unparseable}', reviewed pin is $REVIEWED_TART"
  command -v softnet >/dev/null 2>&1 || fail "softnet not installed — install pinned Softnet $REVIEWED_SOFTNET via the owner-approved setup first"
  SOFTNET_VER="$(softnet --version 2>/dev/null | grep -m1 -o '[0-9][0-9.]*' | head -n1 || true)"
  [ "$SOFTNET_VER" = "$REVIEWED_SOFTNET" ] \
    || fail "softnet version drift — have '${SOFTNET_VER:-unparseable}', reviewed pin is $REVIEWED_SOFTNET"
  if command -v security >/dev/null 2>&1; then
    if security find-identity -v -p codesigning 2>/dev/null | grep -Ei 'iPhone (Distribution|Developer)|Apple (Development|Distribution)' >/dev/null; then
      fail "signing identity present in keychain — image work runs as the dedicated CI account with no signing identities"
    fi
  fi
  IPSW_SHA="$(shasum -a 256 "$IPSW" | cut -d' ' -f1)"
  XCODE_SHA="$(shasum -a 256 "$XCODE_ARCHIVE" | cut -d' ' -f1)"
  STAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  LOCK_TMP="$LOCK_OUT.tmp.$$"
  cat >"$LOCK_TMP" <<EOF
{
  "schemaVersion": "1.0",
  "recipeRevision": "$RECIPE_REVISION",
  "source": {
    "ipsw": {"path": "$IPSW", "osVersion": "$REVIEWED_MACOS", "build": null, "sha256": "$IPSW_SHA"},
    "xcodeArchive": {"path": "$XCODE_ARCHIVE", "version": "$REVIEWED_XCODE", "build": "$REVIEWED_XCODE_BUILD", "sha256": "$XCODE_SHA"}
  },
  "recordedAt": "$STAMP",
  "recordedBy": "image-recipe.sh",
  "note": "digests recorded from owner-provided inputs; remaining tool/runtime fields completed by prepare-image/image validation (task 2.4)"
}
EOF
  mv "$LOCK_TMP" "$LOCK_OUT"
  note "lock recorded: $LOCK_OUT"
  note "owner steps still required: disable automatic pruning for TART_HOME=$TART_HOME; documented first-boot/license steps; simulator/runtime smoke (task 2.4)"
  exit 0
fi

# --- Dry-run (default): validate + print the plan, mutate nothing. ---
note "PLAN (dry-run — no changes made):"
note "  1. digest owner IPSW: $IPSW (expect macOS $REVIEWED_MACOS)"
note "  2. digest owner Xcode archive: $XCODE_ARCHIVE (expect $REVIEWED_XCODE ($REVIEWED_XCODE_BUILD))"
note "  3. verify tart $REVIEWED_TART / softnet $REVIEWED_SOFTNET / runner $REVIEWED_RUNNER ($REVIEWED_RUNNER_PLATFORM)"
note "  4. verify xcodegen $XCODEGEN_PIN (sha $XCODEGEN_ZIP_SHA256) + swiftlint $SWIFTLINT_PIN (sha $SWIFTLINT_PKG_SHA256) + Pillow $PILLOW_PIN"
note "  5. export TART_HOME=\"$TART_HOME\" (isolated; automatic pruning disabled by owner step)"
note "  6. documented first-boot/license steps, then image validation per task 2.4"
note "dry-run: inputs valid, no changes made (pass --execute with PILOT_OWNER_CONFIRM=YES for real work)"
