#!/bin/sh
# Host single-job lifecycle driver skeleton for the private pilot.
#
# Design Decision 4: host-controlled, single-job JIT lifecycle with an atomic
# host lock. One clean VM clone per GitHub job: clone -> boot -> credential-
# free isolation canary -> repository JIT config -> one job -> diagnostics ->
# destruction. No persistent daemon or launchd registration in the pilot.
#
# Safety properties (all tested in tests/test_lifecycle.sh + test_safety.sh):
# - Exactly one session: mkdir-based atomic lock; unique runner names/labels.
# - Owned resources only: every destructive command is scoped to the owned
#   VM name, owned work dir, and owned registration. Never broad rm/pkill,
#   simulator shutdown, or Tart cache pruning.
# - No credentials in logs/journal/git: the JIT config is written once to a
#   0600 file, passed to the guest over the private bootstrap channel, and
#   shredded after runner start. journal/log paths refuse and redact secret
#   material; diagnostics are bounded, fixed-path, with no symlink traversal
#   and no untrusted archive extraction.
# - Isolation first: the credential-free canary preflight runs BEFORE any JIT
#   request. Canary failure (or unknown policy) blocks registration — there
#   is NEVER a silent fallback to NAT.
# - Cleanup failure is loud: teardown verifies absence and, on failure,
#   writes CLEANUP_FAILED and refuses all new work until reconciled.
# - Kill/reboot recovery: --reconcile replays the journal, removes owned
#   leftovers, verifies absence, and refuses new work while any remain.
#
# ALL external effects (tart/ssh/gh/canary/JIT/assignment/clock) go through
# overridable FAKE_* env hooks so tests run without a VM, GitHub, or network:
#   FAKE_TART / FAKE_SSH / FAKE_GH   stub executables replacing tart/ssh/gh
#   FAKE_CANARY                      credential-free canary stub (exit 0/1)
#   FAKE_JIT_REQUEST                 JIT-config stub: prints encoded config
#   FAKE_ASSIGNMENT                  file whose content is the assigned run id
#                                    (empty/absent = not yet assigned)
#   FAKE_ASSIGN_ID                   value fake-gh reports as assigned run id
#   FAKE_FREE_KB                     overrides `df` free-space reading (KiB)
#   FAKE_BASE_DIR                    overrides BASE_DIR for base-state checks
# Real defaults (tart/ssh/gh, live df, live API polling) apply when unset.
#
# Usage:
#   sh run-session.sh --run-id ID --attempt N --sha SHA --session-label LABEL
#     --repo REPO --actor ACTOR --control-rev REV
#     --lock-dir DIR --journal FILE --work-dir DIR --base NAME
#   sh run-session.sh --reconcile --lock-dir DIR --journal FILE --work-dir DIR
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PREFLIGHT="$SCRIPT_DIR/preflight.sh"

TART="${FAKE_TART:-tart}"
SSH="${FAKE_SSH:-ssh}"
GH_BIN="${FAKE_GH:-gh}"
CANARY_BIN="${FAKE_CANARY:-}"
JIT_REQUEST="${FAKE_JIT_REQUEST:-}"
ASSIGNMENT_FILE="${FAKE_ASSIGNMENT:-}"

BOOT_TIMEOUT_SECS="${BOOT_TIMEOUT_SECS:-300}"
IDLE_TIMEOUT_SECS="${IDLE_TIMEOUT_SECS:-600}"
SESSION_TIMEOUT_SECS="${SESSION_TIMEOUT_SECS:-4500}"
RESERVE_GB="${RESERVE_GB:-40}"
BASE_DIR="${FAKE_BASE_DIR:-${BASE_DIR:-}}"

RUN_ID=""
ATTEMPT=""
SHA=""
LABEL=""
REPO=""
ACTOR=""
CONTROL_REV=""
LOCK_DIR=""
JOURNAL=""
WORK_DIR=""
BASE_IMAGE=""
RECONCILE=0

