"""Disposable CI probe: exercise `xcodebuild test` startup, not the test run."""

import datetime
import json
import os
from pathlib import Path
import re
import selectors
import signal
import subprocess
import sys
import threading
import time


MODE, directory = sys.argv[1:]
OUT = Path(directory)
OUT.mkdir(parents=True, exist_ok=True)
START = time.monotonic()
EVENTS = OUT / "events.jsonl"


def event(kind, **details):
    line = json.dumps({
        "event": kind,
        "seconds": round(time.monotonic() - START, 3),
        "utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        **details,
    })
    with EVENTS.open("a") as sink:
        sink.write(line + "\n")
    print(line, flush=True)


def select_device():
    event("simctl-list-start")
    output = subprocess.check_output(
        ["xcrun", "simctl", "list", "devices", "available", "-j"], timeout=45
    )
    (OUT / "devices.json").write_bytes(output)
    devices = json.loads(output)["devices"]
    name = next(
        d["name"] for ds in devices.values() for d in ds
        if "iPhone" in d["name"] and d["isAvailable"]
    )

    def rank(candidate):
        runtime, _ = candidate
        ver = re.search(r"iOS-(\d+)[.-](\d+)", runtime)
        return tuple(map(int, ver.groups())) if ver else (0, 0)

    runtime, device = max(
        ((runtime, d) for runtime, ds in devices.items() for d in ds
         if d["name"] == name and d["isAvailable"]), key=rank,
    )
    event("simctl-list-end", runtime=runtime, name=name, udid=device["udid"],
          state=device["state"])
    if device["state"] != "Shutdown":
        raise RuntimeError("expected an initially shut-down simulator")
    return device["udid"]


def monitor_boot(boot, log, udid):
    try:
        result = boot.wait(timeout=180)
        event("boot-command-exit", result=result)
        if result == 0:
            status = subprocess.run(
                ["xcrun", "simctl", "bootstatus", udid],
                stdout=log, stderr=subprocess.STDOUT, timeout=60, check=False,
            )
            event("bootstatus-exit", result=status.returncode)
    except subprocess.TimeoutExpired:
        event("boot-monitor-timeout")
    finally:
        log.close()


def run_probe(udid):
    boot_monitor = None
    if MODE == "preboot":
        boot_log = (OUT / "boot.log").open("w")
        event("boot-command-start")
        boot = subprocess.Popen(
            ["xcrun", "simctl", "boot", udid], stdout=boot_log,
            stderr=subprocess.STDOUT, start_new_session=True,
        )
        boot_monitor = threading.Thread(
            target=monitor_boot, args=(boot, boot_log, udid), daemon=True,
        )
        boot_monitor.start()

    cmd = ["xcodebuild", "-scheme", "TimeOfLife",
           "-destination", f"platform=iOS Simulator,id={udid}",
           "-resultBundlePath", str(OUT.parent / "Probe.xcresult"),
           "COMPILATION_CACHE_ENABLE_CACHING=YES", "test"]
    event("xcodebuild-start", argv=cmd)
    started = time.monotonic()
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            start_new_session=True)
    selector = selectors.DefaultSelector()
    selector.register(proc.stdout, selectors.EVENT_READ)
    pending = b""
    sampled = False
    sample_proc = None
    stop = None
    try:
        with (OUT / "raw-xcode.log").open("wb") as raw:
            while time.monotonic() - started < 420 and not stop:
                if not sampled and time.monotonic() - started > 60:
                    sampled = True
                    event("sample-start", pid=proc.pid)
                    with (OUT / "sample-command.log").open("w") as sample_log:
                        sample_proc = subprocess.Popen(
                            ["/usr/bin/sample", str(proc.pid), "1", "1",
                             "-file", str(OUT / "xcodebuild.sample.txt")],
                            stdout=sample_log, stderr=subprocess.STDOUT,
                        )
                if not selector.select(timeout=1):
                    continue
                chunk = os.read(proc.stdout.fileno(), 65536)
                if not chunk:
                    break
                raw.write(chunk)
                raw.flush()
                lines = (pending + chunk).split(b"\n")
                pending = lines.pop()
                for line in lines:
                    line = line.strip()
                    if line == b"Command line invocation:":
                        event("invocation-printed")
                    elif line == b"Resolve Package Graph":
                        event("package-graph-start")
                    elif line == b"Resolved source packages:":
                        event("package-graph-complete")
                        stop = "boundary-reached"
                        break
                    elif line.startswith((b"SwiftCompile ", b"SwiftDriver ",
                                          b"CompileC ", b"ComputeTargetDependencyGraph")):
                        stop = "unexpected-build-boundary"
                        break
    finally:
        selector.close()
        if proc.poll() is None:
            os.killpg(proc.pid, signal.SIGTERM)
            try:
                proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                os.killpg(proc.pid, signal.SIGKILL)
                proc.wait(timeout=5)
        if sample_proc is not None:
            try:
                event("sample-exit", result=sample_proc.wait(timeout=5))
            except subprocess.TimeoutExpired:
                sample_proc.kill()
                sample_proc.wait(timeout=5)
        event("probe-end", outcome=stop or "boundary-not-observed",
              process_exit=proc.returncode)
        if boot_monitor is not None:
            boot_monitor.join(timeout=3)
    return stop == "boundary-reached"


event("probe-start", mode=MODE, image=os.getenv("ImageVersion"),
      xcode=(OUT.parent / "xcode-version.txt").read_text().strip())
sys.exit(0 if run_probe(select_device()) else 1)
