# German Duo raw pilot — 2026-12-16

The revised 59-character title passed preflight for all 55 entries. Both pinned sessions exported the four requested product screens from one owned iPhone Duo on Xcode 27.2 (27B52) / iOS 27.2 Duo (24B91016s); one simulator and one build at a time. Build base `d3fd1d448eefeaf5d8aee64848be2cd777519d48`, modified working tree, arm64 Screenshot executable SHA-256 `5b40d4a2261bcd4c562fbe9f2f77cd3c0b2b5114ddc1ffc9792c0db49cb3648a`. The local review ZIP contains all eight full PNG hashes, app/extension provenance and frame/session evidence. PNGs and ZIP remain outside git.

| Target | Run | Attested display | PNGs | Pinned phases (approx.) |
|---|---|---|---|---|
| Outer portrait | `iphone-duo-outer-de-r1-20261216T171816Z` | Closed, 1, 1398×2034 | 4 | 30 s |
| Inner landscape | `iphone-duo-inner-landscape-de-r1-20261216T171816Z` | Open, 3, 2853×2007 export | 4 | 22 s |

These are session timings, not end-to-end timing or a benchmark of the default panel bundle. Each PNG was rehashed, geometry-checked, and joined to the German request and complete cleanup receipt. Fixture totals matched 4,500 s today, 12,300 s for the Berlin week and 198,600 s all time. German timer (`12:34`) and week total (`3h 25min`) were visible on both targets.

Visual review confirmed split Track and side-by-side Insights on the inner display. Outer History elides the search prompt; the shortened long entry is not in the top viewport and its visual fit is unproved. Add Entry's Notes value is below the fold on outer portrait and clipped at the bottom on inner landscape, so neither frame fully satisfies the Notes-visible storyboard. The bottom category row is partly below the Track viewport on both displays.

Lock Screen and both Island states are pending for both displays, not N/A. No panels, captions, inner portrait, upload, or screenshot approval.

Verification: 542 Python tests ran (2 skipped), SwiftLint found no violations, Screenshot app build succeeded, and the unchanged Go backend passed format, vet, lint, test and build checks. The Screenshot test bundle did not compile: unchanged `DormantResumeTests.swift` calls `LocalStore.setSuspendForTests`, which is only built under `DEBUG`. No Screenshot Swift suite pass is claimed.
