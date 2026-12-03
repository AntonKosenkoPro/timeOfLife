#!/usr/bin/env python3
"""Record Debug provenance for result reuse (speed-up-pr-checks).

Runs at the end of the `lint-build-test` lane (macOS). Writes
`debug-provenance.json`: the tested merge identity, input snapshot + policy
hashes (via ios_debug_reuse), and the observed environment (Xcode, resolved
simulator runtime, runner image). Best-effort: prints a warning and exits 0
when the environment cannot be fully observed — a missing record only means
future follow-ups fail open to `run`, never a silent skip.

Usage: python3 .github/scripts/record_provenance.py --sim-name NAME --out PATH
"""

import argparse
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ios_debug_reuse import (  # noqa: E402
    policy_hash_for_snap,
    snapshot_from_ls_tree,
    snapshot_hash,
)


def sh(*cmd):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    except Exception:
        return ""
    if p.returncode != 0:
        return ""
    return p.stdout


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sim-name", default="")
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    ls_tree = sh("git", "ls-tree", "-r", "HEAD").splitlines()
    try:
        snap = snapshot_from_ls_tree(ls_tree)
    except ValueError as exc:
        print("::warning::provenance snapshot failed: %s" % exc)
        snap = {}
    merge_sha = sh("git", "rev-parse", "HEAD").strip() or None
    base_sha = sh("git", "rev-parse", "HEAD^1").strip() or None
    head_sha = sh("git", "rev-parse", "HEAD^2").strip() or None

    xcode = ""
    for line in sh("xcodebuild", "-version").splitlines():
        line = line.strip()
        if line.startswith("Xcode"):
            xcode = line
            break
    sim_runtime, runtimes = "", []
    try:
        devices = json.loads(sh("xcrun", "simctl", "list", "devices", "-j")
                             or "{}").get("devices", {})
        for runtime, devs in devices.items():
            runtimes.append(runtime)
            for d in devs:
                if d.get("name") == args.sim_name and d.get("isAvailable"):
                    sim_runtime = runtime
                    break
            if sim_runtime:
                break
    except (ValueError, AttributeError):
        pass

    record = {
        "version": 1,
        "merge_sha": merge_sha,
        "base_sha": base_sha,
        "head_sha": head_sha,
        "snapshot_hash": snapshot_hash(snap) if snap else None,
        "policy_hash": policy_hash_for_snap(snap) if snap else None,
        "env": {
            "xcode": xcode or None,
            "sim_runtime": sim_runtime or None,
            "sim_name": args.sim_name or None,
            "image_version": os.environ.get("ImageVersion"),
            "image_os": os.environ.get("ImageOS"),
            "runner_name": os.environ.get("RUNNER_NAME"),
        },
    }
    with open(args.out, "w") as fh:
        json.dump(record, fh, indent=1, sort_keys=True)
        fh.write("\n")
    print("provenance: merge=%s snapshot=%s policy=%s env=%s" % (
        merge_sha, record["snapshot_hash"], record["policy_hash"],
        json.dumps(record["env"], sort_keys=True)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
