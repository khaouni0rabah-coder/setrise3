# Tencent UGSV editor (lib/features/studio/tencent)

محرر فيديو مبني على Tencent Cloud UGSV الرسمي (الحزمة `tavmagic_cut_flutter` 1.0.1).
هذا المجلد معزول عن المحرر القديم `lib/features/studio/`، ولا يغيّر الـ router ولا تدفق النشر.

## ما الذي يعمل فعلاً

الحزمة تفتح واجهة Tencent الجاهزة (اختيار وسائط، تسجيل، مسودات، شاشة التحرير)،
وما تقدمه أدوات التحرير هو ما فيها هي. كودنا لا يعيد بناء أي أداة تحرير.
ما نملكه نحن:

1. تفعيل الترخيص قبل فتح أي شاشة.
2. فتح شاشة Tencent المطلوبة.
3. استقبال حدث النشر (PUBLISH) وتشغيل التصدير مع عرض التقدم.
4. إرجاع مسار الفيديو الناتج إلى SetRise.

## البنية

| الملف | المسؤولية |
|---|---|
| `config/tencent_license_config.dart` | قراءة `TENCENT_LICENSE_URL` و`TENCENT_LICENSE_KEY` من `--dart-define` |
| `services/tencent_license_service.dart` | تفعيل الترخيص ونتيجته، مع مهلة 30 ثانية وإعادة محاولة |
| `services/tencent_ugsv_service.dart` | فتح المحرر، حدث PUBLISH، التصدير، الإلغاء، إعادة المحاولة |
| `models/tencent_media_result.dart` | نتيجة التصدير: مسار الفيديو، الغلاف، الحجم |
| `models/tencent_export_state.dart` | حالة التصدير للواجهة |
| `widgets/tencent_export_progress.dart` | شريط التقدم ورسالة الخطأ |
| `screens/tencent_studio_screen.dart` | شاشة الدخول؛ تُرجع `TencentMediaResult` عند النجاح |
| `navigation/tencent_routes.dart` | `TencentRoutes.openStudio(context)` |

لا توجد شاشة تحرير أو تصدير خاصة بنا: التحرير يتم في شاشات Tencent، والتصدير يظهر تقدمه في `TencentExportProgress`.

## التدفق

```
create_hub_screen ("Tencent Studio")
  -> TencentRoutes.openStudio
  -> الترخيص يُفعَّل
  -> openSelectEdit / openRecordEdit / openDraftListForEdit
  -> المستخدم يحرر ويضغط نشر داخل واجهة Tencent
  -> generateVideoByEditKey (تقدم + إلغاء)
  -> TencentMediaResult(videoPath)
  -> PublishScreen(mediaPath: videoPath, isVideo: true)
```

## البناء

الـ SDK لا يُرفع إلى Git (أحد ملفات `.aar` حجمه نحو 119 MB). يُنزَّل وقت البناء:

```
bash tool/prepare_tencent_ugsv.sh install   # قبل flutter pub get
flutter pub get
flutter build apk --debug \
  --dart-define=TENCENT_LICENSE_URL=... \
  --dart-define=TENCENT_LICENSE_KEY=...
```

الناتج: `packages/tencent_ugsv/` و`android/app/src/main/assets/resource/` وكلاهما في `.gitignore`.

## الترخيص

1. احصل على License URL وLicense Key من لوحة Tencent (CSS أو VOD).
2. على Codemagic: أنشئ مجموعة متغيرات باسم `tencent_ugsv` فيها `TENCENT_LICENSE_URL` و`TENCENT_LICENSE_KEY` (سرّية)،
   ثم أزل التعليق عن سطري `groups` في workflow `tencent-ugsv-android`.
3. محلياً: مرّرهما بـ `--dart-define`.

لا تضعهما في المستودع. القيم المُمرَّرة بـ `--dart-define` تُضمَّن داخل التطبيق، وهذا أسلوب Tencent لتسليم الترخيص لتطبيق العميل.
بدون ترخيص تظهر شاشة الدخول رسالة واضحة وتبقى أزرار التحرير معطلة.

## قيود معروفة

- Android فقط. iOS غير مُعدّ (لم تُضف موارد `Resource/IOS`)، وتُرجع خدمة الترخيص خطأً واضحاً على iOS.
- لا يوجد كود خطأ خاص بامتلاء التخزين في الـ SDK؛ نكتشفه من نص الرسالة فقط.
- مقياس `progress` غير موثّق (0..1 أم 0..100)، فنقبل الحالتين.
- لا يوجد حدث عند خروج المستخدم من المحرر دون نشر؛ يعود ببساطة إلى شاشة الدخول.
- تمرير فيديو جاهز من SetRise عبر `openEdit(mediaResultList: ...)` غير منفذ: وحدة `FTAVKitMediaPickResult.duration` غير موثّقة.
- حزمة الـ plugin لا تسجّل مستقبل نتيجة الترخيص ولا مستقبل اختيار الوسائط؛ لذلك نسجّل نحن مستقبل الترخيص (`FTAVMagicBaseEvent.setUp`) ولا نستخدم `openMediaSelected`.
