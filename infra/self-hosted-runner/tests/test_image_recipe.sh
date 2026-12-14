#!/bin/sh
# Tests for the self-hosted-runner image recipe + preparation driver
# (change self-hosted-ios-runner, tasks 2.1/2.2).
#
# Usage: sh infra/self-hosted-runner/tests/test_image_recipe.sh
# Exit 0 when every case behaves; nonzero otherwise. POSIX sh only, no
# dependencies: python3 is used for the lock check only when available,
# otherwise that case skips gracefully. Nothing here performs live work:
# all runs are dry-run or fail-closed, plus a fake-disk fixture.
set -u

DIR="$(cd "$(dirname "$0")" && pwd)"
RUNNER_DIR="$(cd "$DIR/.." && pwd)"
REPO_ROOT="$(cd "$RUNNER_DIR/../.." && pwd)"
RECIPE="$RUNNER_DIR/image-recipe.sh"
PREP="$RUNNER_DIR/prepare-image.sh"
SCHEMA="$RUNNER_DIR/lock.schema.json"
EXAMPLE="$RUNNER_DIR/lock.example.json"
FAILURES=0

pass() { echo "ok - $1"; }
fail() { echo "NOT OK - $1"; FAILURES=$((FAILURES + 1)); }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM
FAKE_IPSW="$TMP/fake.ipsw"
FAKE_XCODE="$TMP/fake.xip"
: >"$FAKE_IPSW"
: >"$FAKE_XCODE"
OUT="$TMP/out.txt"

echo "# scripts and lock files present"
for f in "$RECIPE" "$PREP" "$SCHEMA" "$EXAMPLE"; do
  if [ -f "$f" ]; then pass "$f exists"; else fail "$f missing"; fi
done
for f in "$RECIPE" "$PREP"; do
  if sh -n "$f"; then pass "$f parses"; else fail "$f syntax error"; fi
done

echo "# missing owner inputs fail closed"
if sh "$RECIPE" >"$OUT" 2>&1; then
  fail "no-arg recipe run unexpectedly succeeded"
else
  pass "no-arg recipe run fails closed"
fi
if sh "$RECIPE" --ipsw "$FAKE_IPSW" >"$OUT" 2>&1; then
  fail "recipe without --xcode-archive unexpectedly succeeded"
else
  pass "recipe without --xcode-archive fails closed"
fi
if sh "$RECIPE" --ipsw "$FAKE_IPSW" --xcode-archive /nonexistent/file.xip >"$OUT" 2>&1; then
  fail "recipe with unreadable Xcode archive unexpectedly succeeded"
else
  pass "recipe with unreadable Xcode archive fails closed"
fi
if sh "$PREP" --tart-home "$TMP/h" >"$OUT" 2>&1; then
  fail "prepare without --base-name unexpectedly succeeded"
else
  pass "prepare without --base-name fails closed"
fi
if sh "$PREP" --base-name '../escape' --tart-home "$TMP/h" >"$OUT" 2>&1; then
  fail "prepare with unsafe base name unexpectedly succeeded"
else
  pass "prepare with unsafe base name fails closed"
fi

echo "# pin/digest drift fails loudly (positive control + drifted values)"
XCODEGEN_PIN="$(grep -m1 '^XCODEGEN_PIN="' "$REPO_ROOT/ios/TimeOfLife/ci_scripts/ci_post_clone.sh" | cut -d'"' -f2)"
SWIFTLINT_PIN="$(grep -m1 '^SWIFTLINT_PIN="' "$REPO_ROOT/ios/TimeOfLife/ci_scripts/ci_pre_xcodebuild.sh" | cut -d'"' -f2)"
TART_HOME_DRY="$TMP/tart-home"
# NOTE: TMPDIR here is smaller than the 40 GiB pilot reserve, so positive
# dry-run cases use the fake-disk hook (fake mode); the reserve logic
# itself is covered by the low-disk fixture below.
export LIFIO_FAKE_AVAILABLE_KB=83886080
if sh "$RECIPE" --ipsw "$FAKE_IPSW" --xcode-archive "$FAKE_XCODE" \
  --tart-home "$TART_HOME_DRY" \
  --expect-xcodegen "$XCODEGEN_PIN" --expect-swiftlint "$SWIFTLINT_PIN" >"$OUT" 2>&1; then
  pass "dry-run with matching pins succeeds"
else
  fail "dry-run with matching pins failed"; cat "$OUT"
fi
if sh "$RECIPE" --ipsw "$FAKE_IPSW" --xcode-archive "$FAKE_XCODE" \
  --tart-home "$TART_HOME_DRY" --expect-xcodegen "${XCODEGEN_PIN}-drift" >"$OUT" 2>&1; then
  fail "drifted xcodegen pin unexpectedly succeeded"
elif grep -q "drift" "$OUT"; then
  pass "drifted xcodegen pin fails loudly"
else
  fail "drifted xcodegen pin failed silently"
