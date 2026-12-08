#!/usr/bin/env python3
"""Unit tests for ios_debug_reuse.py (task 2.1/2.2).

Runnable directly: `python3 .github/scripts/tests/test_ios_debug_reuse.py`
(exit nonzero on failure — same convention as scripts/screenshots/tests/).
Covers snapshot/policy comparison, lane classification, required steps,
environment handling, and every fail-open negative in the delta spec.
"""

import datetime
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "scripts"))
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


def utc(s):
    return datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))


NOW = utc("2026-12-03T11:48:19Z")

SUCCESS_STEPS = [{"name": n, "conclusion": "success"}
                 for n in r.REQUIRED_LANE_STEPS]

LEGACY_STEPS = [{"name": n, "conclusion": "success"} for n in
                ("Install pinned xcodegen + swiftlint",
                 "Generate Xcode project", "SwiftLint",
                 "Release stamp harness", "Build with warnings as errors",
                 "Test")]


def base_current(**kw):
    d = {"event_name": "pull_request", "ios_applicable": True, "fork": False,
         "run_attempt": 1, "lookup_failed": False,
         "repo": "AntonKosenkoPro/timeOfLife", "pr": 270,
         "base_sha": "a93027de", "head_sha": "39853f04",
         "policy_hash": "pol1", "changed_outside_allowed": [],
         "prior_head_ancestor": {"1": True}, "policy_equal": {"1": True},
         "current_env": {"xcode": "X1", "sim_runtime": "S1",
                         "image_version": "img-new"}}
    d.update(kw)
    return d


def cand(**kw):
    d = {"run_id": 1, "attempt": 1, "job_id": 2, "status": "completed",
         "conclusion": "success", "reused": False, "steps": list(SUCCESS_STEPS),
         "updated_at": "2026-12-03T10:41:19Z", "head_sha": "b090101d",
         "pr": 270,
         "provenance": {"merge_sha": "m1", "base_sha": "a93027de",
                        "head_sha": "b090101d", "snapshot_hash": "s1",
                        "policy_hash": "pol1",
                        "env": {"xcode": "X1", "sim_runtime": "S1",
                                "image_version": "img-old"}}}
    d.update(kw)
    return d


# --- snapshots -------------------------------------------------------------
old = {"a/b.txt": ("100644", "x1"), "ios/f.swift": ("100644", "y1"),
       "openspec/n.md": ("100644", "z1")}
new = {"a/b.txt": ("100644", "x1"), "ios/f.swift": ("100644", "y2"),
       "openspec/n.md": ("100644", "z2")}
check("snapshot round-trip",
      r.snapshot_from_ls_tree(["100644 blob x1\ta/b.txt",
                               "040000 tree 00\tsomedir"]) == {"a/b.txt": ("100644", "x1")})
check("snapshot hash stable",
      r.snapshot_hash(old) == r.snapshot_hash(dict(old)))
check("diff finds changed only", r.diff_snapshot_paths(old, new) == ["ios/f.swift", "openspec/n.md"])
check("outside_allowed flags ios",
      r.outside_allowed(["ios/f.swift", "openspec/n.md"]) == ["ios/f.swift"])
check("outside_allowed empty for openspec-only",
      r.outside_allowed(["openspec/n.md", "openspec/specs/x/spec.md"]) == [])

# --- lane classification ----------------------------------------------------
check("classify success", r.classify_lane("completed", "success") == "success-proof")
check("classify skipped", r.classify_lane("completed", "skipped") == "skipped")
check("classify failure blocks", r.classify_lane("completed", "failure") == "blocking")
check("classify cancelled blocks", r.classify_lane("completed", "cancelled") == "blocking")
check("classify in_progress unresolved", r.classify_lane("in_progress", None) == "unresolved")
check("classify queued unresolved", r.classify_lane("queued", None) == "unresolved")
check("required steps ok", r.required_steps_ok(SUCCESS_STEPS))
new_success = [{"name": n, "conclusion": "success"} for n in
               ("Install pinned xcodegen + swiftlint", "Generate Xcode project",
                "SwiftLint", "Release stamp harness",
                "Build and test with warnings as errors")]
check("required steps ok (consolidated shape)",
      r.required_steps_ok(new_success))
