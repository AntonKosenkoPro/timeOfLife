"""The release review has a fixed wide matrix and no wide system panels."""

import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import executor as ex
import request_schema as req
import run_release_review as rr
import session


class ReleaseReviewTests(unittest.TestCase):
    def test_argent_compact_ax_button_is_a_consent_tap_target(self):
        buttons = ex.parse_describe_buttons(
            'AXButton "Allow" @(0.717, 0.811)\n'
            'AXStaticText "Allow" @(0.5, 0.5)\n'
            'AXButton "Don’t Allow" tap=(0.300, 0.811)')
        self.assertEqual(len(buttons), 2)
        self.assertEqual(ex.find_consent_button({"buttons": buttons}, "Allow"), (0.717, 0.811))

    def test_exact_native_matrix(self):
        sizes = {
            "iphone-duo-outer": (1398, 2034),
            "iphone-duo-inner-portrait": (2007, 2853),
            "iphone-duo-inner-landscape": (2853, 2007),
            "ipad13": (2064, 2752),
            "ipad13-landscape": (2752, 2064),
        }
        self.assertEqual(
            {key: session.DEVICE_CATALOG[key]["geometry"] for key in sizes},
            sizes,
        )
        self.assertEqual(set(req.RELEASE_LOCALES), {"de", "el", "fr", "it", "ja", "ko", "nl"})
        self.assertTrue(all(size in req.MATRIX_GEOMETRIES for size in sizes.values()))
        self.assertNotIn((2034, 1398), req.MATRIX_GEOMETRIES)

    def test_inner_portrait_uses_proven_physical_orientation(self):
        def run(argv):
            if argv[2] == "fold":
                body = ('{"activeScreen":3,"posture":"open",'
                        '"screen":{"id":3,"width":2007,"height":2853}}')
            else:
                self.assertEqual(argv[-2], "LandscapeLeft")
                body = '{"orientation":"LandscapeLeft"}'
            return subprocess.CompletedProcess(argv, 0, stdout=body)

        proof = ex.prepare_duo_display(run, "owned", "iphone-duo-inner-portrait")
        self.assertEqual(proof["device_orientation"], "LandscapeLeft")

    def _fabricate_retained(self, root, macho):
        cell = root / "iphone69" / "de"
        run_id = "iphone69-de-abc123def456"
        nonce = "a" * 32
        (cell / "runs" / run_id / "sessions").mkdir(parents=True)
        (cell / "run-id.txt").write_text(run_id + "\n")
        sessions = cell / "runs" / run_id / "sessions"
        (sessions / f"{nonce}.receipt.json").write_text(json.dumps({
            "session_nonce": nonce, "session_domain": "pinned",
            "status": "complete", "run_id": run_id,
            "device_key": "iphone69"}))
        (sessions / f"{nonce}.json").write_text(json.dumps({
            "app_provenance": {"macho_sha256": macho}}))
        return cell

    def test_retained_missing_run_dir_fails_closed(self):
        with tempfile.TemporaryDirectory() as out:
            root = Path(out)
            cell = root / "iphone69" / "de"
            cell.mkdir(parents=True)
            (cell / "run-id.txt").write_text("iphone69-de-abc123def456\n")
            result = rr.new_session(root, "iphone69", "de", "owned", "b" * 64)
            self.assertTrue(result.startswith("failed"), result)

    def test_retained_wrong_macho_fails_closed(self):
        with tempfile.TemporaryDirectory() as out:
            root = Path(out)
            self._fabricate_retained(root, "c" * 64)
            result = rr.new_session(root, "iphone69", "de", "owned", "b" * 64)
            self.assertTrue(result.startswith("failed"), result)
            self.assertIn("MACH-O", result)

    def test_symlinked_run_id_pointer_fails_closed(self):
        with tempfile.TemporaryDirectory() as out:
            root = Path(out)
            cell = root / "iphone69" / "de"
            cell.mkdir(parents=True)
            outside = root / "outside.txt"
            outside.write_text("keep-me\n")
            (cell / "run-id.txt").symlink_to(outside)
            result = rr.new_session(root, "iphone69", "de", "owned", "b" * 64)
            self.assertTrue(result.startswith("failed"), result)
            self.assertIn("symlink", result)
            self.assertEqual(outside.read_text(), "keep-me\n")

    def test_new_ipad_landscape_target_is_pinned_only(self):
        with tempfile.TemporaryDirectory() as out:
            with self.assertRaisesRegex(ex.FrameError, "pinned"):
                ex.run_session(
                    lambda _: self.fail("unexpected simulator I/O"), "owned",
                    {"locale": "ja"}, "realtime", Path(out), device_key="ipad13-landscape")