while [ $# -gt 0 ]; do
    case "$1" in
        --run-id) RUN_ID="${2:-}"; shift 2 ;;
        --attempt) ATTEMPT="${2:-}"; shift 2 ;;
        --sha) SHA="${2:-}"; shift 2 ;;
        --label|--session-label) LABEL="${2:-}"; shift 2 ;;
        --repo) REPO="${2:-}"; shift 2 ;;
        --actor) ACTOR="${2:-}"; shift 2 ;;
        --control-rev) CONTROL_REV="${2:-}"; shift 2 ;;
        --lock-dir) LOCK_DIR="${2:-}"; shift 2 ;;
        --journal) JOURNAL="${2:-}"; shift 2 ;;
        --work-dir) WORK_DIR="${2:-}"; shift 2 ;;
        --base) BASE_IMAGE="${2:-}"; shift 2 ;;
        --reconcile) RECONCILE=1; shift ;;
        --) shift; break ;;
        *) echo "run-session: unknown argument $1" >&2; exit 2 ;;
    esac
done

LOG_FILE=""
if [ -n "$WORK_DIR" ]; then
    LOG_FILE="$WORK_DIR/session.log"
fi

# --- redaction + logging (no credentials in logs, ever) ---
redact_stream() {
    # Fixed-string + anchored patterns only; untrusted text is data here.
    sed -e 's/ghp_[A-Za-z0-9_]*/[REDACTED]/g' \
        -e 's/github_pat_[A-Za-z0-9_]*/[REDACTED]/g' \
        -e 's/ghu_[A-Za-z0-9_]*/[REDACTED]/g' \
        -e 's/ghr_[A-Za-z0-9_]*/[REDACTED]/g' \
        -e 's/[Bb]earer [A-Za-z0-9_.~+/-]*/Bearer [REDACTED]/g' \
        -e 's/jitconfig[^ "]*\\"/jitconfig [REDACTED]"/g'
}

log() {
    msg="run-session: $1"
    echo "$msg"
    if [ -n "$LOG_FILE" ]; then
        printf '%s\n' "$msg" | redact_stream >>"$LOG_FILE" 2>/dev/null || true
    fi
}

fail() {
    log "FATAL: $1"
    return 1
}

secret_in_text() {
    # Fixed-string grep: glob chars in secrets cannot false-negative.
    text="$1"
    case "$text" in
        *ghp_*|*github_pat_*|*ghu_*|*ghr_*|*BEGIN*PRIVATE*KEY*)
            return 0 ;;
    esac
    if [ -n "${JIT_SECRET_VALUE:-}" ]; then
        if printf '%s' "$text" | grep -F -q -- "$JIT_SECRET_VALUE" 2>/dev/null; then
            return 0
        fi
    fi
    return 1
}

journal_append() {
    # Owned-resource journal: VM name, run/attempt, runner id — NEVER
    # credentials. Refuses to record secret-bearing lines (fail-closed).
    event="$1"
    detail="${2:-}"
    if secret_in_text "$event $detail"; then
        log "journal refused secret-bearing entry (event=$event)"
        return 1
    fi
    ts="$(date -u '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date)"
    printf '%s %s %s\n' "$ts" "$event" "$detail" >>"$JOURNAL"
}

