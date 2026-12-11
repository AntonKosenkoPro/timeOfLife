"""Replay sanitized incident patterns without touching historical PRs.

Covers: #262/#306 missed continuation, #311 in_progress without test
progress, German verifier exit 65 masked by wrapper 0, missed delivery,
restart recovery, stale-head invalidation, duplicate wakeups.
"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))


class IncidentReplayTests(unittest.TestCase):
    def test_missed_continuation_resumes(self):
        from pr_handoff.ledger import apply_event, enroll
        from pr_handoff.watcher import reconcile

        ledger = enroll({}, {
            "repo": "timeOfLife", "pr": 262, "head": "304ae9d2", "phase": "ci",
            "generation": 1, "session_id": "ses_owner",
            "deadline_at": "2026-12-04T00:00:00Z", "next_action": "trigger-review",
            "state": "pending",
        }, watcher_available=True)
        # Retry passes while the owner session is idle: reconcile wakes it.
        actions = reconcile(ledger, "2026-12-03T14:25:00Z",
                            {"transition": True, "state": "completed"})
        self.assertEqual(len(actions), 1)
        self.assertEqual(actions[0]["generation"], 1)
        # Acknowledging the wakeup must not repeat the retry on redelivery.
        ledger, first = apply_event(ledger, "timeOfLife|262|1", "evt-retry-green",
                                    {"state": "completed", "outcome": "ci-green"})
        ledger, second = apply_event(ledger, "timeOfLife|262|1", "evt-retry-green",
                                     {"state": "completed", "outcome": "ci-green"})
        self.assertTrue(first)
        self.assertFalse(second)

    def test_nominal_in_progress_is_unknown_progress(self):
        from pr_handoff.evidence import classify_job

        # #311: job in_progress, last test started 21:30:08, no further
        # output for 21 minutes until cancellation. Status alone is not progress.
        job = {"name": "lint-build-test", "status": "in_progress",
               "runner_name": "mac-1", "started_at": "2026-12-08T21:21:12Z",
               "steps": [{"name": "Build and test", "status": "in_progress"}]}
        verdict = classify_job(job)
        self.assertEqual(verdict["queue"], "allocated")
        self.assertEqual(verdict["execution"], "unknown")

    def test_masked_65_fails_closed(self):
        from pr_handoff.verify import classify_result

        self.assertFalse(classify_result(
            {"wrapper_exit": 0, "underlying_exit": 65, "head": "de-v2"})["passed"])

    def test_restart_recovers_overdue(self):
        from pr_handoff.watcher import reconcile

        pending = {"k": {"key": "k", "generation": 3, "state": "pending",
                         "head": "h", "phase": "review",
                         "deadline_at": "2026-12-08T00:00:00Z"}}
        actions = reconcile(pending, "2026-12-09T00:00:00Z", {"transition": False})
        self.assertEqual(len(actions), 1)
        self.assertEqual(actions[0]["generation"], 3)

    def test_stale_head_cannot_handoff(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(
            pr_head="new",
            ci={"head": "old", "backend": "success", "ios": "success", "openspec": "success"},
            threads=[],
            ledger={"head": "old", "reconciled": True},
        )
        self.assertFalse(out["ready"])
        self.assertIn("current head", " ".join(out["reasons"]))


if __name__ == "__main__":
    unittest.main()
