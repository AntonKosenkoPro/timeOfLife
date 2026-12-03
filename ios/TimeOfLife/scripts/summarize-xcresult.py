#!/usr/bin/env python3
"""Slowest-first tail of an `xcresulttool get test-results tests` JSON doc.

Reads the JSON document from stdin and prints the top 10 slowest suites
(sum of contained test durations) plus the top 10 slowest tests. Used by
the `Test summary` step in `.github/workflows/ios.yml` — raw `xcodebuild`
output streams full Swift Testing progress, and this replaces the summary
role the old `xcpretty` pipe used to play. Stdlib only.
"""
import json
import sys
from collections import defaultdict


def main() -> None:
    doc = json.load(sys.stdin)
    cases = []
    stack = [(doc.get("testNodes", []), None)]
    while stack:
        nodes, suite = stack.pop()
        for n in nodes:
            kind = n.get("nodeType")
            current = suite
            if kind == "Test Suite":
                current = n.get("name")
            if kind == "Test Case":
                cases.append((n.get("durationInSeconds", 0), current, n.get("name")))
            stack.append((n.get("children", []), current))
    by_suite = defaultdict(float)
    for secs, suite, _ in cases:
        by_suite[suite or "?"] += secs
    print("top 10 slowest suites (sum of test durations):")
    for suite, total in sorted(by_suite.items(), key=lambda kv: -kv[1])[:10]:
        print("  %7.2fs %s" % (total, suite))
    print("top 10 slowest tests:")
    for secs, suite, name in sorted(cases, reverse=True)[:10]:
        print("  %7.2fs %s :: %s" % (secs, suite or "?", name))


if __name__ == "__main__":
    main()
