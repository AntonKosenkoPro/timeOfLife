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


if __name__ == "__main__":
    unittest.main()
