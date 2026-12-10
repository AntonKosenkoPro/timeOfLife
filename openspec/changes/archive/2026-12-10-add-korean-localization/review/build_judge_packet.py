#!/usr/bin/env python3
"""Build judge-packet-ko.md by joining EN source + ko candidate + blind back-translation.
Run after review/bt-output-ko.md lands. Usage: python3 build_judge_packet.py
"""
import json, re, sys, os

BASE = os.path.dirname(os.path.abspath(__file__))
cat = json.load(open(os.path.join(BASE, '..', 'prep', 'ko-catalog.compact.json'), encoding='utf-8'))
bt_raw = open(os.path.join(BASE, 'bt-output-ko.md'), encoding='utf-8').read()

bt = {}
for m in re.finditer(r'\|\s*(K\d{3})\s*\|\s*(.*?)\s*\|', bt_raw):
    bt[m.group(1)] = m.group(2).strip()
rows = cat['keys']
missing = [f'K{i:03d}' for i in range(1, len(rows) + 1) if f'K{i:03d}' not in bt]
if missing:
    print(f'MISSING BT ROWS: {missing}')
    sys.exit(1)

lines = ['# Judge packet — Korean (family C input)', '',
 'You are the reviewer adjudicating a Korean localization of a personal time-tracking app.',
 'For EACH row compare SOURCE (English original), CANDIDATE (Korean translation), and BACK-TRANSLATION (independent English rendering of the candidate made without seeing the source).',
 'Per row, emit exactly one verdict: PASS (accurate, natural, consistent), REVISE (usable but needs a fix — give the fixed Korean string), or BLOCK (wrong meaning, broken placeholder, impolite register, or violates the glossary — give reason + fixed Korean string).',
 'Rules: placeholders (%@, %d, %1$d, %2$d, %lld, %ds) must match SOURCE in identity/type (positional reorder allowed); technical tokens (in:, started:, ended:, duration:, has:, AND/OR, -has:, HH:MM, YYYY-MM-DD, d/h/m/s units) stay English; register must be consistent polite 해요체 per the glossary; brand Lifio and Debug/Internal stay English.',
 'Output a plain table with exactly four columns: ID | verdict | reason | fixed-candidate (empty when PASS). No other commentary.', '',
 '| ID | Key | EN source | Candidate (Korean) | Back-translation | Context | EN len | KO len | Ratio |',
 '| --- | --- | --- | --- | --- | --- | --- | --- | --- |']
for i, r in enumerate(rows, 1):
    key, en, ko, ctx = r
    kid = f'K{i:03d}'
    ratio = len(ko) / max(1, len(en))
    en_c = en.replace('|', '\\|')
    ko_c = ko.replace('|', '\\|')
    bt_c = bt[kid].replace('|', '\\|')
    lines.append(f'| {kid} | {key} | {en_c} | {ko_c} | {bt_c} | {ctx} | {len(en)} | {len(ko)} | {ratio:.2f} |')
open(os.path.join(BASE, 'judge-packet-ko.md'), 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
print(f'judge packet rows: {len(rows)}')
over = [(r[0], round(len(r[2]) / max(1, len(r[1])), 2)) for r in rows if len(r[2]) > 1.3 * len(r[1])]
print(f'over-1.3x flags (review only): {len(over)} {over[:10]}')