# --- path safety (no traversal, no symlink escape, no option injection) ---
unsafe_path() {
    p="$1"
    case "$p" in
        ""|-*) return 0 ;;
    esac
    case "$p" in
        /*) ;;
        *) return 0 ;;
    esac
    case "$p" in
        *../*|*/..|*/../*) return 0 ;;
    esac
    # Reject symlinks along existing prefixes (fixed paths, bounded copies).
    cur="$p"
    while [ "$cur" != "/" ] && [ -n "$cur" ]; do
        if [ -L "$cur" ]; then
            return 0
        fi
        if [ -e "$cur" ]; then
            cur="$(dirname "$cur")"
        else
            cur="$(dirname "$cur")"
        fi
        case "$cur" in
            /*) ;;
            *) break ;;
        esac
    done
    return 1
}

# --- lock (atomic, exactly one session) ---
LOCK_HELD=0
acquire_lock() {
    lock_path="$LOCK_DIR/session.lock"
    if unsafe_path "$lock_path"; then
        fail "unsafe lock path"
        return 1
    fi
    if mkdir "$lock_path" 2>/dev/null; then
        LOCK_HELD=1
        printf '%s' "$$" >"$lock_path/pid" 2>/dev/null || true
        journal_append "lock-acquired" "label=$LABEL run=$RUN_ID" || return 1
        log "phase: lock acquired"
        return 0
    fi
    fail "another session holds the lock — exactly-one-job refusal"
    return 1
}

release_lock() {
    if [ "$LOCK_HELD" = "1" ]; then
        rm -rf "$LOCK_DIR/session.lock" 2>/dev/null || true
        LOCK_HELD=0
    fi
}

# --- teardown + reconcile (idempotent, owned resources only) ---
VM_NAME=""
RUNNER_NAME=""
CLEANUP_FAILED=0

owned_vm_path() {
    printf '%s' "$WORK_DIR/vm-$VM_NAME"
}

teardown() {
    # Idempotent: safe to rerun; only touches the owned VM name, owned work
    # dir, and owned runner registration. Verifies absence afterwards.
    log "phase: teardown"
    if [ -n "$VM_NAME" ]; then
        "$TART" stop "$VM_NAME" >/dev/null 2>&1 || true
        if ! "$TART" delete "$VM_NAME" >/dev/null 2>&1; then
            CLEANUP_FAILED=1
            log "teardown: VM delete failed for owned $VM_NAME"
        fi
        rm -rf "$(owned_vm_path)" 2>/dev/null || CLEANUP_FAILED=1
        if "$TART" list 2>/dev/null | grep -F -q -- "$VM_NAME"; then
            CLEANUP_FAILED=1
            log "teardown: owned VM still listed after delete"
        fi
    fi
    if [ -n "$RUNNER_NAME" ]; then
        if ! "$GH_BIN" runner-delete "$RUNNER_NAME" >/dev/null 2>&1; then
            # Deletion best-effort: verify registration is actually gone.
            if "$GH_BIN" runner-get "$RUNNER_NAME" >/dev/null 2>&1; then
                CLEANUP_FAILED=1
                log "teardown: stale runner registration remains for $RUNNER_NAME"
            fi
        fi
    fi
    # JIT material is shredded at runner start AND here (belt and suspenders).
    rm -f "$WORK_DIR/jitconfig.enc" 2>/dev/null || true
    if [ "$CLEANUP_FAILED" = "1" ]; then
        journal_append "cleanup-failed" "label=$LABEL run=$RUN_ID" || true
        : >"$WORK_DIR/CLEANUP_FAILED" 2>/dev/null || true
        log "HARD REFUSAL: cleanup failed — new work refused until reconciled"
        return 1
    fi
    journal_append "teardown-ok" "label=$LABEL run=$RUN_ID" || true
    log "phase: teardown complete"
    return 0
}

on_signal() {
    log "signal $1 received — tearing down owned session"
    teardown >/dev/null 2>&1 || true
    release_lock
    exit 143
}

reconcile() {
    # Next-start reconciliation after kill/reboot: replay the journal, clean
    # owned leftovers, verify absence, refuse new work while any remain.
    log "phase: reconcile"
    if [ -f "$WORK_DIR/CLEANUP_FAILED" ]; then
        log "reconcile: prior cleanup failure marker present"
    fi
    # Derive owned names from the journal (last lock-acquired line), never
    # from untrusted input: journal lines are `ts event detail`.
    last_vm=""
    last_runner=""
    if [ -f "$JOURNAL" ]; then
        last_vm="$(grep -F 'vm-created ' "$JOURNAL" 2>/dev/null | tail -n1 | awk '{print $NF}' || true)"
        last_runner="$(grep -F 'runner-started ' "$JOURNAL" 2>/dev/null | tail -n1 | awk '{print $NF}' || true)"
    fi
    [ -n "$last_vm" ] || last_vm="$VM_NAME"
    [ -n "$last_runner" ] || last_runner="$RUNNER_NAME"
    if [ -n "$last_vm" ]; then
        VM_NAME="$last_vm"
        "$TART" stop "$VM_NAME" >/dev/null 2>&1 || true
        "$TART" delete "$VM_NAME" >/dev/null 2>&1 || true
        rm -rf "$WORK_DIR/vm-$VM_NAME" 2>/dev/null || true
        if "$TART" list 2>/dev/null | grep -F -q -- "$VM_NAME"; then
            log "reconcile: owned VM $VM_NAME still present — refusing new work"
            return 1
        fi
    fi
    if [ -n "$last_runner" ]; then
        "$GH_BIN" runner-delete "$last_runner" >/dev/null 2>&1 || true
        if "$GH_BIN" runner-get "$last_runner" >/dev/null 2>&1; then
            log "reconcile: stale registration $last_runner remains — refusing new work"
            return 1
        fi
    fi
    rm -f "$WORK_DIR/CLEANUP_FAILED" "$WORK_DIR/jitconfig.enc" 2>/dev/null || true
    # A stale lock from a dead holder is removed only after owned leftovers
    # are verified gone; a live holder keeps it (kill -0 check).
    if [ -d "$LOCK_DIR/session.lock" ]; then
        holder="$(cat "$LOCK_DIR/session.lock/pid" 2>/dev/null || true)"
        if [ -n "$holder" ] && kill -0 "$holder" 2>/dev/null; then
            log "reconcile: lock held by live pid $holder — refusing new work"
            return 1
        fi
        rm -rf "$LOCK_DIR/session.lock" 2>/dev/null || true
    fi
    journal_append "reconcile-ok" "workdir=$WORK_DIR" || return 1
    log "phase: reconcile complete — session may proceed"
    return 0
}

# --- unresolved prior run (journal replay before new work) ---
check_no_unresolved() {
    # Refuses new work when the journal ends with a vm-created entry that
    # has no later teardown-ok/reconcile-ok AND owned leftovers still
    # exist. A crashed session whose leftovers are already gone only warns.
    [ -f "$JOURNAL" ] || return 0
    last_vm_line="$(grep -n -F 'vm-created ' "$JOURNAL" 2>/dev/null | tail -n1 || true)"
    [ -n "$last_vm_line" ] || return 0
    last_done_line="$(grep -n -E 'teardown-ok|reconcile-ok' "$JOURNAL" 2>/dev/null | tail -n1 || true)"
    last_vm_n="${last_vm_line%%:*}"
    if [ -n "$last_done_line" ]; then
        last_done_n="${last_done_line%%:*}"
        case "$last_vm_n$last_done_n" in
            *[!0-9]*) fail "unreadable journal line numbers — refusing"; return 1 ;;
        esac
        if [ "$last_done_n" -gt "$last_vm_n" ]; then
            return 0
        fi
    fi
    old_vm="$(printf '%s' "$last_vm_line" | awk '{print $NF}' || true)"
    case "$old_vm" in
        ""|*[!A-Za-z0-9-]*) fail "unreadable journal VM entry — refusing"; return 1 ;;
    esac
    if "$TART" list 2>/dev/null | grep -F -q -- "$old_vm"; then
        fail "unresolved prior run ($old_vm still registered) — reconcile first"
        return 1
    fi
    if [ -e "$WORK_DIR/vm-$old_vm" ]; then
        fail "unresolved prior run (owned leftovers for $old_vm) — reconcile first"
        return 1
    fi
    log "warning: journal mentions $old_vm but no leftovers found — proceeding"
    return 0
}

# --- bounded waits ---
now_s() {
    date '+%s'
}

wait_until_ready() {
    # wait_until_ready <deadline_s> <description> <command...>
    deadline="$1"
    desc="$2"
    shift 2
    end=$(( $(now_s) + deadline ))
    while [ "$(now_s)" -lt "$end" ]; do
        if "$@" >/dev/null 2>&1; then
            return 0
        fi
        sleep 2
    done
    return 1
}

check_disk() {
    free_kb=""
    if [ -n "${FAKE_FREE_KB:-}" ]; then
        free_kb="$FAKE_FREE_KB"
    else
        free_kb="$(df -k "$WORK_DIR" 2>/dev/null | awk 'NR==2 {print $4}' || true)"
    fi
    case "$free_kb" in
        ''|*[!0-9]*) fail "cannot determine free space — refusing"; return 1 ;;
    esac
    need_kb=$(( RESERVE_GB * 1024 * 1024 ))
    if [ "$free_kb" -lt "$need_kb" ]; then
        fail "low disk: ${free_kb}KiB free < ${RESERVE_GB}GiB reserve — refusing"
        return 1
    fi
    log "phase: disk ok (${free_kb}KiB free)"
    return 0
}

check_base() {
    # Base-mutation refusal: the stopped golden base must carry its expected
    # marker and no DIRTY flag. A job-used clone is never promoted to base.
    [ -n "$BASE_DIR" ] || { fail "BASE_DIR unset — refusing without a validated base"; return 1; }
    if unsafe_path "$BASE_DIR"; then
        fail "unsafe base path"
        return 1
    fi
    [ -e "$BASE_DIR/BASE_OK" ] || { fail "base marker missing — refusing"; return 1; }
    if [ -L "$BASE_DIR/BASE_OK" ]; then
        fail "base marker is a symlink — refusing"
        return 1
    fi
    if [ -n "${EXPECTED_BASE_DIGEST:-}" ]; then
        got="$(cat "$BASE_DIR/BASE_OK" 2>/dev/null || true)"
        [ "$got" = "$EXPECTED_BASE_DIGEST" ] || { fail "base digest drift — refusing"; return 1; }
    fi
    if [ -e "$BASE_DIR/DIRTY" ]; then
        fail "base DIRTY flag present — refusing (a job clone may have touched the base)"
        return 1
    fi
    log "phase: base clean"
    return 0
}

run_canary() {
    # Credential-free isolation preflight: runs BEFORE any JIT request.
    # Failure (or unknown policy) blocks registration — never NAT fallback.
    log "phase: isolation canary"
    if [ -n "$CANARY_BIN" ]; then
        if "$CANARY_BIN" "$VM_NAME" >/dev/null 2>&1; then
            log "canary: host/LAN rejection proven, public traffic ok"
            return 0
        fi
        fail "isolation canary FAILED — refusing registration (no NAT fallback)"
        return 1
    fi
    # Built-in default: probe blocked host/LAN canaries via the owned SSH
    # channel without credentials; any rejection failure blocks the session.
    if "$SSH" -o BatchMode=yes -o ConnectTimeout=5 "guest@$VM_NAME" \
            'sh /opt/lifio-pilot/canary.sh' >/dev/null 2>&1; then
        log "canary: host/LAN rejection proven, public traffic ok"
        return 0
    fi
    fail "isolation canary FAILED — refusing registration (no NAT fallback)"
    return 1
}

request_jit() {
    # Repository JIT config for the private pilot repo only, with a unique
    # runner name and verified group/labels. Written once to a 0600 file,
    # never logged, never journaled, shredded after runner start.
    log "phase: JIT request"
    RUNNER_NAME="lifio-pilot-$RUN_ID-$ATTEMPT"
    jit_file="$WORK_DIR/jitconfig.enc"
    : >"$jit_file" 2>/dev/null || { fail "cannot create JIT file"; return 1; }
    chmod 600 "$jit_file" 2>/dev/null || true
    if [ -n "$JIT_REQUEST" ]; then
        if ! "$JIT_REQUEST" "$RUNNER_NAME" >"$jit_file" 2>/dev/null; then
            rm -f "$jit_file" 2>/dev/null || true
            fail "JIT request failed"
            return 1
        fi
    else
        if ! "$GH_BIN" jit-request "$RUNNER_NAME" >"$jit_file" 2>/dev/null; then
            rm -f "$jit_file" 2>/dev/null || true
            fail "JIT request failed"
            return 1
        fi
    fi
    [ -s "$jit_file" ] || { rm -f "$jit_file" 2>/dev/null || true; fail "empty JIT config"; return 1; }
    # Capture the secret value ONLY for redaction/journal-refusal checks —
    # it is never echoed, logged, or journaled.
    JIT_SECRET_VALUE="$(cat "$jit_file" 2>/dev/null || true)"
    journal_append "jit-issued" "runner=$RUNNER_NAME" || return 1
    log "JIT config issued for $RUNNER_NAME (material never logged)"
    return 0
}

start_runner() {
    log "phase: runner start"
    # The guest receives the JIT config over the private bootstrap channel
    # and executes `run.sh --jitconfig ...` exactly once (one-job semantics).
    if ! "$SSH" -o BatchMode=yes "guest@$VM_NAME" \
            'sh /opt/lifio-pilot/start-runner.sh' >/dev/null 2>&1; then
        fail "runner start failed over bootstrap channel"
        return 1
    fi
    rm -f "$WORK_DIR/jitconfig.enc" 2>/dev/null || true
    journal_append "runner-started" "$RUNNER_NAME" || return 1
    return 0
}

read_assignment() {
    # Prints the currently assigned run id, or nothing when unassigned.
    if [ -n "$ASSIGNMENT_FILE" ] && [ -f "$ASSIGNMENT_FILE" ]; then
        cat "$ASSIGNMENT_FILE" 2>/dev/null || true
        return 0
    fi
    if [ -n "${FAKE_ASSIGN_ID:-}" ]; then
        printf '%s' "$FAKE_ASSIGN_ID"
        return 0
    fi
    "$GH_BIN" job-assignment "$RUNNER_NAME" 2>/dev/null || true
}

monitor() {
    log "phase: monitor"
    idle_end=$(( $(now_s) + IDLE_TIMEOUT_SECS ))
    session_end=$(( $(now_s) + SESSION_TIMEOUT_SECS ))
    assigned=0
    while [ "$(now_s)" -lt "$session_end" ]; do
        current="$(read_assignment)"
        if [ -n "$current" ]; then
            if [ "$current" != "$RUN_ID" ]; then
                fail "unexpected assignment '$current' (want run $RUN_ID) — refusing"
                return 1
            fi
            assigned=1
            break
        fi
        if [ "$(now_s)" -ge "$idle_end" ]; then
            fail "idle assignment deadline exceeded (${IDLE_TIMEOUT_SECS}s) — no job picked up"
            return 1
        fi
        sleep 2
    done
    [ "$assigned" = "1" ] || { fail "session deadline exceeded before assignment"; return 1; }
    journal_append "job-assigned" "run=$RUN_ID runner=$RUNNER_NAME" || return 1
    log "job assigned for run $RUN_ID — waiting for completion"
    while [ "$(now_s)" -lt "$session_end" ]; do
        status="$("$GH_BIN" job-status "$RUN_ID" 2>/dev/null || true)"
        case "$status" in
            success|completed)
                journal_append "job-done" "run=$RUN_ID status=$status" || return 1
                log "job completed: $status"
                return 0
                ;;
            failure|cancelled|timed_out)
                journal_append "job-done" "run=$RUN_ID status=$status" || return 1
                log "job ended: $status"
                return 1
                ;;
        esac
        sleep 5
    done
    fail "session deadline exceeded while job running"
    return 1
}

main_session() {
    [ -n "$RUN_ID" ] || { fail "missing --run-id"; return 1; }
    [ -n "$LABEL" ] || { fail "missing --label"; return 1; }
    [ -n "$LOCK_DIR" ] || { fail "missing --lock-dir"; return 1; }
    [ -n "$JOURNAL" ] || { fail "missing --journal"; return 1; }
    [ -n "$WORK_DIR" ] || { fail "missing --work-dir"; return 1; }
    [ -n "$BASE_IMAGE" ] || { fail "missing --base"; return 1; }
    for p in "$LOCK_DIR" "$WORK_DIR"; do
        if unsafe_path "$p"; then
            fail "unsafe path: $p"
            return 1
        fi
    done
    if unsafe_path "$JOURNAL"; then
        fail "unsafe journal path"
        return 1
    fi
    mkdir -p "$LOCK_DIR" "$WORK_DIR" 2>/dev/null || { fail "cannot create lock/work dirs"; return 1; }
    : >"$LOG_FILE" 2>/dev/null || true
    if [ -f "$WORK_DIR/CLEANUP_FAILED" ]; then
        fail "prior cleanup failure marker present — reconcile before new work"
        return 1
    fi

    # 1. Trusted run-metadata validation (hosted preflight, trusted revision).
    log "phase: validate"
    if ! sh "$PREFLIGHT" --sha "$SHA" --label "$LABEL" --repo "$REPO" \
            --actor "$ACTOR" --control-rev "$CONTROL_REV"; then
        fail "run-metadata validation rejected"
        return 1
    fi

    # 2. Single-run lock + journal; refuse unresolved prior runs.
    if ! acquire_lock; then
        return 1
    fi
    trap 'on_signal TERM' TERM
    trap 'on_signal INT' INT
    trap 'on_signal HUP' HUP

    # Refuse when a prior owned session never resolved (kill/reboot residue).
    if ! check_no_unresolved; then
        release_lock
        return 1
    fi

    # 3. Free space, base cleanliness, stopped-base clone, bounded boot.
    if ! check_disk; then
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi
    if ! check_base; then
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi
    VM_NAME="lifio-pilot-$RUN_ID"
    log "phase: clone"
    if ! "$TART" clone "$BASE_IMAGE" "$VM_NAME" >/dev/null 2>&1; then
        fail "clone failed"
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi
    mkdir -p "$(owned_vm_path)" 2>/dev/null || true
    journal_append "vm-created" "$VM_NAME" || { teardown >/dev/null 2>&1 || true; release_lock; return 1; }
    log "phase: boot"
    if ! "$TART" run "$VM_NAME" >/dev/null 2>&1; then
        fail "boot failed"
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi
    if ! wait_until_ready "$BOOT_TIMEOUT_SECS" "ssh" "$SSH" -o BatchMode=yes \
            -o ConnectTimeout=5 "guest@$VM_NAME" true; then
        fail "SSH readiness deadline exceeded (${BOOT_TIMEOUT_SECS}s)"
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi

    # 4. Isolation canary BEFORE any credential exists, then JIT + start.
    if ! run_canary; then
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi
    if ! request_jit; then
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi
    if ! start_runner; then
        teardown >/dev/null 2>&1 || true
        release_lock
        return 1
    fi

    # 5. Monitor, then idempotent teardown; release the lock last.
    rc=0
    monitor || rc=1
    if ! teardown; then
        rc=1
    fi
    release_lock
    if [ "$rc" = "0" ]; then
        log "session complete"
    else
        log "session ended with failures"
    fi
    return "$rc"
}

if [ "$RECONCILE" = "1" ]; then
    [ -n "$LOCK_DIR" ] || { echo "run-session: --reconcile needs --lock-dir" >&2; exit 2; }
    [ -n "$JOURNAL" ] || { echo "run-session: --reconcile needs --journal" >&2; exit 2; }
    [ -n "$WORK_DIR" ] || { echo "run-session: --reconcile needs --work-dir" >&2; exit 2; }
    : >"$LOG_FILE" 2>/dev/null || true
    reconcile
    exit "$?"
fi

main_session
exit "$?"
