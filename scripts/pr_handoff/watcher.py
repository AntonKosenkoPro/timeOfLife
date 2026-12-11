"""Independent reconciler: periodic, ledger-driven, duplicate-safe wakeups.

Pure decision function plus a thin delivery adapter. The adapter admits a
queued OpenCode session prompt; admission is delivery, never advancement.
"""
from __future__ import annotations

import json
import subprocess
from typing import Any, Dict, List


def dedupe_key(record: Dict[str, Any], observation: Dict[str, Any]) -> str:
    gen = record.get("generation")
    head = record.get("head")
    kind = "transition" if observation.get("transition") else "deadline"
    return f"{record.get('key', '')}|g{gen}|{head}|{kind}"


def build_wakeup(record: Dict[str, Any], observation: Dict[str, Any]) -> Dict[str, Any]:
    """Small typed continuation: no secrets, prompts, commands, or raw logs."""
    return {
        "type": "pr_handoff.wakeup",
        "key": record.get("key"),
        "generation": record.get("generation"),
        "head": record.get("head"),
        "phase": record.get("phase"),
        "transition": bool(observation.get("transition")),
        "observation": {
            "state": observation.get("state"),
            "elapsed_s": observation.get("elapsed_s"),
        },
        "next_action": record.get("next_action"),
        "dedupe_key": dedupe_key(record, observation),
    }


def reconcile(pending: Dict[str, Dict[str, Any]], now: str,
              observation: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Decide wakeups for pending records. Idempotent; old states redeliver."""
    actions: List[Dict[str, Any]] = []
    for key, rec in pending.items():
        if rec.get("state") not in ("pending", "acknowledged"):
            continue
        record = dict(rec)
        record["key"] = key
        deadline = str(record.get("deadline_at", ""))
        overdue = bool(deadline) and now >= deadline
        if observation.get("transition") or overdue:
            actions.append(build_wakeup(record, observation))
    return actions


def deliver_wakeup(session_id: str, payload: Dict[str, Any]) -> Dict[str, Any]:
    """Admit one queued continuation to the owning session."""
    body = {
        "text": json.dumps(payload, sort_keys=True),
        "metadata": {"kind": "pr_handoff.wakeup", "dedupe": payload.get("dedupe_key")},
        "delivery": "queue",
        "resume": True,
    }
    proc = subprocess.run(
        ["opencode", "api", "post", f"/api/session/{session_id}/prompt",
         "--data", json.dumps(body)],
        capture_output=True, text=True, timeout=30,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"wakeup delivery failed: {proc.stderr[-500:]}")
    return json.loads(proc.stdout or "{}")
