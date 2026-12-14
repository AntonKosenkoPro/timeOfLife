#!/bin/sh
# Hosted-side input/run-metadata validation for the private pilot workflow.
#
# Design Decision 1: owner-only workflow_dispatch on a trusted control
# revision, fixed Lifio source repository, validated immutable SHA and
# unique session label, read-only job token. This script runs from the
# TRUSTED template revision (hosted preflight step), never from the Lifio
# SHA under test — PR-controlled text must never execute on the host.
#
# Allowlists arrive via environment (never via CLI from untrusted sources):
#   EXPECTED_PILOT_REPO   private pilot repo that owns the run
#                         (default AntonKosenkoPro/lifio-runner-pilot)
#   EXPECTED_SOURCE_REPO  fixed public Lifio repo under test
#                         (default AntonKosenkoPro/timeOfLife)
#   ALLOWED_ACTORS        comma-separated owner login(s); REQUIRED, no default
#   TRUSTED_CONTROL_REV   pinned template revision (40-hex); REQUIRED
# Untrusted run values arrive via CLI: --sha --label --repo --actor
# [--event] --control-rev. They are validated as DATA: exact string
# comparison only, no eval, no interpolation into shell, no pattern match
# against untrusted text (a crafted `*` must not match an allowlist).
#
# Usage:
#   sh preflight.sh --sha <40-hex> --label <label> --repo <repo>
#                   --actor <actor> --control-rev <40-hex> [--event <event>]
# Exit 0 with validated metadata on stdout; nonzero on any rejection.
set -u

SCRIPT_NAME="preflight"
EXPECTED_PILOT_REPO="${EXPECTED_PILOT_REPO:-AntonKosenkoPro/lifio-runner-pilot}"
EXPECTED_SOURCE_REPO="${EXPECTED_SOURCE_REPO:-AntonKosenkoPro/timeOfLife}"
ALLOWED_ACTORS="${ALLOWED_ACTORS:-}"
TRUSTED_CONTROL_REV="${TRUSTED_CONTROL_REV:-}"

fail() {
    echo "$SCRIPT_NAME: REJECTED: $1" >&2
    exit 1
}

SHA=""
LABEL=""
REPO=""
ACTOR=""
EVENT="workflow_dispatch"
CONTROL_REV=""
while [ $# -gt 0 ]; do
    case "$1" in
        --sha) SHA="${2:-}"; shift 2 ;;
        --label) LABEL="${2:-}"; shift 2 ;;
        --repo) REPO="${2:-}"; shift 2 ;;
        --actor) ACTOR="${2:-}"; shift 2 ;;
        --event) EVENT="${2:-}"; shift 2 ;;
        --control-rev) CONTROL_REV="${2:-}"; shift 2 ;;
        --) shift; break ;;
        *) fail "unknown argument (refusing to parse further)" ;;
    esac
done

# Fail-closed allowlist configuration: no broad defaults.
[ -n "$ALLOWED_ACTORS" ] || fail "ALLOWED_ACTORS is unset — refusing without an actor allowlist"
[ -n "$TRUSTED_CONTROL_REV" ] || fail "TRUSTED_CONTROL_REV is unset — refusing without a pinned control revision"
[ -n "$SHA" ] || fail "missing --sha"
[ -n "$LABEL" ] || fail "missing --label"
[ -n "$REPO" ] || fail "missing --repo"
[ -n "$ACTOR" ] || fail "missing --actor"
[ -n "$CONTROL_REV" ] || fail "missing --control-rev"

is_hex40() {
    # Exactly 40 hex chars. Length via ${#}, charset via negated class so a
    # crafted value cannot slip through.
    [ "${#1}" = "40" ] || return 1
    case "$1" in
        *[!0-9a-fA-F]*) return 1 ;;
        *) return 0 ;;
    esac
}

is_hex40 "$SHA" || fail "lifio_sha is not a full 40-hex SHA"
is_hex40 "$TRUSTED_CONTROL_REV" || fail "TRUSTED_CONTROL_REV is not a full 40-hex revision"
is_hex40 "$CONTROL_REV" || fail "control revision is not a full 40-hex revision"

# Session label: 1-64 chars, alphanumerics and hyphens, never leading dash
# (leading dashes become option injection downstream; slashes/dots would
# become path traversal in runner names and work folders).
label_len=${#LABEL}
[ "$label_len" -ge 1 ] && [ "$label_len" -le 64 ] || fail "session_label length must be 1-64"
case "$LABEL" in
    -*|*[!A-Za-z0-9-]*) fail "session_label charset violation (want [A-Za-z0-9-], no leading dash)" ;;
esac

# Exact string comparisons only ([ = ], never `case` against untrusted text,
# never eval). Untrusted values stay quoted data throughout.
[ "$CONTROL_REV" = "$TRUSTED_CONTROL_REV" ] \
    || fail "control revision drift — expected trusted revision, got untrusted value"
[ "$REPO" = "$EXPECTED_PILOT_REPO" ] \
    || fail "unexpected repository — refusing (public-repo scheduling attack boundary)"
[ "$EVENT" = "workflow_dispatch" ] \
    || fail "unexpected event '$EVENT' — manual dispatch only"
[ -n "$EXPECTED_SOURCE_REPO" ] \
    || fail "EXPECTED_SOURCE_REPO is unset — refusing without a fixed source repository"

# Actor allowlist: iterate comma-separated entries with pathname expansion
# disabled and compare with exact string equality — no substring or glob
# matching, so actor `*` or `owner-substring` cannot false-match.
actor_ok=0
old_noglob="$-"
set -f
old_ifs="$IFS"
IFS=","
for entry in $ALLOWED_ACTORS; do
    if [ -n "$entry" ] && [ "$entry" = "$ACTOR" ]; then
        actor_ok=1
        break
    fi
done
IFS="$old_ifs"
case "$old_noglob" in
    *f*) ;;
    *) set +f ;;
esac
[ "$actor_ok" = "1" ] || fail "untrusted actor — refusing"

# Validated values use a restricted charset by construction (hex, label
# rules, exact allowlist matches), so echoing them here is safe. Secrets
# are never accepted, logged, or echoed by this script.
echo "$SCRIPT_NAME: OK sha=$SHA label=$LABEL repo=$REPO actor=$ACTOR control=$CONTROL_REV source=$EXPECTED_SOURCE_REPO"
