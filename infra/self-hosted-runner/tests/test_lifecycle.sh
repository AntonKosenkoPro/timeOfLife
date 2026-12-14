#!/bin/sh
# Lifecycle tests for the private pilot (tasks 3.1-3.4 / 4.1-4.4, order half).
#
# Covers: lifecycle order with fakes, exactly-one-job semantics, secret
# redaction (no token/JIT material in logs/journal/git), wrong-repo/actor/
# control-revision rejection, unexpected assignment rejection, guest<->hosted
# parity mapping, and public-workflow/product untouched checks.
#
# No VM, no GitHub, no network: every external effect goes through the
# FAKE_* hooks. Usage: sh infra/self-hosted-runner/tests/test_lifecycle.sh
set -u

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
RUNSH="$ROOT/infra/self-hosted-runner/run-session.sh"
PRESH="$ROOT/infra/self-hosted-runner/preflight.sh"
GUEST="$ROOT/infra/self-hosted-runner/guest-verify.sh"
WORKFLOW="$ROOT/infra/self-hosted-runner/pilot-workflow.yml"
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
    # mkfakes <dir> : stub tart/ssh/gh/canary/jit-request logging to $ORDER_LOG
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
    # mksession <dir> <run-id> : base marker + assignment file, prints workdir
    dir="$1"
    runid="$2"
    mkdir -p "$dir/base" "$dir/lock" "$dir/work"
    echo "base-digest-1" >"$dir/base/BASE_OK"
    echo "$runid" >"$dir/assign"
}

session_env() {
    # Common fake environment for a session dir (call inside test body).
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
    export BOOT_TIMEOUT_SECS="10"
    export IDLE_TIMEOUT_SECS="5"
    export SESSION_TIMEOUT_SECS="60"
    export RESERVE_GB="40"
    export FAKE_TART_MODE="ok" FAKE_SSH_MODE="ok" FAKE_GH_MODE="ok"
    export FAKE_JIT_MODE="ok" FAKE_CANARY_RC="0"
    export FAKE_JOB_STATUS="success" FAKE_STALE_REG="0" STUCK_VM=""
    export FAKE_JIT_TOKEN="fake-jit-config-no-secret"
    : >"$ORDER_LOG"
}

run_ok_session() {
    # run_ok_session <dir> <run-id> <label> : full success path, echoes rc
    dir="$1"
    runid="$2"
    label="$3"
    sh "$RUNSH" --run-id "$runid" --attempt 1 --sha "$SHA_OK" \
        --session-label "$label" --repo "$REPO_OK" --actor owner \
        --control-rev "$CTL_OK" --lock-dir "$dir/lock" \
        --journal "$dir/journal.log" --work-dir "$dir/work" \
        --base GoldenBase >"$dir/out.log" 2>&1
}

echo "# 1. lifecycle order with fakes"
T="$(mktemp -d)"
T="$(cd "$T" && pwd -P)"
mkfakes "$T"
mksession "$T" "1001"
session_env "$T"
if run_ok_session "$T" "1001" "lifio-pilot-1001"; then
    pass "full session exits 0"
else
    bad "full session exits 0 (rc=$?)"
fi
pos() {
    grep -n -F -m1 "$1" "$T/order.log" 2>/dev/null | cut -d: -f1
}
P_CLONE="$(pos 'tart clone')" P_BOOT="$(pos 'tart run')"
P_CANARY="$(pos 'canary ')" P_JIT="$(pos 'jit lifio-pilot-')"
P_STATUS="$(pos 'gh job-status')" P_DEL="$(pos 'tart delete')"
if [ -n "$P_CLONE" ] && [ -n "$P_BOOT" ] && [ -n "$P_CANARY" ] \
    && [ -n "$P_JIT" ] && [ -n "$P_STATUS" ] && [ -n "$P_DEL" ] \
    && [ "$P_CLONE" -lt "$P_BOOT" ] && [ "$P_BOOT" -lt "$P_CANARY" ] \
    && [ "$P_CANARY" -lt "$P_JIT" ] && [ "$P_JIT" -lt "$P_STATUS" ] \
    && [ "$P_STATUS" -lt "$P_DEL" ]; then
    pass "order clone<boot<canary<jit<monitor<teardown"
