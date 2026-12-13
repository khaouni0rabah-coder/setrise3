# تقرير إصلاح إعداد بناء Android وCI — SetRise

## التغييرات الفعلية في النسخة الحالية

| الملف | التعديل |
|---|---|
| `android/gradle/wrapper/gradle-wrapper.properties` | تثبيت Gradle 9.9.4 مع SHA-256 الرسمي للتوزيعة. |
| `tool/restore_android_binaries.sh` | استعادة أيقونات Android الخمس من Base64، وتنزيل Wrapper JAR الرسمي عبر HTTPS، والتحقق من SHA-256 ومن وجود `GradleWrapperMain.class` قبل تثبيته. |
| `android/app/build.gradle.kts` | تطبيق Kotlin Gradle Plugin المعلن في settings لأن `android.builtInKotlin=false`، وإزالة توقيع Debug من Release، والتحقق من keystore حقيقي قبل مهام Release. |
| `android/settings.gradle.kts` | يعلن AGP 9.3.1 وKGP 2.4.20. |
| `.github/workflows/dart.yml` | CI لـFlutter 3.50.3: استعادة الـWrapper والأيقونات، إعداد Android SDK/NDK في وظيفتي Debug وRelease، تحليل Dart واختبارات وبناء Debug APK؛ Release AAB مشروط بأسرار المالك. |
| `codemagic.yaml` | محاذاة Flutter 3.50.3 وJava 17، وتشغيل بناء Debug غير موقّع بدلاً من محاولة Release بلا keystore. |
| `AURORA.md` | تصحيح وصف حفظ ملف Wrapper القديم. |

## تشغيل البناء المحلي

يحتاج أول تشغيل إلى اتصال إنترنت لتنزيل Wrapper JAR وتوزيعة Gradle. نفّذ من جذر المشروع:

```bash
bash tool/restore_android_binaries.sh
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --debug --no-pub
```

لا يحتوي ملف ZIP على `gradle-wrapper.jar`؛ هذا مقصود لأن الملف القديم المحفوظ في المصدر كان Wrapper Gradle 2.10 وغير متوافق مع سلسلة البناء الحالية. السكربت ينزّل Wrapper JAR الرسمي 9.9.4 ويتحقق من البصمة وبنية الأرشيف قبل تثبيته. ملف توزيع Gradle نفسه يتحقق منه Wrapper بواسطة `distributionSha256Sum`.

## إعداد توقيع Release

أنشئ keystore خاصاً بك مرة واحدة واحتفظ بنسخة احتياطية آمنة:

```bash
keytool -genkeypair -v \
  -keystore android/release-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias setrise-release
```

ثم أنشئ محلياً `android/key.properties`:

```properties
storeFile=release-keystore.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=setrise-release
keyPassword=YOUR_KEY_PASSWORD
```

`storeFile` مساره نسبةً إلى مجلد `android/`. ملفات التوقيع مستثناة من Git. في GitHub Actions استخدم الأسرار `ANDROID_KEYSTORE_BASE64` و`RELEASE_STORE_PASSWORD` و`RELEASE_KEY_ALIAS` و`RELEASE_KEY_PASSWORD`. لا تضع الأسرار في ملفات المشروع.

`MAPS_API_KEY` يُقرأ من Gradle property أو متغير بيئة. من دون مفتاح صالح لن تعمل خرائط Google الفعلية.

## ما تم التحقق منه في بيئة التحرير

- أداة الفحص المصدرية المحلية قرأت 1,026 ملف Dart: صفر أخطاء توازن delimiters، صفر استيرادات نسبية مفقودة، صفر callbacks فارغة حسب النمط الذي تفحصه الأداة.
- فحص YAML وXML ومجلدات الأصول المعلنة نجح عبر أداة الفحص نفسها.
- SHA-256 لإصدار Gradle 9.9.4 وWrapper JAR مطابقان لقيم Gradle الرسمية المنشورة.
- لا يوجد JAR جديد في الحزمة نفسها؛ سيُنزّل وقت استعادة البيئة. لم يتم فحص محتواه أو تشغيله محلياً بسبب انقطاع DNS.
- يجري في نهاية التسليم `bash -n` لسكربت الاستعادة و`android/gradlew`، وفحص YAML وXML وZIP.

## قيود لا يمكن تجاوزها هنا

- لا تحتوي البيئة على Flutter أو Dart أو Gradle. كما تعذر الوصول إلى `services.gradle.org` بسبب فشل DNS؛ لذلك لم يُنفذ `flutter pub get` أو `flutter analyze` أو `flutter test` أو APK/AAB build.
- KGP 2.4.20 موثق كتوافق كامل حتى Gradle 9.7.0؛ Kotlin يذكر إمكانية استخدام الإصدارات الأحدث مع احتمال تحذيرات أو عدم عمل بعض الميزات الحديثة. Gradle 9.9.4 اختير لإصلاحات أمان حديثة موثقة؛ يجب أن يحسم CI الفعلي توافق المجموعة قبل الإصدار.
- لم يقدم مالك المشروع keystore أو كلمات مروره أو مفتاح Google Maps. لذلك لا يمكن توقيع Release أو تفعيل الخرائط الحقيقية من هذه الجلسة.
- الخدمات الخلفية مثل الدفع، RTC والبث، الرسائل والنسخ الاحتياطي والمزامنة، الرفع والتخزين، إشعارات Push، AI، الروابط العامة والمشاركة الخارجية تحتاج مزود Backend وبيانات اعتماد فعلية. في المواضع التي تمت مراجعتها عُطلت رسائل النجاح الوهمية أو حُولت إلى تنبيه معاينة/عدم اتصال.
- ما زالت بيانات بعض الأقسام fixtures/preview. تم وضع إشعارات معاينة في الشاشات التي تمت مراجعتها، ولا يصح وصف التطبيق بأنه مكتمل Backend أو جاهز للنشر قبل إكمال تكامل الخدمات.
- لم تُدفع التغييرات إلى GitHub؛ لن يعمل CI حتى تُدمج في المستودع.
