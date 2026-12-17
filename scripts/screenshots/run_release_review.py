#!/usr/bin/env python3
"""Capture a release-review slice on one expressly supplied, owned simulator.

Run sequentially by simulator family. This does not provision, erase, or
select a simulator for you, and it never runs the wide Live Activity domain.
"""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import uuid

import capture
import executor
import output_guard as guard
import request_schema as req
import session


TARGET_ORIENTATION = {
    **dict.fromkeys(session.DUO_PILOT_TARGETS),
    "ipad13": "Portrait",
    "ipad13-landscape": "LandscapeLeft",
    "iphone69": "Portrait",
    "iphone63": "Portrait",
}


def command(argv):
    return subprocess.run(argv, capture_output=True, text=True, timeout=30, check=True).stdout


def verify_sim(udid, targets):
    devices = json.loads(command(["xcrun", "simctl", "list", "devices", "booted", "-j"]))
    found = [(runtime, d) for runtime, entries in devices["devices"].items()
             for d in entries if d["udid"] == udid and d["state"] == "Booted"]
    if len(found) != 1:
        raise ValueError("the explicitly supplied capture simulator must be booted")
    runtime, row = found[0]
    for key in targets:
        duo = key in session.DUO_PILOT_TARGETS
        prefix = ("local-bundle-duo-de-" if duo else
                  "local-bundle-ipad-" if key.startswith("ipad") else "local-bundle-review-")
        runtime_id = session.DUO_RUNTIME if duo else "com.apple.CoreSimulator.SimRuntime.iOS-27-2"
        if not row["name"].startswith(prefix) or runtime != runtime_id:
            raise ValueError(f"{key} requires an owned {prefix}* simulator on {runtime_id}")
        errors = session.check_catalog_model(key, row["deviceTypeIdentifier"], row["name"])
        if errors:
            raise ValueError(errors[0])


def new_session(root, target, locale, udid):
    cell = root / target / locale
    cell.mkdir(parents=True, exist_ok=True)
    if (cell / "run-id.txt").exists():
        return "retained"
    run_id = f"{target}-{locale}-{uuid.uuid4().hex[:12]}"
    width, height = session.DEVICE_CATALOG[target]["geometry"]
    size = f"{width}x{height}"
    base = req.build_base_request(locale, (width, height))
    request_path = cell / f"{run_id}-request.json"
    totals_path = cell / f"{run_id}-totals.json"
    request_path.write_bytes(req.canonical_bytes(base))
    totals_path.write_bytes(req.canonical_bytes(base["expected_totals"]))
    # Keep command output with the cell without buffering device-progress
    # JSON for the entire matrix. The historical technical gate is explicit.
    logger = cell / f"{run_id}.log"
    argv = [
        sys.executable, str(Path(capture.__file__).resolve()), "run-session",
        "--device", udid, "--device-key", target, "--request", str(request_path),
        "--domain", "pinned", "--out", str(cell), "--run-id", run_id,
        "--geometry", size, "--pinned-totals", str(totals_path),
    ]
    with logger.open("w") as log:
        result = subprocess.run(argv, stdout=log, stderr=subprocess.STDOUT, check=False)
    if result.returncode:
        return f"failed; see {logger}"
    (cell / "run-id.txt").write_text(run_id + "\n")
    return "captured"


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--device", required=True, help="explicit owned simulator UDID")
    p.add_argument("--targets", nargs="+", required=True, choices=TARGET_ORIENTATION)
    p.add_argument("--locales", nargs="+", default=req.RELEASE_LOCALES, choices=req.KNOWN_LOCALES)
    p.add_argument("--out", required=True)
    p.add_argument("--app-sha", required=True)
    args = p.parse_args()
    if os.environ.get("LIFIO_CAPTURE_LEASE") != "1" or os.environ.get("LIFIO_CAPTURE_CI") != "1":
        p.error("run under the capture lease and explicit technical review gate")
    if not re.fullmatch(r"[a-f0-9]{64}", args.app_sha):
        p.error("--app-sha must be the verified Screenshot Mach-O SHA-256")
    args.device = str(uuid.UUID(args.device)).upper()
    root = guard.ensure_out_root(args.out)
    verify_sim(args.device, args.targets)
    proven = executor.app_provenance(executor.default_run, args.device, req.SCREENSHOT_BID)
    if proven["macho_sha256"] != args.app_sha:
        p.error("installed Screenshot app differs from the verified build")
    # Re-check all input pins before touching a device orientation.
    for locale in args.locales:
        req.load_pinned_totals_for_locale(locale)

    for target in args.targets:
        orientation = TARGET_ORIENTATION[target]
        if orientation is not None:
            rotated = json.loads(command([
                "argent", "run", "rotate", "--udid", args.device,
                "--orientation", orientation, "--json",
            ]))
            if rotated.get("warning") or rotated.get("orientation") != orientation:
                raise ValueError(f"{target}: unverified orientation: {rotated!r}")
        for locale in args.locales:
            result = new_session(root, target, locale, args.device)
            print(f"{target}/{locale}: {result}", flush=True)
            if result.startswith("failed"):
                # The executor may have left a contamination marker. Never
                # continue on a potentially contaminated simulator unattended.
                return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
