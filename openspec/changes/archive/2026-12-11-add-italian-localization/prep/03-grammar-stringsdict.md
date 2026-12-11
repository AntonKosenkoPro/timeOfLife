# 03 — Duration / date / count grammar + stringsdict branches (candidate)

> Candidate grammar note for the judge. No formatter code changes (existing Foundation
> formatters render; this file only pins the Italian wording contract + the candidate
> `stringsdict` XML to wire at shipment).

## Dates and times (Italy region, system formatters — no custom code)

- Relative days: `Oggi` / `Ieri` (`history.day.today/yesterday`, `timer.startToday/startYesterday`,
  `insights.period.today`). Unchanged semantics; system calendar supplies the day math.
- Start timestamps: `Iniziato %@` / `Iniziato ieri %@` — `%@` is the system-formatted time
  (24-hour `HH:mm` in `it-IT`; the locale, not the string, decides).
- Start/end editor cards (`Inizio` / `Fine`), `Ora di inizio`, forward-shift labels
  (`Sposta l'inizio di 15/30 minuti più tardi`): minute numerals stay Arabic digits.
- Interval validation (`La fine deve essere dopo l'inizio`) and entry duration
  (`Durata: %@`) take the formatter-produced duration verbatim.
- 24-hour rendering is a **QA assertion on an Italy-region device**, not a string property.

## Counts and durations (singular/plural)

- Italian CLDR cardinals: **one** (exactly integer 1) vs **other** (0, 2+, fractions).
  Zero takes the plural: `0 voci corrispondenti`, never the singular.
- Search summary (the only `stringsdict` key): `one` → `%d voce corrispondente`,
  `other` → `%d voci corrispondenti`. Outer format `%#@entries@ · %@` unchanged
  (identity/type identical to EN; only the branch words translate).
- OTP VoiceOver (`Codice monouso, %d cifre`), undo position (`Selezionato, %d di %d`),
  planner progress (`Completate %1$d di %2$d` — positional specifiers preserved),
  name-too-long (`max %lld caratteri` — `%lld` preserved): numerals render via format args,
  Italian supplies only agreement around them.
- Qualifier keywords in search diagnostics (`in:`, `started:`, `ended:`, `duration:`, `has:`,
  field names `name/categories/notes`, `AND/OR`, `-has:`, `HH:MM`, units `d/h/m/s`, example
  dates) **stay English** in every locale per `LocalizationTests`; only surrounding copy translates.
  Draft `04` IT-0144..IT-0155 preserves every keyword byte-for-byte (judge must verify).

## Candidate `Localizable.stringsdict` (wire at shipment, NOT now)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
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
            <key>one</key>
            <string>%d voce corrispondente</string>
            <key>other</key>
            <string>%d voci corrispondenti</string>
        </dict>
    </dict>
</dict>
</plist>
```

- Branch check: `one` fires only for exactly 1 (CLDR `i = 1, v = 0`); fixtures at shipment:
  0 → other, 1 → one, 2 → other (task 4.1).
- No `zero` branch (Italian CLDR has none; adding one would be dead config).
- `NSStringFormatValueTypeKey = d` unchanged from EN (format-identity rule).
