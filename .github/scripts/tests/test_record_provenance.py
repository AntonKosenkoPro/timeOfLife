#!/usr/bin/env python3
"""Unit tests for record_provenance.py (speed-up-pr-checks review findings).

Runnable directly: `python3 .github/scripts/tests/test_record_provenance.py`
(exit nonzero on failure — same convention as test_ios_debug_reuse.py).
Covers the finding-C fix (runtime identifier -> resolved runtime name) and
the finding-D wiring (--print-env for the live --current-env step).
"""

import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import record_provenance as p  # noqa: E402
import ios_debug_reuse as r  # noqa: E402

PASS, FAIL = 0, 0


def check(name, cond, extra=""):
    global PASS, FAIL
    if cond:
        PASS += 1
        print("ok: %s" % name)
    else:
        FAIL += 1
        print("FAIL: %s %s" % (name, extra))


IDENT = "com.apple.CoreSimulator.SimRuntime.iOS-18-6"
RUNTIMES = {"runtimes": [
    {"identifier": IDENT, "name": "iOS 18.6", "version": "18.6",
     "buildversion": "23G123"},
    {"identifier": "com.apple.CoreSimulator.SimRuntime.iOS-26-0",
     "name": "iOS 26.0", "version": "26.0", "buildversion": "23A123"},
]}
DEVICES = {"devices": {
    IDENT: [{"name": "iPhone 16", "isAvailable": True, "udid": "AAA"}],
    "com.apple.CoreSimulator.SimRuntime.iOS-26-0":
        [{"name": "iPhone 17", "isAvailable": True, "udid": "BBB"}],
}}


def fake_sh(mapping):
    def run(*cmd):
        return mapping.get(" ".join(cmd), "")
    return run


# --- resolve_runtime_name ------------------------------------------------------
real_sh = p.sh
try:
    p.sh = fake_sh({"xcrun simctl list runtimes -j": json.dumps(RUNTIMES)})
    check("identifier resolves to runtime name",
          p.resolve_runtime_name(IDENT) == "iOS 18.6")
    check("unknown identifier falls back to itself",
          p.resolve_runtime_name("com.apple.CoreSimulator.SimRuntime.iOS-99-9")
          == "com.apple.CoreSimulator.SimRuntime.iOS-99-9")
    check("empty identifier passes through", p.resolve_runtime_name("") == "")
    p.sh = fake_sh({})
    check("unavailable runtimes list falls back to identifier",
          p.resolve_runtime_name(IDENT) == IDENT)
    p.sh = fake_sh({"xcrun simctl list runtimes -j": "garbage{"})
    check("malformed runtimes list falls back to identifier",
          p.resolve_runtime_name(IDENT) == IDENT)
    p.sh = fake_sh({"xcrun simctl list runtimes -j": "[]"})
    check("non-dict (list) runtimes payload falls back to identifier",
          p.resolve_runtime_name(IDENT) == IDENT)
    p.sh = fake_sh({"xcrun simctl list runtimes -j": "null"})
    check("null runtimes payload falls back to identifier",
          p.resolve_runtime_name(IDENT) == IDENT)
finally:
    p.sh = real_sh

# --- observe_env ----------------------------------------------------------------
try:
    p.sh = fake_sh({
        "xcodebuild -version": "Xcode 16.4\nBuild version 16F6\n",
        "xcrun simctl list devices -j": json.dumps(DEVICES),
        "xcrun simctl list runtimes -j": json.dumps(RUNTIMES),
    })
    env = p.observe_env("iPhone 16")
    check("observe_env records Xcode + resolved runtime name",
          env["xcode"] == "Xcode 16.4" and env["sim_runtime"] == "iOS 18.6"
          and env["sim_name"] == "iPhone 16", env)
    check("identical observe_env outputs verify equal (finding C)",
          r.env_status(dict(env), dict(env))[0] == "verified-equal")
    drifted = dict(env, sim_runtime="iOS 26.0")
    check("runtime drift verifies as mismatch, not equal",
          r.env_status(env, drifted)[0] == "mismatch")
    p.sh = fake_sh({})  # Ubuntu decision runner: no Xcode/simctl
    bare = p.observe_env()
    check("missing toolchain yields null env fields (fail-open shape)",
          bare["xcode"] is None and bare["sim_runtime"] is None, bare)
    check("null current env is unverified, never equal",
          r.env_status(env, bare)[0] == "unverified")
finally:
    p.sh = real_sh

# --- round-4 finding 4787113940: live probe without --sim-name -------------
# auto-detects the lane simulator so both sides agree -------------------------
try:
    p.sh = fake_sh({
        "xcodebuild -version": "Xcode 16.4\nBuild version 16F6\n",
        "xcrun simctl list devices -j": json.dumps(DEVICES),
        "xcrun simctl list runtimes -j": json.dumps(RUNTIMES),
    })
    lane_env = p.observe_env("iPhone 16")
    probe_env = p.observe_env()
    check("live probe without --sim-name auto-detects the lane simulator",
          probe_env["sim_name"] == "iPhone 16"
          and probe_env["sim_runtime"] == "iOS 18.6", probe_env)
    check("probe and lane record agree (verified-equal once enforced)",
          r.env_status(lane_env, probe_env)[0] == "verified-equal",
          (lane_env, probe_env))
    p.sh = fake_sh({
        "xcodebuild -version": "Xcode 16.4\nBuild version 16F6\n",
        "xcrun simctl list devices -j": json.dumps({"devices": {}}),
        "xcrun simctl list runtimes -j": json.dumps(RUNTIMES),
    })
    empty_probe = p.observe_env()
    check("no available simulator stays null (fail-open, never crash)",
          empty_probe["sim_runtime"] is None
          and empty_probe["sim_name"] is None, empty_probe)
finally:
    p.sh = real_sh

# --- --print-env CLI (finding-D wiring) ------------------------------------------
proc = subprocess.run(
    [sys.executable, os.path.join(HERE, "..", "record_provenance.py"),
     "--print-env"],
    capture_output=True, text=True, timeout=120)
try:
    printed = json.loads(proc.stdout.strip().splitlines()[-1])
except (ValueError, IndexError) as exc:
    printed = None
    print("FAIL: --print-env output unparseable: %r" % (exc,))
    FAIL += 1
if printed is not None:
    check("--print-env exits 0 with single-line env JSON",
          proc.returncode == 0
          and set(("xcode", "sim_runtime")) <= set(printed), printed)

# --- --out still required without --print-env --------------------------------------
try:
    p.main([])
    check("--out required without --print-env", False, "no SystemExit")
except SystemExit as exc:
    check("--out required without --print-env", exc.code == 2, exc.code)

print("---")
print("pass=%d fail=%d" % (PASS, FAIL))
sys.exit(1 if FAIL else 0)
