# تقرير تدقيق وإصلاح مستودع SetRise

**المستودع:** https://github.com/khaouni0rabah-coder/setrise3.git  
**تاريخ التحقق:** 2026-12-03  
**نوع المشروع:** Flutter / Dart، مع Android Gradle وملفات منصات متعددة.

تم الآن بناء APK تجريبي بنجاح بعد إصلاح مصادر التطبيق والاعتماديات وإعداد Android. ملف APK صالح من ناحية سلامة الأرشيف والتوقيع، لكنه **Debug** وموقّع بمفتاح Android التجريبي، وليس إصدارًا نهائيًا للتوزيع التجاري أو النشر في Google Play.

## نتائج التحقق

- نجح `flutter pub get` بعد تحديث `connectivity_plus` في حزمة `core` من 5.0.2 إلى 6.1.5 وتحديث ملف القفل.
- نجح `dart run build_runner build` في الفحص السابق بعد تصحيح نماذج Freezed/JSON وإنشاء الملفات المولدة الناقصة.
- نجح `flutter test --no-pub`: **18 اختبارًا ناجحًا**.
- اكتمل `flutter analyze --no-pub` دون أخطاء من نوع `error`، لكن المحلل لا يزال يعرض **105 تحذيرات و1,165 معلومة lint**؛ أي 1,270 issue إجمالًا، ولذلك يخرج الأمر برمز غير صفري. أبرزها استعمالات API قديمة وملفات Material القديمة.
- نجح الأمر `flutter build apk --debug --target-platform android-arm64 --no-pub` بعد توحيد `compileSdk` لمكتبات Android الفرعية مع القيمة التي يحددها Flutter للتطبيق.
- اجتاز APK اختبار سلامة ZIP، وتحقق `apksigner` من توقيعه بتوقيع v2. يعرّف التطبيق نفسه بالمعرّف `app.setrise.setrise`، والحد الأدنى Android API 24، و`targetSdk` 36. يحتوي الأرشيف على مجلدات native للمعماريات `arm64-v8a` و`armeabi-v7a` و`x86_64`، وتوجد مكتبة Whisper الخاصة بـarm64.

حجم ملف Debug الحالي **378,395,284 بايت**. بصمته SHA-256 هي:

```text
fa40b8c935e9c7ae2073fac4fdd40ef1c53f29dc4e18236cf6024aaa2a0f4063
```

لم يُختبر التثبيت على هاتف فعلي في هذه البيئة. نتيجة البناء والتحقق من التوقيع تعني أن الملف صالح تقنيًا للتثبيت الجانبي على جهاز متوافق، لكنها لا تثبت عمل كل ميزة أو تكامل الخادم.

## أسباب الانكسار التي عولجت

كان المستودع يفتقد أجزاء Android/Gradle الأساسية، ومنها إعداد التطبيق وManifest و`MainActivity` وموارد التشغيل وGradle Wrapper. أُنشئت الملفات أو أُصلحت، وعولجت قواعد التجاهل التي كانت تمنع إدراج ملفات Wrapper في Git.

ظهرت كذلك ملفات Dart تالفة أو بأسماء مبتورة، واستيرادات إلى ملفات مفقودة، وأخطاء صياغة وعدم توافق في الاستدعاءات والنماذج. أُعيدت الملفات الصحيحة أو أُنشئت، وصُححت الشيفرة، ثم نجح توليد الملفات والاختبارات.

كان `record_linux` المحلول من Pub لا يطابق واجهة `record_platform_interface` الحديثة. أُضيف fork محلي للنسخة 1.1.1 مع دعم المعامل الاختياري `hasPermission(request:)`. ويُظهر سجل واجهة المنصة أن `request` أصبح اختياريًا في الإصدارات الحديثة؛ كما وثّق مشروع `record` مشكلة عدم توافق إصدار Linux القديم مع `startStream` [3] [4] [5].

كان استيراد Whisper لـFFmpeg يسبب تسجيل إضافتي FFmpeg المتعارضتين معًا. حُل ذلك عبر shim Dart محلي يوجّه Whisper إلى FFmpeg الكامل، دون تسجيل إضافة Android ثانية متضاربة.

