#!/usr/bin/env python3
"""Japanese prep packet builder (mechanical only — no linguistic judgment).

Reads en source + ja draft, emits:
  review/parity-report.txt   key parity vs en (one-line assignments only;
                             unparsed lines are warned on stderr, NOT validated
                             — run plutil -lint separately per tasks.md 2.3),
                             format-specifier identity/type check (same regex as
                             LocalizationTests), stringsdict other-only check
  review/ratios.tsv          key, en_len, ja_len, ratio, flag(>1.3x)
  review/verdict-ledger.tsv  key, en_source, ja_candidate, ratio, verdict(PENDING), notes
  review/blind-input.md      opaque-ID blind packet (candidate + neutral context only)
  review/blind-mapping.tsv   opaque-ID -> key (LOCAL ONLY, never send to Family B)
"""
import re, sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]  # review/
REPO = ROOT.parents[3]  # repo root: review -> change -> changes -> openspec -> repo
EN = REPO / "ios/TimeOfLife/TimeOfLife/Localization/en.lproj/Localizable.strings"
JA = ROOT / "draft-ja/Localizable.strings"
DICT = ROOT / "draft-ja/Localizable.stringsdict"

STR_RE = re.compile(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)";\s*$')
SPEC_RE = re.compile(r"%ds|%lld|%(?:\d+\$)?[@dfsu]|%#@\w+@")

def parse(path):
    d = {}
    order = []
    with open(path, encoding="utf-8") as f:
        for ln, line in enumerate(f, 1):
            s = line.strip()
            if not s or s.startswith("/*") or s.startswith("//"):
                continue
            m = STR_RE.match(s)
            if not m:
                print(f"WARN {path.name}:{ln}: unparsed: {s[:80]}", file=sys.stderr)
                continue
            k, v = m.group(1), m.group(2)
            d[k] = v
            order.append(k)
    return d, order

def specs(text):
    out = []
    for pos, m in enumerate(SPEC_RE.finditer(text)):
        s = m.group(0)
        if s == "%ds":
            out.append("%d")
            continue
        if "$" in s:
            dollar = s.index("$")
            try:
                slot = int(s[1:dollar])
            except ValueError:
                out.append(s)
                continue
            if slot == pos + 1:
                out.append("%" + s[dollar + 1:])
                continue
        out.append(s)
    return out

# Neutral surface context per key prefix (location only — never source text).
def neutral_context(key):
    p = key.split(".")[0]
    return {
        "app": "app identity label", "welcome": "welcome screen",
        "authGate": "launch gate screen", "guest": "guest data screen",
        "syncEnrollment": "sync enrollment sheet", "track": "track screen, chip",
        "emailEntry": "email entry screen", "otp": "code entry screen",
        "signOut": "sign-out control", "account": "account screen",
        "common": "shared fragment", "validation": "validation message",
        "error": "error banner", "appleSignIn": "sign-in button",
        "timer": "timer screen", "activity": "system live surface",
        "tab": "tab bar", "profile": "profile screen",
        "history": "history screen", "insights": "insights screen",
        "logTime": "log-time sheet", "entry": "entry form",
        "name": "name picker", "notes": "notes editor",
        "category": "category editor", "catalogIcon": "icon accessibility label",
        "undo": "selection accessibility", "manage": "categories list",
        "categoryEditor": "category editor", "planner": "day planner",
        "delete": "delete confirmation",
    }.get(p, "app surface")

en, en_order = parse(EN)
ja, ja_order = parse(JA)

lines = []
lines.append(f"en keys: {len(en)}  ja keys: {len(ja)}")
missing = [k for k in en if k not in ja]
extra = [k for k in ja if k not in en]
lines.append(f"missing in ja: {len(missing)} {missing if missing else ''}")
lines.append(f"extra in ja: {len(extra)} {extra if extra else ''}")
order_ok = (ja_order == en_order) if not missing and not extra else False
lines.append(f"key order parity vs en: {'OK' if order_ok else 'DIFF (see ledger order)'}")

spec_drift = []
for k in en:
    if k in ja and specs(en[k]) != specs(ja[k]):
        spec_drift.append((k, specs(en[k]), specs(ja[k])))
lines.append(f"specifier drift: {len(spec_drift)}")
for k, e, j in spec_drift:
    lines.append(f"  {k}: en={e} ja={j}")