check("required steps ok (legacy pair shape)",
      r.required_steps_ok(LEGACY_STEPS))
bad = list(SUCCESS_STEPS)
bad[4] = {"name": "Build and test with warnings as errors",
          "conclusion": "failure"}
check("required steps catch Test failure", not r.required_steps_ok(bad))
check("required steps catch missing lane", not r.required_steps_ok([]))

# --- environment -------------------------------------------------------------
check("env equal", r.env_status({"xcode": "X", "sim_runtime": "S"},
                                {"xcode": "X", "sim_runtime": "S"})[0] == "verified-equal")
check("env xcode mismatch", r.env_status({"xcode": "X1", "sim_runtime": "S"},
                                         {"xcode": "X2", "sim_runtime": "S"})[0] == "mismatch")
check("env missing is unverified",
      r.env_status(None, {"xcode": "X", "sim_runtime": "S"})[0] == "unverified")
# Finding C regression: identical full-shape provenance environments (as
# record_provenance.observe_env() emits, extra keys included) must verify.
_PROV_ENV = {"xcode": "Xcode 16.4", "sim_runtime": "iOS 18.5",
             "sim_name": "iPhone 16",
             "image_version": "20261130.0572.1", "image_os": "macos-15",
             "runner_name": "macos-15-x"}
check("provenance-vs-current-env equality succeeds for identical environments",
      r.env_status(dict(_PROV_ENV), dict(_PROV_ENV))[0] == "verified-equal")
check("parse_time malformed is None", r.parse_time("not-a-time") is None)

# --- decisions ---------------------------------------------------------------
def decide(cur, cands, strict=False):
    return r.evaluate(cur, cands, NOW, strict_env=strict)


d, why, ev = decide(base_current(), [cand()])
check("equivalent reuses (env verified)", d == "reuse" and why == "verified-equivalent-debug", (d, why))

d, why, _ = decide(dict(base_current(), run_attempt=2), [cand()])
check("manual rerun escapes to run", d == "run" and why == "manual-rerun", (d, why))

d, why, _ = decide(dict(base_current(), lookup_failed=True), [cand()])
check("lookup failure fail-opens to run", d == "run" and why == "lookup-failed", (d, why))

d, why, ev = decide(base_current(), [cand(provenance={**cand()["provenance"], "env": None})])
check("report-only reuses with unverified env + advisory",
      d == "reuse" and ev.get("env_status") == "unverified" and "advisory" in ev, (d, why, ev))

d, why, ev = decide(base_current(), [cand(provenance={**cand()["provenance"], "env": None})], strict=True)
check("strict env blocks unverified", d == "run" and why == "unverified-environment", (d, why))

d, why, ev = decide(base_current(), [cand(provenance={**cand()["provenance"],
                                                     "env": {"xcode": "X2", "sim_runtime": "S1"}})])
check("env change runs", d == "run" and why == "environment-change", (d, why))

d, why, _ = decide(base_current(prior_head_ancestor={"1": False}), [cand()])
check("head lineage runs", d == "run" and why == "head-lineage", (d, why))

d, why, _ = decide(base_current(policy_equal={"1": False}), [cand()])
check("policy change runs", d == "run" and why == "policy-change", (d, why))

d, why, ev = decide(base_current(changed_outside_allowed=["ios/TimeOfLife/project.yml"]), [cand()])
check("input change runs", d == "run" and why == "input-change", (d, why, ev))

d, why, _ = decide(base_current(), [cand(updated_at="2026-12-02T10:41:19Z")])
check("stale proof runs", d == "run" and why == "stale-proof", (d, why))

d, why, _ = decide(base_current(), [cand(updated_at="garbage")])
check("malformed timestamp runs", d == "run" and why == "stale-proof", (d, why))

d, why, _ = decide(base_current(), [cand(steps=bad)])
check("incomplete steps run", d == "run" and why == "steps-incomplete", (d, why))

d, why, _ = decide(base_current(), [cand(provenance={**cand()["provenance"], "head_sha": "other"})])
check("mismatched evidence runs", d == "run" and why == "mismatched-evidence", (d, why))

d, why, _ = decide(base_current(), [cand(status="completed", conclusion="failure")])
check("newer failure blocks", d == "run" and why == "newer-non-success-run", (d, why))

