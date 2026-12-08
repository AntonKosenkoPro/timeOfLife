# Judge calibration packet (family C input)

For EACH item: compare SOURCE vs CANDIDATE (via BACK-TRANSLATION as a cross-check) and return verdict PASS / REVISE / BLOCK plus one-line rationale. Flag any wrong action, dropped/altered placeholder, wrong plural/counter, or bidirectional-text hazard.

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

