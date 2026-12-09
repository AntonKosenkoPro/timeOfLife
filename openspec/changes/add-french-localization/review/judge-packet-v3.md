# Judge packet - French v3 mini re-review (family C input, 4 rows)

Four rows rewritten after v2. For EACH row: compare SOURCE (English) vs FIXED CANDIDATE (French), using BACK-TRANSLATION as a cross-check, and return verdict PASS / REVISE / BLOCK plus a one-line rationale (same criteria: accuracy; vouvoiement never tu; placeholder/token identity, reordering allowed; orthography; tight fit; bidi). Output: one line per ID - `ID | verdict | rationale`. No other text.

| ID | L10n key | Tight | Long | Area context | Element | Source (EN) | Fixed candidate (FR) | Back-translation (EN) | Fixtures |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| FR-1566c2fe49 | delete.category.message | TIGHT |  | Manage categories | Manage categories | %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | La catégorie %@ sera retirée de toutes les entrées. Elles seront conservées. Secouez pour annuler. | The category %@ will be removed from all entries. They will be kept. Shake to undo. | « Exemple » |
| FR-94563d999d | history.search.error.date | TIGHT |  | History | History | Check the date after \"%@\". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | Vérifiez la date après « %@ ». Utilisez YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ ou HH:MM. | Check the date after « %@ ». Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ or HH:MM. | « Exemple » |
| FR-be01709cd8 | planner.progressLabel | TIGHT |  | My Day planner | My Day planner | Done %1$d of %2$d | %1$d/%2$d terminées | %1$d/%2$d completed | 2; 5 |
| FR-550f96e3ff | welcome.tagline |  | LONG | Welcome/guest | Welcome/guest | Personal time tracker. | Votre outil personnel de suivi du temps. | Your personal time tracking tool. |  |
