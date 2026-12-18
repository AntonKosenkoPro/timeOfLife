#!/usr/bin/env python3
"""Standalone opt-in genuine Live Activity pass for an EXISTING release run.

``run_release_review.py`` captures only the pinned app frames of a fresh
iphone69 run. This separate script (explicit ``--iphone69-regular-live``
opt-in; never part of the review runner and never automatic) adds the
realtime Live Activity evidence to that SAME run:

  pregrant once (en, device setup) -> realtime ``run-session --hold-open``
  -> register only provably genuine staged frames -> ``finalize-run``.

Contract (fail-closed everywhere):

- Regular iPhone targets only (``iphone69`` / ``iphone63`` via
  ``--target``). iPad/Duo targets and locales outside the release set
  are unreachable.
- The owned simulator is verified with
  ``run_release_review.verify_sim(device, ["iphone69"])`` (booted,
  ``local-bundle-review-*``, iOS 27.2 runtime, catalog model), the
  installed Screenshot Mach-O must equal the explicit ``--app-sha``,
  and ``LIFIO_CAPTURE_LEASE=1`` + ``LIFIO_CAPTURE_CI=1`` are required
  (the CI bypass is the same technical gate ``run_release_review``
  uses; it is logged in the manifest, never owner approval).
- Each selected locale cell must already hold a ``run-id.txt`` plus
  its ``<run-id>-request.json`` / ``<run-id>-totals.json`` exactly as
  produced by ``run_release_review.py`` (and the four pinned frame
  records). This script NEVER creates a run, never rewrites the
  pinned frames, and never touches any other cell.
- Registration reuses ``register_genuine.py``'s per-frame proof
  checks and ``capture.py record-external-frame`` verbatim (trusted
  stub, per-frame ack, live-capture verdicts, staged PNG). Readiness
  is never loosened here: capture.py re-validates the session ack,
  envelope, and receipt for every frame it registers. A frame
  without provable genuine pixels stays an honest pending stub.
- A locale already at 3/3 genuine skips pregrant+realtime (idempotent
  re-finalize). A partial prior genuine set is replaced only by a
  fresh realtime attempt, which the summary notes explicitly.
- ``pregrant`` runs at most once per invocation (locale ``en`` --
  authorization is per-app), lazily before the first locale needing
  a realtime attempt. Its failure is non-fatal (the realtime hold's
  own consent grant stays as fallback, as in ``run_local_bundle.sh``)
  and is recorded in the summary and log.
- A contaminated realtime session (nonzero rc) or a hard finalize
  failure stops later locales unattended, mirroring
  ``run_release_review``; earlier cells and all logs are preserved.

Outputs per attempted locale cell (beside ``run-id.txt``):

  <run-id>-regular-live-pregrant.log    (first attempted cell only)
  <run-id>-regular-live.log             realtime run-session log
  <run-id>-regular-live-register.log    record/finalize log
  <run-id>-regular-live-summary.json    proof-first per-cell summary

Stdout is one JSON object (progress lines go to stderr). Exit codes:
0 = every selected locale genuine 3/3 and manifest ``complete``;
3 = honest pending (genuine < 3/3, or manifest needs-inspection
e.g. provenance not supplied); 1 = contaminated/hard failure;
2 = invalid args or gates (opt-in/lease/SHA/sim/cell validation).
"""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import uuid

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import executor
import output_guard as guard
import register_genuine as reg
import request_schema as req
import run_release_review as review
import session

TARGET = "iphone69"
GEOMETRY = tuple(session.DEVICE_CATALOG[TARGET]["geometry"])
GEO_STR = f"{GEOMETRY[0]}x{GEOMETRY[1]}"
LA_FRAMES = list(reg.LA_FRAMES[TARGET])
CAPTURE_PY = HERE / "capture.py"

EXIT_OK = 0
EXIT_FAILED = 1
EXIT_PENDING = 3


def _load_json(path: Path):
    try:
        obj = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError, UnicodeError):
        return None
    return obj if isinstance(obj, dict) else None


