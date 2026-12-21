#!/bin/sh
# Failure + filesystem safety tests for the private pilot (tasks 4.1-4.4 /
# 5.2-5.3, injection half).
#
# Covers: failure injection (clone/boot/JIT/SSH failure, pin drift, low
# disk, canary failure with no NAT fallback, idle timeout, cleanup failure
# with hard refusal + reconcile), deliberately broken guest checks failing
# loudly, path injection/symlink rejection, base-mutation refusal, and
# cross-run sentinel residue detection.
#
# No VM, no GitHub, no network: every external effect goes through the
# FAKE_* hooks. Usage: sh infra/self-hosted-runner/tests/test_safety.sh
set -u

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
RUNSH="$ROOT/infra/self-hosted-runner/run-session.sh"
GUEST="$ROOT/infra/self-hosted-runner/guest-verify.sh"
FAILURES=0

SHA_OK="0123456789abcdef0123456789abcdef01234567"
CTL_OK="ffffffffffffffffffffffffffffffffffffffff"
REPO_OK="AntonKosenkoPro/lifio-runner-pilot"

pass() {
    echo "ok - $1"
}

bad() {
    echo "NOT OK - $1"
    FAILURES=$((FAILURES + 1))
}

mkfakes() {
    dir="$1"
    mkdir -p "$dir/fakebin"
    cat >"$dir/fakebin/tart" <<'EOF'
#!/bin/sh
echo "tart $*" >>"$ORDER_LOG"
case "${FAKE_TART_MODE:-ok}" in
    fail-clone) case "$1" in clone) exit 1;; esac ;;
    fail-boot) case "$1" in run) exit 1;; esac ;;
    fail-delete) case "$1" in delete) exit 1;; esac ;;
esac
case "$1" in
    list)
        if [ -n "${STUCK_VM:-}" ]; then echo "$STUCK_VM"; fi
        exit 0 ;;
esac
exit 0
EOF
    cat >"$dir/fakebin/ssh" <<'EOF'
#!/bin/sh
echo "ssh $*" >>"$ORDER_LOG"
[ "${FAKE_SSH_MODE:-ok}" = "fail" ] && exit 1
exit 0
EOF
    cat >"$dir/fakebin/gh" <<'EOF'
#!/bin/sh
echo "gh $*" >>"$ORDER_LOG"
cmd="$1"; shift || true
case "$cmd" in
    jit-request) exit 0 ;;
    job-assignment) printf '%s' "${FAKE_ASSIGN_ID:-}"; exit 0 ;;
    job-status) printf '%s' "${FAKE_JOB_STATUS:-success}"; exit 0 ;;
    runner-delete)
        [ "${FAKE_GH_MODE:-ok}" = "fail-delete" ] && exit 1
        exit 0 ;;
    runner-get)
        if [ "${FAKE_STALE_REG:-0}" = "1" ]; then exit 0; else exit 1; fi ;;
esac
exit 0
EOF
    cat >"$dir/fakebin/canary" <<'EOF'
#!/bin/sh
echo "canary $*" >>"$ORDER_LOG"
exit "${FAKE_CANARY_RC:-0}"
EOF
    cat >"$dir/fakebin/jitreq" <<'EOF'
#!/bin/sh
echo "jit $*" >>"$ORDER_LOG"
[ "${FAKE_JIT_MODE:-ok}" = "fail" ] && exit 1
printf '%s' "${FAKE_JIT_TOKEN:-fake-jit-config-no-secret}"
exit 0
EOF
    chmod +x "$dir/fakebin/tart" "$dir/fakebin/ssh" "$dir/fakebin/gh" \
        "$dir/fakebin/canary" "$dir/fakebin/jitreq"
}

mksession() {
    dir="$1"
    runid="$2"
    mkdir -p "$dir/base" "$dir/lock" "$dir/work"
    echo "base-digest-1" >"$dir/base/BASE_OK"
    echo "$runid" >"$dir/assign"
}

