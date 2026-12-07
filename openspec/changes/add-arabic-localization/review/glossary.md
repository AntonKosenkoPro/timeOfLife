# Arabic (MSA) glossary — add-arabic-localization — DRAFT/UNREVIEWED Family-A first pass

Status: draft, unreviewed, non-shipping. No judge, no BT family fan-out.
Register: Modern Standard Arabic, formal, VSO-friendly reordering allowed.
Date tree: origin/main 9f978e8f + proposal 8e9ec45e. German #287 policy not yet landed; this draft does not touch ar.lproj/app/appex.

## Fixed decisions (apply to every candidate)

- Brand `Lifio` never translated (`app.name`).
- `Apple` stays `Apple` in Latin inside Arabic (`Sign in with Apple` → `تسجيل الدخول باستخدام Apple`). Reason: system brand, matches platform sheets.
- Technical badges `Debug` / `Internal` stay Latin (universal technical terms, same precedent as ru).
- `OK` → `موافق` (system OK equivalent). Standalone `Cancel` → `إلغاء`.
- History query grammar stays ASCII: `in:`, `started:`, `ended:`, `duration:`, `has:`, `-has:`, `AND`/`OR`, field names `name`, `categories`, `notes`, ranges `A..B`, `A..*`, `*..B`, units `d/h/m/s`, dates `YYYY-MM-DD`, `YYYY-MM-DDTHH:MM:SSZ`, times `HH:MM`, example `duration:>30m` never translated.
- Placeholders preserved byte-for-byte: `%@`, `%d`, `%ds`, `%lld`, `%1$d`, `%2$d`, `%%`-free; `%@ • %d/2000`, `%d/2000`, `“%@”`, `\"%@\"`, `\\\"`/`\\\\` escapes unchanged.
- OTP digits: display strings may be Arabic; wire stays six ASCII digits (normalization is code, not copy).
- Numerals/calendar/time: no forced digit style in copy; system formatters decide.
- No bidi control characters in any candidate (U+200E/U+200F/U+202A–U+202E/U+2066–U+2069 forbidden — verified by check script).
- Punctuation: Arabic question mark `؟` for direct questions, `…` kept as `…`, middle dot `·` and bullet `•` kept ASCII as in source layout.

## Term table (source → approved MSA for this draft)

| Concept | MSA | Notes |
|---|---|---|
| Track (tab) | التتبع | short tab label |
| History (tab) | السجل | |
| Insights (tab) | الرؤى | |
| Profile | الملف الشخصي | |
| My Day | يومي | planner title, short |
| Sync / Sync now / Enable sync | المزامنة / مزامنة الآن / تفعيل المزامنة | verb `زامن` avoided; nominal preferred |
| Account | الحساب | |
| Category / Categories | فئة / الفئات | |
| Entry (time entry) | إدخال | plural إدخالات; keeps entry/entry-editor consistent |
| Task (planner) | مهمة | plural مهام |
| Timer Start / Stop | بدء / إيقاف | |
| Running / Ready / Saved / Saving | قيد التشغيل / جاهز / تم الحفظ / جارٍ الحفظ | |
| Recent | الأحدث | |
| Log Time | تسجيل الوقت | |
| Edit entry / Add entry / Save entry | تحرير الإدخال / إضافة إدخال / حفظ الإدخال | |
| Name | الاسم | |
| Notes | الملاحظات | |
| Duration | المدة | |
| Delete (destructive) | حذف | Erase local data also حذف (message disambiguates) |
| Sign out | تسجيل الخروج | Sign in = تسجيل الدخول |
| Continue | متابعة | Continue with Email = المتابعة باستخدام… |
| Guest / without an account | ضيف (avoided) / دون حساب | use دون حساب, no guest noun |
| Email | البريد الإلكتروني | |
| One-time code / code | رمز لمرة واحدة / الرمز | OTP short = الرمز where space tight |
| Resend | إعادة إرسال | |
| Offline / online | دون اتصال / — | |
| Search / Clear search | بحث / مسح البحث | |
| Matching (summary link) | مطابق | `history.matching` |
| Today / Yesterday / This week / All time | اليوم / أمس / هذا الأسبوع / كل الوقت | |
| In progress | قيد التنفيذ (planner) / جارٍ (history) — unified to قيد التنفيذ except history.inProgress → جارٍ for row brevity; see candidates |
| Without category | بلا فئة | |
| By category / By activity | حسب الفئة / حسب النشاط | |
| Clock / icons | descriptive MSA, no transliteration where Arabic word exists (هاتف for Phone, قلب for Heart) | icon a11y names stay functional, not poetic |
| Work/Hobby/Sport/Education/Relax/Sleep/Entertainment/Food seeds | العمل / الهواية / الرياضة / التعليم / الاسترخاء / النوم / الترفيه / الطعام | new datasets only |
| Selected / Not selected | محدد / غير محدد | |
| Shake to undo | هز للتراجع | matches existing undo voice |
| Double-tap to edit | انقر نقرًا مزدوجًا للتحرير | VoiceOver hint |
| Timer stopped (notes decision) | توقّف المؤقت | |
| Stop the timer first. | أوقف المؤقت أولًا. | blocked-Start message, visible + fades per #269 — copy unchanged in meaning |
| You can't delete the running task | لا يمكنك حذف المهمة الجارية | no apostrophe issue in Arabic |
| Less than a minute ago | قبل أقل من دقيقة | |
| %@ ago | قبل %@ | positional reorder allowed but kept prefix for sinmplicity |
