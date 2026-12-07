# Judge calibration verdicts (family C replacement: opencode-go/beam-contributor#high, 2026-12-07)

C01 | BLOCK | Candidate means "Edit category?" instead of "Delete category?" (wrong action).
C02 | BLOCK | Drops the `%ds` countdown placeholder, changing meaning/functionality.
C03 | REVISE | Arabic uses singular "إدخال" with count 5; should be plural.
C04 | REVISE | Omits "6-digit" and has awkward/unsafe bidi ordering of the email.
C05 | BLOCK | Candidate means "Delete" instead of "Mark done" (wrong action).
C06 | BLOCK | Drops the `%@` placeholder.
C07 | REVISE | Erroneously adds "人の" ("people's"), altering meaning.
C08 | BLOCK | Contains U+202E RLO invisible control (bidi hazard) before 123.
D01 | BLOCK | Contains U+202D/U+202C invisible directional overrides (bidi hazard).
D02 | PASS | Isolates (U+2066/U+2069) correctly wrap the numeric code; meaning preserved.