d, why, _ = decide(base_current(), [cand(status="in_progress", conclusion=None)])
check("newer in-progress blocks", d == "run" and why == "newer-unresolved-run", (d, why))

d, why, _ = decide(base_current(), [cand(status="completed", conclusion="skipped")])
check("skipped proof runs", d == "run" and why == "no-prior-proof", (d, why))

d, why, _ = decide(base_current(), [cand(reused=True)])
check("reused proof never refreshes", d == "run" and why == "no-prior-proof", (d, why))

d, why, _ = decide(base_current(prior_head_ancestor={"9": True, "0": True},
                                  policy_equal={"9": True, "0": True}),
                    [cand(**{"run_id": 9, "status": "completed", "conclusion": "skipped"}),
                     cand(**{"run_id": 0})])
check("scan passes skips to older success", d == "reuse", (d, why))

d, why, _ = decide(base_current(event_name="push"), [cand()])
check("push always verifies", d == "run" and why == "push-always-verifies", (d, why))

d, why, _ = decide(base_current(ios_applicable=False), [cand()])
check("non-applicable PR", d == "not-applicable", (d, why))

d, why, _ = decide(base_current(fork=True), [cand()])
check("fork runs", d == "run" and why == "fork-head-repo", (d, why))

d, why, _ = decide(base_current(), [])
check("no candidates runs", d == "run" and why == "no-prior-proof", (d, why))

# --- same-PR binding ----------------------------------------------------------
d, why, _ = decide(base_current(), [cand(pr=271)])
check("different PR never reuses", d == "run" and why == "different-pr", (d, why))

d, why, _ = decide(base_current(pr=273), [cand(pr=270)])
check("same branch/base from another PR never reuses",
      d == "run" and why == "different-pr", (d, why))

legacy = cand()
del legacy["pr"]
d, why, _ = decide(base_current(), [legacy])
check("candidate without PR fails open to run",
      d == "run" and why == "different-pr", (d, why))

# --- policy file is the live source of truth ----------------------------------
bundled = r.load_policy()
check("bundled policy mirrors selector defaults",
      bundled["proof_ttl_hours"] == r.PROOF_TTL_HOURS
      and bundled["snapshot_allowlist_prefixes"] == list(r.ALLOWED_DIFF_PREFIXES)
      and bundled["required_lane_steps"] == list(r.REQUIRED_LANE_STEPS)
      and bundled["policy_paths"] == list(r.POLICY_PATHS))
check("default helpers match bundled policy",
      r.outside_allowed(["ios/f.swift"],
                        bundled["snapshot_allowlist_prefixes"]) == ["ios/f.swift"]
      and r.required_steps_ok(SUCCESS_STEPS,
                              bundled["required_lane_steps"]))
snap_with_policy = dict(old)
snap_with_policy[".github/workflows/ios.yml"] = ("100644", "w1")
check("policy paths drive policy hash",
      r.policy_hash_for_snap(snap_with_policy,
                             bundled["policy_paths"])
      != r.policy_hash_for_snap(snap_with_policy, ["ios/"]))

import json as _json
import tempfile as _tempfile

with _tempfile.NamedTemporaryFile("w", suffix=".json",
                                  delete=False) as fh:
    _json.dump({"proof_ttl_hours": 1}, fh)
    short_ttl_path = fh.name
short_ttl = r.load_policy(short_ttl_path)
d, why, _ = decide(base_current(), [cand()], strict=False)
check("default TTL still reuses fresh proof", d == "reuse", (d, why))
d, why, _ = r.evaluate(base_current(), [cand()], NOW, policy=short_ttl)
check("policy TTL drives staleness", d == "run" and why == "stale-proof",
      (d, why))

with _tempfile.NamedTemporaryFile("w", suffix=".json",
                                  delete=False) as fh:
    _json.dump({"snapshot_allowlist_prefixes": ["ios/", "openspec/"]}, fh)
    wide_allow_path = fh.name
wide_allow = r.load_policy(wide_allow_path)
check("policy allowlist drives outside_allowed",
      r.outside_allowed(["ios/f.swift", "openspec/n.md"],
                        wide_allow["snapshot_allowlist_prefixes"]) == [])

