#!/bin/sh
# agent-test.sh — the ONLY iOS test entrypoint agents need.
# Replaces hand-rolled xcodebuild + sleep-poll loops (which caused 7.75h of
# foreground `sleep 100-150` waits in the #254 sessions and one 480s stall).
#
# Usage (run from ios/TimeOfLife/):
#   scripts/agent-test.sh --affected [--rev origin/main...HEAD] [-- <extra files>]
#   scripts/agent-test.sh --suite TrackViewModelTests [MoreTests...]
#   scripts/agent-test.sh --full            # milestones only (full suite)
#   scripts/agent-test.sh --report          # slowest suites from the ledger
#
# Rules enforced here (not in prose, so they survive context compaction):
# - one xcodebuild at a time is the caller's job (repo rule); this script
#   never backgrounds + sleeps: polls are 10s, stall-kill at 120s of silence.
# - unmapped product paths fail closed to FULL (deliberate); add an explicit
#   mapping below to shrink. --full is the explicit milestone-only path.
# - every run appends build/test seconds to /tmp/lifio-agent-test.log.
set -eu

LEDGER="${AGENT_TEST_LEDGER:-/tmp/lifio-agent-test.log}"
POLL=10
STALL_SILENCE=120
HARD_TIMEOUT=1200

usage() {
  awk 'NR>1 && /^#/ {sub(/^# ?/,""); print; next} NR>1 {exit}' "$0"
}

