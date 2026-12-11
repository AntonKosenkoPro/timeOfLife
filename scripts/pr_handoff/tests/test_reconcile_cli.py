"""reconcile_cli reports only claimable waits, never the raw record count."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))


class TickSummaryTests(unittest.TestCase):
    def test_pending_counts_only_claimable(self):
        from pr_handoff.reconcile_cli import claimable_count

        records = {
            "a": {"state": "pending"},
            "b": {"state": "acknowledged"},
            "c": {"state": "completed"},
            "d": {"state": "failed"},
            "e": {"state": "blocked"},
        }
        self.assertEqual(claimable_count(records), 2)

    def test_already_delivered_wakeups_are_skipped(self):
        from pr_handoff import ledger as L
        from pr_handoff.reconcile_cli import undelivered

        recs = L.enroll({}, {
            "repo": "r", "pr": 1, "head": "h", "phase": "ci", "generation": 1,
            "session_id": "s", "deadline_at": "2030-01-01T00:00:00Z",
            "next_action": "x", "state": "pending",
        }, watcher_available=True)
        key = "r|1|1"
        actions = [{"key": key, "dedupe_key": "k|g1|h|transition"}]
        self.assertEqual(undelivered(recs, actions), actions)
        recs, _ = L.apply_event(recs, key, "k|g1|h|transition", {})
        self.assertEqual(undelivered(recs, actions), [])


if __name__ == "__main__":
    unittest.main()
