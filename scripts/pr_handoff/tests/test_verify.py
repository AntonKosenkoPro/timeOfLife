"""Verify wrapper: underlying exit decides; missing evidence fails closed."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))


class VerifierTests(unittest.TestCase):
    def test_wrapper_zero_with_65_fails(self):
        from pr_handoff.verify import classify_result

        self.assertFalse(classify_result({"wrapper_exit": 0, "underlying_exit": 65, "head": "h"})["passed"])

    def test_missing_evidence_fails_closed(self):
        from pr_handoff.verify import classify_result

        self.assertFalse(classify_result({"wrapper_exit": 0, "head": "h"})["passed"])
        self.assertFalse(classify_result({"wrapper_exit": 0, "underlying_exit": 0})["passed"])

    def test_clean_pass(self):
        from pr_handoff.verify import classify_result

        self.assertTrue(classify_result({"wrapper_exit": 0, "underlying_exit": 0, "head": "h"})["passed"])

    def test_run_verifier_captures_exit(self):
        from pr_handoff.verify import run_verifier

        ok = run_verifier([sys.executable, "-c", "pass"], head="h1")
        self.assertTrue(ok["passed"])
        bad = run_verifier([sys.executable, "-c", "import sys; sys.exit(65)"], head="h1")
        self.assertFalse(bad["passed"])
        self.assertEqual(bad["underlying_exit"], 65)


if __name__ == "__main__":
    unittest.main()
