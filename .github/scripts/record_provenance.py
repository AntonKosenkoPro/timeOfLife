#!/usr/bin/env python3
"""Record Debug provenance for result reuse (speed-up-pr-checks).

Runs at the end of the `lint-build-test` lane (macOS). Writes
`debug-provenance.json`: the tested merge identity, input snapshot + policy
hashes (via ios_debug_reuse), and the observed environment (Xcode, resolved
simulator runtime, runner image). Best-effort: prints a warning and exits 0
when the environment cannot be fully observed — a missing record only means
future follow-ups fail open to `run`, never a silent skip.

Usage: python3 .github/scripts/record_provenance.py --sim-name NAME --out PATH
       python3 .github/scripts/record_provenance.py --print-env  # env JSON only
"""

import argparse
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ios_debug_reuse import (  # noqa: E402
    load_policy,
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


def resolve_runtime_name(identifier):
    """Map a simctl runtime identifier to its human-readable runtime name.

    `simctl list devices -j` keys runtimes by identifier
    (e.g. ``com.apple.CoreSimulator.SimRuntime.iOS-18-6``) while humans and
    `simctl list runtimes -j` report the name (e.g. ``iOS 18.6``). Both the
    recorded provenance and the live current-env go through this function,
    so either representation compares equal as long as it is consistent —
    but the resolved name is the stable, readable record. Falls back to the
    identifier when the runtimes list is unavailable or has no match.
    """
    if not identifier:
        return identifier
    try:
        payload = json.loads(
            sh("xcrun", "simctl", "list", "runtimes", "-j") or "{}")
    except ValueError:
        return identifier
    if not isinstance(payload, dict):
        # simctl printed valid JSON of the wrong shape (e.g. `[]`, `null`):
        # not a runtimes map, so nothing can resolve.
        return identifier
    runtimes = payload.get("runtimes") or []
    if not isinstance(runtimes, list):
        return identifier
    for rt in runtimes:
        if isinstance(rt, dict) and rt.get("identifier") == identifier:
            return rt.get("name") or identifier
    return identifier


def observe_env(sim_name=""):
    """Best-effort snapshot of the verification environment (Xcode, simulator).

    Missing tools (e.g. an Ubuntu decision runner with no Xcode/simctl)
    yield None fields; the selector treats that as unverified and fail-opens
    to `run`, never a skip.
    """
    xcode = ""
    for line in sh("xcodebuild", "-version").splitlines():
        line = line.strip()
        if line.startswith("Xcode"):
            xcode = line
            break
    sim_runtime = ""
    detected_name = sim_name
    try:
        devices = json.loads(sh("xcrun", "simctl", "list", "devices", "-j")
                             or "{}").get("devices", {})
        wanted = sim_name
        if not wanted:
            # Live probe without a lane simulator name (the decision job
            # invokes --print-env with no --sim-name): auto-detect the same
            # simulator the lane resolves — first available iPhone in
            # simctl order, mirroring the workflow `sim` step — so the
            # equality keys (xcode, sim_runtime) can verify equal on a
            # macOS runner. No simctl (Ubuntu) leaves the fields None
            # (fail-open: unverified -> run).
            for runtime, devs in devices.items():
                for d in (devs or []):
                    if ("iPhone" in (d.get("name") or "")
                            and d.get("isAvailable")):
                        sim_runtime = runtime
                        wanted = detected_name = d.get("name")
                        break
                if sim_runtime:
                    break
        if wanted and not sim_runtime:
            for runtime, devs in devices.items():
                for d in (devs or []):
                    if d.get("name") == wanted and d.get("isAvailable"):
                        sim_runtime = runtime
                        break
                if sim_runtime:
                    break
    except (ValueError, AttributeError, TypeError):
        pass
    return {
        "xcode": xcode or None,
        "sim_runtime": resolve_runtime_name(sim_runtime) or None,
        "sim_name": detected_name or None,
        "image_version": os.environ.get("ImageVersion"),
        "image_os": os.environ.get("ImageOS"),
        "runner_name": os.environ.get("RUNNER_NAME"),
    }


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--sim-name", default="")
    ap.add_argument("--out", default="",
                    help="provenance file path (not required with --print-env)")
    ap.add_argument("--minimal", action="store_true",
                    help="write only the run-identity binding "
                         "{version, merge_sha, base_sha, head_sha} (per-lane "
                         "lineage for lanes without their own snapshot/policy "
                         "hashes: per-lane-incremental-reuse)")
    ap.add_argument("--print-env", action="store_true",
                    help="print only the observed environment JSON to stdout "
                         "(for --current-env wiring); without --sim-name the "
                         "simulator is auto-detected when available; writes no file")
    args = ap.parse_args(argv)

    env = observe_env(args.sim_name)
    if args.print_env:
        print(json.dumps(env, sort_keys=True))
        return 0
    if not args.out:
        ap.error("--out is required without --print-env")

    if args.minimal:
        if not args.out:
            ap.error("--out is required without --print-env")
        record = {
            "version": 1,
            "merge_sha": sh("git", "rev-parse", "HEAD").strip() or None,
            "base_sha": sh("git", "rev-parse", "HEAD^1").strip() or None,
            "head_sha": sh("git", "rev-parse", "HEAD^2").strip() or None,
        }
        with open(args.out, "w") as fh:
            json.dump(record, fh, indent=1, sort_keys=True)
            fh.write("\n")
        print("provenance(minimal): merge=%s base=%s head=%s" % (
            record["merge_sha"], record["base_sha"], record["head_sha"]))
        return 0

    ls_tree = sh("git", "ls-tree", "-r", "HEAD").splitlines()
    try:
        snap = snapshot_from_ls_tree(ls_tree)
    except ValueError as exc:
        print("::warning::provenance snapshot failed: %s" % exc)
        snap = {}
    merge_sha = sh("git", "rev-parse", "HEAD").strip() or None
    base_sha = sh("git", "rev-parse", "HEAD^1").strip() or None
    head_sha = sh("git", "rev-parse", "HEAD^2").strip() or None

    # Policy paths are the versioned source of truth (design.md): hash the
    # configured list, falling back to the selector defaults when the
    # policy file is unreadable (fail-open: a missing record only means
    # future follow-ups run afresh).
    try:
        policy_paths = load_policy().get("policy_paths")
    except (ValueError, OSError) as exc:
        print("::warning::provenance policy fallback: %s" % exc)
        policy_paths = None

    record = {
        "version": 1,
        "merge_sha": merge_sha,
        "base_sha": base_sha,
        "head_sha": head_sha,
        "snapshot_hash": snapshot_hash(snap) if snap else None,
        "policy_hash": policy_hash_for_snap(snap, policy_paths) if snap else None,
        "env": env,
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
