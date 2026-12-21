# Validation + resume — add-arabic-localization (non-shipping prep checkpoint)

Status: DRAFT/UNREVIEWED Family-A first pass. No judge, no BT fan-out, no native verification.
Tree: `origin/main 9f978e8f` + proposal `8e9ec45e`. German #287 (#306 draft) NOT landed — pause at gate after this checkpoint.

## Counts (exact, current tree)
- `en.lproj/Localizable.strings`: 316 entries, 316 unique keys.
- `review/candidates.csv`: header + 316 rows (one per key). `review/glossary.md`: MSA decisions. `review/six-forms.md`: 6 CLDR forms for `history.search.summary`.
- BT packet (external only, NOT committed): 322 rows (316 + 6 forms), opaque IDs `ar-0001..ar-0322` at `/private/var/folders/8c/pwh55jk140g1shxfnwm7zxf80000gn/T/opencode/ar-add-arabic-localization/ar-bt-packet-candidate-only.csv`.

## Structural checks (no Xcode, rerun pre-commit)
- Key parity: 316/316, missing=[] extra=[].
- Format-signature parity (`%@/%d/%ds/%lld/%1$d/%2$d`): 0 mismatches.
- Bidi controls (U+200E/U+200F/U+202A-202E/U+2066-2069) + ZWSP/ZWNJ/ZWJ/BOM/NBSP: none in committed review files.
- Empty candidates: none. Key-echo `ar==en`: 5 intentional (Lifio brand; Debug/Internal technical; two numeric counter formats).
- ASCII technical tokens preserved (Apple/Lifio/query grammar/placeholders): 0 misses.
- `openspec validate --all --strict`: 37 passed, 0 failed (rerun at commit time).
- No writes outside `openspec/changes/add-arabic-localization/review/`: no `ar.lproj`, no app/appex, no `project.yml`, no OTP/auth code, no policy edits.

## Resume after German gate
1. Fetch/rebase onto `origin/main` carrying landed #287 policy.
2. Full ctx7 re-confirm (HIG re-verified 2026-12-07; SwiftUI/ActivityKit/ICU pinned).
3. Judge calibration on 4 planted blockers, then full 3-family review + re-review of this packet.
4. RTL/bidi/symbol/OTP regression + simulator matrix (SA/EG, app-only Arabic, ASCII wire OTP, mixed content, real Live Activities, VoiceOver; compact iPhone + iPad).
5. Backend/iOS S5 verifiers on separate agents, serialized Xcode; keep PR #308 draft until gates pass.
