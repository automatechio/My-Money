# خريطة مشروع رصيد

## عايز تعمل إيه؟

- **تثبيت التطبيق أو تحديثه** — افتح مجلد `Releases` بجوار مجلد المشروع. اختر أحدث إصدار، ثم افتح `app-arm64-v8a-release.apk` على أغلب هواتف أندرويد الحديثة. اختر نفس نوع المعالج اللي استخدمته في الإصدار السابق. نسخة `armeabi-v7a` لأجهزة ARM القديمة ونسخة `x86_64` للمحاكي.
- **معرفة آخر مرحلة** — افتح [سجل التقدم](Docs/PROGRESS.md) ثم [خطة التنفيذ](Docs/05-build-plan.md).
- **تسليم المشروع لمبرمج** — ابدأ بـ[دليل الفريق](Docs/07-engineering-guide.md) و[قواعد الكود](Docs/06-coding-standards.md).

## إصدار نسخة جديدة على ويندوز

من مجلد `My Money` اضغط مرتين على [release.cmd](release.cmd). لإضافة وصف مخصص للتغييرات شغّل الأمر التالي من PowerShell داخل نفس المجلد.

```powershell
python -X utf8 tools/release.py --notes "تحسين شاشة المصروفات وإصلاح حساب الرصيد"
```

احفظ تغييراتك قبل البدء. يستخدم السكربت ملفات المشروع الحالية، ويأخذ عنوان آخر commit كوصف افتراضي. يحتاج Python 3.11 أو أحدث وFlutter وAndroid SDK وJava وملفات التوقيع الخاصة بالمشروع. لو شغّلت المشروع على جهاز جديد، نفّذ `flutter pub get` أولًا لتجهيز المكتبات.

1. يختار أعلى إصدار متاح من ملف المشروع ومجلدات الإصدارات، ثم يزيد الرقم الأخير ورقم البناء. مثلًا بعد `1.0.1+3` ينتج `1.0.2+4`.
2. يشغّل التحليل والاختبارات ويبني نسخ أندرويد في مجلد مؤقت. ما تعدّلش ملفات المشروع أثناء البناء.
3. يفحص شهادة التوقيع وهوية التطبيق `com.rasid.rasid` ورقم كل نسخة. أرقام أندرويد تختلف حسب المعالج.
4. بعد نجاح الفحوص ينشئ مجلدًا مثل `../Releases/v1.0.2/` ويحدّث `pubspec.yaml`. راجع التعديل واحفظه في Git. الرفع إلى GitHub يدوي.

| الملف داخل الإصدار | استخدامه |
|---|---|
| `RELEASE.md` | وصف التغييرات والتاريخ ورقم البناء |
| `release.json` | بيانات الإصدار والتوقيع ومصدر الكود |
| `SHA256SUMS.txt` | بصمة كل ملف للتأكد من سلامة النقل |
| `*.apk` | ثلاث نسخ، اختار واحدة مناسبة لجهازك |

### التحديث مع الاحتفاظ بالبيانات

اعمل نسخة احتياطية من الإعدادات قبل التحديث. افتح ملف APK على الهاتف واضغط **تحديث**. لو ظهر تعارض في التوقيع، توقّف وراجع مصدر النسخة المثبّتة. نسخة التطوير القديمة موقّعة بمفتاح مختلف، وحذف التطبيق يمسح بياناته المحلية. احتفظ بنسخة آمنة مشفرة من مجلد `.rasid` في حساب مستخدم ويندوز، فيه مفتاح التوقيع وكلمة مروره. فقدان المفتاح يمنع توقيع التحديثات بنفس الهوية.

## ترتيب الملفات

| المكان | المحتوى |
|---|---|
| `My Money/` | مستودع Git والكود والاختبارات |
| `../Releases/` | نسخ التسليم المحلية مرتبة بالإصدار |
| `../Archive/Original-docs/` | الفكرة والخطة القديمة ونسخة تعليمات Copilot المكررة |
| `../Archive/Debug/` و`Java-logs/` و`Coverage/` | نسخة التطوير القديمة وتقارير الأعطال والاختبارات |

استنساخ Git يجلب المستودع فقط. احتفظ بنسخة مستقلة من الإصدارات والأرشيف.

## أعدّل فين؟

| المطلوب | ابدأ هنا |
|---|---|
| بدء التطبيق والتنقل | [main.dart](lib/main.dart) و[المسارات](lib/navigation/app_router.dart) |
| الرئيسية والمحافظ | `lib/features/home` و`lib/features/containers` |
| الدخل والمشتريات وسجل النشاط | `lib/features/entries` |
| التحويل والتسوية وإقفال الشهر | `lib/features/transfers` و`lib/features/reconciliation` |
| الخطط والفروع | [أوامر الخطط](lib/features/plans/plan_commands.dart) و[محركات الحساب](lib/domain/engine) |
| القفل والخصوصية | [شاشات الأمان](lib/features/safety) و[خدمة القفل](lib/application/providers/safety_provider.dart) |
| النسخ الاحتياطي | [اختيار الملفات](lib/application/services/backup_service.dart) و[التحقق والاستعادة](lib/data/repositories/backup_repository.dart) |
| التنبيهات | [الشاشة](lib/features/reminders/reminder_screen.dart) و[الخدمة](lib/application/services/local_notification_service.dart) و[مهمة أندرويد](android/app/src/main/kotlin/com/rasid/rasid/ReminderJob.kt) |
| الألوان والنصوص والأموال | `lib/core` و`lib/shared/presentation/widgets` |
| التخزين والمعاملات | `lib/data/repositories` و`lib/data/database` و[مرجع الجداول](Docs/03-data-model.md) |
| الاختبارات | `test/` وصور المقارنة داخل `goldens` |
| المنصات والخطوط والمكتبات | `android/` و`ios/` و`assets/` و`pubspec.yaml` و`pubspec.lock` |

مثال لتتبّع مصروف قبل حفظه. يقرأ [استعلام الميزانية](lib/data/database/daos/entry_budget_dao.dart) حدود الفرع واستهلاكه. يمرّر [مزود البيانات](lib/application/providers/entry_budget_provider.dart) النتائج للنموذج. تحسب [دالة المعاينة](lib/domain/engine/purchase_preview.dart) المتبقي بالقروش وتعرضه [الواجهة](lib/features/entries/budget_hint.dart).

## ملاحظات التشغيل

عند تفعيل التذكيرات، يطلب التطبيق من أندرويد مراجعتها دوريًا في الخلفية. توقيت التنفيذ خاضع لتوفير الطاقة وإعدادات الجهاز. بعد الإيقاف الإجباري افتح التطبيق مجددًا.

تتولّد مجلدات `build/` و`.dart_tool/` أثناء العمل. احتفظ بملفات `.g.dart` المتتبعة وملف `pubspec.lock`. بعد التنظيف شغّل `flutter pub get` ثم `flutter analyze` و`flutter test`. تعليمات العمل في [AGENTS.md](AGENTS.md).
