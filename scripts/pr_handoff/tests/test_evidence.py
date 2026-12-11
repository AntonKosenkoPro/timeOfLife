"""Evidence: head/run/attempt binding; queue vs execution; review identity."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))


class EvidenceBindingTests(unittest.TestCase):
    def test_status_is_not_progress(self):
        from pr_handoff.evidence import classify_job

        job = {"name": "lint-build-test", "status": "in_progress", "runner_name": None,
               "started_at": None, "steps": []}
        verdict = classify_job(job)
        self.assertEqual(verdict["execution"], "unknown")
        self.assertNotEqual(verdict["execution"], "progressing")

    def test_wrapper_zero_masks_failure(self):
        from pr_handoff.verify import classify_result

        res = {"wrapper_exit": 0, "underlying_exit": 65, "head": "abc", "evidence": "log"}
        self.assertFalse(classify_result(res)["passed"])

    def test_queued_vs_executing(self):
        from pr_handoff.evidence import classify_job

        queued = classify_job({"status": "queued", "runner_name": None, "steps": []})
        self.assertEqual(queued["queue"], "queued")
        running = classify_job({"status": "in_progress", "runner_name": "mac-1",
                                "started_at": "t", "steps": [{"status": "completed"}]})
        self.assertEqual(running["queue"], "allocated")
        self.assertEqual(running["execution"], "progressing")

    def test_terminal_outcomes(self):
        from pr_handoff.evidence import classify_job

        self.assertEqual(classify_job({"status": "completed", "conclusion": "success"})["execution"], "passed")
        self.assertEqual(classify_job({"status": "completed", "conclusion": "failure"})["execution"], "failed")
        self.assertEqual(classify_job({"status": "completed", "conclusion": "cancelled"})["execution"], "cancelled")

    def test_head_binding_rejects_stale(self):
        from pr_handoff.evidence import bind_check_to_head

        self.assertFalse(bind_check_to_head("new", {"head_sha": "old"})["bound"])
        self.assertTrue(bind_check_to_head("abc", {"head_sha": "abc"})["bound"])

    def test_review_identity_uses_trigger_not_timestamp(self):
        from pr_handoff.evidence import resolve_review_run

        trigger = {"pr_head": "abc", "comment_id": 7}
        cands = [
            {"run_id": 1, "head_sha": "abc", "trigger_comment_id": 6, "check_name": "ai-review"},
            {"run_id": 2, "head_sha": "abc", "trigger_comment_id": 7, "check_name": "ai-review"},
        ]
        hit = resolve_review_run(trigger, cands)
        self.assertEqual(hit, {"matched": True, "run_id": 2})
        miss = resolve_review_run(trigger, [{"run_id": 3, "head_sha": "old",
                                             "trigger_comment_id": 7, "check_name": "ai-review"}])
        self.assertFalse(miss["matched"])

    def test_missing_trigger_marker_fails_closed(self):
        from pr_handoff.evidence import resolve_review_run

        cands = [
            {"run_id": 1, "head_sha": "abc", "trigger_comment_id": 6, "check_name": "ai-review"},
            {"run_id": 2, "head_sha": "abc", "trigger_comment_id": 7, "check_name": "ai-review"},
        ]
        self.assertFalse(resolve_review_run({"pr_head": "abc"}, cands)["matched"])
        self.assertFalse(resolve_review_run({}, cands)["matched"])

    def test_ambiguous_candidates_fail_closed(self):
        from pr_handoff.evidence import resolve_review_run

        trigger = {"pr_head": "abc", "comment_id": 7}
        dupes = [
            {"run_id": 1, "head_sha": "abc", "trigger_comment_id": 7, "check_name": "ai-review"},
            {"run_id": 2, "head_sha": "abc", "trigger_comment_id": 7, "check_name": "ai-review"},
        ]
        self.assertFalse(resolve_review_run(trigger, dupes)["matched"])

    def test_zero_counts_never_reconcile(self):
        from pr_handoff.evidence import reconcile_review_ledger

        self.assertFalse(reconcile_review_ledger(0, 0, 0, 0)["reconciled"])
        self.assertFalse(reconcile_review_ledger(0, 0, 0, 0, partial=True)["reconciled"])
        ok = reconcile_review_ledger(6, 5, 1, 6)
        self.assertTrue(ok["reconciled"])

    def test_missing_run_id_fails_closed(self):
        from pr_handoff.evidence import resolve_review_run

        trigger = {"pr_head": "abc", "comment_id": 7}
        self.assertFalse(resolve_review_run(trigger, [
            {"head_sha": "abc", "trigger_comment_id": 7, "check_name": "ai-review"},
        ])["matched"])
        self.assertFalse(resolve_review_run(trigger, [
            {"run_id": None, "head_sha": "abc", "trigger_comment_id": 7,
             "check_name": "ai-review"},
        ])["matched"])


if __name__ == "__main__":
    unittest.main()
