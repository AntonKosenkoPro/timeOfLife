"""Durable PR handoff ledger: persist before yielding, claim per generation.

Outside-checkout JSON ledger, owner-only permissions, atomic updates.
Keys: "<repo>|<pr>|<generation>". No secrets/prompts/commands/raw logs.
"""
from __future__ import annotations

import json
import os
import tempfile
from typing import Any, Dict, Tuple

VERSION = 1


def record_key(repo: str, pr: int | str, generation: int) -> str:
    return f"{repo}|{pr}|{generation}"


def enroll(ledger: Dict[str, Any], rec: Dict[str, Any], watcher_available: bool) -> Dict[str, Any]:
    """Add one pending wait. Fails closed when no watcher can supervise it."""
    if not watcher_available:
        raise RuntimeError("no watcher: refusing agent-only wait")
    for field in ("repo", "pr", "head", "phase", "generation", "session_id", "deadline_at", "next_action"):
        if field not in rec:
            raise ValueError(f"missing ledger field: {field}")
    if rec.get("state", "pending") != "pending":
        raise ValueError("enroll only creates pending records")
    if "secrets" in rec or "prompt" in rec or "command" in rec or "log" in rec:
        raise ValueError("ledger must not hold secrets/prompts/commands/logs")
    key = record_key(str(rec["repo"]), rec["pr"], int(rec["generation"]))
    if key in ledger:
        raise ValueError(f"duplicate generation: {key}")
    stored = dict(rec)
    stored.setdefault("state", "pending")
    stored.setdefault("event_ids", [])
    stored.setdefault("retry_count", 0)
    out = dict(ledger)
    out[key] = stored
    return out


def apply_event(ledger: Dict[str, Any], key: str, event_id: str, outcome: Dict[str, Any]) -> Tuple[Dict[str, Any], bool]:
    """Idempotent event application. Duplicate delivery returns (ledger, False)."""
    if key not in ledger:
        raise KeyError(f"unknown ledger key: {key}")
    rec = dict(ledger[key])
    seen = list(rec.get("event_ids", []))
    if event_id in seen:
        return ledger, False
    seen.append(event_id)
    rec["event_ids"] = seen
    # A wakeup is not advancement: only a real transition mutates state.
    if outcome.get("state") in ("completed", "failed", "blocked"):
        rec["state"] = outcome["state"]
    if "outcome" in outcome:
        rec["outcome"] = outcome["outcome"]
    out = dict(ledger)
    out[key] = rec
    return out, True


def claim(ledger: Dict[str, Any], key: str, generation: int) -> Dict[str, Any]:
    """Compare-and-set the live generation. Old generations may inspect, never advance."""
    if key not in ledger:
        raise KeyError(f"unknown ledger key: {key}")
    rec = ledger[key]
    if int(rec.get("generation")) != int(generation):
        raise ValueError("stale generation: refusing to advance")
    if rec.get("state") not in ("pending", "acknowledged"):
        raise ValueError(f"generation not claimable from state {rec.get('state')}")
    out = dict(ledger)
    claimed = dict(rec)
    claimed["state"] = "acknowledged"
    out[key] = claimed
    return out


def record_trigger_intent(ledger: Dict[str, Any], key: str, intent: Dict[str, Any]) -> Dict[str, Any]:
    """Record a PR-mutation intent before submission; ambiguous acceptance blocks."""
    if key not in ledger:
        raise KeyError(f"unknown ledger key: {key}")
    if not intent.get("kind") or not intent.get("head"):
        raise ValueError("trigger intent needs kind + head")
    out = dict(ledger)
    rec = dict(out[key])
    intents = list(rec.get("trigger_intents", []))
    intents.append(dict(intent))
    rec["trigger_intents"] = intents
    # Ambiguous acceptance never counts as success: caller must reconcile externally.
    accepted = intent.get("accepted")
    if not isinstance(accepted, bool):
        rec["state"] = "blocked"
        rec["outcome"] = "ambiguous trigger acceptance"
    out[key] = rec
    return out


def ledger_path(base_dir: str | None = None) -> str:
    base = base_dir or os.environ.get(
        "LIFIO_PR_HANDOFF_DIR",
        os.path.join(os.path.expanduser("~"), ".local", "share", "lifio-pr-handoff"),
    )
    return os.path.join(base, "ledger.json")


def load(base_dir: str | None = None) -> Dict[str, Any]:
    path = ledger_path(base_dir)
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except FileNotFoundError:
        return {}
    if not isinstance(data, dict):
        raise ValueError("ledger root must be an object")
    records = data.get("records", {})
    if not isinstance(records, dict):
        raise ValueError("ledger records must be an object")
    return records


def save(records: Dict[str, Any], base_dir: str | None = None) -> str:
    path = ledger_path(base_dir)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path), prefix="ledger-", suffix=".tmp")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            json.dump({"version": VERSION, "records": records}, fh, indent=2, sort_keys=True)
            fh.write("\n")
        os.chmod(tmp, 0o600)
        os.replace(tmp, path)
    finally:
        try:
            if os.path.exists(tmp):
                os.unlink(tmp)
        except OSError:
            pass
    try:
        os.chmod(os.path.dirname(path), 0o700)
    except OSError:
        pass
    return path
