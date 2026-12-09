#!/usr/bin/env python3
"""iOS Debug reuse decision helper (OpenSpec change fix-ios-debug-reuse-skip).

Pure-python, stdlib-only selector logic shared by:
  - the `debug-decision` job in `.github/workflows/ios.yml` (live mode), and
  - `.github/scripts/tests/test_ios_debug_reuse.py` + `replay_270.py` (fixture mode).

Decision contract (see `openspec/changes/fix-ios-debug-reuse-skip/design.md`
decisions 1-3 and the `pr-check-verification` delta spec):
  - `run`            fresh Debug verification must execute (fail-open default).
  - `not-applicable` the PR has no applicable iOS inputs (Debug lane skipped).
  - `reuse`          a prior verified success covers these inputs.
                     The lane skips before macOS allocation; the gate records
                     the reused run and attempt.

An unavailable reuse lookup selects `run`; only an internal selector error
(exit 2: bad arguments, unreadable policy) fails the gate.

Selector knobs (proof TTL, snapshot allowlist, required lane steps, policy
paths, environment equality/advisory keys) load live from
`.github/ios-debug-policy.json` via `load_policy()`; tool pins and the
runner class stay owned by the CI scripts (see design.md).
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

# Verification environment: equality requires the same Xcode build and
# simulator runtime; the image build number stays advisory (the macos-15
# pool is heterogeneous — runs 525/526 of #270 landed on image builds
# 20261130.0572.1 vs 20261123.0558.1 within 67 minutes, so pinning the
# image build would make reuse nearly unreachable while Xcode+simulator
# define test semantics). The versioned policy JSON may override both
# lists (see load_policy); these are the defaults it mirrors.
DEFAULT_ENV_EQUALITY_KEYS = ("xcode", "sim_runtime")
DEFAULT_ENV_ADVISORY_KEYS = ("image_version", "runner_name")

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

# Versioned Debug policy: single source of truth for the knobs below.
# Resolved relative to this file so the selector, the workflow and the
# fixture tests all read the same document regardless of cwd.
POLICY_DEFAULT_PATH = os.path.join(
    os.path.dirname(os.path.abspath(__file__)), "..", "ios-debug-policy.json")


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


def outside_allowed(paths, allowed=None):
    """Paths NOT covered by the allowed prefixes (forces `run`).

    `allowed` overrides ALLOWED_DIFF_PREFIXES (the live policy allowlist);
    None keeps the module defaults for fixture/tests use.
    """
    allow = ALLOWED_DIFF_PREFIXES if allowed is None else tuple(allowed)
    return [p for p in paths
            if not any(p == a.rstrip("/") or p.startswith(a) for a in allow)]


def policy_covers(path, policy_paths):
    """True when a tree path is a policy-defining blob (exact or dir prefix).

    A trailing "/" marks a directory prefix (e.g. the stamp harness dir);
    other entries match exactly.
    """
    for entry in policy_paths:
        if entry.endswith("/"):
            if path.startswith(entry):
                return True
        elif path == entry:
            return True
    return False


def policy_hash_for_snap(snap, policy_paths=None):
    """Hash of the policy-defining blobs inside a tree snapshot.

    A policy change (workflow, selector, pins, stamp harness) between the
    prior head and the current head invalidates reuse even when the rest of
    the tree is untouched.
    """
    tracked_paths = POLICY_PATHS if policy_paths is None else tuple(policy_paths)
    tracked = {p: snap[p] for p in snap if policy_covers(p, tracked_paths)}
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


def required_steps_ok(steps, required=None):
    """Every required lane entry completed green (attempt-specific).

    Transitional: pre-consolidation lanes (e.g. #270 runs 525/526) prove the
    legacy pair "Build with warnings as errors" + "Test"; both shapes satisfy
    the combined entry. A future lane missing either shape fails.
    """
    have = {s.get("name"): s.get("conclusion") for s in (steps or [])}
    names = REQUIRED_LANE_STEPS if required is None else tuple(required)
    for name in names:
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


def env_status(provenance_env, current_env, equality_keys=None,
               advisory_keys=None):
    """Compare recorded vs current verification environment.

    Equality requires every key in `equality_keys` (default
    DEFAULT_ENV_EQUALITY_KEYS: Xcode build + simulator runtime); the image
    build number stays advisory (the macos-15 pool is heterogeneous:
    runs 525/526 of #270 landed on image builds 20261130.0572.1 vs
    20261123.0558.1 within 67 minutes, so pinning the image build would make
    reuse nearly unreachable while Xcode+simulator define test semantics).
    Advisory drift (default DEFAULT_ENV_ADVISORY_KEYS) is reported in the
    detail but never blocks reuse. Missing provenance (historical runs
    predate the artifact) is unverified: advisory in report-only mode,
    blocking once reuse is enforced (the caller applies strictness — this
    helper only classifies evidence).
    """
    eq = (tuple(equality_keys) if equality_keys is not None
          else DEFAULT_ENV_EQUALITY_KEYS)
    adv = (tuple(advisory_keys) if advisory_keys is not None
           else DEFAULT_ENV_ADVISORY_KEYS)
    if not provenance_env:
        return ("unverified", "no prior environment record (pre-artifact run)")
    if not current_env:
        return ("unverified", "no current environment record")
    for key in eq:
        old, new = provenance_env.get(key), current_env.get(key)
        if not old or not new:
            return ("unverified", "environment record incomplete (%s)" % key)
        if old != new:
            detail = "environment changed (%s: %r -> %r)" % (key, old, new)
            return ("mismatch", detail)
    detail = "xcode=%s sim_runtime=%s image=%s" % (
        provenance_env.get("xcode"), provenance_env.get("sim_runtime"),
        provenance_env.get("image_version", "?"))
    drift = ["%s: %r -> %r" % (k, provenance_env.get(k), current_env.get(k))
             for k in adv if provenance_env.get(k) != current_env.get(k)]
    if drift:
        detail += "; advisory drift (%s)" % "; ".join(drift)
    return ("verified-equal", detail)


def evaluate(current, candidates, now, strict_env=False, policy=None):
    """Decide run/reuse/not-applicable.

    current: dict with event_name, ios_applicable, fork, repo, pr,
             base_sha, head_sha, policy_hash, changed_outside_allowed (list,
             legacy fallback), changed_map (per-candidate map run_id ->
             outside paths list),
             prior_head_ancestor (per-candidate map run_id -> bool),
             policy_equal (per-candidate map run_id -> bool),
             lane (label recorded into evidence),
             current_env (dict|None).
    candidates: newest-first list of dicts with run_id, attempt, job_id,
             status, conclusion, reused (bool: lane skipped via prior reuse),
             steps (list), updated_at, head_sha, pr (workflow run PR number),
             provenance (dict|None with
             merge_sha/base_sha/head_sha/snapshot_hash/policy_hash/env).
    policy: live selector knobs from load_policy() (proof_ttl_hours,
              required_lane_steps, policy_paths, environment_equality_keys,
              environment_advisory_keys); None keeps module defaults
              (fixtures).
    Returns (decision, reason, evidence); decision is always a DECISIONS member.
    """
    if current.get("event_name") != "pull_request":
        return ("run", "push-always-verifies",
                {"note": "push/release verification never consumes PR results"})
    if not current.get("ios_applicable", False):
        return ("not-applicable", "no-ios-inputs", {})
    try:
        if int(current.get("run_attempt") or 1) > 1:
            return ("run", "manual-rerun",
                    {"run_attempt": current.get("run_attempt"),
                     "note": "full manual rerun always verifies afresh"})
    except (TypeError, ValueError):
        pass
    if current.get("fork"):
        return ("run", "fork-head-repo",
                {"note": "fork PRs never reuse same-repo results"})
    if current.get("lookup_failed"):
        return ("run", "lookup-failed",
                {"note": "evidence lookup errored; fail-open to run"})
    if not candidates:
        return ("run", "no-prior-proof", {})

    pol = policy or {}
    ttl_hours = pol.get("proof_ttl_hours", PROOF_TTL_HOURS)
    required = pol.get("required_lane_steps", REQUIRED_LANE_STEPS)
    equality_keys = pol.get("environment_equality_keys",
                            DEFAULT_ENV_EQUALITY_KEYS)
    advisory_keys = pol.get("environment_advisory_keys",
                            DEFAULT_ENV_ADVISORY_KEYS)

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
        # Proof never crosses PRs: a success on the same branch from another
        # PR (same base, sequential head) must verify afresh. A candidate
        # without a recorded PR fails open to `run`.
        if str(current.get("pr") or "") != str(cand.get("pr") or ""):
            return ("run", "different-pr",
                    {"run_id": run_id,
                     "note": "prior proof is from a different PR (same-PR only)"})
        prov = cand.get("provenance") or {}
        if prov:
            if (prov.get("head_sha") != cand.get("head_sha")
                    or cand.get("head_sha") is None):
                return ("run", "mismatched-evidence",
                        {"run_id": run_id,
                         "note": "provenance head does not match run head"})
        if not required_steps_ok(cand.get("steps"), required):
            return ("run", "steps-incomplete",
                    {"run_id": run_id,
                     "note": "prior lane missed a required build/test step"})
        ancestor = (current.get("prior_head_ancestor") or {}).get(key)
        if not ancestor:
            return ("run", "head-lineage",
                    {"run_id": run_id,
                     "note": "prior head is not an ancestor of current head"})
        policy_map = current.get("policy_equal") or {}
        if key in policy_map:
            policy_ok = bool(policy_map.get(key))
        else:
            # Fallback when the per-candidate map lacks an entry: compare
            # the live --policy-hash (current tree over the
            # policy-configured paths) against the recorded provenance
            # hash. Both empty/None fail closed to a policy change.
            cur_hash = current.get("policy_hash")
            prov_hash = prov.get("policy_hash")
            policy_ok = bool(cur_hash and prov_hash
                             and cur_hash == prov_hash)
        if not policy_ok:
            return ("run", "policy-change",
                    {"run_id": run_id,
                     "note": "workflow/selector/pins/harness changed"})
        changed_map = current.get("changed_map") or {}
        if key in changed_map:
            outside = changed_map.get(key) or []
        else:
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
        if updated is None or now is None or (now - updated).total_seconds() > ttl_hours * 3600:
            return ("run", "stale-proof",
                    {"run_id": run_id, "updated_at": cand.get("updated_at"),
                     "note": "proof older than %s h or undated" % ttl_hours})
        env = env_status(prov.get("env"), current.get("current_env"),
                         equality_keys, advisory_keys)
        evidence = {"lane": current.get("lane", "debug"),
                    "run_id": run_id, "attempt": cand.get("attempt"),
                    "job_id": cand.get("job_id"),
                    "prior_head": cand.get("head_sha"),
                    "provenance_merge": prov.get("merge_sha"),
                    "env_status": env[0], "env_detail": env[1]}
        if env[0] == "mismatch":
            return ("run", "environment-change", evidence)
        if env[0] == "unverified" and strict_env:
            return ("run", "unverified-environment", evidence)
        if env[0] == "unverified":
            evidence["advisory"] = ("environment not verified on Ubuntu verdict "
                                    "runner; honored under 24h TTL")
        return ("reuse", "verified-equivalent-debug", evidence)

    return ("run", "no-prior-proof",
            {"note": "no completed successful lane in range"})


# ---------------------------------------------------------------------------
# CLI (live mode for the workflow; fixture mode for replay/tests)
# ---------------------------------------------------------------------------

def load_json(path):
    with open(path) as fh:
        return json.load(fh)


def default_policy():
    """Selector knobs when no policy file overrides them (mirror the JSON)."""
    return {
        "proof_ttl_hours": PROOF_TTL_HOURS,
        "snapshot_allowlist_prefixes": list(ALLOWED_DIFF_PREFIXES),
        "required_lane_steps": list(REQUIRED_LANE_STEPS),
        "policy_paths": list(POLICY_PATHS),
        "environment_equality_keys": list(DEFAULT_ENV_EQUALITY_KEYS),
        "environment_advisory_keys": list(DEFAULT_ENV_ADVISORY_KEYS),
        "report_only": True,
        "strict_env": False,
    }


def load_policy(path=None):
    """Load selector knobs from the versioned Debug policy JSON.

    `.github/ios-debug-policy.json` is the single source of truth for proof
    TTL, the snapshot allowlist, required lane steps, policy paths, and the
    environment equality/advisory keys; the environment strictness follows
    `environment.enforce_in_report_only`. Tool pins and the runner class
    stay owned by the CI scripts (design.md). Raises ValueError/OSError on
    unreadable or invalid input — the caller fails the gate, since an
    unverified policy cannot produce reusable evidence.
    """
    raw = load_json(path or POLICY_DEFAULT_PATH)
    if not isinstance(raw, dict):
        raise ValueError("policy JSON must be an object")
    policy = default_policy()
    if "proof_ttl_hours" in raw:
        ttl = raw["proof_ttl_hours"]
        if (isinstance(ttl, bool) or not isinstance(ttl, (int, float))
                or ttl <= 0):
            raise ValueError("policy proof_ttl_hours must be a positive number")
        policy["proof_ttl_hours"] = ttl
    for key in ("snapshot_allowlist_prefixes", "required_lane_steps",
                "policy_paths"):
        if key in raw:
            vals = raw[key]
            if (not isinstance(vals, list) or not vals
                    or any(not isinstance(v, str) or not v for v in vals)):
                raise ValueError("policy %s must be a non-empty string list"
                                 % key)
            policy[key] = list(vals)
    if "report_only" in raw:
        if not isinstance(raw["report_only"], bool):
            raise ValueError("policy report_only must be a boolean")
        policy["report_only"] = raw["report_only"]
    env = raw.get("environment") or {}
    if not isinstance(env, dict):
        raise ValueError("policy environment must be an object")
    policy["strict_env"] = bool(env.get("enforce_in_report_only", False))
    if "equality_keys" in env:
        vals = env["equality_keys"]
        if (not isinstance(vals, list) or not vals
                or any(not isinstance(v, str) or not v for v in vals)):
            raise ValueError("policy environment.equality_keys must be a "
                             "non-empty string list")
        policy["environment_equality_keys"] = list(vals)
    if "advisory_keys" in env:
        vals = env["advisory_keys"]
        if (not isinstance(vals, list)
                or any(not isinstance(v, str) or not v for v in vals)):
            raise ValueError("policy environment.advisory_keys must be a "
                             "string list")
        policy["environment_advisory_keys"] = list(vals)
    return policy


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
                    help="newline-separated changed paths outside openspec/ "
                         "(legacy fallback when --changed-map lacks the entry)")
    ap.add_argument("--changed-map", default="{}",
                    help="JSON {run_id: [outside paths]} per-candidate diff "
                         "(fix-ios-debug-reuse-skip: replaces the union)")
    ap.add_argument("--lane", default="debug",
                    help="lane label recorded into evidence (debug, tooling, "
                         "panels, backend); the skip predicate itself is "
                         "lane-agnostic (per-lane-incremental-reuse)")
    ap.add_argument("--required-steps", default="",
                    help="JSON list overriding the policy's required lane steps "
                         "for this lane (per-lane-incremental-reuse)")
    ap.add_argument("--ancestor-map", default="{}",
                    help="JSON {run_id: bool} prior-head ancestry")
    ap.add_argument("--policy-map", default="{}",
                    help="JSON {run_id: bool} policy equality")
    ap.add_argument("--candidates", default="[]",
                    help="JSON list (live: written by the workflow step)")
    ap.add_argument("--current-env", default="{}")
    ap.add_argument("--strict-env", action="store_true")
    ap.add_argument("--policy-file", default="",
                    help="path to ios-debug-policy.json "
                         "(default: the bundled policy file)")
    ap.add_argument("--now", default="",
                    help="ISO-8601 now override (fixture replay)")
    ap.add_argument("--run-attempt", default="1")
    ap.add_argument("--lookup-failed", default="false",
                    help="true when an evidence lookup errored (fail-open)")
    args = ap.parse_args(argv)

    try:
        policy = load_policy(args.policy_file or None)
    except (ValueError, OSError) as exc:
        print("ios-debug-reuse: internal error: %s" % exc, file=sys.stderr)
        return 2
    try:
        candidates = json.loads(args.candidates)
        ancestor = json.loads(args.ancestor_map)
        policy_map = json.loads(args.policy_map)
        changed_map_raw = json.loads(args.changed_map or "{}")
        now = parse_time(args.now) if args.now else datetime.datetime.now(datetime.timezone.utc)
        if (not isinstance(candidates, list)
                or not all(isinstance(c, dict) for c in candidates)
                or not isinstance(ancestor, dict)
                or not isinstance(policy_map, dict)
                or not isinstance(changed_map_raw, dict)):
            raise ValueError("candidates/ancestor/policy/changed maps must be "
                             "JSON list/object shapes")
        for _mk, _mv in changed_map_raw.items():
            if not isinstance(_mv, list) or any(not isinstance(_x, str) for _x in _mv):
                raise ValueError("changed-map values must be string lists")
        req_steps = None
        if args.required_steps:
            req_steps = json.loads(args.required_steps)
            if (not isinstance(req_steps, list) or not req_steps
                    or any(not isinstance(_x, str) or not _x for _x in req_steps)):
                raise ValueError("required-steps must be a non-empty string list")
        if req_steps is not None:
            policy = dict(policy, required_lane_steps=list(req_steps))
    except ValueError as exc:
        print("ios-debug-reuse: internal error: %s" % exc, file=sys.stderr)
        return 2
    try:
        current_env = json.loads(args.current_env or "{}") or None
    except ValueError:
        # Fail-open: a garbled environment record must never fail the gate
        # or (worse) read as a match — it degrades to unverified, and the
        # selector runs afresh (or reuses with an advisory under the TTL).
        print("ios-debug-reuse: warning: unparseable --current-env; "
              "treating as unverified", file=sys.stderr)
        current_env = None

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
        "changed_map": {str(k): (v or []) for k, v in changed_map_raw.items()},
        "lane": args.lane or "debug",
        "prior_head_ancestor": {str(k): v for k, v in ancestor.items()},
        "policy_equal": {str(k): v for k, v in policy_map.items()},
        "current_env": current_env,
    }
    # run_id keys may be ints in JSON: normalize candidate lookup by str().
    norm_candidates = [dict(cand) for cand in candidates]

    try:
        decision, reason, evidence = evaluate(
            current, norm_candidates, now,
            strict_env=(args.strict_env or policy.get("strict_env", False)),
            policy=policy)
    except Exception as exc:
        print("ios-debug-reuse: internal error: %s" % exc, file=sys.stderr)
        return 2
    if decision not in DECISIONS:
        print("ios-debug-reuse: internal error: unknown decision %r" % (decision,),
              file=sys.stderr)
        return 2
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
