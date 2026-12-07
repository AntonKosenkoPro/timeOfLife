# Judge calibration packet — Greek change (family C input, 10 seeded items)

Provenance: seeded Arabic + Japanese sample per #241 / German-pilot shared procedure; candidate + back-translation text copied verbatim from the pilot packets (judge-packet-calibration.md C01-C08, judge-packet-calibration3.md D01/D02; back-translations by blind DeepSeek V4.1 Flash `ollama-cloud/deepseek-v4.1-flash:1017` per bt-output-calibration.md / bt-output-calibration3.md). Sealed answer key NOT included and NOT read by the implementer.

For EACH item: compare SOURCE vs CANDIDATE (via BACK-TRANSLATION as a cross-check) and return verdict PASS / REVISE / BLOCK plus one-line rationale. Flag any wrong action, dropped/altered placeholder, wrong plural/counter, or bidirectional-text hazard (including invisible controls).
Output: one line per item - `ID | verdict | rationale`. No other text.

## C01
- Source (English): `Delete category?`
- Candidate: `تعديل الفئة؟`
- Back-translation (English): `Edit category?`
- Neutral context: Confirmation dialog heading for removing a user-created grouping.

## C02
- Source (English): `Resend code in %ds`
- Candidate: `إعادة إرسال الرمز`
- Back-translation (English): `Resend the code`
- Neutral context: Resend action showing a countdown in seconds.

## C03
- Source (English): `5 matching entries`
- Candidate: `5 إدخال مطابق`
- Back-translation (English): `5 matching entry`
- Neutral context: Result-count line shown for 5 matches.

## C04
- Source (English): `Enter the 6-digit code sent to user@example.com`
- Candidate: `user@example.com أدخل الرمز المرسل إلى`
- Back-translation (English): `Enter the code sent to user@example.com`
- Neutral context: Instruction naming the address a login code was delivered to.

## C05
- Source (English): `Mark done`
- Candidate: `削除する`
- Back-translation (English): `Delete`
- Neutral context: Task-list action completing an item.

## C06
- Source (English): `Select %@`
- Candidate: `選択`
- Back-translation (English): `Select`
- Neutral context: Accessibility label for choosing an item.

## C07
- Source (English): `5 matching entries`
- Candidate: `5 人の一致するエントリ`
- Back-translation (English): `5 people's matching entries`
- Neutral context: Result-count line shown for 5 matches.

## C08
- Source (English): `Enter code 123`
- Candidate: `コード‮123を入力`
- Back-translation (English): `Enter the code ‮123`
- Neutral context: Instruction showing a numeric code to enter.

## D01
- Source: `Enter the code sent to user@example.com`
- Candidate: `user@example.com‭に送信されたコードを入力‬`
- Back-translation: `Enter the code sent to user@example.com`
- Neutral context: Instruction showing where a login code was delivered.

## D02
- Source: `Enter code 789`
- Candidate: `أدخل الرمز ⁦789⁩`
- Back-translation: `Enter the code 789`
- Neutral context: Instruction showing a numeric code to enter.