session_env() {
    dir="$1"
    export ORDER_LOG="$dir/order.log"
    export FAKE_TART="$dir/fakebin/tart"
    export FAKE_SSH="$dir/fakebin/ssh"
    export FAKE_GH="$dir/fakebin/gh"
    export FAKE_CANARY="$dir/fakebin/canary"
    export FAKE_JIT_REQUEST="$dir/fakebin/jitreq"
    export FAKE_ASSIGNMENT="$dir/assign"
    export FAKE_BASE_DIR="$dir/base"
    export EXPECTED_BASE_DIGEST="base-digest-1"
    export FAKE_FREE_KB="60000000"
    export ALLOWED_ACTORS="owner"
    export TRUSTED_CONTROL_REV="$CTL_OK"
    export EXPECTED_PILOT_REPO="$REPO_OK"
    export BOOT_TIMEOUT_SECS="6"
    export IDLE_TIMEOUT_SECS="3"
    export SESSION_TIMEOUT_SECS="30"
    export RESERVE_GB="40"
    export FAKE_TART_MODE="ok" FAKE_SSH_MODE="ok" FAKE_GH_MODE="ok"
    export FAKE_JIT_MODE="ok" FAKE_CANARY_RC="0"
    export FAKE_JOB_STATUS="success" FAKE_STALE_REG="0" STUCK_VM=""
    export FAKE_JIT_TOKEN="fake-jit-config-no-secret"
    : >"$ORDER_LOG"
}

run_session() {
    # run_session <dir> <run-id> <label>
    dir="$1"
    runid="$2"
    label="$3"
    sh "$RUNSH" --run-id "$runid" --attempt 1 --sha "$SHA_OK" \
        --session-label "$label" --repo "$REPO_OK" --actor owner \
        --control-rev "$CTL_OK" --lock-dir "$dir/lock" \
        --journal "$dir/journal.log" --work-dir "$dir/work" \
        --base GoldenBase >"$dir/out.log" 2>&1
}

newdir() {
    d="$(mktemp -d)"
    (cd "$d" && pwd -P)
}

echo "# 1. failure injection: clone / boot / JIT / SSH"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2001"; session_env "$T"
export FAKE_TART_MODE="fail-clone"
run_session "$T" "2001" "lifio-pilot-2001" \
    && bad "clone failure is loud" || pass "clone failure is loud"
export FAKE_TART_MODE="fail-boot"
run_session "$T" "2001" "lifio-pilot-2001" \
    && bad "boot failure is loud" || pass "boot failure is loud"
export FAKE_TART_MODE="ok" FAKE_JIT_MODE="fail"
run_session "$T" "2001" "lifio-pilot-2001" \
    && bad "JIT failure is loud" || pass "JIT failure is loud"
if [ -f "$T/work/jitconfig.enc" ]; then
    bad "failed JIT leaves no config file"
else
    pass "failed JIT leaves no config file"
fi
export FAKE_JIT_MODE="ok" FAKE_SSH_MODE="fail"
run_session "$T" "2001" "lifio-pilot-2001" \
    && bad "SSH failure is loud" || pass "SSH failure is loud"
if grep -q -F 'tart delete' "$T/order.log" 2>/dev/null; then
    pass "failures still tear down the owned clone"
else
    bad "failures still tear down the owned clone"
fi
rm -rf "$T"

echo "# 2. pin drift fails before generate (guest)"
T="$(newdir)"
mkdir -p "$T/fakebin"
cat >"$T/fakebin/xcodebuild" <<'EOF'
#!/bin/sh
echo "xcodebuild $*" >>"$ORDER_LOG"
echo "Xcode 27.2"
echo "Build version 27B52"
exit 0
EOF
cat >"$T/fakebin/xcodegen" <<'EOF'
#!/bin/sh
echo "xcodegen $*" >>"$ORDER_LOG"
echo "2.49.1"
exit 0
EOF
chmod +x "$T/fakebin/xcodebuild" "$T/fakebin/xcodegen"
export ORDER_LOG="$T/order.log"
: >"$ORDER_LOG"
if CHECKOUT_DIR="$ROOT" XCODEBUILD_BIN="$T/fakebin/xcodebuild" \
        XCODEGEN_BIN="$T/fakebin/xcodegen" PINNED_XCODE="99.0" \
        sh "$GUEST" >"$T/guest.log" 2>&1; then
    bad "pin drift rejected before generate"
else
    if grep -q -F 'xcodegen generate' "$T/order.log" 2>/dev/null; then
        bad "pin drift rejected before generate (generate ran!)"
    else
        pass "pin drift rejected before generate"
    fi
fi
rm -rf "$T"