else
    bad "order clone<boot<canary<jit<monitor<teardown (got $P_CLONE $P_BOOT $P_CANARY $P_JIT $P_STATUS $P_DEL)"
fi
if grep -q -F 'vm-created lifio-pilot-1001' "$T/journal.log" \
    && grep -q -F 'teardown-ok' "$T/journal.log" \
    && [ ! -f "$T/work/CLEANUP_FAILED" ] \
    && [ ! -d "$T/lock/session.lock" ]; then
    pass "journal/lock/teardown state clean"
else
    bad "journal/lock/teardown state clean"
fi
rm -rf "$T"

echo "# 2. exactly-one-job semantics"
T="$(mktemp -d)"
T="$(cd "$T" && pwd -P)"
mkfakes "$T"
mksession "$T" "1002"
session_env "$T"
mkdir -p "$T/lock/session.lock"
if run_ok_session "$T" "1002" "lifio-pilot-1002"; then
    bad "second session refused while lock held"
else
    pass "second session refused while lock held"
fi
rm -rf "$T/lock/session.lock"
echo "1002" >"$T/assign"
if run_ok_session "$T" "1002" "lifio-pilot-1002" \
    && { echo "1003" >"$T/assign"; run_ok_session "$T" "1003" "lifio-pilot-1003"; }; then
    N1="$(grep -c -F 'jit lifio-pilot-1002-1' "$T/order.log")"
    N2="$(grep -c -F 'jit lifio-pilot-1003-1' "$T/order.log")"
    if [ "$N1" = "1" ] && [ "$N2" = "1" ]; then
        pass "sequential sessions register unique runner names once each"
    else
        bad "unique runner names once each (got $N1 $N2)"
    fi
else
    bad "sequential sessions both succeed"
fi
rm -rf "$T"

echo "# 3. secret redaction"
T="$(mktemp -d)"
T="$(cd "$T" && pwd -P)"
mkfakes "$T"
mksession "$T" "1004"
session_env "$T"
export FAKE_JIT_TOKEN="ghp_REDACTMETOKEN1234567890abcdef"
if run_ok_session "$T" "1004" "lifio-pilot-1004"; then
    pass "session with token-bearing JIT exits 0"
else
    bad "session with token-bearing JIT exits 0"
fi
if grep -r -F "ghp_REDACTMETOKEN1234567890abcdef" "$T/work" "$T/journal.log" \
        "$T/order.log" >/dev/null 2>&1; then
    bad "no token/JIT material in workdir/journal/order log"
else
    pass "no token/JIT material in workdir/journal/order log"
fi
if [ -f "$T/work/jitconfig.enc" ]; then
    bad "JIT file shredded after runner start"
else
    pass "JIT file shredded after runner start"
fi
if grep -F "ghp_REDACTMETOKEN1234567890abcdef" \
        "$ROOT/infra/self-hosted-runner/pilot-workflow.yml" \
        "$ROOT/infra/self-hosted-runner/preflight.sh" \
        "$ROOT/infra/self-hosted-runner/guest-verify.sh" \
        "$ROOT/infra/self-hosted-runner/run-session.sh" >/dev/null 2>&1; then
    bad "no token material in shipped change files"
else
    pass "no token material in shipped change files"
fi
rm -rf "$T"

echo "# 4. wrong-repo / actor / control-revision rejection"
T="$(mktemp -d)"
T="$(cd "$T" && pwd -P)"
mkfakes "$T"
mksession "$T" "1005"
session_env "$T"
if sh "$RUNSH" --run-id "1005" --attempt 1 --sha "$SHA_OK" \
        --session-label "lifio-pilot-1005" --repo "AntonKosenkoPro/timeOfLife" \
        --actor owner --control-rev "$CTL_OK" --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/work" --base GoldenBase \
        >"$T/out.log" 2>&1; then
    bad "public-repo run rejected"
else
    pass "public-repo run rejected"
