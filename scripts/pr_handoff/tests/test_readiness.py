"""Readiness: fresh head-bound gate; stale/superseded/ambiguous evidence blocks."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))


def _ci(head="abc", **over):
    base = {"head": head, "backend": "success", "ios": "success", "openspec": "success"}
    base.update(over)
    return base


class ReadinessGateTests(unittest.TestCase):
    def test_stale_head_blocks(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(pr_head="new", ci=_ci("old"), threads=[],
                              ledger={"head": "old", "reconciled": True})
        self.assertFalse(out["ready"])

    def test_all_green_current_head_readies(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(pr_head="abc", ci=_ci("abc"), threads=[],
                              ledger={"head": "abc", "reconciled": True})
        self.assertTrue(out["ready"])

    def test_red_gate_blocks(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(pr_head="abc", ci=_ci("abc", ios="failure"), threads=[],
                              ledger={"head": "abc", "reconciled": True})
        self.assertFalse(out["ready"])

    def test_unresolved_threads_block(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(pr_head="abc", ci=_ci("abc"),
                              threads=[{"id": "t1", "isResolved": False}],
                              ledger={"head": "abc", "reconciled": True})
        self.assertFalse(out["ready"])

    def test_unreconciled_ledger_blocks(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(pr_head="abc", ci=_ci("abc"), threads=[],
                              ledger={"head": "abc", "reconciled": False})
        self.assertFalse(out["ready"])

    def test_ambiguous_ci_blocks(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(pr_head="abc", ci={"head": "abc"}, threads=[],
                              ledger={"head": "abc", "reconciled": True})
        self.assertFalse(out["ready"])

    def test_absent_resolution_flag_is_unresolved(self):
        from pr_handoff.readiness import check_readiness

        out = check_readiness(pr_head="abc", ci=_ci("abc"),
                              threads=[{"id": "t1"}],
                              ledger={"head": "abc", "reconciled": True})
        self.assertFalse(out["ready"])


if __name__ == "__main__":
    unittest.main()
