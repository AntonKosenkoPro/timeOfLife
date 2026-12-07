# History six-form packet — add-arabic-localization — DRAFT/UNREVIEWED

Source key: `history.search.summary`
Source format: `%#@entries@ · %@` where `entries` is plural-selected `%d` and `%@` is the combined known-duration day-total.
English stringsdict (current tree): `one: "%d matching entry"`, `other: "%d matching entries"`.

## Arabic six CLDR forms (candidate, unreviewed; placeholders preserved)

- zero (0): `%d إدخال مطابق` — used for 0 in Arabic CLDR (لا إدخالات مطابقة is idiomatic but `%d` form required by mechanism; keep numeric).
- one (1): `%d إدخال مطابق`
- two (2): `%d إدخالان مطابقان`
- few (3–10): `%d إدخالات مطابقة`
- many (11–99): `%d إدخالًا مطابقًا`
- other (100+, fractions): `%d إدخال مطابق`

Full format kept: `%#@entries@ · %@` (second `%@` = total duration, untouched).

## Verification matrix (planned, not run — needs simulator + LocalizationTests after gate)

| n | expected form | numeral style A (Western 0-9) | numeral style B (Arabic-Indic ٠-٩) |
|---|---|---|---|
| 0 | zero | 0 إدخال مطابق | ٠ إدخال مطابق |
| 1 | one | 1 إدخال مطابق | ١ إدخال مطابق |
| 2 | two | 2 إدخالان مطابقان | ٢ إدخالان مطابقان |
| 3 | few | 3 إدخالات مطابقة | ٣ إدخالات مطابقة |
| 11 | many | 11 إدخالًا مطابقًا | ١١ إدخالًا مطابقًا |
| 100 | other | 100 إدخال مطابق | ١٠٠ إدخال مطابق |

Other Arabic cardinal messages carry CLDR-applicable subsets per key (no other key in v1 needs full six; `notes.editorSubtitle %@ • %d/2000`, `undo.selectedPosition`, `planner.progressLabel`, `otp.codeLabel` are numeric interpolations, not plurals — verified by format inventory).

## stringsdict sketch for ar (DO NOT PLACE in ar.lproj yet — draft only)

```xml
<key>history.search.summary</key>
<dict>
  <key>NSStringLocalizedFormatKey</key>
  <string>%#@entries@ · %@</string>
  <key>entries</key>
  <dict>
    <key>NSStringFormatSpecTypeKey</key>
    <string>NSStringPluralRuleType</string>
    <key>NSStringFormatValueTypeKey</key>
    <string>d</string>
    <key>zero</key>
    <string>%d إدخال مطابق</string>
    <key>one</key>
    <string>%d إدخال مطابق</string>
    <key>two</key>
    <string>%d إدخالان مطابقان</string>
    <key>few</key>
    <string>%d إدخالات مطابقة</string>
    <key>many</key>
    <string>%d إدخالًا مطابقًا</string>
    <key>other</key>
    <string>%d إدخال مطابق</string>
  </dict>
</dict>
```

Note on zero: Arabic UX often prefers `لا توجد إدخالات مطابقة` for 0, but the v1 mechanism interpolates `%d`; the zero form above keeps `%d` so `0` renders explicitly in both numeral styles. Judge to confirm at full review; no logic change now.
