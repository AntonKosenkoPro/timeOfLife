"""Disposable CI probe: startup prefixes and a focused XCTest sentinel."""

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
    if MODE in ("early-boot-sentinel", "delayed-boot-sentinel"):
        runtime = "com.apple.CoreSimulator.SimRuntime.iOS-27-2"
        candidates = [d for d in devices.get(runtime, [])
                      if d["name"] == "iPhone 18 Pro" and d["isAvailable"]]
        if len(candidates) != 1 or candidates[0]["state"] != "Shutdown":
            raise RuntimeError("expected exactly one shut-down iPhone 18 Pro on iOS 27.2")
        d = candidates[0]
        event("simctl-list-end", runtime=runtime, name=d["name"], udid=d["udid"], state=d["state"])
        return d["udid"]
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
        if result == 0 and MODE == "preboot-traced":
            # -d observes migration; without -b it doesn't request a second boot.
            with (OUT / "bootstatus.log").open("w") as status_log:
                status = subprocess.run(
                    ["/usr/bin/script", "-q", "/dev/null", "xcrun", "simctl",
                     "bootstatus", udid, "-d"],
                    stdin=subprocess.DEVNULL, stdout=status_log,
                    stderr=subprocess.STDOUT, timeout=360, check=False,
                )
                event("bootstatus-exit", result=status.returncode)
    except subprocess.TimeoutExpired:
        event("boot-monitor-timeout")
    finally:
        log.close()


def request_boot(udid):
    boot_log = (OUT / "boot.log").open("w")
    event("boot-command-start")
    boot = subprocess.Popen(
        ["xcrun", "simctl", "boot", udid], stdout=boot_log,
        stderr=subprocess.STDOUT, start_new_session=True,
    )
    monitor = threading.Thread(
        target=monitor_boot, args=(boot, boot_log, udid), daemon=True,
    )
    monitor.start()
    return monitor


def run_probe(udid):
    compare_boot = MODE in ("early-boot-sentinel", "delayed-boot-sentinel")
    sentinel = compare_boot or MODE == "sentinel-no-preboot"
    boot_monitor = None
    if MODE in ("preboot-no-observer", "preboot-traced", "early-boot-sentinel"):
        boot_monitor = request_boot(udid)

    bundle = OUT.parent / "Probe.xcresult"
    cmd = ["xcodebuild", "-scheme", "TimeOfLife",
           "-destination", f"platform=iOS Simulator,id={udid}",
           "-resultBundlePath", str(bundle),
           "COMPILATION_CACHE_ENABLE_CACHING=YES"]
    if sentinel:
        cmd += ["-only-testing:TimeOfLifeTests/AuthValidatorTests"]
    cmd += ["test-without-building" if MODE == "sentinel-no-preboot" else "test"]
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
    eof = False
    heartbeat = 20
    first_compile = False
    first_app_log = False
    first_test_case = False
    saw_suite = False
    try:
        with (OUT / "raw-xcode.log").open("wb") as raw:
            while time.monotonic() - started < (1200 if compare_boot else 420) and not stop:
                if time.monotonic() - started > heartbeat:
                    event("xcodebuild-heartbeat")
                    heartbeat += 20
                if not sentinel and not sampled and time.monotonic() - started > 60:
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
                    eof = True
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
                        if MODE == "delayed-boot-sentinel" and boot_monitor is None:
                            boot_monitor = request_boot(udid)
                        if not sentinel:
                            stop = "boundary-reached"
                            break
                    elif compare_boot and re.match(rb"^\d{4}-\d\d-\d\d .+ TimeOfLife\[\d+:\d+\] ", line) and not first_app_log:
                        first_app_log = True
                        event("first-app-log", app_timestamp=line.split(b" TimeOfLife[")[0].decode())
                    elif sentinel and line.startswith(b"Test Suite 'Selected tests' started at"):
                        event("xctest-start", output=line.decode(errors="replace"))
                    elif sentinel and line.decode(errors="replace").startswith("◇ Test run started"):
                        saw_suite = True
                        event("sentinel-suite-start")
                    elif sentinel and not first_test_case and line.decode(errors="replace").startswith('◇ Test "'):
                        first_test_case = True
                        event("first-sentinel-test-case")
                    elif sentinel and b"Test run with " in line and b" passed after " in line:
                        event("sentinel-suite-end", output=line.decode(errors="replace"))
                    elif line.startswith((b"SwiftCompile ", b"SwiftDriver ",
                                          b"CompileC ", b"ComputeTargetDependencyGraph")):
                        if not compare_boot:
                            stop = "unexpected-build-boundary"
                            break
                        if not first_compile and not line.startswith(b"ComputeTargetDependencyGraph"):
                            first_compile = True
                            event("first-compile-milestone", task=line.split(b" ", 1)[0].decode())
    finally:
        selector.close()
        if sentinel and eof:
            try:
                proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                pass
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
        event("probe-end", outcome=stop or ("natural-exit" if sentinel else "boundary-not-observed"),
              process_exit=proc.returncode)
        if boot_monitor is not None:
            boot_monitor.join(timeout=3)
    if not sentinel:
        return stop == "boundary-reached"
    if stop or proc.returncode or (compare_boot and (boot_monitor is None or not saw_suite)):
        return False
    result = subprocess.check_output(
        ["xcrun", "xcresulttool", "get", "test-results", "summary", "--path", str(bundle)],
        timeout=45,
    )
    (OUT / "test-summary.json").write_bytes(result)
    summary = json.loads(result)
    devices = [config.get("device") for config in summary.get("devicesAndConfigurations", [])]
    event("sentinel-verified", passed=summary.get("passedTests"),
          failed=summary.get("failedTests"), skipped=summary.get("skippedTests"),
          devices=devices)
    if compare_boot and (len(devices) != 1 or (devices[0] or {}).get("osBuildNumber") != "24B8117"):
        raise RuntimeError("expected the sentinel to execute on simulator build 24B8117")
    return (summary.get("passedTests"), summary.get("failedTests"),
            summary.get("skippedTests")) == (19, 0, 0)


event("probe-start", mode=MODE, trial=os.getenv("TRIAL"), image=os.getenv("ImageVersion"),
      xcode=(OUT.parent / "xcode-version.txt").read_text().strip())
sys.exit(0 if run_probe(select_device()) else 1)
