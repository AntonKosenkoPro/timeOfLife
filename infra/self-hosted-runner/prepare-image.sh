#!/bin/sh
# prepare-image.sh — bounded preparation driver for the owned pilot image.
#
# Change: self-hosted-ios-runner, tasks 2.1/2.2 (design.md Decision 2).
# Owns exactly one resource: TART_HOME/<base-name>. Idempotent: repeated
# runs with the same base name are no-ops once prepared; a *different*
# ready base is never overwritten (replacement needs validation, task 2.4).
# Dry-run by default; --execute only with PILOT_OWNER_CONFIRM=YES.
#
# Usage:
#   sh prepare-image.sh --base-name lifio-pilot-r1 --tart-home DIR \
#       [--journal FILE] [--reserve-gib N] [--execute]
#
# Journal (default <tart-home>/pilot-journal.log) records every preparation;
# a DIRTY/FAILED tail for the same base refuses new work until reconciled.
set -eu

BASE=""
TART_HOME_ARG=""
JOURNAL_ARG=""
RESERVE_GIB=40
EXECUTE=0

while [ $# -gt 0 ]; do
  case "$1" in
    --base-name) [ $# -ge 2 ] || { echo "error: --base-name needs a value"; exit 2; }; BASE="$2"; shift 2 ;;
    --tart-home) [ $# -ge 2 ] || { echo "error: --tart-home needs a value"; exit 2; }; TART_HOME_ARG="$2"; shift 2 ;;
    --journal) [ $# -ge 2 ] || { echo "error: --journal needs a value"; exit 2; }; JOURNAL_ARG="$2"; shift 2 ;;
    --reserve-gib) [ $# -ge 2 ] || { echo "error: --reserve-gib needs a value"; exit 2; }; RESERVE_GIB="$2"; shift 2 ;;
    --execute) EXECUTE=1; shift ;;
    -h|--help) sed -n '2,/^set -eu$/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "error: unknown argument '$1'"; exit 2 ;;
  esac
done

fail() { echo "error: $1" >&2; exit 1; }
note() { echo "$1"; }

# Owned names only: fixed prefix, no slashes/spaces/dots (no traversal).
case "$BASE" in lifio-pilot-*) ;; *) fail "--base-name must start with 'lifio-pilot-': '${BASE:-empty}'" ;; esac
case "$BASE" in *[!a-z0-9-]*) fail "--base-name allows only [a-z0-9-]: $BASE" ;; esac

if [ -n "$TART_HOME_ARG" ]; then
  TART_HOME="$TART_HOME_ARG"
elif [ -n "${PILOT_TART_HOME:-}" ]; then
  TART_HOME="$PILOT_TART_HOME"
else
  fail "no isolated TART_HOME: pass --tart-home DIR or set PILOT_TART_HOME"
fi
case "$TART_HOME" in /*) ;; *) fail "TART_HOME must be absolute: $TART_HOME" ;; esac
[ "$TART_HOME" != "$HOME/.tart" ] || fail "TART_HOME must not be the shared default ~/.tart (isolation)"

if [ -n "$JOURNAL_ARG" ]; then
  JOURNAL="$JOURNAL_ARG"
else
  JOURNAL="$TART_HOME/pilot-journal.log"
fi
case "$RESERVE_GIB" in ''|*[!0-9]*) fail "--reserve-gib must be a positive integer" ;; esac
[ "$RESERVE_GIB" -gt 0 ] || fail "--reserve-gib must be a positive integer"

# Free-space reserve on the TART_HOME filesystem (fake hook: test-only).
existing_dir_of() {
  d="$1"
  while [ ! -e "$d" ] && [ "$d" != "/" ] && [ "$d" != "." ]; do d="$(dirname "$d")"; done
  printf '%s' "$d"
}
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
  || fail "free-space reserve violated: ${AVAIL_KB}KB available, need ${NEED_KB}KB (${RESERVE_GIB} GiB)"
note "disk: ${AVAIL_KB}KB available, ${NEED_KB}KB reserve OK"

# Journal reconciliation: same-name READY is idempotent; same-name
# DIRTY/FAILED refuses new work; a DIFFERENT ready base is never replaced
# here (replacement validation belongs to task 2.4+).
if [ -f "$JOURNAL" ]; then
  LAST_SELF="$(grep -F " $BASE " "$JOURNAL" 2>/dev/null | tail -n1 || true)"
  if [ -n "$LAST_SELF" ]; then
    case "$LAST_SELF" in
      *" READY "*)
        note "idempotent: $BASE already prepared (journal $JOURNAL) — nothing to do"
        exit 0
        ;;
      *)
        fail "$BASE journal tail is unresolved: $LAST_SELF — reconcile before new work"
        ;;
    esac
  fi
  OTHER_READY="$(grep -F " READY " "$JOURNAL" 2>/dev/null | grep -vF " $BASE " | tail -n1 || true)"
  if [ -n "$OTHER_READY" ]; then
    fail "another base is the working base ($OTHER_READY) — refusing to overwrite before replacement validation"
  fi
fi

if [ "$EXECUTE" = "1" ]; then
  [ "${PILOT_OWNER_CONFIRM:-}" = "YES" ] \
    || fail "--execute requires explicit owner confirmation: PILOT_OWNER_CONFIRM=YES"
  mkdir -p "$TART_HOME"
  STAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '%s %s READY prepared reserve-gib=%s\n' "$STAMP" "$BASE" "$RESERVE_GIB" >>"$JOURNAL"
  tail -n1 "$JOURNAL" | grep -F " $BASE READY " >/dev/null \
    || fail "journal write unverified — refusing to report success on a failed write"
  note "prepared: $TART_HOME for $BASE (journal $JOURNAL)"
  note "owner step: disable automatic pruning for this TART_HOME and record the exact command in the journal"
  exit 0
fi

note "PLAN (dry-run — no changes made):"
note "  1. mkdir -p $TART_HOME (owned resource only)"
note "  2. journal PREPARED $BASE in $JOURNAL"
note "  3. owner step: disable automatic pruning for this TART_HOME"
note "dry-run: checks pass, no changes made (pass --execute with PILOT_OWNER_CONFIRM=YES for real work)"