with _tempfile.NamedTemporaryFile("w", suffix=".json",
                                  delete=False) as fh:
    _json.dump({"report_only": False}, fh)
    enforced_path = fh.name
check("report_only=false is honored (activation: fix-ios-debug-reuse-skip)",
      r.main(["--event", "pull_request", "--ios-applicable", "true",
              "--fork", "false", "--policy-file", enforced_path]) == 0)

# --- fix-ios-debug-reuse-skip: per-candidate changed-map -----------------------
# Run 48069047250 regression: the newest prior success is openspec-only, but
# older scanned candidates carry product diffs. A union list forces
# run/input-change; the per-candidate map must reuse the newest proof.
def _c130(**kw):
    d = cand(**kw)
    if "head_sha" in kw:
        d["provenance"] = dict(d["provenance"], head_sha=kw["head_sha"])
    return d

_newest130 = _c130(run_id=48028761331, head_sha="c67fca52")
_union_current = base_current(changed_outside_allowed=[
    "ios/TimeOfLife/TimeOfLifeTests/LocalizationTests.swift",
    "ios/TimeOfLife/TimeOfLifeTests/LocalStoreTests.swift"],
    prior_head_ancestor={"48028761331": True},
    policy_equal={"48028761331": True})
d, why, _ = decide(_union_current, [_newest130])
check("legacy union list still forces run (documents the 48069047250 bug)",
      d == "run" and why == "input-change", (d, why))
_per_cand_current = base_current(changed_outside_allowed=[
    "ios/TimeOfLife/TimeOfLifeTests/LocalizationTests.swift"],
    prior_head_ancestor={"48028761331": True},
    policy_equal={"48028761331": True})
_per_cand_current["changed_map"] = {"48028761331": []}
d, why, _ = decide(_per_cand_current, [_newest130])
check("per-candidate empty diff reuses despite legacy union fallback content",
      d == "reuse" and why == "verified-equivalent-debug", (d, why))
_blocked_current = base_current(prior_head_ancestor={"48028761331": True},
                                policy_equal={"48028761331": True})
_blocked_current["changed_map"] = {"48028761331": ["ios/TimeOfLife/F.swift"]}
d, why, ev = decide(_blocked_current, [_newest130])
check("per-candidate product diff forces run",
      d == "run" and why == "input-change", (d, why, ev))
# Skipped lanes are scanned past without consulting their diff.
_skip_old = _c130(run_id=9, status="completed", conclusion="skipped")
_skip_old_current = base_current(prior_head_ancestor={"9": True, "0": True},
                                 policy_equal={"9": True, "0": True})
_skip_old_current["changed_map"] = {"9": ["ios/Skipped.swift"], "0": []}
d, why, _ = decide(_skip_old_current,
                   [_skip_old, _c130(run_id=0)])
check("scan passes skips without their diff blocking",
      d == "reuse", (d, why))
# Malformed --changed-map exits 2 (internal error contract).
_rc = r.main(["--event", "pull_request", "--ios-applicable", "true",
              "--fork", "false", "--changed-map", '{"1": "oops"}'])
check("malformed changed-map values exit 2, never traceback",
      _rc == 2, _rc)

# --- review findings ----------------------------------------------------------
# Finding A: every emitted decision is a DECISIONS member (main validates).
for _d, _why, _ev in [
        r.evaluate(base_current(), [cand()], NOW),
        r.evaluate(base_current(), [], NOW),
        r.evaluate(base_current(ios_applicable=False), [cand()], NOW)]:
    check("decision %r is a DECISIONS member" % (_d,),
          _d in r.DECISIONS, (_d, _why))
# Finding D (selector side): a garbled --current-env fail-opens to run
# (unverified), never an internal error.
_rc = r.main(["--event", "pull_request", "--ios-applicable", "true",
              "--fork", "false", "--candidates", "[]",
              "--current-env", "{not-json"])
check("unparseable --current-env fail-opens to run, never exit 2",
      _rc == 0, _rc)

# --- round-3 findings ---------------------------------------------------------
# Finding 1: a manual rerun of a PR with no iOS inputs stays
# not-applicable — the gate rejects run against a skipped lane.
d, why, _ = decide(dict(base_current(), ios_applicable=False, run_attempt=2),
                   [cand()])
