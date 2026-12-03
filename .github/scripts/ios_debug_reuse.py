#!/usr/bin/env python3
"""iOS Debug reuse decision helper (OpenSpec change speed-up-pr-checks).

Pure-python, stdlib-only selector logic shared by:
  - the `debug-decision` job in `.github/workflows/ios.yml` (live mode), and
  - `.github/scripts/tests/test_ios_debug_reuse.py` + `replay_270.py` (fixture mode).

Decision contract (see `openspec/changes/speed-up-pr-checks/design.md`
decisions 1-3 and the `pr-check-verification` delta spec):
  - `run`            fresh Debug verification must execute (fail-open default).
  - `not-applicable` the PR has no applicable iOS inputs (Debug lane skipped).
  - `reuse`          REPORT-ONLY: a prior verified success covers these inputs.
                     The lane still executes; the gate records the would-reuse.

An unavailable reuse lookup selects `run`; only an internal selector error
(exit 2: bad arguments, unreadable policy) fails the gate.
"""

import argparse
import datetime
import hashlib
import json
import os
import sys

DECISIONS = ("run", "reuse", "not-applicable")

# Proof expires with the rolling hosted image (design decision 2).
PROOF_TTL_HOURS = 24

# Tree paths that may change without invalidating Debug verification.
# An archive-only OpenSpec update is the eligible case (replay #270).
ALLOWED_DIFF_PREFIXES = ("openspec/",)

# Required successful steps inside a prior Debug lane job. Names must match
# the step `name:` fields in `.github/workflows/ios.yml` (lint-build-test).
REQUIRED_LANE_STEPS = (
    "Install pinned xcodegen + swiftlint",
    "Generate Xcode project",
    "SwiftLint",
    "Release stamp harness",
    "Build and test with warnings as errors",
)

# Files that define HOW Debug verification runs (policy). Any change between
# the prior head and the current head invalidates reuse. Product/build
# configuration (ios/**) is a snapshot input instead: any change outside
# openspec/ already forces `run` via the tree comparison.
POLICY_PATHS = (
    ".github/workflows/ios.yml",
    ".github/scripts/ios_debug_reuse.py",
    ".github/ios-debug-policy.json",
    "ios/TimeOfLife/ci_scripts/",
)


# ---------------------------------------------------------------------------
# Snapshots: deterministic input comparison (design decision 2, task 2.1)
# ---------------------------------------------------------------------------

def snapshot_from_ls_tree(lines):
    """Build {path: (mode, blob_sha)} from `git ls-tree -r HEAD` output."""
    snap = {}
    for line in lines:
        line = line.rstrip("\n")
        if not line:
            continue
        meta, _, path = line.partition("\t")
        parts = meta.split()
        if len(parts) != 3:
            raise ValueError("unparseable ls-tree line: %r" % line)
        mode, kind, sha = parts
        if kind != "blob":
            continue
        snap[path] = (mode, sha)
    return snap


def snapshot_hash(snap):
    """Stable sha256 over sorted path/mode/sha lines (immutable provenance)."""
    h = hashlib.sha256()
    for path in sorted(snap):
        mode, sha = snap[path]
        h.update(("%s %s %s\n" % (path, mode, sha)).encode())
    return h.hexdigest()


def diff_snapshot_paths(old, new):
    """Sorted paths whose (mode, sha) differs (added/removed/modified)."""
    return sorted(p for p in set(old) | set(new) if old.get(p) != new.get(p))


def outside_allowed(paths, allowed=ALLOWED_DIFF_PREFIXES):
    """Paths NOT covered by the allowed prefixes (forces `run`)."""
    return [p for p in paths
            if not any(p == a.rstrip("/") or p.startswith(a) for a in allowed)]


