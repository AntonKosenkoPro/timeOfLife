"""Ledger: recoverable continuation, generation claims, trigger intents, deadlines."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))


def _rec(**over):
    base = {
        "repo": "r", "pr": 262, "head": "aaa", "phase": "ci",
        "generation": 1, "session_id": "ses_1",
        "deadline_at": "2030-01-01T00:00:00Z",
        "next_action": "resume", "state": "pending",
    }
    base.update(over)
    return base


class LedgerContinuationTests(unittest.TestCase):
    def test_enroll_requires_watcher(self):
        from pr_handoff.ledger import enroll

        with self.assertRaises(Exception):
            enroll({}, {"pr": 1}, watcher_available=False)

    def test_duplicate_delivery_no_repeat(self):
        from pr_handoff.ledger import enroll, apply_event

        ledger = enroll({}, _rec(), watcher_available=True)
        key = "r|262|1"
        ledger, first = apply_event(ledger, key, "evt-1", {"state": "completed"})
        ledger, second = apply_event(ledger, key, "evt-1", {"state": "completed"})
        self.assertTrue(first)
        self.assertFalse(second)
        self.assertEqual(ledger[key]["state"], "completed")

    def test_enroll_rejects_secrets_and_missing_fields(self):
        from pr_handoff.ledger import enroll

        with self.assertRaises(ValueError):
            enroll({}, _rec(prompt="do it"), watcher_available=True)
        with self.assertRaises(ValueError):
            enroll({}, {"repo": "r"}, watcher_available=True)

    def test_claim_rejects_stale_generation(self):
        from pr_handoff.ledger import claim, enroll

        ledger = enroll({}, _rec(), watcher_available=True)
        with self.assertRaises(ValueError):
            claim(ledger, "r|262|1", 2)
        claimed = claim(ledger, "r|262|1", 1)
        self.assertEqual(claimed["r|262|1"]["state"], "acknowledged")

    def test_wakeup_is_not_advancement(self):
        from pr_handoff.ledger import apply_event, enroll

        ledger = enroll({}, _rec(), watcher_available=True)
        ledger, applied = apply_event(ledger, "r|262|1", "evt-wake", {})
        self.assertTrue(applied)
        self.assertEqual(ledger["r|262|1"]["state"], "pending")

    def test_save_load_roundtrip_owner_only(self):
        import os
        import tempfile
        from pr_handoff import ledger as mod
        from pr_handoff.ledger import enroll

        tmp = tempfile.mkdtemp()
        records = enroll({}, _rec(), watcher_available=True)
        path = mod.save(records, base_dir=tmp)
        self.assertTrue(os.path.exists(path))
        self.assertEqual(oct(os.stat(path).st_mode & 0o777), "0o600")
        self.assertEqual(mod.load(base_dir=tmp), records)

    def test_malformed_records_fail_closed(self):
        import json
        import os
        import tempfile
        from pr_handoff import ledger as mod

        tmp = tempfile.mkdtemp()
        for bad in (None, [], "x"):
            with open(os.path.join(tmp, "ledger.json"), "w", encoding="utf-8") as fh:
                json.dump({"version": 1, "records": bad}, fh)
            with self.assertRaises(ValueError):
                mod.load(base_dir=tmp)

    def test_numeric_acceptance_is_ambiguous(self):
        from pr_handoff.ledger import enroll, record_trigger_intent

        ledger = enroll({}, _rec(), watcher_available=True)
        blocked = record_trigger_intent(ledger, "r|262|1",
                                        {"kind": "/review", "head": "aaa", "accepted": 1})
        self.assertEqual(blocked["r|262|1"]["state"], "blocked")
        clean = record_trigger_intent(ledger, "r|262|1",
                                      {"kind": "/review", "head": "aaa", "accepted": True})
        self.assertNotEqual(clean["r|262|1"].get("state"), "blocked")


if __name__ == "__main__":
    unittest.main()
