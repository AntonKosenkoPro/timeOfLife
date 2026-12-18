"""German Duo pilot: select a real display, without inventing island evidence."""

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import executor as ex
import preflight as pf
import request_schema as req
from capture import build_parser


class DuoPilotTests(unittest.TestCase):
    def test_german_pins_on_both_native_sizes(self):
        self.assertEqual(
            build_parser().parse_args(["locale-totals", "--locale", "de"]).locale,
            "de")
        for geometry in ((1398, 2034), (2853, 2007)):
            base = req.build_base_request("de", geometry)
            self.assertEqual((base["region"], base["timezone"]),
                             ("DE", "Europe/Berlin"))
            self.assertEqual(base["keyboard"]["language"], "de-DE")
            self.assertEqual(base["expected_totals"]["week_seconds"], 12300)
            self.assertEqual(
                req.validate_request_dict(req.build_frame_request(
                    base, "track-running")), [])

    def test_fold_attests_the_selected_panel_before_export(self):
        for key, posture, display, width, height in (
            ("iphone-duo-outer", "closed", 1, 1398, 2034),
            ("iphone-duo-inner-landscape", "open", 3, 2007, 2853),
        ):
            calls = []

            def run(argv):
                calls.append(argv)
                if argv[2] == "fold":
                    body = (f'{{"activeScreen":{display},"posture":"{posture}",'
                            f'"screen":{{"id":{display},"width":{width},'
                            f'"height":{height}}}}}')
                else:
                    body = '{"orientation":"Portrait"}'
                return subprocess.CompletedProcess(argv, 0, stdout=body)

            proof = ex.prepare_duo_display(run, "owned", key)
            self.assertEqual(proof["activeScreen"], display)
            self.assertIn(posture, calls[0])
            self.assertIn("Portrait", calls[1])
            argv = pf.screenshot_argv("owned", "/tmp/shot.png",
                                      display=proof["activeScreen"])
            self.assertIn(f"--display={display}", argv)

    def test_wrong_active_panel_does_not_rotate_or_export(self):
        calls = []

        def run(argv):
            calls.append(argv)
            return subprocess.CompletedProcess(
                argv, 0, stdout='{"activeScreen":1,"posture":"open",'
                '"screen":{"id":1,"width":1398,"height":2034}}')

        with self.assertRaisesRegex(ex.FrameError, "display attestation"):
            ex.prepare_duo_display(run, "owned", "iphone-duo-inner-landscape")
        self.assertEqual(len(calls), 1)

    def test_unproven_live_activity_does_not_touch_the_simulator(self):
        with tempfile.TemporaryDirectory() as out:
            with self.assertRaisesRegex(ex.FrameError, "Live Activity"):
                ex.run_session(
                    lambda _: self.fail("unexpected simulator I/O"), "owned",
                    {"locale": "de"}, "realtime", Path(out),
                    device_key="iphone-duo-outer")

    def test_request_must_bind_the_capture_geometry(self):
        wrong_size = req.build_base_request("de", (2853, 2007))
        with tempfile.TemporaryDirectory() as out:
            with self.assertRaisesRegex(ex.FrameError, "request geometry"):
                ex.run_session(
                    lambda _: self.fail("unexpected simulator I/O"), "owned",
                    wrong_size, "pinned", Path(out),
                    device_key="iphone-duo-outer")


if __name__ == "__main__":
    unittest.main()
