"""Watcher: resume without nudges; restart recovers; no duplicate effects."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))


def _pending(**over):
    base = {"key": "r|262|1", "generation": 1, "state": "pending", "acked": False,
            "head": "aaa", "phase": "ci", "next_action": "resume",
            "deadline_at": "2030-01-01T00:00:00Z"}
    base.update(over)
    return base


class WatcherRecoveryTests(unittest.TestCase):
    def test_restart_redelivers_without_duplicate_effect(self):
        from pr_handoff.watcher import reconcile

        pending = _pending()
        actions1 = reconcile({"r|262|1": pending}, now="2026-01-01T00:00:00Z",
                             observation={"transition": True})
        self.assertEqual(len(actions1), 1)
        actions2 = reconcile({"r|262|1": pending}, now="2026-01-01T00:05:00Z",
                             observation={"transition": True})
        self.assertEqual(actions2[0]["dedupe_key"], actions1[0]["dedupe_key"])

    def test_no_transition_before_deadline_stays_quiet(self):
        from pr_handoff.watcher import reconcile

        actions = reconcile({"r|262|1": _pending()}, now="2026-01-01T00:00:00Z",
                            observation={"transition": False})
        self.assertEqual(actions, [])

    def test_overdue_wakes_without_transition(self):
        from pr_handoff.watcher import reconcile

        actions = reconcile({"r|262|1": _pending(deadline_at="2026-01-01T00:00:00Z")},
                            now="2026-01-02T00:00:00Z",
                            observation={"transition": False})
        self.assertEqual(len(actions), 1)

    def test_terminal_states_never_wake(self):
        from pr_handoff.watcher import reconcile

        for state in ("completed", "failed", "blocked"):
            actions = reconcile({"k": _pending(state=state)}, now="2030-02-01T00:00:00Z",
                                observation={"transition": True})
            self.assertEqual(actions, [], state)

    def test_wakeup_carries_no_secrets(self):
        from pr_handoff.watcher import build_wakeup

        wake = build_wakeup(_pending(), {"transition": True, "state": "in_progress"})
        blob = str(wake)
        for banned in ("ghp_", "secret", "prompt"):
            self.assertNotIn(banned, blob)


if __name__ == "__main__":
    unittest.main()