def policy_hash_for_snap(snap):
    """Hash of the policy-defining blobs inside a tree snapshot.

    A policy change (workflow, selector, pins, stamp harness) between the
    prior head and the current head invalidates reuse even when the rest of
    the tree is untouched.
    """
    tracked = {p: snap[p] for p in snap
               if p in POLICY_PATHS or p.startswith("ios/TimeOfLife/ci_scripts/")}
    h = hashlib.sha256()
    for path in sorted(tracked):
        mode, sha = tracked[path]
        h.update(("%s %s %s\n" % (path, mode, sha)).encode())
    return h.hexdigest()


# ---------------------------------------------------------------------------
# Candidate classification (design decision 3, task 2.2)
# ---------------------------------------------------------------------------

def classify_lane(status, conclusion):
    """Map a prior lane job to proof handling.

    success-proof: usable proof iff every other binding check passes.
    skipped:       not proof, keep scanning older runs (non-applicable or a
                   reuse-skip both defer to the original execution; a reuse
                   result can never become new proof).
    blocking:      a newer failed/cancelled run blocks reuse outright.
    unresolved:    a newer in-progress/queued run blocks reuse outright.
    """
    if status in ("in_progress", "queued", "pending", "requested", "waiting"):
        return "unresolved"
    if conclusion is None:
        return "unresolved"
    if conclusion == "success":
        return "success-proof"
    if conclusion == "skipped":
        return "skipped"
    return "blocking"


def required_steps_ok(steps):
    """Every REQUIRED_LANE_STEPS entry completed green (attempt-specific).

    Transitional: pre-consolidation lanes (e.g. #270 runs 525/526) prove the
    legacy pair "Build with warnings as errors" + "Test"; both shapes satisfy
    the combined entry. A future lane missing either shape fails.
    """
    have = {s.get("name"): s.get("conclusion") for s in (steps or [])}
    for name in REQUIRED_LANE_STEPS:
        if name == "Build and test with warnings as errors":
            if have.get(name) == "success":
                continue
            if (have.get("Build with warnings as errors") == "success"
                    and have.get("Test") == "success"):
                continue
            return False
        elif have.get(name) != "success":
            return False
    return True


def parse_time(value):
    """Parse a GitHub ISO-8601 timestamp; None on malformed input."""
    if not value or not isinstance(value, str):
        return None
    try:
        text = value.replace("Z", "+00:00")
        dt = datetime.datetime.fromisoformat(text)
    except ValueError:
        return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=datetime.timezone.utc)
    return dt


def env_status(provenance_env, current_env, strict):
    """Compare recorded vs current verification environment.

    Equality requires the same Xcode build and simulator runtime; the image
    build number is recorded but advisory (the macos-15 pool is heterogeneous:
    runs 525/526 of #270 landed on image builds 20261130.0572.1 vs
    20261123.0558.1 within 67 minutes, so pinning the image build would make
    reuse nearly unreachable while Xcode+simulator define test semantics).
    Missing provenance (historical runs predate the artifact) is unverified:
    advisory in report-only mode, blocking once reuse is enforced.
    """
    if not provenance_env:
        return ("unverified", "no prior environment record (pre-artifact run)")
    if not current_env:
        return ("unverified", "no current environment record")
    for key in ("xcode", "sim_runtime"):
        old, new = provenance_env.get(key), current_env.get(key)
        if not old or not new:
            return ("unverified", "environment record incomplete (%s)" % key)
        if old != new:
            detail = "environment changed (%s: %r -> %r)" % (key, old, new)
            return ("mismatch", detail)
    return ("verified-equal", "xcode=%s sim_runtime=%s image=%s" % (
        provenance_env.get("xcode"), provenance_env.get("sim_runtime"),
        provenance_env.get("image_version", "?")))