# Map a repo-relative product path to test suites (space-separated).
map_suites() {
  case "$1" in
    ios/TimeOfLife/TimeOfLifeTests/*Tests.swift)
      basename "$1" .swift ;;
    ios/TimeOfLife/TimeOfLifeTests/Helpers/*|ios/TimeOfLife/TimeOfLifeTests/TestDoubles/*) echo "FULL" ;;
    ios/TimeOfLife/TimeOfLifeTests/*) echo "" ;;
    *Features/*History*|*HistoryViewModel*|*EntryRow*|*HistorySearch*)
      echo "HistoryViewModelTests HistorySearchEvaluationTests HistorySearchParserTests HistorySearchGroupsTests HistorySearchSummaryTests HistorySearchViewModelTests HistorySearchChromeTests HistorySearchClockTests HistorySearchDateTests HistorySearchDurationTests HistoryPullModelTests EntryRefreshWiringTests EntryRowAccessibilityTests" ;;
    *Features/TimeTracking/*)
      echo "TrackViewModelTests TrackSnapshotTests TrackSyncReloadTests TrackAccessibilityTests TimerServiceTests TimerClockTests RecentsFitPolicyTests RecentActivitiesChipsTests RunningNotesReviewTests LocalStoreStopTests RunningStartTimeResolverTests TagSelectorTests LiveActivityLifecycleTests LiveActivityStringsLocaleTests" ;;
    *Features/Catalog/*)
      echo "CatalogIconTests CategoryDomainTests CategoryManagementViewModelTests CategoryEditorDeleteTests TagSelectorTests" ;;
    *Features/Sync/*)
      echo "SyncControllerTests SyncFlushTests SyncDeletionFenceTests SyncSessionSpanTests SyncSpanBufferTests SyncTelemetryTests SyncRelativeTimeTests SyncControllerSuspensionTests" ;;
    # Account-deletion files live under Features/Auth + Features/AppShell, so
    # this arm must precede those arms or it never fires.
    *AccountDeletion*|*EraseAccount*)
      echo "AccountDeletionCoordinatorTests AccountDeletionMonitorTests AccountDeletionStorageTests AccountNavigationCopyTests AccountViewModelTests RemoteAccountDeletionTests LocalStoreEraseAccountTests" ;;
    *Features/AppShell/*)
      echo "AppShellViewModelTests AppNavigationStackTests HistoryPullModelTests AccountViewModelTests" ;;
    *Features/Insights/*)
      echo "InsightsViewModelTests InsightsBreakdownTests" ;;
    *Features/Auth/*|*Features/AppleSignIn/*|*AuthValidator*|*APIClient*|*RemoteAuth*)
      echo "AuthValidatorTests AuthServiceTests AuthGateTests OtpEntryViewModelTests EmailEntryViewModelTests WelcomeViewModelTests SignInLifecycleTests AppleSignInServiceTests AppleCredentialObserverTests DeviceIdentityStoreTests APIClientTests APIClientDeviceIdHeaderTests APIClientStatusBearerTests APIClientUnauthorizedTests RemoteAuthRepositoryTests AuthRefreshRecoveryTests AuthServiceStatusEvidenceTests" ;;
    *Core/Storage/*|*LocalStore*|*SessionCache*|*UndoBuffer*)
      echo "LocalStoreTests LocalStoreSuspensionTests LocalStoreEraseAccountTests LocalStoreStopTests SessionCacheSidecarTests ActiveAccountFileResolverTests DatabaseSuspensionTests RecordIDGeneratorTests" ;;
    *LifioLiveActivityCore/*)
      echo "TimerClockTests TimerActivityAttributesTests LiveActivityStringsLocaleTests DeepLinkTests" ;;
    *Core/Capture/*|*Screenshot*|*LiveActivit*)
      echo "SCREENSHOT-CONFIG-NOTE" ;;
    # Non-product paths: nothing executable to verify on-device.
    opencode.json|docs/*|*.md|backend/*|scripts/*|.github/*|openspec/*|Requirements/*|Design/*|web/*|*scripts/*)
      echo "" ;;
    *Localization*|*L10n*)
      echo "LocalizationTests" ;;
    *Utilities/TimeFormatter*)
      echo "TimeFormatterTests" ;;
    *) echo "FULL" ;;
  esac
}

MODE="affected"
REV=""
REV_EXPLICIT=0
EXTRA=""
REPORT=0

while [ $# -gt 0 ]; do
  case "$1" in
    --affected) MODE="affected"; shift ;;
    --suite) MODE="suite"; shift ;;
    --full) MODE="full"; shift ;;
    --report) REPORT=1; shift ;;
    --rev) [ $# -ge 2 ] || { echo "agent-test: --rev needs a git range (e.g. origin/main...HEAD)"; exit 1; }; REV="$2"; REV_EXPLICIT=1; shift 2 ;;
    --) shift; EXTRA="$*"; break ;;
    -h|--help) usage; exit 0 ;;
    *) break ;;
  esac
done

if [ "$REPORT" -eq 1 ]; then
  if [ ! -f "$LEDGER" ]; then echo "no ledger yet at $LEDGER"; exit 0; fi
  echo "slowest suites (avg test seconds, runs):"
  awk -F'|' '{s[$2]+=$4; n[$2]+=1} END {for (k in s) printf "%8.1f  %3d  %s\n", s[k]/n[k], n[k], k}' "$LEDGER" | sort -rn | head -20
  exit 0
fi

SUITES=""
if [ "$MODE" = "suite" ]; then
  SUITES="$* $EXTRA"
elif [ "$MODE" = "affected" ]; then
  if [ "$REV_EXPLICIT" -eq 1 ]; then
    _REV_OK=1
    case "$REV" in
      *...*)
        git rev-parse --verify "${REV%%...*}" >/dev/null 2>&1 || _REV_OK=0
        git rev-parse --verify "${REV##*...}" >/dev/null 2>&1 || _REV_OK=0 ;;
      *..*)
        git rev-parse --verify "${REV%%..*}" >/dev/null 2>&1 || _REV_OK=0
        git rev-parse --verify "${REV##*..}" >/dev/null 2>&1 || _REV_OK=0 ;;
      *)
        git rev-parse --verify "$REV" >/dev/null 2>&1 || _REV_OK=0 ;;
    esac
    if [ "$_REV_OK" -eq 0 ]; then
      echo "agent-test: bad --rev '$REV' (usage: --rev <rev-or-range>, e.g. origin/main...HEAD)"
      exit 2
    fi
    FILES="$(git diff --name-only "$REV" 2>/dev/null || true)"
  else
    # Default: the working tree (tracked mods vs HEAD + untracked) — what an
    # agent actually changed. Use --rev for committed ranges (e.g. PR review).
    FILES="$(git diff --name-only HEAD 2>/dev/null || true)"
  fi
  FILES="$FILES $(git ls-files --others --exclude-standard 2>/dev/null || true) $EXTRA"
  SEEN=""
  WANT_FULL=0
  for f in $FILES; do
    for s in $(map_suites "$f"); do
      case "$s" in
        "") continue ;;
        FULL) WANT_FULL=1; break 2 ;;
        SCREENSHOT-CONFIG-NOTE) echo "note: capture-only change — no Debug-executable suites (covered by the CI screenshot lane) — skipping, rest still runs." ;;
        *) case " $SEEN " in *" $s "*) ;; *) SEEN="$SEEN $s";; esac ;;
      esac
    done
  done
  if [ "$WANT_FULL" = 1 ]; then MODE="full"; else SUITES="$(echo $SEEN)"; fi
  if [ -z "$SUITES" ] && [ "$MODE" != "full" ]; then
    echo "agent-test: no mappable product changes in the working tree — nothing to run (use --full at milestones)."
    exit 0
  fi
fi

# Expand a suite token to -only-testing keys. A token is usually a test FILE
# basename, but filters match STRUCT names — and one file can hold several
# suites (e.g. RecentsFitPolicyTests.swift holds RecentsFitPolicyCountsTests,
# RecentsFitPolicyFitsTests, ...). A bare file basename matches nothing and
# is silently skipped, so expand via the file: structs carrying @Suite plus
# any *Tests* type. Tokens without a matching file pass through untouched.
expand_token() {
  tok="$1"
  f="TimeOfLifeTests/$tok.swift"
  if [ ! -f "$f" ]; then echo "$tok"; return; fi
  awk '
    /@Suite\(/ { suite=1; next }
    {
      name=""
      if ($1=="final" && ($2=="class"||$2=="struct"||$2=="actor")) name=$3
      else if ($1=="struct"||$1=="class"||$1=="actor"||$1=="enum") name=$2
      if (name != "") {
        sub(/[<(:{].*$/, "", name)
        if (suite==1 || name ~ /Tests?$/) print name
      }
      suite=0
    }' "$f" | sort -u
}

# --- destination: one booted iPhone by ID ---
UDID="$(xcrun simctl list devices available -j 2>/dev/null | python3 -c \
  'import json,sys; ds=json.load(sys.stdin)["devices"]; bs=[d["udid"] for rt in ds for d in ds[rt] if d.get("isAvailable") and d["state"]=="Booted" and "iPhone" in d["name"]]; print(bs[0] if bs else "")' 2>/dev/null || true)"
if [ -z "$UDID" ]; then
  UDID="$(xcrun simctl list devices available -j 2>/dev/null | python3 -c \
    'import json,sys; ds=json.load(sys.stdin)["devices"]; print(next(d["udid"] for rt in ds for d in ds[rt] if "iPhone" in d["name"] and d.get("isAvailable")))' 2>/dev/null || true)"
  if [ -z "$UDID" ]; then
    echo "agent-test: no available iPhone simulator (create one with: xcrun simctl create <name> <device-type> <runtime>, then boot it with: xcrun simctl boot <UDID>)"
    exit 2
  fi
  echo "agent-test: no booted sim — booting $UDID"
  xcrun simctl boot "$UDID" 2>/dev/null || true
fi
NBOOTED="$(xcrun simctl list devices -j 2>/dev/null | python3 -c 'import json,sys; ds=json.load(sys.stdin)["devices"]; print(sum(1 for rt in ds for d in ds[rt] if d.get("state")=="Booted"))' 2>/dev/null || true)"
if [ "${NBOOTED:-1}" -gt 1 ]; then
  echo "agent-test: WARNING $NBOOTED booted sims (rule: one) — using $UDID; shut the others down."
fi

# --- generate only when project.yml changed ---
if [ "project.yml" -nt "TimeOfLife.xcodeproj/project.pbxproj" ]; then
  echo "agent-test: project.yml newer — regenerating"
  xcodegen generate
fi

# Wait on pid $1 (logging to $2): poll every $POLL s, kill on $STALL_SILENCE s
# of log silence or $HARD_TIMEOUT s elapsed. Returns the process exit code
# (2 when the watchdog itself killed it).
watch_pid() {
  _WPID="$1"; _WLOG="$2"; _WELAPSED=0; _WSILENCE=0
  _WLASTMT=$(stat -f %m "$_WLOG" 2>/dev/null || echo 0)
  while kill -0 "$_WPID" 2>/dev/null; do
    sleep 10 # literal: opencode.json denies shell `sleep` >= 60s; keep short
    _WELAPSED=$((_WELAPSED + POLL))
    _WMT=$(stat -f %m "$_WLOG" 2>/dev/null || echo 0)
    if [ "$_WMT" != "$_WLASTMT" ]; then _WLASTMT=$_WMT; _WSILENCE=0; else _WSILENCE=$((_WSILENCE + POLL)); fi
    if [ "${_WSILENCE:-0}" -ge "$STALL_SILENCE" ]; then
      kill -9 "$_WPID" 2>/dev/null || true
      echo "agent-test: STALLED (>120s silence after ${_WELAPSED}s) — kill sent. Bisect with --suite per file; see docs/ios-test-loop.md."
      tail -20 "$_WLOG"
      return 2
    fi
    if [ "$_WELAPSED" -ge "$HARD_TIMEOUT" ]; then
      kill -9 "$_WPID" 2>/dev/null || true
      echo "agent-test: HARD TIMEOUT (20m) — kill sent."
      return 2
    fi
  done
  if wait "$_WPID"; then return 0; else return $?; fi
}

# --- build once ---
BLOG="$(mktemp -t agent-test-build.XXXXXX.log)"
T0=$(date +%s)
# shellcheck disable=SC2086
xcodebuild build-for-testing -scheme TimeOfLife \
  -destination "platform=iOS Simulator,id=$UDID" >"$BLOG" 2>&1 &
BPID=$!
if watch_pid "$BPID" "$BLOG"; then BRC=0; else BRC=$?; fi
if [ "$BRC" -ne 0 ]; then
  echo "agent-test: BUILD FAILED — tail:"
  tail -30 "$BLOG"
  exit 1
fi
T1=$(date +%s)
BUILD_S=$((T1 - T0))

# --- test (filtered unless --full) ---
TLOG="$(mktemp -t agent-test.XXXXXX.log)"
ARGS=""
# NOTE: this repo is pure Swift Testing: the legacy XCTest "Executed N tests"
# counter stays 0 — ground truth is the xcodebuild exit code plus the ✔/✘
# suite lines, never the Executed line.
if [ "$MODE" != "full" ]; then
  for s in $SUITES; do
    for t in $(expand_token "$s"); do ARGS="$ARGS -only-testing:TimeOfLifeTests/$t"; done
  done
fi
echo "agent-test: suites: ${SUITES:-FULL} (build ${BUILD_S}s)"
T2=$(date +%s)
# shellcheck disable=SC2086
xcodebuild test-without-building -scheme TimeOfLife \
  -destination "platform=iOS Simulator,id=$UDID" $ARGS >"$TLOG" 2>&1 &
TPID=$!
if watch_pid "$TPID" "$TLOG"; then RC=0; else RC=$?; fi
T3=$(date +%s)
TEST_S=$((T3 - T2))

if [ $RC -eq 0 ] && ! grep -qE 'Suite ".*" (passed|failed)' "$TLOG"; then
  echo "agent-test: filter matched NO suites — check names (struct names, not file basenames)"
  tail -20 "$TLOG"
  exit 2
fi
if [ $RC -eq 0 ]; then RESULT="pass"; else RESULT="fail"; fi
LABEL="${SUITES:-FULL}"
[ "$MODE" = "full" ] && LABEL="FULL"
printf '%s|%s|%s|%s|%s\n' "$(date -u +%FT%TZ)" "$LABEL" "$BUILD_S" "$TEST_S" "$RESULT" >>"$LEDGER"
grep -E "✔ Suite|✘|TEST SUCCEEDED|TEST FAILED" "$TLOG" | tail -8
echo "agent-test: $RESULT build=${BUILD_S}s test=${TEST_S}s suites='${LABEL}' (ledger: $LEDGER)"
exit $RC