def _validate_cell(root: Path, locale: str, app_sha: str) -> dict:
    """Validate one existing release cell; ValueError before any device I/O.

    Also re-attests the retained pinned run (complete receipt, session
    MACH-O == ``--app-sha``, locale/geometry/totals binding) via
    ``run_release_review._validate_retained`` so a stale-build run can
    never be extended with realtime frames into mixed-build evidence.
    """
    cell = root / TARGET / locale
    pointer = cell / "run-id.txt"
    if pointer.is_symlink() or not pointer.is_file():
        raise ValueError(
            f"no existing run-id.txt at {pointer}; run "
            "run_release_review.py first (this script never creates a run)")
    try:
        run_id = pointer.read_text(encoding="utf-8").strip()
    except (OSError, UnicodeError) as exc:
        raise ValueError(f"run-id.txt unreadable: {exc}") from exc
    if not req.RUN_ID_RE.match(run_id or ""):
        raise ValueError(f"run-id.txt carries invalid run-id {run_id!r}")
    if not run_id.startswith(f"{TARGET}-{locale}-"):
        raise ValueError(
            f"run-id {run_id!r} is not a {TARGET}/{locale} "
            "run_release_review run; refusing a foreign run")
    request_path = cell / f"{run_id}-request.json"
    totals_path = cell / f"{run_id}-totals.json"
    for path in (request_path, totals_path):
        if path.is_symlink() or not path.is_file():
            raise ValueError(f"missing {path}; the cell must be exactly as "
                             "run_release_review.py produced it")
    try:
        request = req.load_request_file(str(request_path))
    except req.RequestError as exc:
        raise ValueError(str(exc)) from exc
    if request.get("locale") != locale:
        raise ValueError(
            f"request locale {request.get('locale')!r} != cell locale "
            f"{locale!r} (cross-locale run refused)")
    if request.get("geometry") != {"width": GEOMETRY[0],
                                    "height": GEOMETRY[1]}:
        raise ValueError(
            f"request geometry {request.get('geometry')!r} != "
            f"{TARGET} catalog {GEOMETRY}")
    totals = _load_json(totals_path)
    if totals is None:
        raise ValueError(f"totals file unreadable: {totals_path}")
    if totals != request.get("expected_totals"):
        raise ValueError("totals file != request expected_totals "
                         "(release cell drift refused)")
    run_dir = cell / "runs" / run_id
    if run_dir.is_symlink() or not run_dir.is_dir():
        raise ValueError(f"existing run dir missing: {run_dir}")
    for frame in req.APP_CLOCK_FRAMES:
        rec_path = run_dir / "frames" / f"{frame}.json"
        png_path = run_dir / "frames" / f"{frame}.png"
        if rec_path.is_symlink() or not rec_path.is_file() \
                or png_path.is_symlink() or not png_path.is_file():
            raise ValueError(
                f"pinned frame {frame!r} missing from the existing run; "
                "recapture via run_release_review.py first")
        rec = _load_json(rec_path)
        if rec is None or rec.get("run_id") != run_id:
            raise ValueError(
                f"pinned frame {frame!r} record does not bind run "
                f"{run_id!r} (foreign run refused)")
    try:
        review._validate_retained(cell, TARGET, locale, app_sha)
    except (ValueError, executor.FrameError, OSError,
            UnicodeError) as exc:
        raise ValueError(
            f"retained pinned run invalid for {TARGET}/{locale}: {exc} "
            "(recapture via run_release_review.py first)") from exc
    return {"cell": cell, "run_id": run_id, "request_path": request_path,
            "totals_path": totals_path, "run_dir": run_dir}


def _frame_captures(run_dir: Path) -> dict:
    """Disk truth per LA frame: capture kind + sha (None when absent)."""
    out = {}
    for frame in LA_FRAMES:
        rec = _load_json(run_dir / "frames" / f"{frame}.json") or {}
        out[frame] = {"capture": rec.get("capture"),
                      "screenshot_sha256": rec.get("screenshot_sha256")}
    return out