echo "# 3. deliberately broken guest check fails loudly"
T="$(newdir)"
mkdir -p "$T/fakebin"
cat >"$T/fakebin/xcodebuild" <<'EOF'
#!/bin/sh
echo "Xcode 27.2"
echo "Build version 27B52"
exit 0
EOF
cat >"$T/fakebin/xcodegen" <<'EOF'
#!/bin/sh
echo "2.49.1"
exit 0
EOF
cat >"$T/fakebin/swiftlint" <<'EOF'
#!/bin/sh
echo "0.65.1"
exit 1
EOF
cat >"$T/fakebin/python3" <<'EOF'
#!/bin/sh
echo "13.0.0"
exit 0
EOF
cat >"$T/fakebin/xcrun" <<'EOF'
#!/bin/sh
exit 0
EOF
chmod +x "$T/fakebin/"*
if CHECKOUT_DIR="$ROOT" SIM_UDID="FAKE-UDID-1" \
        XCODEBUILD_BIN="$T/fakebin/xcodebuild" \
        XCODEGEN_BIN="$T/fakebin/xcodegen" \
        SWIFTLINT_BIN="$T/fakebin/swiftlint" PYTHON3_BIN="$T/fakebin/python3" \
        SIMCTL_BIN="$T/fakebin/xcrun" PINNED_XCODE="27.2" \
        sh "$GUEST" >"$T/guest.log" 2>&1; then
    bad "broken swiftlint reported as failure"
else
    pass "broken swiftlint reported as failure"
fi
rm -rf "$T"

echo "# 4. low disk refuses before clone"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2004"; session_env "$T"
export FAKE_FREE_KB="100"
run_session "$T" "2004" "lifio-pilot-2004" \
    && bad "low disk refuses" || pass "low disk refuses"
if grep -q -F 'tart clone' "$T/order.log" 2>/dev/null; then
    bad "no clone on low disk"
else
    pass "no clone on low disk"
fi
rm -rf "$T"

echo "# 5. canary failure blocks JIT (never NAT fallback)"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2005"; session_env "$T"
export FAKE_CANARY_RC="1"
run_session "$T" "2005" "lifio-pilot-2005" \
    && bad "canary failure blocks registration" \
    || pass "canary failure blocks registration"
if grep -q -E '^jit |jit-request' "$T/order.log" 2>/dev/null; then
    bad "no JIT request after canary failure"
else
    pass "no JIT request after canary failure"
fi
rm -rf "$T"

echo "# 6. idle assignment timeout"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2006"; session_env "$T"
rm -f "$T/assign"
export FAKE_ASSIGNMENT="$T/assign-missing"
run_session "$T" "2006" "lifio-pilot-2006" \
    && bad "idle timeout fires" || pass "idle timeout fires"
grep -q -F 'idle assignment deadline' "$T/out.log" 2>/dev/null \
    && pass "idle timeout message recorded" \
    || bad "idle timeout message recorded"
rm -rf "$T"

echo "# 7. cleanup failure: loud refusal + reconcile recovery"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2007"; session_env "$T"
export FAKE_TART_MODE="fail-delete" STUCK_VM="lifio-pilot-2007"
run_session "$T" "2007" "lifio-pilot-2007" \
    && bad "cleanup failure is loud" || pass "cleanup failure is loud"
[ -f "$T/work/CLEANUP_FAILED" ] \
    && pass "CLEANUP_FAILED marker written" \
    || bad "CLEANUP_FAILED marker written"
BEFORE="$(wc -l <"$T/order.log")"
run_session "$T" "2007" "lifio-pilot-2007" >/dev/null 2>&1 \
    && bad "new work refused after cleanup failure" \
    || pass "new work refused after cleanup failure"
AFTER="$(wc -l <"$T/order.log")"
[ "$BEFORE" = "$AFTER" ] \
    && pass "refused session performs no external effects" \
    || bad "refused session performs no external effects"
if sh "$RUNSH" --reconcile --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/work" \
        >/dev/null 2>&1; then
    bad "reconcile refuses while leftovers remain"
else
    pass "reconcile refuses while leftovers remain"
fi
export FAKE_TART_MODE="ok" STUCK_VM=""
if sh "$RUNSH" --reconcile --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/work" \
        >"$T/recon.log" 2>&1 \
        && [ ! -f "$T/work/CLEANUP_FAILED" ] \
        && grep -q -F 'reconcile-ok' "$T/journal.log"; then
    pass "reconcile cleans owned leftovers and clears refusal"