def evaluate(current, candidates, now, strict_env=False):
    """Decide run/reuse/not-applicable.

    current: dict with event_name, ios_applicable, fork, repo, pr,
             base_sha, head_sha, policy_hash, changed_outside_allowed (list),
             prior_head_ancestor (per-candidate map run_id -> bool),
             policy_equal (per-candidate map run_id -> bool),
             current_env (dict|None).
    candidates: newest-first list of dicts with run_id, attempt, job_id,
             status, conclusion, reused (bool: lane skipped via prior reuse),
             steps (list), updated_at, head_sha, provenance (dict|None with
             merge_sha/base_sha/head_sha/snapshot_hash/policy_hash/env).
    Returns (decision, reason, evidence).
    """
    if current.get("event_name") != "pull_request":
        return ("run", "push-always-verifies",
                {"note": "push/release verification never consumes PR results"})
    try:
        if int(current.get("run_attempt") or 1) > 1:
            return ("run", "manual-rerun",
                    {"run_attempt": current.get("run_attempt"),
                     "note": "full manual rerun always verifies afresh"})
    except (TypeError, ValueError):
        pass
    if not current.get("ios_applicable", False):
        return ("not-applicable", "no-ios-inputs", {})
    if current.get("fork"):
        return ("run", "fork-head-repo",
                {"note": "fork PRs never reuse same-repo results"})
    if current.get("lookup_failed"):
        return ("run", "lookup-failed",
                {"note": "evidence lookup errored; fail-open to run"})
    if not candidates:
        return ("run", "no-prior-proof", {})

    for cand in candidates:
        run_id = cand.get("run_id")
        key = str(run_id)
        lane = classify_lane(cand.get("status"), cand.get("conclusion"))
        if lane == "unresolved":
            return ("run", "newer-unresolved-run",
                    {"run_id": run_id,
                     "note": "a newer applicable run is still in flight"})
        if lane == "blocking":
            return ("run", "newer-non-success-run",
                    {"run_id": run_id, "conclusion": cand.get("conclusion"),
                     "note": "a newer failed/cancelled run blocks reuse"})
        if lane == "skipped":
            continue  # not proof (non-applicable or reuse-skip); scan older
        if cand.get("reused"):
            continue  # a reuse result can never become new proof; scan older

        # lane == success-proof: bind provenance to this PR/repo/merge/policy.
        prov = cand.get("provenance") or {}
        if prov:
            if (prov.get("head_sha") != cand.get("head_sha")
                    or cand.get("head_sha") is None):
                return ("run", "mismatched-evidence",
                        {"run_id": run_id,
                         "note": "provenance head does not match run head"})
        if not required_steps_ok(cand.get("steps")):
            return ("run", "steps-incomplete",
                    {"run_id": run_id,
                     "note": "prior lane missed a required build/test step"})
        ancestor = (current.get("prior_head_ancestor") or {}).get(key)
        if not ancestor:
            return ("run", "head-lineage",
                    {"run_id": run_id,
                     "note": "prior head is not an ancestor of current head"})
        if not (current.get("policy_equal") or {}).get(key, False):
            return ("run", "policy-change",
                    {"run_id": run_id,
                     "note": "workflow/selector/pins/harness changed"})
        outside = current.get("changed_outside_allowed") or []
        if outside:
            return ("run", "input-change",
                    {"run_id": run_id, "paths": outside[:10],
                     "note": "%d non-openspec path(s) changed" % len(outside)})
        base_ok = True
        if prov.get("base_sha") and current.get("base_sha"):
            base_ok = prov["base_sha"] == current["base_sha"]
        if not base_ok:
            return ("run", "changed-base",
                    {"run_id": run_id, "note": "tested merge base moved"})
        updated = parse_time(cand.get("updated_at"))
        if updated is None or now is None or (now - updated).total_seconds() > PROOF_TTL_HOURS * 3600:
            return ("run", "stale-proof",
                    {"run_id": run_id, "updated_at": cand.get("updated_at"),
                     "note": "proof older than %dh or undated" % PROOF_TTL_HOURS})
        env = env_status(prov.get("env"), current.get("current_env"), strict_env)
        evidence = {"run_id": run_id, "attempt": cand.get("attempt"),
                    "job_id": cand.get("job_id"),
                    "prior_head": cand.get("head_sha"),
                    "provenance_merge": prov.get("merge_sha"),
                    "env_status": env[0], "env_detail": env[1]}
        if env[0] == "mismatch":
            return ("run", "environment-change", evidence)
        if env[0] == "unverified" and strict_env:
            return ("run", "unverified-environment", evidence)
        if env[0] == "unverified":
            evidence["advisory"] = ("report-only: environment not verified; "
                                    "activation requires provenance artifacts")
        return ("reuse", "verified-equivalent-debug", evidence)

    return ("run", "no-prior-proof",
            {"note": "no completed successful lane in range"})