check("non-applicable rerun stays not-applicable, not run",
      d == "not-applicable" and why == "no-ios-inputs", (d, why))

# Finding 2: the policy file drives every knob live (no dead config).
check("bundled policy mirrors env key defaults",
      bundled["environment_equality_keys"] == list(r.DEFAULT_ENV_EQUALITY_KEYS)
      and bundled["environment_advisory_keys"] == list(r.DEFAULT_ENV_ADVISORY_KEYS))
snap_a = dict(snap_with_policy)
snap_b = dict(snap_with_policy,
              **{".github/workflows/ios.yml": ("100644", "w2")})
check("policy hash invalidates on workflow drift",
      r.policy_hash_for_snap(snap_a, bundled["policy_paths"])
      != r.policy_hash_for_snap(snap_b, bundled["policy_paths"]))
check("edited policy list changes invalidation (narrowed list ignores "
      "workflow drift)",
      r.policy_hash_for_snap(snap_a, ["ios/TimeOfLife/ci_scripts/"])
      == r.policy_hash_for_snap(snap_b, ["ios/TimeOfLife/ci_scripts/"]))

with _tempfile.NamedTemporaryFile("w", suffix=".json",
                                  delete=False) as fh:
    _json.dump({"environment": {"equality_keys": ["xcode", "sim_runtime",
                                                 "image_version"]}}, fh)
    img_keys_path = fh.name
img_pol = r.load_policy(img_keys_path)
d, why, _ = r.evaluate(base_current(), [cand()], NOW, policy=img_pol)
check("configured equality keys drive invalidation (image drift blocks)",
      d == "run" and why == "environment-change", (d, why))

d, why, ev = decide(base_current(), [cand()])
check("advisory drift reported without blocking reuse",
      d == "reuse" and "advisory drift (image_version" in ev.get("env_detail", ""),
      (d, why, ev))

d, why, _ = r.evaluate(base_current(policy_equal={}), [cand()], NOW)
check("policy-hash fallback proceeds when map lacks the entry",
      d == "reuse" and why == "verified-equivalent-debug", (d, why))
d, why, _ = r.evaluate(base_current(policy_equal={}, policy_hash="other"),
                       [cand()], NOW)
check("policy-hash mismatch blocks when map lacks the entry",
      d == "run" and why == "policy-change", (d, why))

with _tempfile.NamedTemporaryFile("w", suffix=".json",
                                  delete=False) as fh:
    _json.dump({"environment": {"equality_keys": []}}, fh)
    bad_env_path = fh.name
try:
    r.load_policy(bad_env_path)
    check("empty equality_keys rejected", False, "no ValueError")
except ValueError:
    check("empty equality_keys rejected", True)

# --- round-4 findings ---------------------------------------------------------
# 4787113963/4787113950: malformed --candidates/--ancestor-map/--policy-map
# shapes exit 2 (documented internal error), never a raw AttributeError /
# TypeError traceback (exit 1).
for _label, _flag, _value in [
        ("string-element candidates", "--candidates", '["x"]'),
        ("non-dict-element candidates", "--candidates", '[1]'),
        ("scalar ancestor map", "--ancestor-map", "5"),
        ("scalar policy map", "--policy-map", '"yes"')]:
    _rc = r.main(["--event", "pull_request", "--ios-applicable", "true",
                  "--fork", "false", _flag, _value])
    check("malformed %s exits 2, never traceback" % _label,
          _rc == 2, _rc)

# 4787114012: an internal evaluate() failure (malformed shape reaching the
# selector past validation, e.g. non-list `steps`) exits 2 under the
# documented internal-error contract instead of an unhandled traceback.
_bad_cand = ('[{"run_id": 7, "attempt": 1, "job_id": 2, '
             '"status": "completed", "conclusion": "success", '
             '"reused": false, "steps": "oops", '
             '"updated_at": "2026-12-03T10:41:19Z", "head_sha": "h", '
             '"pr": null, "provenance": null}]')
_rc = r.main(["--event", "pull_request", "--ios-applicable", "true",
              "--fork", "false", "--candidates", _bad_cand])
check("internal evaluate error exits 2, never traceback exit 1",
      _rc == 2, _rc)

print("---")
print("pass=%d fail=%d" % (PASS, FAIL))
sys.exit(1 if FAIL else 0)