كُشف أثناء البناء عن تعارضين في `compileSdk`: إصدار `connectivity_plus 5.0.2` كان يطلب Android API 33 بينما تتطلب بعض AndroidX API 34. كما كان `file_picker` يبني على API 34 في حين تطلب إضافة Android مرتبطة به API 36. سجل `connectivity_plus 5.0.2` يذكر التراجع عن رفع compileSdk إلى 34، بينما يوثق الإصدار 6.1.5 متطلبات compileSdk 34 وJava 17 وAGP 8.3 أو أحدث وGradle 8.4 أو أحدث [1] [2]. رُفع الاعتماد إلى 6.1.5، وعُدّل `NetworkInfo` ليفحص قائمة `ConnectivityResult` الجديدة، ثم جرى توحيد compileSdk للإضافات مع قيمة Flutter الفعلية.

## ما لم يُحسم بعد

البناء الذي تحقق هنا هو Debug فقط. محاولة Release السابقة تعطلت عند تشغيل أداة AOT `gen_snapshot` عبر QEMU على بيئة ARM، لذلك ينبغي إجراء بناء Release على جهاز Linux x86_64 أصلي أو CI مناسب، ثم توقيعه بمفتاح Release خاص. إعداد المشروع الحالي يوقّع Release بمفتاح Debug للتطوير؛ يجب استبداله قبل أي توزيع رسمي.

لتجنب ترجمة أربع معماريات native ببطء شديد على ARM/QEMU، حُصر `abiFilters` لحزمة `whisper_ggml` في كاش Pub المحلي لهذه الجلسة على `arm64-v8a` أثناء إنشاء هذا APK. لم يُضف هذا التغيير إلى المستودع أو الحزمة المصدرية؛ بناء نظيف يعيد الاعتماد الرسمي إلى إعداداته الأصلية.

حجم APK كبير. يُنصح بتقليل المكتبات الأصلية غير اللازمة لكل جهاز، ثم إنتاج Android App Bundle أو ملفات APK مقسمة حسب ABI بعد اختبارها على أجهزة فعلية. كما بقيت تحذيرات lint كثيرة، ولم يُختبر اتصال `ApiClient` بالخادم أو الوظائف التي تتطلب خدمات خارجية.

جرى تعديل **150 إدخالًا** في شجرة العمل المحلية، منها ملفات معدّلة ومضافة ومحذوفة. فهرسها الكامل في `FILES_FIXED_AR.md`. لم تُنشأ commit ولم تُرفع التغييرات إلى GitHub؛ بقيت في مساحة العمل المحلية.

## توصيات الخطوة التالية

1. تثبيت APK Debug على هاتف Android متوافق مع arm64 واختبار فتح التطبيق والصلاحيات والكاميرا والصوت واختيار الملفات.
2. تشغيل بناء Release على CI أو Linux x86_64 أصلي، وإعداد keystore خاص ثم التحقق من التوقيع النهائي.
3. مراجعة تحذيرات ومعلومات `flutter analyze` تدريجيًا، مع إعطاء الأولوية للتحذيرات التي تتعلق بإهمال API أو سلامة الأنواع.
4. اختبار خدمات الشبكة وواجهة API ومفاتيح الخدمات الخارجية؛ نجاح البناء لا يثبت توافر الخادم أو صحة بيانات الإنتاج.
5. بعد مراجعة التغييرات، إنشاء commit ورفعها إلى GitHub إذا رغبت.

## المراجع

[1]: https://pub.dev/packages/connectivity_plus/versions/5.0.2/changelog "سجل تغييرات connectivity_plus 5.0.2"
[2]: https://pub.dev/packages/connectivity_plus/versions/6.1.5 "متطلبات connectivity_plus 6.1.5 وتوثيق واجهته"
[3]: https://github.com/llfbandit/record/issues/597 "مشكلة عدم توافق record_linux مع واجهة التسجيل"
[4]: https://pub.dev/packages/record_linux/versions/1.1.1/changelog "سجل تغييرات record_linux 1.1.1"
[5]: https://pub.dev/packages/record_platform_interface/changelog "سجل تغييرات record_platform_interface"
[6]: https://github.com/justsoft/video_thumbnail/issues/189 "مشكلة مستودع JCenter في إضافة الصور المصغرة"
[7]: https://jitpack.io/com/github/lincollincol/Amplituda/2.2.2/Amplituda-2.2.2.pom "بيانات POM لـ Amplituda 2.2.2 على JitPack"
[8]: https://github.com/lincollincol/Amplituda/releases "إصدارات Amplituda الرسمية"