# ---------------------------------------------------------------------------
# CLI (live mode for the workflow; fixture mode for replay/tests)
# ---------------------------------------------------------------------------

def load_json(path):
    with open(path) as fh:
        return json.load(fh)


def main(argv=None):
    ap = argparse.ArgumentParser(description="iOS Debug reuse decision")
    ap.add_argument("--event", required=True)
    ap.add_argument("--ios-applicable", required=True, choices=("true", "false"))
    ap.add_argument("--fork", required=True, choices=("true", "false"))
    ap.add_argument("--repo", default="")
    ap.add_argument("--pr", default="")
    ap.add_argument("--base-sha", default="")
    ap.add_argument("--head-sha", default="")
    ap.add_argument("--policy-hash", default="")
    ap.add_argument("--changed-outside-allowed", default="",
                    help="newline-separated changed paths outside openspec/")
    ap.add_argument("--ancestor-map", default="{}",
                    help="JSON {run_id: bool} prior-head ancestry")
    ap.add_argument("--policy-map", default="{}",
                    help="JSON {run_id: bool} policy equality")
    ap.add_argument("--candidates", default="[]",
                    help="JSON list (live: written by the workflow step)")
    ap.add_argument("--current-env", default="{}")
    ap.add_argument("--strict-env", action="store_true")
    ap.add_argument("--now", default="",
                    help="ISO-8601 now override (fixture replay)")
    ap.add_argument("--run-attempt", default="1")
    ap.add_argument("--lookup-failed", default="false",
                    help="true when an evidence lookup errored (fail-open)")
    args = ap.parse_args(argv)

    try:
        candidates = json.loads(args.candidates)
        ancestor = json.loads(args.ancestor_map)
        policy_map = json.loads(args.policy_map)
        current_env = json.loads(args.current_env or "{}") or None
        now = parse_time(args.now) if args.now else datetime.datetime.now(datetime.timezone.utc)
        if not isinstance(candidates, list):
            raise ValueError("candidates must be a JSON list")
    except ValueError as exc:
        print("ios-debug-reuse: internal error: %s" % exc, file=sys.stderr)
        return 2

    changed = [p for p in args.changed_outside_allowed.split("\n") if p]
    current = {
        "event_name": args.event,
        "run_attempt": args.run_attempt,
        "lookup_failed": args.lookup_failed == "true",
        "ios_applicable": args.ios_applicable == "true",
        "fork": args.fork == "true",
        "repo": args.repo,
        "pr": args.pr,
        "base_sha": args.base_sha or None,
        "head_sha": args.head_sha or None,
        "policy_hash": args.policy_hash or None,
        "changed_outside_allowed": changed,
        "prior_head_ancestor": {str(k): v for k, v in ancestor.items()},
        "policy_equal": {str(k): v for k, v in policy_map.items()},
        "current_env": current_env,
    }
    # run_id keys may be ints in JSON: normalize candidate lookup by str().
    norm_candidates = []
    for cand in candidates:
        cand = dict(cand)
        norm_candidates.append(cand)
    current["prior_head_ancestor"] = {
        str(k): v for k, v in ancestor.items()}
    current["policy_equal"] = {str(k): v for k, v in policy_map.items()}

    decision, reason, evidence = evaluate(current, norm_candidates, now,
                                         strict_env=args.strict_env)
    out_lines = ["decision=%s" % decision, "reason=%s" % reason,
                 "evidence=%s" % json.dumps(evidence, sort_keys=True)]
    out_path = os.environ.get("GITHUB_OUTPUT")
    if out_path:
        with open(out_path, "a") as fh:
            fh.write("\n".join(out_lines) + "\n")
    print("\n".join(out_lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
