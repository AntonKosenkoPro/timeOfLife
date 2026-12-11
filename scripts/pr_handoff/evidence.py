"""Evidence collection: bind reads to head/run/attempt; status is not progress."""
from __future__ import annotations

from typing import Any, Dict


def classify_job(job: Dict[str, Any]) -> Dict[str, Any]:
    """Split queueing from execution; never infer progress from status alone."""
    status = job.get("status")
    conclusion = job.get("conclusion")
    runner = job.get("runner_name")
    steps = job.get("steps") or []

    if status == "queued":
        queue, execution = "queued", "unknown"
    elif status == "in_progress" and not runner:
        queue, execution = "queued", "unknown"
    elif status == "in_progress":
        queue = "allocated"
        advancing = any(
            isinstance(s, dict) and s.get("status") == "completed"
            for s in steps
        )
        # Step-level advancement only: job start alone never proves progress.
        execution = "progressing" if advancing else "unknown"
    elif status == "completed":
        queue = "allocated"
        if conclusion == "success":
            execution = "passed"
        elif conclusion in ("failure", "timed_out"):
            execution = "failed"
        elif conclusion == "cancelled":
            execution = "cancelled"
        else:
            execution = "unknown"
    else:
        queue, execution = "unknown", "unknown"
    return {"queue": queue, "execution": execution,
            "status": status, "conclusion": conclusion}


def bind_check_to_head(pr_head: str, check: Dict[str, Any]) -> Dict[str, Any]:
    """Accept only evidence for the intended head; merge commits must map back."""
    head = check.get("head_sha") or check.get("head")
    if head != pr_head:
        return {"bound": False, "reason": f"head mismatch: {head!r} != {pr_head!r}"}
    return {"bound": True, "head": head}


def resolve_review_run(trigger: Dict[str, Any], candidates: list[Dict[str, Any]]) -> Dict[str, Any]:
    """Identify the review run via trigger + PR-head markers, never timestamps.

    Each candidate needs: run_id, head_sha, trigger_comment_id, check_name.
    """
    want_head = trigger.get("pr_head")
    want_comment = trigger.get("comment_id")
    if not want_head or want_comment is None:
        return {"matched": False, "reason": "trigger missing PR head or comment id"}
    matches = [
        cand for cand in candidates
        if cand.get("head_sha") == want_head
        and cand.get("trigger_comment_id") == want_comment
        and cand.get("check_name")
        and cand.get("run_id")
    ]
    if len(matches) != 1:
        return {"matched": False, "reason": "review run is not uniquely bound to trigger"}
    return {"matched": True, "run_id": matches[0].get("run_id")}


def map_merge_commit(pr_head: str, merge_commit: str | None, check_head: str | None) -> Dict[str, Any]:
    """Associate Actions evidence reported on a generated merge commit to the PR head."""
    if not check_head:
        return {"bound": False, "reason": "missing check head"}
    if check_head == pr_head:
        return {"bound": True, "head": pr_head, "via": "direct"}
    if merge_commit and check_head == merge_commit:
        return {"bound": True, "head": pr_head, "via": "merge-commit"}
    return {"bound": False, "reason": "check head matches neither PR head nor merge commit"}


def reconcile_review_ledger(summary_count: int, inline_posted: int, listed: int,
                            computed: int, partial: bool = False) -> Dict[str, Any]:
    """Reconcile sticky-summary counts against collected findings (incl. partial fallback)."""
    if partial:
        ok = computed > 0 and (inline_posted + listed) == computed
        return {"reconciled": ok, "expected": computed,
                "got": inline_posted + listed, "mode": "partial-fallback"}
    # All three must agree; empty results never prove a clean round.
    ok = (computed > 0 and summary_count == computed
          and computed == (inline_posted + listed))
    return {"reconciled": ok, "expected": summary_count,
            "got": inline_posted + listed, "computed": computed, "mode": "full"}
