#!/usr/bin/env python3
"""Periodic reconciler: discover pending waits, observe, deliver queued wakeups.

Supervised independently of OpenCode (see lifio-pr-handoff.plist.example).
Discovery is from disk on every tick, so a restart recovers overdue work.
Default is dry-run; pass --deliver to admit queued session prompts.
"""
import argparse
import datetime
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from pr_handoff import ledger as ledger_mod
from pr_handoff import watcher as watcher_mod


def _now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")


def claimable_count(records: dict) -> int:
    """Count only waits the reconciler can advance; terminal states never wake."""
    return sum(
        1 for rec in records.values()
        if rec.get("state") in ("pending", "acknowledged")
    )


def undelivered(records: dict, actions: list) -> list:
    """Drop wakeups whose dedupe key is already recorded; delivery is not advancement."""
    fresh = []
    for action in actions:
        rec = records.get(action.get("key", ""), {})
        if action.get("dedupe_key") in (rec.get("event_ids") or []):
            continue
        fresh.append(action)
    return fresh


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--base-dir", default=None)
    ap.add_argument("--now", default=None)
    ap.add_argument("--observation", default='{"transition": true}',
                    help="JSON observation applied to all pending records in this tick")
    ap.add_argument("--deliver", action="store_true",
                    help="actually admit queued prompts (default: dry-run)")
    args = ap.parse_args()
    records = ledger_mod.load(args.base_dir)
    now = args.now or _now()
    try:
        observation = json.loads(args.observation)
    except json.JSONDecodeError as exc:
        print(f"bad --observation JSON: {exc}", file=sys.stderr)
        return 2
    if not isinstance(observation, dict):
        print("observation must be a JSON object", file=sys.stderr)
        return 2
    actions = watcher_mod.reconcile(records, now, observation)
    actions = undelivered(records, actions)
    pending = claimable_count(records)
    print(json.dumps({"now": now, "pending": pending,
                      "actions": len(actions)}, indent=2, sort_keys=True))
    rc = 0
    delivered_any = False
    for action in actions:
        print(json.dumps(action, sort_keys=True))
        if not args.deliver:
            continue
        session_id = None
        key = action.get("key", "")
        if key in records:
            session_id = records[key].get("session_id")
        if not session_id:
            print(f"skip delivery: no session for {key}", file=sys.stderr)
            rc = 1
            continue
        try:
            watcher_mod.deliver_wakeup(session_id, action)
        except Exception as exc:  # noqa: BLE001 - report, keep tick alive
            print(f"delivery failed for {key}: {exc}", file=sys.stderr)
            rc = 1
            continue
        # Recording delivery is not advancement: the generation still needs
        # a real transition or explicit completion to move.
        records, _ = ledger_mod.apply_event(records, key, action.get("dedupe_key", ""), {})
        delivered_any = True
    if args.deliver and delivered_any:
        ledger_mod.save(records, args.base_dir)
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
