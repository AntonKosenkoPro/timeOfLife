"""Structured local verification: the subprocess exit decides, never the wrapper."""
from __future__ import annotations

import subprocess
from typing import Any, Dict, Sequence


def classify_result(res: Dict[str, Any]) -> Dict[str, Any]:
    """Fail closed on missing/invalid evidence; wrapper exit never overrides."""
    underlying = res.get("underlying_exit")
    if underlying is None or not isinstance(underlying, int):
        return {"passed": False, "reason": "missing underlying exit"}
    if underlying != 0:
        return {"passed": False, "reason": f"verifier exit {underlying}"}
    if not res.get("head"):
        return {"passed": False, "reason": "missing head binding"}
    return {"passed": True}


def run_verifier(cmd: Sequence[str], head: str, timeout_s: int = 600) -> Dict[str, Any]:
    """Run one required verifier; return head-bound structured evidence."""
    try:
        proc = subprocess.run(list(cmd), capture_output=True, text=True, timeout=timeout_s)
    except Exception as exc:  # noqa: BLE001 - evidence, not control flow
        return {"passed": False, "head": head, "cmd": list(cmd),
                "underlying_exit": None, "reason": f"launch failed: {exc}"}
    res: Dict[str, Any] = {
        "head": head,
        "cmd": list(cmd),
        "underlying_exit": proc.returncode,
        "wrapper_exit": 0,
        "stdout_tail": (proc.stdout or "")[-2000:],
        "stderr_tail": (proc.stderr or "")[-2000:],
    }
    res.update(classify_result(res))
    return res