fi
if sh "$RUNSH" --run-id "1005" --attempt 1 --sha "$SHA_OK" \
        --session-label "lifio-pilot-1005" --repo "$REPO_OK" \
        --actor mallory --control-rev "$CTL_OK" --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/work" --base GoldenBase \
        >"$T/out2.log" 2>&1; then
    bad "untrusted-actor run rejected"
else
    pass "untrusted-actor run rejected"
fi
if sh "$RUNSH" --run-id "1005" --attempt 1 --sha "$SHA_OK" \
        --session-label "lifio-pilot-1005" --repo "$REPO_OK" \
        --actor owner --control-rev "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" \
        --lock-dir "$T/lock" --journal "$T/journal.log" --work-dir "$T/work" \
        --base GoldenBase >"$T/out3.log" 2>&1; then
    bad "control-revision drift rejected"
else
    pass "control-revision drift rejected"
fi
if sh "$RUNSH" --run-id "1005" --attempt 1 --sha "short" \
        --session-label "lifio-pilot-1005" --repo "$REPO_OK" \
        --actor owner --control-rev "$CTL_OK" --lock-dir "$T/lock" \
        --journal "$T/journal.log" --work-dir "$T/work" --base GoldenBase \
        >"$T/out4.log" 2>&1; then
    bad "malformed SHA rejected"
else
    pass "malformed SHA rejected"
fi
if grep -q -F 'tart clone' "$T/order.log" 2>/dev/null; then
    bad "no clone after metadata rejection"
else
    pass "no clone after metadata rejection"
fi
rm -rf "$T"

echo "# 5. unexpected assignment rejection"
T="$(mktemp -d)"
T="$(cd "$T" && pwd -P)"
mkfakes "$T"
mksession "$T" "9999"
session_env "$T"
if run_ok_session "$T" "1006" "lifio-pilot-1006"; then
    bad "unexpected assignment rejected"
else
    if grep -q -F 'unexpected assignment' "$T/out.log" 2>/dev/null \
        && grep -q -F 'tart delete' "$T/order.log" 2>/dev/null; then
        pass "unexpected assignment rejected (and cleaned up)"
    else
        bad "unexpected assignment rejected (and cleaned up)"
    fi
fi
rm -rf "$T"

echo "# 6. guest<->hosted parity mapping + untouched public surface"
MAP_OK=1
for needle in "xcodegen generate" "swiftlint lint --strict" "stamp_test" \
        "Screenshot" "deny-screenshot-install" "parity:" "SIM_UDID" \
        "Pillow" "no CLI overrides"; do
    grep -q -F "$needle" "$GUEST" || { MAP_OK=0; echo "missing in guest-verify.sh: $needle"; }
done
for needle in "Assert Xcode" "SwiftLint" "Release stamp harness" \
        "Build and test with warnings as errors" "Panels Python suites" \
        "Screenshot runner Python suites" "Screenshot install guard matrix"; do
    grep -q -F "$needle" "$ROOT/.github/workflows/ios.yml" \
        || { MAP_OK=0; echo "hosted lane changed or unreadable: $needle"; }
done
[ "$MAP_OK" = "1" ] && pass "every guest step maps to a current ios.yml step" \
    || bad "every guest step maps to a current ios.yml step"
if grep -q "workflow_dispatch" "$WORKFLOW" \
    && ! grep -q "pull_request" "$WORKFLOW" \
    && ! grep -q -E "^  push" "$WORKFLOW" \
    && ! grep -q "secrets\\." "$WORKFLOW" \
    && grep -q "persist-credentials: false" "$WORKFLOW" \
    && grep -q "contents: read" "$WORKFLOW"; then
    pass "pilot template: manual dispatch, read-only token, no secrets/triggers"
else
    bad "pilot template: manual dispatch, read-only token, no secrets/triggers"
fi
if [ -z "$(git -C "$ROOT" status --porcelain -- .github/workflows docs ios backend 2>/dev/null)" ]; then
    pass "public workflows/docs/product code untouched"
else
    bad "public workflows/docs/product code untouched"
    git -C "$ROOT" status --porcelain -- .github/workflows docs ios backend 2>/dev/null || true
fi

echo "# $FAILURES failure(s)"
exit "$FAILURES"
