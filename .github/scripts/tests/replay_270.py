#!/usr/bin/env python3
"""Replay PR #270 (fix-planner-follow-ups) against the new Debug reuse
selector (tasks 1.2 + 4.2, OpenSpec change speed-up-pr-checks).

Runnable: `python3 .github/scripts/tests/replay_270.py` (exit nonzero on
failure). Uses ONLY recorded fixtures under
`.github/scripts/tests/fixtures/reuse-270/` (real workflow-run/job payloads
for runs 47084974540/47099440753, both tested-merge commits, the full
merge-tree diff, and both job logs' image versions) — no network, no git.

Replayed facts (verified 2026-12-03 via gh API):
  - before-archive run 47084974540 (head b090101d, merge a5f53f07): gate
    10:20:00Z -> 10:41:19Z (21m19s wall); Debug lane 10m47s, Screenshot 15m56s.
  - after-archive run 47099440753 (head 39853f04 child of b090101d, merge
    c256d509): gate 11:48:19Z -> 12:07:42Z (19m23s wall); Debug 11m20s,
    Screenshot 14m01s, +2m24s after Debug.
  - both merges share first parent a93027de; tree diff = 14 blobs, all under
    openspec/ (archive-only update).
  - prior Debug lane (attempt 1, job 144178600535): success, every required
    build/test step green.
  - runner images DRIFTED between the runs (20261130.0572.1 vs 20261123.0558.1)
    and neither lane records xcodebuild -version: environment is UNVERIFIED
    for historical runs by construction.

Expected report-only outcomes:
  - exact case -> `reuse` with env_status=unverified + advisory (report-only);
    the same inputs under --strict-env -> `run`/unverified-environment.
  - every negative mutation -> `run` with the spec-mandated reason.
No savings are claimed from a simulated skip: cost comparison contrasts
measured old costs with the new report-only cost (decision job seconds).
"""

import datetime
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import ios_debug_reuse as r  # noqa: E402

FIX = os.path.join(HERE, "fixtures", "reuse-270")
PASS, FAIL = 0, 0


def check(name, cond, extra=""):
    global PASS, FAIL
    if cond:
        PASS += 1
        print("ok: %s" % name)
    else:
        FAIL += 1
        print("FAIL: %s %s" % (name, extra))


def load(name):
    with open(os.path.join(FIX, name)) as fh:
        return json.load(fh)


run_before = load("run_before.json")
jobs_before = load("jobs_before_attempt1.json")
run_after = load("run_after.json")
jobs_after = load("jobs_after_attempt1.json")
merges = load("merges.json")
tree = load("tree_diff.json")

# --- 1.2: merge-tree comparison ------------------------------------------------
mb, ma = merges["a5f53f07"], merges["c256d509"]
check("same base parent a93027de",
      mb["parents"][0] == ma["parents"][0] == "a93027def0c279dcc33618d2629e430fac28a84d")
check("prior head is PR head before archive",
      mb["parents"][1].startswith(run_before["head_sha"][:8]) and
      mb["parents"][1] == run_before["head_sha"])
check("current head descends from prior head",
      merges["head_39853f04_parents"] == [run_before["head_sha"]] and
      run_after["head_sha"] == "39853f04cb1626ee199d68057b599aa93b01632c")
changed_paths = [c["path"] for c in tree["changed"]]
check("only openspec/ blobs changed (%d)" % len(changed_paths),
      changed_paths and r.outside_allowed(changed_paths) == [], changed_paths)
check("policy paths untouched (workflow/selector/pins/harness)",
      not any(p.startswith("ios/TimeOfLife/ci_scripts/") or
              p in (".github/workflows/ios.yml",
                    ".github/scripts/ios_debug_reuse.py",
                    ".github/ios-debug-policy.json") for p in changed_paths))

# --- prior lane evidence (attempt-specific) ------------------------------------
lane = next(j for j in jobs_before["jobs"] if j["name"] == "lint-build-test")
check("prior run is same workflow success",
      run_before["name"] == "ios" and run_before["conclusion"] == "success"
      and run_before["run_attempt"] == 1)
check("prior lane job is attempt-1 success 144178600535",
      lane["conclusion"] == "success")
check("prior lane required steps all green",
      r.required_steps_ok(lane["steps"]), lane["steps"])

# --- 4.2: exact case through the new selector ----------------------------------
prior_head = run_before["head_sha"]
now = datetime.datetime.fromisoformat(
    run_after["created_at"].replace("Z", "+00:00"))
freshness = (now - datetime.datetime.fromisoformat(
    run_before["updated_at"].replace("Z", "+00:00"))).total_seconds() / 3600

provenance = {"merge_sha": mb["sha"], "base_sha": mb["parents"][0],
              "head_sha": prior_head, "snapshot_hash": tree["snapshot_before"],
              "policy_hash": "equal-by-construction",
              "env": None}  # historical lanes record no environment
