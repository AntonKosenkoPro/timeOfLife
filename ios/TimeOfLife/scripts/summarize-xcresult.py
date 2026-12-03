#!/usr/bin/env python3
"""CI tail for an `xcresulttool get test-results tests` JSON doc (stdin).

Stdout: slowest suites/tests plus failures (existing log tail). Additionally,
when running under GitHub Actions:
- appends a markdown report to $GITHUB_STEP_SUMMARY (tier 1: PR checks UI),
- emits capped `::error` annotations with file:line for failed tests, with
  locations resolved via `xcresulttool get test-results test-details`
  (tier 2: inline PR annotations).

Usage: xcresulttool get test-results tests --path BUNDLE \
         | python3 ios/TimeOfLife/scripts/summarize-xcresult.py BUNDLE
Bundle arg is optional; without it, failure locations fall back to the
<SuiteTypeName>.swift convention. Exit code is always 0 (never masks the
job status). Stdlib only.
"""
import json
import os
import re
import subprocess
import sys
from collections import defaultdict

MAX_ANNOTATIONS = 20
MAX_MSG = 500
TESTS_DIR = "ios/TimeOfLife/TimeOfLifeTests"


def walk(nodes, suite=None, cases=None, suites=None):
    for n in nodes:
        kind = n.get("nodeType")
        current = suite
        if kind == "Test Suite":
            current = n.get("name")
        if kind == "Test Case":
            cases.append(n)
            suites[current or "?"].append(n)
        walk(n.get("children", []), current, cases, suites)


def failure_messages(case):
    out = []

    def rec(nodes):
        for n in nodes:
            if n.get("nodeType") == "Failure Message" and n.get("name"):
                out.append(n["name"])
            rec(n.get("children", []))

    rec(case.get("children", []))
    return out


def type_name(case):
    ident = case.get("nodeIdentifier", "") or ""
    return ident.split("/")[0] if "/" in ident else ""


def locate(bundle, case):
    """Return (path, line) for a failed test case, best effort."""
    ident = case.get("nodeIdentifier", "") or ""
    if bundle and ident:
        try:
            raw = subprocess.run(
                ["xcrun", "xcresulttool", "get", "test-results",
                 "test-details", "--path", bundle, "--test-id", ident],
                capture_output=True, text=True, timeout=60, check=False,
            )
            if raw.returncode == 0:
                hit = search_location(json.loads(raw.stdout))
                if hit:
                    return hit
        except Exception:
            pass
    tname = type_name(case)
    cand = os.path.join(TESTS_DIR, tname + ".swift")
    if tname and os.path.exists(cand):
        return (cand, 1)
    return (None, None)


def search_location(node):
    """Depth-first hunt for a plausible (swift file, line) pair."""
    hits = []

    def rec(n):
        if isinstance(n, dict):
            f = n.get("file") or n.get("filePath") or n.get("filename")
            ln = n.get("line") or n.get("lineNumber")
            if isinstance(f, str) and f.endswith(".swift") and isinstance(ln, int):
                hits.append((f, ln))
                return
            # documentLocation-style strings: ".../Foo.swift:12:34"
            for v in n.values():
                if isinstance(v, str):
                    m = re.search(r"(\S+\.swift):(\d+)", v)
                    if m:
                        hits.append((m.group(1), int(m.group(2))))
                        return
                rec(v)
        elif isinstance(n, list):
            for v in n:
                rec(v)

    rec(node)
    return hits[0] if hits else None


def gh_escape(s):
    return s.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def main():
    bundle = sys.argv[1] if len(sys.argv) > 1 else None
    doc = json.load(sys.stdin)
    cases, suites = [], defaultdict(list)
    walk(doc.get("testNodes", []), None, cases, suites)
    passed = sum(1 for c in cases if c.get("result") == "Passed")
    failed_cases = [c for c in cases if c.get("result") == "Failed"]
    skipped = sum(1 for c in cases if c.get("result") == "Skipped")
    durations = [
        (c.get("durationInSeconds", 0) or 0,
         next((s for s, cs in suites.items() if c in cs), "?"),
         c.get("name", "?"), c)
        for c in cases
    ]
    by_suite = defaultdict(float)
    for secs, suite, _, _ in durations:
        by_suite[suite] += secs
    slowest_suites = sorted(by_suite.items(), key=lambda kv: -kv[1])[:10]
    slowest_tests = sorted(durations, key=lambda t: (t[0], t[1], t[2]),
                         reverse=True)[:10]

    print("top 10 slowest suites (sum of test durations):")
    for suite, total in slowest_suites:
        print("  %7.2fs %s" % (total, suite))
    print("top 10 slowest tests:")
    for secs, suite, name, _ in slowest_tests:
        print("  %7.2fs %s :: %s" % (secs, suite, name))

    failures = []
    if failed_cases:
        print("failed tests (%d):" % len(failed_cases))
        for c in failed_cases[:MAX_ANNOTATIONS]:
            suite = next((s for s, cs in suites.items() if c in cs), "?")
            msgs = failure_messages(c)
            path, line = locate(bundle, c)
            failures.append((suite, c.get("name", "?"), msgs, path, line))
            where = (" %s:%s" % (path, line)) if path else ""
            print("  FAIL %s :: %s%s" % (suite, c.get("name", "?"), where))
            for m in msgs[:3]:
                print("    %s" % m[:MAX_MSG])
        if len(failed_cases) > MAX_ANNOTATIONS:
            print("  ... and %d more" % (len(failed_cases) - MAX_ANNOTATIONS))
    else:
        print("no failures: %d passed, %d skipped" % (passed, skipped))

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with open(summary_path, "a") as fh:
            fh.write("## Test results: %d passed, %d failed, %d skipped\n\n"
                     % (passed, len(failed_cases), skipped))
            fh.write("### Slowest suites\n\n| time | suite |\n| --- | --- |\n")
            for suite, total in slowest_suites:
                fh.write("| %.2fs | %s |\n" % (total, suite))
            fh.write("\n### Slowest tests\n\n| time | test |\n| --- | --- |\n")
            for secs, suite, name, _ in slowest_tests:
                fh.write("| %.2fs | %s :: %s |\n" % (secs, suite, name))
            if failures:
                fh.write("\n### Failures\n\n| test | location | message |\n"
                         "| --- | --- | --- |\n")
                for suite, name, msgs, path, line in failures:
                    loc = ("%s:%s" % (path, line)) if path else "-"
                    msg = (msgs[0][:MAX_MSG] if msgs else "").replace("|", "\\|")
                    fh.write("| %s :: %s | %s | %s |\n" % (suite, name, loc, msg))
            fh.write("\n")

    for suite, name, msgs, path, line in failures:
        msg = (msgs[0] if msgs else "test failed")[:MAX_MSG]
        title = "%s :: %s" % (suite, name)
        if path:
            print("::error file=%s,line=%s,title=%s::%s"
                  % (path, line or 1, gh_escape(title), gh_escape(msg)))
        else:
            print("::error title=%s::%s" % (gh_escape(title), gh_escape(msg)))


if __name__ == "__main__":
    main()
