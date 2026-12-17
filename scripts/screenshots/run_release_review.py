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
import session_evidence as evidence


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


def _validate_retained(cell, target, locale, app_sha):
    """Fail closed unless a retained run still attests to this invocation.

    A leftover ``run-id.txt`` must never silently satisfy a later run:
    the retained run's pinned receipt must be complete, its session
    MACH-O must equal ``--app-sha``, its frame records must bind this
    run/locale/geometry, and its totals must match the current pins.
    """
    pointer = cell / "run-id.txt"
    if pointer.is_symlink():
        raise ValueError(f"retained run-id.txt is a symlink; refusing escape: {pointer}")
    run_id = pointer.read_text(encoding="utf-8").strip()
    if not req.RUN_ID_RE.match(run_id or "") \
            or not run_id.startswith(f"{target}-{locale}-"):
        raise ValueError(
            f"retained run-id {run_id!r} is not a {target}/{locale} run")
    run = cell / "runs" / run_id
    if run.is_symlink() or not run.is_dir():
        raise ValueError(f"retained run dir missing: {run}")
    errs: list[str] = []
    receipts = evidence._index_receipts(run, errs)
    pinned = {n: r for n, r in receipts.items()
              if isinstance(r, dict)
              and r.get("session_domain") == "pinned"}
    if errs or len(pinned) != 1:
        raise ValueError(
            f"retained run receipts invalid: {errs or len(pinned)} pinned")
    nonce, receipt = next(iter(pinned.items()))
    if receipt.get("status") != "complete" \
            or receipt.get("run_id") != run_id:
        raise ValueError("retained run pinned receipt incomplete/foreign")
    if isinstance(receipt.get("device_key"), str) \
            and receipt["device_key"] != target:
        raise ValueError(
            f"retained receipt device_key {receipt['device_key']!r} "
            f"!= {target!r}")
    model = json.loads(
        (run / "sessions" / f"{nonce}.json").read_text(encoding="utf-8"))
    prov = model.get("app_provenance") if isinstance(model, dict) else None
    macho = prov.get("macho_sha256") if isinstance(prov, dict) else None
    if macho != app_sha:
        raise ValueError(
            f"retained run MACH-O {str(macho)[:12]}… != --app-sha "
            f"{app_sha[:12]}…; recapture under the requested build")
    records = [executor.load_frame_record(run, f)
               for f in req.APP_CLOCK_FRAMES]
    binding = list(records)
    for frame in ("la-lock", "la-compact", "la-expanded"):
        try:
            binding.append(executor.load_frame_record(run, frame))
        except executor.FrameError:
            pass
    if executor._require_locale_binding(run, binding, run_id) != locale:
        raise ValueError("retained run locale binding mismatch")
    geometry = tuple(session.DEVICE_CATALOG[target]["geometry"])
    totals = req.load_pinned_totals_for_locale(locale)
    for rec in records:
        if rec.get("run_id") != run_id:
            raise ValueError("retained frame record is foreign to the run")
        geo = rec.get("geometry") or {}
        if (geo.get("width"), geo.get("height")) != geometry:
            raise ValueError("retained frame geometry drift")
        if rec.get("expected_totals") != totals:
            raise ValueError("retained frame totals drift vs current pins")
    for frame, rec in zip(req.APP_CLOCK_FRAMES, records):
        evidence._check_frame_record(run, frame, rec, errs)
        evidence._check_frame_png(run, frame, rec, errs)
        evidence._check_session_binding(run, frame, rec, receipts, errs)
    if errs:
        raise ValueError(f"retained frame evidence invalid: {errs[:3]}")
    return run_id


def new_session(root, target, locale, udid, app_sha):
    cell = root / target / locale
    cell.mkdir(parents=True, exist_ok=True)
    pointer = cell / "run-id.txt"
    if pointer.is_symlink():
        return (f"failed; retained run invalid: run-id.txt is a symlink; "
                f"refusing escape: {pointer}")
    if pointer.exists():
        try:
            _validate_retained(cell, target, locale, app_sha)
        except (ValueError, executor.FrameError, OSError,
                UnicodeError) as exc:
            return (f"failed; retained run invalid: {exc} "
                    "(delete the cell to recapture)")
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
            result = new_session(root, target, locale, args.device,
                                 args.app_sha)
            print(f"{target}/{locale}: {result}", flush=True)
            if result.startswith("failed"):
                # The executor may have left a contamination marker. Never
                # continue on a potentially contaminated simulator unattended.
                return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