current = {"event_name": "pull_request", "ios_applicable": True, "fork": False,
           "repo": "AntonKosenkoPro/timeOfLife", "pr": 270,
           "base_sha": ma["parents"][0], "head_sha": run_after["head_sha"],
           "policy_hash": "equal-by-construction",
           "changed_outside_allowed": r.outside_allowed(changed_paths),
           "prior_head_ancestor": {str(run_before["id"]): True},
           "policy_equal": {str(run_before["id"]): True},
           "current_env": None}
candidate = {"run_id": run_before["id"], "attempt": run_before["run_attempt"],
             "job_id": lane["id"] if "id" in lane else 144178600535,
             "status": "completed", "conclusion": "success", "reused": False,
             "steps": lane["steps"], "updated_at": run_before["updated_at"],
             "head_sha": prior_head, "pr": 270, "provenance": provenance}

check("proof fresh (%.1fh < 24h)" % freshness, freshness < 24)
decision, reason, evidence = r.evaluate(current, [candidate], now)
check("exact #270 follow-up reuses report-only with unverified-env advisory",
      decision == "reuse" and reason == "verified-equivalent-debug"
      and evidence.get("env_status") == "unverified" and "advisory" in evidence,
      (decision, reason, evidence))
decision_s, reason_s, _ = r.evaluate(current, [candidate], now, strict_env=True)
check("strict-env yields fail-safe run/unverified-environment",
      decision_s == "run" and reason_s == "unverified-environment",
      (decision_s, reason_s))

# --- negatives (spec-mandated run reasons) -------------------------------------
def mutate_current(**kw):
    d = dict(current)
    d.update(kw)
    return d


def mutate_cand(**kw):
    d = dict(candidate)
    d.update(kw)
    return d


cases = [
    ("changed base", mutate_current(base_sha="otherbase"),
     [candidate], "changed-base"),
    ("broken head lineage",
     mutate_current(prior_head_ancestor={str(run_before["id"]): False}),
     [candidate], "head-lineage"),
    ("product input change",
     mutate_current(changed_outside_allowed=["ios/TimeOfLife/project.yml"]),
     [candidate], "input-change"),
    ("workflow/pin change",
     mutate_current(policy_equal={str(run_before["id"]): False}),
     [candidate], "policy-change"),
    ("stale proof", current, [mutate_cand(updated_at="2026-12-02T10:41:19Z")],
     "stale-proof"),
    ("incomplete steps", current, [mutate_cand(
        steps=[{"name": n, "conclusion": "success"}
               for n in r.REQUIRED_LANE_STEPS[:-1]])], "steps-incomplete"),
    ("mismatched evidence", current, [mutate_cand(
        provenance={**provenance, "head_sha": "deadbeef"})],
     "mismatched-evidence"),
    ("skipped lane is not proof", current, [mutate_cand(conclusion="skipped")],
     "no-prior-proof"),
    ("reused lane never refreshes", current, [mutate_cand(reused=True)],
     "no-prior-proof"),
    ("failed lane blocks", current, [mutate_cand(conclusion="failure")]
     , "newer-non-success-run"),
    ("in-flight lane blocks", current,
     [mutate_cand(status="in_progress", conclusion=None)],
     "newer-unresolved-run"),
    ("fork runs", mutate_current(fork=True), [candidate], "fork-head-repo"),
    ("manual rerun escapes", dict(mutate_current(), run_attempt=2),
     [candidate], "manual-rerun"),
    ("malformed timestamp runs", current,
     [mutate_cand(updated_at="not-a-time")], "stale-proof"),
]
for name, cur, cands, want in cases:
    d, why, _ = r.evaluate(cur, cands, now)
    check("negative: %s -> run/%s" % (name, want),
          d == "run" and why == want, (d, why))

# --- cost comparison (measured only, no simulated savings) --------------------
def mins(a, b):
    f = lambda s: datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))
    return (f(b) - f(a)).total_seconds() / 60


gate_old = mins(run_before["created_at"], run_before["updated_at"])
gate_new_old = mins(run_after["created_at"], run_after["updated_at"])
lane_old = next(j for j in jobs_after if j["name"] == "lint-build-test")
shot_old = next(j for j in jobs_after if j["name"] == "screenshot-build-test")
debug_min = mins(lane_old["started_at"], lane_old["completed_at"])
shot_min = mins(shot_old["started_at"], shot_old["completed_at"])
print("---")
print("measured archive run 47099440753: gate wall %.1fm; Debug lane %.1fm; "
      "Screenshot lane %.1fm (+%.1fm after Debug)" %
      (gate_new_old, debug_min, shot_min,
       mins(lane_old["completed_at"], shot_old["completed_at"])))
print("measured pre-archive run 47084974540: gate wall %.1fm" % gate_old)
print("new report-only cost: same lanes + one ubuntu decision job (seconds); "
      "no macOS time is skipped until activation")
print("---")
print("pass=%d fail=%d" % (PASS, FAIL))
sys.exit(1 if FAIL else 0)