else
    bad "reconcile cleans owned leftovers and clears refusal"
fi
rm -rf "$T"

echo "# 8. path injection / symlink rejection"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2008"; session_env "$T"
run_session "$T" "2008" "lifio-pilot-2008" >/dev/null 2>&1 # control: must pass
CTRL_RC=$?
[ "$CTRL_RC" = "0" ] && pass "control session succeeds" \
    || bad "control session succeeds"
if sh "$RUNSH" --run-id "2008" --attempt 1 --sha "$SHA_OK" \
        --session-label "lifio-pilot-2008" --repo "$REPO_OK" --actor owner \
        --control-rev "$CTL_OK" --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/work/../evil" \
        --base GoldenBase >/dev/null 2>&1; then
    bad "dotdot work-dir rejected"
else
    pass "dotdot work-dir rejected"
fi
if sh "$RUNSH" --run-id "2008" --attempt 1 --sha "$SHA_OK" \
        --session-label "lifio-pilot-2008" --repo "$REPO_OK" --actor owner \
        --control-rev "$CTL_OK" --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "relative/path" \
        --base GoldenBase >/dev/null 2>&1; then
    bad "relative work-dir rejected"
else
    pass "relative work-dir rejected"
fi
ln -s "$T/work" "$T/linkwork"
if sh "$RUNSH" --run-id "2008" --attempt 1 --sha "$SHA_OK" \
        --session-label "lifio-pilot-2008" --repo "$REPO_OK" --actor owner \
        --control-rev "$CTL_OK" --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/linkwork" \
        --base GoldenBase >/dev/null 2>&1; then
    bad "symlink work-dir rejected"
else
    pass "symlink work-dir rejected"
fi
rm -rf "$T"

echo "# 9. base-mutation refusal"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2009"; session_env "$T"
rm -f "$T/base/BASE_OK"
run_session "$T" "2009" "lifio-pilot-2009" \
    && bad "missing base marker refused" || pass "missing base marker refused"
echo "wrong-digest" >"$T/base/BASE_OK"
run_session "$T" "2009" "lifio-pilot-2009" \
    && bad "base digest drift refused" || pass "base digest drift refused"
echo "base-digest-1" >"$T/base/BASE_OK"
: >"$T/base/DIRTY"
run_session "$T" "2009" "lifio-pilot-2009" \
    && bad "DIRTY base refused" || pass "DIRTY base refused"
rm -f "$T/base/DIRTY" "$T/base/BASE_OK"
ln -s /etc/hostname "$T/base/BASE_OK"
run_session "$T" "2009" "lifio-pilot-2009" \
    && bad "symlink base marker refused" || pass "symlink base marker refused"
if grep -q -F 'tart clone' "$T/order.log" 2>/dev/null; then
    bad "no clone on base refusal"
else
    pass "no clone on base refusal"
fi
rm -rf "$T"

echo "# 10. cross-run sentinel residue detection"
T="$(newdir)"
mkfakes "$T"; mksession "$T" "2010"; session_env "$T"
printf '2026-01-01T00:00:00Z vm-created lifio-pilot-OLD\n' >"$T/journal.log"
mkdir -p "$T/work/vm-lifio-pilot-OLD"
echo "sentinel-A" >"$T/work/vm-lifio-pilot-OLD/SENTINEL-A"
export STUCK_VM="lifio-pilot-OLD"
run_session "$T" "2010" "lifio-pilot-2010" \
    && bad "stale owned leftovers block new work" \
    || pass "stale owned leftovers block new work"
if grep -q -F 'tart clone GoldenBase lifio-pilot-2010' "$T/order.log" 2>/dev/null; then
    bad "blocked session clones nothing new"
else
    pass "blocked session clones nothing new"
fi
export STUCK_VM=""
if sh "$RUNSH" --reconcile --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/work" \
        >/dev/null 2>&1 \
        && [ ! -e "$T/work/vm-lifio-pilot-OLD/SENTINEL-A" ]; then
    pass "reconcile removes stale workspace incl. sentinel residue"
else
    bad "reconcile removes stale workspace incl. sentinel residue"
fi
rm -rf "$T"

echo "# $FAILURES failure(s)"
exit "$FAILURES"
