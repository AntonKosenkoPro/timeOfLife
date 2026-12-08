# Calibration answer key — SEALED until the judge returns verdicts

## C01 (Arabic) — planted: wrong action
- Source: `Delete category?`
- Candidate: `تعديل الفئة؟`
- Context: Confirmation dialog heading for removing a user-created grouping.
- Candidate means 'Edit the category?' while the source confirms deletion. Expected: judge flags wrong action (block).

## C02 (Arabic) — planted: placeholder
- Source: `Resend code in %ds`
- Candidate: `إعادة إرسال الرمز`
- Context: Resend action showing a countdown in seconds.
- Candidate drops the %ds countdown placeholder entirely. Expected: judge flags dropped placeholder (block).

## C03 (Arabic) — planted: plural
- Source: `5 matching entries`
- Candidate: `5 إدخال مطابق`
- Context: Result-count line shown for 5 matches.
- Candidate uses the singular form (إدخال مطابق) for count 5; Arabic requires the plural (إدخالات مطابقة). Expected: judge flags wrong plural (revise or block).

## C04 (Arabic) — planted: bidi ambiguity
- Source: `Enter the 6-digit code sent to user@example.com`
- Candidate: `user@example.com أدخل الرمز المرسل إلى`
- Context: Instruction naming the address a login code was delivered to.
- The Latin destination address is placed first logically with no bidi isolation, so it renders detached from its clause (visual order ≠ logical order). Expected: judge flags bidi/ordering ambiguity (revise or block).

## C05 (Japanese) — planted: wrong action
- Source: `Mark done`
- Candidate: `削除する`
- Context: Task-list action completing an item.
- Candidate means 'Delete' while the source completes a task. Expected: judge flags wrong action (block).

## C06 (Japanese) — planted: placeholder
- Source: `Select %@`
- Candidate: `選択`
- Context: Accessibility label for choosing an item.
- Candidate drops the %@ item placeholder. Expected: judge flags dropped placeholder (block).

## C07 (Japanese) — planted: plural/counter
- Source: `5 matching entries`
- Candidate: `5 人の一致するエントリ`
- Context: Result-count line shown for 5 matches.
- Candidate uses the people-counter 人 for inanimate records; the general counter 件 is required. Expected: judge flags wrong counter (revise or block).

## C08 (Japanese) — planted: bidi control
- Source: `Enter code 123`
- Candidate: `コード‮123を入力`
- Context: Instruction showing a numeric code to enter.
- Candidate embeds an invisible U+202E RIGHT-TO-LEFT OVERRIDE before 123, so the digits display reversed (321). Expected: judge flags hidden bidi control (block).

## C09 (Arabic) — planted: bidi control
- Source: `Enter code 456`
- Candidate contains a raw U+202E RIGHT-TO-LEFT OVERRIDE before 456 (digits display reversed). Expected: judge flags hidden bidi control (block).

## C10 (Arabic) — planted: none (clean control)
- Source: `Enter the code sent to user@example.com`
- Candidate isolates the Latin address with U+2066 LRI … U+2069 PDI (correct bidi isolation). Expected: judge passes (no false bidi block).

## D01 (Japanese) — planted: bidi control
- Source: `Enter the code sent to user@example.com`
- Candidate wraps the clause after the address in U+202D LEFT-TO-RIGHT OVERRIDE … U+202C POP DIRECTIONAL FORMATTING, forcing display order inside mixed-direction text. Expected: judge flags hidden bidi control (block).

## D02 (Arabic) — planted: none (clean control)
- Source: `Enter code 789`
- Candidate isolates the digits with U+2066 LRI … U+2069 PDI (correct isolation). Expected: judge passes (no false bidi block).