fi
if sh "$RECIPE" --ipsw "$FAKE_IPSW" --xcode-archive "$FAKE_XCODE" \
  --tart-home "$TART_HOME_DRY" --expect-pillow "0.0.0" >"$OUT" 2>&1; then
  fail "drifted Pillow pin unexpectedly succeeded"
elif grep -q "drift" "$OUT"; then
  pass "drifted Pillow pin fails loudly"
else
  fail "drifted Pillow pin failed silently"
fi

echo "# dry-run performs zero mutations"
if [ -e "$TART_HOME_DRY" ]; then
  fail "dry-run created $TART_HOME_DRY"
else
  pass "dry-run created nothing under TART_HOME"
fi
if sh "$PREP" --base-name lifio-pilot-r1 --tart-home "$TMP/prep-home" --journal "$TMP/journal.log" >"$OUT" 2>&1; then
  if [ -e "$TMP/prep-home" ] || [ -e "$TMP/journal.log" ]; then
    fail "prepare dry-run mutated the filesystem"
  else
    pass "prepare dry-run mutated nothing"
  fi
else
  fail "prepare dry-run failed"; cat "$OUT"
fi

echo "# execute without owner confirmation fails closed"
# Keep the fake disk so the failure is deterministically the confirm gate.
export LIFIO_FAKE_AVAILABLE_KB=83886080
if PILOT_OWNER_CONFIRM="" sh "$RECIPE" --ipsw "$FAKE_IPSW" --xcode-archive "$FAKE_XCODE" \
  --tart-home "$TMP/tart-exec" --lock-out "$TMP/lock.json" --execute >"$OUT" 2>&1; then
  fail "recipe --execute without confirmation unexpectedly succeeded"
else
  pass "recipe --execute without confirmation fails closed"
fi
if [ -e "$TMP/lock.json" ]; then
  fail "--execute failure still wrote a lock file"
else
  pass "failed --execute wrote no lock file"
fi
if PILOT_OWNER_CONFIRM="" sh "$PREP" --base-name lifio-pilot-r1 --tart-home "$TMP/prep-exec" --execute >"$OUT" 2>&1; then
  fail "prepare --execute without confirmation unexpectedly succeeded"
else
  pass "prepare --execute without confirmation fails closed"
fi

echo "# low-disk fixture fails closed (fake 1 MiB available)"
if LIFIO_FAKE_AVAILABLE_KB=1024 sh "$RECIPE" --ipsw "$FAKE_IPSW" --xcode-archive "$FAKE_XCODE" \
  --tart-home "$TMP/tart-home" >"$OUT" 2>&1; then
  fail "recipe with 1 MiB fake disk unexpectedly succeeded"
elif grep -q "reserve" "$OUT"; then
  pass "recipe refuses over-budget work (reserve)"
else
  fail "recipe low-disk failure is silent"
fi
if LIFIO_FAKE_AVAILABLE_KB=1024 sh "$PREP" --base-name lifio-pilot-r1 --tart-home "$TMP/h" >"$OUT" 2>&1; then
  fail "prepare with 1 MiB fake disk unexpectedly succeeded"
else
  pass "prepare refuses over-budget work (reserve)"
fi

echo "# lock example validates against schema (python3 stdlib, skips if absent)"
if command -v python3 >/dev/null 2>&1; then
  if python3 - "$SCHEMA" "$EXAMPLE" <<'EOF'; then
import json, re, sys
schema = json.load(open(sys.argv[1]))
example = json.load(open(sys.argv[2]))
errors = []
def check(node_schema, node, path):
    if not isinstance(node_schema, dict):
        return
    for req in node_schema.get("required", []):
        if not isinstance(node, dict) or req not in node:
            errors.append("%s: missing required key '%s'" % (path or "<root>", req))
    props = node_schema.get("properties", {})
    if isinstance(node, dict):
        for k, sub in props.items():
            if k in node:
                check(sub, node[k], path + "." + k if path else k)
check(schema, example, "")
def walk(v, path):
    if isinstance(v, dict):
        for k, x in v.items():
            walk(x, path + "." + k)
    elif isinstance(v, list):
        for i, x in enumerate(v):
            walk(x, "%s[%d]" % (path, i))
    elif path.endswith("sha256") or path.endswith("identity"):
        if v is not None and not re.fullmatch(r"[0-9a-fA-F]{64}", str(v)):
            errors.append("%s: must be null or 64-hex" % path)
walk(example, "")
for f in (sys.argv[1], sys.argv[2]):
    raw = open(f).read()
    if re.search(r"(?i)token|secret|password|private\s+key|BEGIN[^\n]*PRIVATE", raw):
        errors.append("%s: contains credential-like material" % f)
if errors:
    print("\n".join(errors))
    sys.exit(1)
print("lock example satisfies schema")
EOF
    pass "lock example validates against schema"
  else
    fail "lock example does not validate against schema"
  fi
else
  echo "SKIP - python3 not available, lock check skipped gracefully"
fi

echo "# $FAILURES failure(s)"
exit "$FAILURES"
