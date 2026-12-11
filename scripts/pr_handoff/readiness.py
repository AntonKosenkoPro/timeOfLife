"""Deterministic handoff gate: fresh head-bound evidence only. No mutations here."""
from __future__ import annotations

from typing import Any, Dict, List

MANDATORY = ("backend", "ios", "openspec")


def _norm_gate(value: Any) -> str:
    return str(value or "").lower()


def check_readiness(pr_head: str, ci: Dict[str, Any], threads: List[Dict[str, Any]],
                    ledger: Dict[str, Any]) -> Dict[str, Any]:
    """Return {'ready': bool, 'reasons': [...], 'head': pr_head}."""
    reasons: List[str] = []
    if not pr_head:
        return {"ready": False, "reasons": ["missing pr head"], "head": pr_head}
    if (ci.get("head") or ci.get("head_sha")) != pr_head:
        reasons.append("ci evidence is not for the current head")
    for gate in MANDATORY:
        state = _norm_gate(ci.get(gate))
        if state not in ("success", "green", "passed"):
            reasons.append(f"mandatory gate not green: {gate}={state or 'missing'}")
    unresolved = [
        t for t in threads
        if not (t.get("isResolved", t.get("resolved")) is True)
    ]
    if unresolved:
        reasons.append(f"{len(unresolved)} unresolved review threads")
    if (ledger.get("head") or ledger.get("head_sha")) != pr_head:
        reasons.append("ledger is not reconciled to the current head")
    elif not ledger.get("reconciled"):
        reasons.append("latest review ledger not reconciled")
    return {"ready": not reasons, "reasons": reasons, "head": pr_head}