def _run_logged(argv: list[str], log_path: Path, env: dict):
    """Run a device verb with output to its log (run_release_review style).

    Returns the return code, or "launch-fail" when the spawn itself
    fails (recorded in the log; treated as a contaminated attempt).
    """
    try:
        with log_path.open("w", encoding="utf-8") as log:
            try:
                result = subprocess.run(argv, stdout=log,
                                        stderr=subprocess.STDOUT,
                                        env=env, check=False)
            except OSError as exc:
                log.write(f"launch failed: {exc}\n")
                return "launch-fail"
            return result.returncode
    except OSError:
        return "launch-fail"


def _register_and_finalize(info: dict, udid: str,
                           provenance: str | None, notes: list) -> dict:
    """Register provable genuine frames, then finalize (register_genuine)."""
    cell, run_id, run_dir = info["cell"], info["run_id"], info["run_dir"]
    pin = str(info["totals_path"])
    result = {"genuine": {}, "finalize_rc": None, "manifest_status": None,
              "manifest_pending": None, "ci_approval_bypass": None}
    live = _load_json(run_dir / "staging" / "live-capture.json")
    if live is None:
        notes.append("staging/live-capture.json missing "
                     "(realtime session never staged)")
    log_path = cell / f"{run_id}-regular-live-register.log"
    with log_path.open("w", encoding="utf-8") as logf:
        for frame in LA_FRAMES:
            frec = {"attempted": False, "rc": None, "sha256": None,
                    "skipped": None, "status": "pending"}
            result["genuine"][frame] = frec
            stub = _load_json(run_dir / "frames" / f"{frame}.json")
            if stub is None:
                frec["skipped"] = ("no trusted stub (realtime session "
                                   "never ran frame)")
                continue
            if stub.get("capture") == "external-lock-screen":
                frec["skipped"] = "already genuine"
                frec["sha256"] = stub.get("screenshot_sha256")
                frec["status"] = "genuine"
                continue
            nonce, seq = stub.get("session_nonce"), stub.get("seq")
            statep = (run_dir / "states"
                      / f"session-{nonce}-{seq}-{frame}.ack.json")
            if not statep.is_file():
                frec["skipped"] = f"per-frame ack missing: {statep.name}"
                continue
            if live is None:
                frec["skipped"] = "no live-capture record"
                continue
            if frame == "la-lock":
                png = run_dir / "staging" / "live-la-lock.png"
                cap_at = (live.get("lock") or {}).get("captured_at_iso")
                mask = "default"
                dism = (live.get("consent_dismissal") or {}).get("outcome")
                if dism and dism != "absent":
                    notes.append(f"lock consent_dismissal={dism} "
                                 "(pixels still genuine)")
            elif frame == "la-compact":
                if not (live.get("compact") or {}).get("verdict", {}).get("live"):
                    frec["skipped"] = (
                        "compact verdict not live "
                        f"({(live.get('compact') or {}).get('verdict', {}).get('reason', '')}); "
                        "no island claim, stub stays pending")
                    continue
                png = run_dir / "staging" / "live-la-compact.png"
                cap_at = (live.get("compact") or {}).get("captured_at_iso")
                mask = "black"
            else:  # la-expanded
                exp = live.get("expanded")
                if not isinstance(exp, dict) or "captured_at_iso" not in exp:
                    why = (live.get("expanded_attempt") or {}).get(
                        "reason", "no-card")
                    frec["skipped"] = f"no verified card ({why}); stays pending"
                    continue
                png = run_dir / "staging" / "live-la-expanded.png"
                cap_at = exp.get("captured_at_iso")
                mask = "black"
            if not cap_at:
                frec["skipped"] = "captured_at missing in live record"
                continue
            if not png.is_file():
                frec["skipped"] = f"staged PNG missing: {png.name}"
                continue
            frec["attempted"] = True
            proc = reg.run_cap(
                ["record-external-frame", "--out", str(cell),
                 "--run-id", run_id, "--frame", frame,
                 "--png", str(png), "--captured-at", cap_at,
                 "--state", str(statep), "--pinned-totals", pin,
                 "--geometry", GEO_STR, "--device", udid,
                 "--mask", mask], logf)
            if proc is None:
                frec["rc"] = "launch-fail"
                continue
            frec["rc"] = proc.returncode
            if proc.returncode == 0:
                frec["status"] = "genuine"
                try:
                    frec["sha256"] = json.loads(proc.stdout).get(
                        "screenshot_sha256")
                except ValueError:
                    pass
        fin_argv = ["finalize-run", "--out", str(cell), "--run-id", run_id]
        if provenance is not None:
            fin_argv += ["--provenance", provenance]
        proc = reg.run_cap(fin_argv, logf)
        if proc is None:
            result["finalize_rc"] = "launch-fail"
            notes.append("finalize-run launch failed")
        else:
            result["finalize_rc"] = proc.returncode
            if proc.returncode in (EXIT_OK, EXIT_PENDING):
                man = _load_json(run_dir / "run-manifest.json") or {}
                result["manifest_status"] = man.get("status")
                result["manifest_pending"] = man.get("pending_evidence")
                result["ci_approval_bypass"] = man.get("ci_approval_bypass")
            else:
                notes.append(
                    f"finalize-run rc={proc.returncode}; any existing "
                    "run-manifest.json is stale from a prior attempt")
    result["register_log"] = str(log_path)
    return result


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--device", required=True,
                   help="explicit owned iphone69 simulator UDID")
    p.add_argument("--out", required=True,
                   help="captures root produced by run_release_review.py")
    p.add_argument("--locales", nargs="+", default=req.RELEASE_LOCALES,
                   choices=req.RELEASE_LOCALES,
                   help="release locales whose EXISTING iphone69 runs "
                        "gain genuine Live Activity frames (default: all)")
    p.add_argument("--target", choices=["iphone69", "iphone63"],
                   default="iphone69",
                   help="regular iPhone capture target (default iphone69)")
    p.add_argument("--app-sha", required=True,
                   help="verified Screenshot Mach-O SHA-256 (64 lowercase hex)")
    p.add_argument("--provenance", required=False, default=None,
                   help="optional finalize provenance JSON file "
                        "{commit_base: str, dirty: bool}")
    p.add_argument("--iphone69-regular-live", action="store_true",
                   help="required standalone opt-in: add a realtime "
                        "hold-open Live Activity pass to the existing "
                        "iphone69 release run(s)")
    args = p.parse_args(argv)
    global TARGET, GEOMETRY, GEO_STR, LA_FRAMES
    TARGET = args.target
    GEOMETRY = tuple(session.DEVICE_CATALOG[TARGET]["geometry"])
    GEO_STR = f"{GEOMETRY[0]}x{GEOMETRY[1]}"
    LA_FRAMES = list(reg.LA_FRAMES[TARGET])
    if not args.iphone69_regular_live:
        p.error("--iphone69-regular-live is required (standalone opt-in; "
                "this script never runs as part of run_release_review.py)")
    if os.environ.get("LIFIO_CAPTURE_LEASE") != "1" \
            or os.environ.get("LIFIO_CAPTURE_CI") != "1":
        p.error("run under the capture lease and explicit technical "
                "review gate (LIFIO_CAPTURE_LEASE=1 LIFIO_CAPTURE_CI=1)")
    if not re.fullmatch(r"[a-f0-9]{64}", args.app_sha):
        p.error("--app-sha must be the verified Screenshot Mach-O SHA-256")
    try:
        udid = str(uuid.UUID(args.device)).upper()
    except (ValueError, AttributeError, TypeError):
        p.error("--device must be a simulator UDID")
    if args.provenance is not None and not Path(args.provenance).is_file():
        p.error(f"--provenance file not found: {args.provenance}")
    try:
        root = guard.ensure_out_root(args.out)
    except guard.GuardError as exc:
        p.error(f"output root rejected: {exc}")
    locales = list(dict.fromkeys(args.locales))
    # Validate every existing cell before any device work.
    cells = {}
    for locale in locales:
        try:
            cells[locale] = _validate_cell(root, locale, args.app_sha)
        except ValueError as exc:
            p.error(f"{TARGET}/{locale}: {exc}")
    try:
        review.verify_sim(udid, [TARGET])
    except (ValueError, subprocess.SubprocessError, OSError) as exc:
        p.error(f"{TARGET} simulator verification failed: {exc}")
    proven = executor.app_provenance(executor.default_run, udid,
                                     req.SCREENSHOT_BID)
    if proven.get("macho_sha256") != args.app_sha:
        detail = proven.get("unavailable_reason") or "macho_sha256 mismatch"
        p.error(f"installed Screenshot app differs from the verified "
                f"build ({detail})")

    env = dict(os.environ)
    env["LIFIO_CAPTURE_LEASE"] = "1"
    env["LIFIO_CAPTURE_CI"] = "1"
    pregrant = {"attempted": False, "rc": None, "log": None,
                "consent_outcome": None, "for_locale": None}
    summaries: list[dict] = []
    hard_failed = False
    stopped: str | None = None
    for locale in locales:
        info = cells[locale]
        cell, run_id, run_dir = info["cell"], info["run_id"], info["run_dir"]
        summary: dict = {
            "target": TARGET, "locale": locale, "run_id": run_id,
            "cell": str(cell), "status": "unattempted",
            "pregrant": dict(pregrant), "realtime": {
                "attempted": False, "rc": None, "log": None,
                "skipped": None},
            "genuine": {}, "genuine_count": 0, "genuine_total": len(LA_FRAMES),
            "finalize_rc": None, "manifest_status": None,
            "manifest_pending": None, "ci_approval_bypass": None,
            "register_log": None, "summary_path": None, "notes": [],
        }
        if stopped is not None:
            summary["notes"].append(stopped)
            summaries.append(summary)
            continue
        notes = summary["notes"]
        prior = _frame_captures(run_dir)
        prior_genuine = [f for f in LA_FRAMES
                         if prior[f]["capture"] == "external-lock-screen"]
        contaminated = False
        if len(prior_genuine) == len(LA_FRAMES):
            summary["realtime"]["skipped"] = (
                "already 3/3 genuine in this run; re-finalize only")
            notes.append("already 3/3 genuine; pregrant+realtime skipped")
        else:
            if prior_genuine:
                notes.append(
                    f"prior genuine {prior_genuine} will be replaced by "
                    "this fresh realtime attempt")
            if not pregrant["attempted"]:
                pregrant["attempted"] = True
                pregrant["for_locale"] = locale
                pre_log = cell / f"{run_id}-regular-live-pregrant.log"
                pregrant["log"] = str(pre_log)
                pregrant["rc"] = _run_logged(
                    [sys.executable, str(CAPTURE_PY), "pregrant",
                     "--device", udid, "--device-key", TARGET,
                     "--geometry", GEO_STR, "--locale", "en"], pre_log, env)
                rec = _load_json(pre_log) or {}
                consent = rec.get("consent") if isinstance(rec, dict) else None
                if isinstance(consent, dict):
                    pregrant["consent_outcome"] = consent.get("outcome")
                if pregrant["rc"] != 0:
                    notes.append(
                        f"pregrant rc={pregrant['rc']} (non-fatal; "
                        "realtime consent grant remains as fallback; "
                        f"see {pre_log})")
                print(f"{TARGET}/{locale}: pregrant rc={pregrant['rc']} "
                      f"outcome={pregrant['consent_outcome']} "
                      f"log={pre_log}", file=sys.stderr, flush=True)
            summary["pregrant"] = dict(pregrant)
            rt_log = cell / f"{run_id}-regular-live.log"
            summary["realtime"].update({"attempted": True, "log": str(rt_log)})
            summary["realtime"]["rc"] = _run_logged(
                [sys.executable, str(CAPTURE_PY), "run-session",
                 "--device", udid, "--device-key", TARGET,
                 "--request", str(info["request_path"]),
                 "--domain", "realtime", "--out", str(cell),
                 "--run-id", run_id, "--geometry", GEO_STR,
                 "--pinned-totals", str(info["totals_path"]),
                 "--hold-open"], rt_log, env)
            if summary["realtime"]["rc"] != 0:
                contaminated = True
                notes.append(
                    f"realtime session rc={summary['realtime']['rc']} "
                    "(contaminated; registration below still attempts "
                    f"only capture.py-provable frames; see {rt_log})")
        reg_result = _register_and_finalize(info, udid, args.provenance,
                                            notes)
        summary["genuine"] = reg_result["genuine"]
        summary["finalize_rc"] = reg_result["finalize_rc"]
        summary["manifest_status"] = reg_result["manifest_status"]
        summary["manifest_pending"] = reg_result["manifest_pending"]
        summary["ci_approval_bypass"] = reg_result["ci_approval_bypass"]
        summary["register_log"] = reg_result["register_log"]
        after = _frame_captures(run_dir)
        summary["genuine_count"] = sum(
            1 for f in LA_FRAMES
            if after[f]["capture"] == "external-lock-screen")
        for frame in LA_FRAMES:
            if after[frame]["capture"] == "external-lock-screen":
                summary["genuine"].setdefault(frame, {})["status"] = "genuine"
                summary["genuine"][frame]["sha256"] = after[frame][
                    "screenshot_sha256"]
        if summary["finalize_rc"] not in (EXIT_OK, EXIT_PENDING):
            contaminated = True
            notes.append("finalize-run hard failure; stopping later "
                         "locales unattended")
        # Status is computed only after every contamination check above:
        # a contaminated attempt is never reported complete, even when
        # its frames happened to register.
        summary["status"] = (
            "failed" if contaminated
            else "complete" if summary["genuine_count"] == len(LA_FRAMES)
            and summary["finalize_rc"] == EXIT_OK
            else "pending" if summary["finalize_rc"] in (EXIT_OK, EXIT_PENDING)
            else "failed")
        summary_path = cell / f"{run_id}-regular-live-summary.json"
        summary["summary_path"] = str(summary_path)
        try:
            summary_path.write_text(
                json.dumps(summary, indent=2, sort_keys=True) + "\n",
                encoding="utf-8")
        except OSError as exc:
            notes.append(f"summary file unwritable: {exc}")
            contaminated = True
            summary["status"] = "failed"
        print(f"{TARGET}/{locale}: genuine="
              f"{summary['genuine_count']}/{len(LA_FRAMES)} "
              f"finalize_rc={summary['finalize_rc']} "
              f"status={summary['status']} summary={summary_path}",
              file=sys.stderr, flush=True)
        summaries.append(summary)
        if contaminated:
            hard_failed = True
            stopped = (f"stopped after contaminated attempt "
                       f"{TARGET}/{locale}; later locales unattempted "
                       "(never continue on a potentially contaminated "
                       "simulator unattended)")
    attempted = [s for s in summaries if s["status"] != "unattempted"]
    overall = {
        "target": TARGET,
        "genuine_total": sum(s["genuine_count"] for s in attempted),
        "genuine_frames": len(LA_FRAMES) * len(attempted),
        "locales": summaries,
    }
    print(json.dumps(overall, indent=2, sort_keys=True))
    if hard_failed:
        return EXIT_FAILED
    if attempted and all(s["genuine_count"] == len(LA_FRAMES)
                          and s["finalize_rc"] == EXIT_OK
                          for s in attempted) \
            and len(attempted) == len(locales):
        return EXIT_OK
    return EXIT_PENDING


if __name__ == "__main__":
    raise SystemExit(main())
