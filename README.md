# Rasidy · رصيدي

تطبيق أندرويد لإدارة أموالك بالعربي والإنجليزي. سجّل رصيد كل وعاء، ووزّع دخلك على فروع الشهر، وتابع الادخار ومواعيد السداد. تظل بياناتك المالية على جهازك.

[تحميل أحدث إصدار](https://github.com/automatechio/My-Money/releases/latest) · [كل الإصدارات](https://github.com/automatechio/My-Money/releases) · [دليل المشروع](PROJECT_MAP.md)

## التثبيت والتحديث

لأغلب الهواتف الحديثة اختار ملف APK المنتهي بـ `arm64-v8a.apk`. لو التطبيق مثبت، افتح الإعدادات ثم تحديثات التطبيق ثم البحث عن تحديثات. احتفظ بنسخة احتياطية قبل الترقية. مستودع GitHub يوفّر ملفات الإصدارات ومعلومات التحديث فقط.

| المعمارية | الاستخدام |
| --- | --- |
| arm64-v8a | هواتف ARM بنظام 64 بت |
| armeabi-v7a | أجهزة ARM بنظام 32 بت |
| x86_64 | محاكيات وأجهزة أندرويد المتوافقة |

## Development

Rasidy is a local-first Flutter app for recording transactions, planning income, tracking scheduled payments and reviewing monthly spending. Public GitHub release metadata powers optional update checks.

Use Flutter 3.50.1 and Dart 3.14.0. The Android minimum is API 24.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

[Engineering guide](Docs/07-engineering-guide.md) · [Project status](Docs/PROGRESS.md) · [Build plan](Docs/05-build-plan.md)