# stringsdict other-only check: all CLDR plural categories, not just `one`.
# ru ships one/few/many/other, so a `few`-branch draft must fail loudly too.
dtext = DICT.read_text(encoding="utf-8")
plural_keys = re.findall(r"<key>(zero|one|two|few|many|other)</key>", dtext)
has_other = "other" in plural_keys
extra_plurals = [k for k in plural_keys if k != "other"]
lines.append(f"stringsdict other present: {has_other}, non-other plural keys (must be empty): {extra_plurals}")
if not has_other or extra_plurals:
    (ROOT / "parity-report.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    raise SystemExit(f"stringsdict must be other-only: has_other={has_other}, extra={extra_plurals}")

(ROOT / "parity-report.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")

# ratios + ledger scaffold (never clobber adjudication: a rebuild preserves any
# existing non-PENDING verdict/notes per key; fresh keys start PENDING)
rat = ["key\ten_len\tja_len\tratio\tflag_gt_1_3"]
led = ["key\ten_source\tja_candidate\tratio\tverdict\tnotes"]
led_path = ROOT / "verdict-ledger.tsv"
prior = {}
if led_path.exists():
    for row in led_path.read_text(encoding="utf-8").splitlines()[1:]:
        cols = row.split("\t")
        if len(cols) >= 6 and cols[4] not in ("", "PENDING"):
            prior[cols[0]] = (cols[4], cols[5])
flags = 0
for k in en_order:
    e = en[k]
    j = ja.get(k, "")
    rl = (len(j) / len(e)) if len(e) else 0.0
    f = "FLAG" if rl > 1.3 else "ok"
    if f == "FLAG":
        flags += 1
    rat.append(f"{k}\t{len(e)}\t{len(j)}\t{rl:.2f}\t{f}")
    e1 = e.replace("\t", " ")
    j1 = j.replace("\t", " ")
    v, n = prior.get(k, ("PENDING", ""))
    led.append(f"{k}\t{e1}\t{j1}\t{rl:.2f}\t{v}\t{n}")
(ROOT / "ratios.tsv").write_text("\n".join(rat) + "\n", encoding="utf-8")
(ROOT / "verdict-ledger.tsv").write_text("\n".join(led) + "\n", encoding="utf-8")
lines.append(f"length flags >1.3x: {flags}")
SID = f"J{len(en_order) + 1:03d}"  # stringsdict opaque ID derived from key count
lines.append(f"blind items: {len(en_order) + 1} (J001–J{len(en_order):03d} strings + {SID} stringsdict other branch)")
(ROOT / "parity-report.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")

# blind packet: opaque IDs, candidate + neutral context + placeholder fixtures only
FIX = {"%@": "“Gym”", "%d": "3", "%1$d": "2", "%2$d": "5", "%lld": "120"}
def fixtures(candidate):
    found = []
    for ph, val in FIX.items():
        if ph in candidate:
            found.append(f"{ph} → e.g. {val}")
    extra_ph = sorted(set(SPEC_RE.findall(candidate)) - set(FIX))
    for ph in extra_ph:
        found.append(f"{ph} → preserve verbatim")
    return "; ".join(found) if found else "no placeholders — translate as-is"

b = ["# Blind back-translation input — Japanese (opaque IDs)",
     "",
     "Back-translate each candidate into natural English. Rules:",
     "- You see ONLY the Japanese candidate + neutral usage context. No source, no key, no rationale.",
     "- Preserve every placeholder verbatim (%@, %d, %1$d, %2$d, %lld, %#@entries@).",
     "- Keep technical tokens unchanged: Lifio, OK, Debug, Internal.",
     "- Keep search-syntax tokens unchanged: in:, started:, ended:, duration:, has:,",
     "  name, categories, notes, AND/OR, -has:, HH:MM, HH:MM:SS, has:notes, has:category.",
     "- Fixture values are examples only, never part of the translation.",
     "",
     "Family/record: back-translator TBD (distinct from translator and judge).",
     ""]
mp = ["opaque_id\tkey  (LOCAL ONLY — never send to Family B)"]
if missing or extra:
    raise SystemExit(f"Incomplete draft: missing={missing}, extra={extra}")
for i, k in enumerate(en_order, 1):
    oid = f"J{i:03d}"
    mp.append(f"{oid}\t{k}")
    b.append(f"## {oid}")
    b.append(f"- Context: {neutral_context(k)}.")
    b.append(f"- Candidate: {ja[k]}")
    b.append(f"- Placeholders: {fixtures(ja[k])}")
    b.append("")
# Strings plural branch (read the `other` candidate from DICT, never hardcoded,
# so a regenerated packet reviews the current text instead of stale text).
_other = re.search(r"<key>other</key>\s*<string>(.*?)</string>", dtext, re.S)
if not _other:
    raise SystemExit("stringsdict missing <key>other</key>; refusing to fabricate a blind candidate")
OTHER = _other.group(1)
b.append(f"## {SID}")
b.append("- Context: search result count phrase.")
b.append(f"- Candidate: {OTHER}")
b.append(f"- Placeholders: {fixtures(OTHER)} (renders inside the count · duration pattern; preserve %d verbatim)")
b.append("")
mp.append(f"{SID}\t(history.search.summary: stringsdict other branch — LOCAL ONLY)")
(ROOT / "blind-input.md").write_text("\n".join(b), encoding="utf-8")
(ROOT / "blind-mapping.tsv").write_text("\n".join(mp) + "\n", encoding="utf-8")

print("\n".join(lines))
print(f"wrote ratios({len(en_order)}), ledger, blind({len(en_order) + 1} items incl. {SID} other branch)")
