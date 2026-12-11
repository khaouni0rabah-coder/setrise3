# SetRise — تتبّع الخطوط والحركة (دفعة أولى)

تاريخ الفحص: 11 ديسمبر 2026  
مصدر الفحص: ملف `setrise3-main (1).zip` الذي أُرفق في المحادثة.  
النطاق: فحص مصدر الملفات ومسارات الخطوط والحركة، مع تعديل واحد محدود في شاشة الخلاصة العمودية.

> هذه مراجعة لنسخة ZIP المرفوعة فقط. لم أستطع التحقق من أحدث `main` مباشرة لأن الوصول الشبكي إلى GitHub غير متاح في بيئة التنفيذ. كما أن مراجع النسخ داخل الملفات لا تتطابق: `BASE_COMMIT.txt` يشير إلى `4774dc10...`، و`PATCH_BASE_COMMIT.txt` يشير إلى `211eb8b3...`، بينما وثيقة التسليم السابقة تشير إلى `2380c75...`. لذلك لا أتعامل مع أي منها على أنه إثبات لأحدث رأس فرع.

## 1. الخطوط — الحالة الفعلية

- `pubspec.yaml` يضيف `google_fonts: ^6.2.1`.
- `lib/core/theme/app_text_styles.dart` ينشئ أدوار النص باستخدام `GoogleFonts.inter` و`GoogleFonts.interTextTheme`.
- `lib/core/theme/app_theme.dart` يضع `fontFamily: 'Inter'` في `ThemeData` ويستخدم `AuroraTextStyles.textTheme`.
- `assets/fonts/` لا يحتوي حالياً على ملفات TTF/OTF؛ الموجود فقط `.gitkeep`.
- مجلد `assets/fonts/` مدرج كأصل في `pubspec.yaml`، لكن هذا لا يعني أن ملفات الخطوط مضمّنة.
- لا يوجد في `TextStyle` الحالي إعداد صريح لعائلة خط عربية احتياطية. لذلك شكل العربية يعتمد على آلية fallback الخاصة بالنظام/Flutter، وليس على ملف عربي محلي موحد داخل التطبيق.
- النتيجة: Inter محدد في الكود، لكنه يعتمد على `google_fonts` وقت التشغيل، ولا توجد حزمة خطوط Inter/Arabic محلية داخل هذه النسخة. لا يصح وصف الخط بأنه bundled/offline-ready.

## 2. الحركة — الملفات المركزية

| الملف | المسؤولية التي تحقق منها الفحص |
|---|---|
| `lib/core/theme/app_motion.dart` | مدد وحركات Aurora: micro، standard، emphasized، bouncy، passive mount، image crossfade، double-tap like، typing/live/online pulses، spring ceiling. |
| `lib/core/theme/app_physics.dart` | نابض الخلاصة العمودية، عتبة fling، spring لبطاقات المواعدة، حدود السحب، و`CustomSnapPhysics`. |
| `lib/core/theme/gallery_widget.dart` | تمرير معرض الصور، crossfade للصور، وانتقالات العرض. |
| `lib/core/widgets/video_card.dart` | يحتوي `AnimationController` فعلياً لنبضة القلب عند double-tap، مع موضع اللمسة والـhaptic؛ لكن لم أجد استدعاءً لـ`AuroraVideoCard` خارج تعريفه في `lib/` و`test/`، لذلك لا أعد هذه الحركة جزءاً مؤكداً من شاشة مستخدمة حالياً. |
| `lib/core/widgets/story_card.dart` | نبض فعلي لشارة Live وظهور/اختفاء الصور؛ المكوّن مستعمل من `lib/features/setrize/screens/widgets/stories_bar.dart`. |
| `lib/core/widgets/person_card.dart` | سحب البطاقة، الدوران، spring-back/fling، نبض حالة online، وتفاعل الضغط؛ المكوّن مستعمل من `lib/features/date/screens/widgets/swipe_card.dart`. |
| `lib/core/widgets/shop_card.dart` | حركة فعلية مرتبطة بتفاعل البطاقة/السلة وانتقال الصورة؛ المكوّن مستعمل من `lib/features/shop/widgets/product_card.dart`. |
| `lib/features/chat/screens/widgets/message_bubble.dart` | دخول الرسالة عبر Fade/Slide وسحب الرد. |
| `lib/core/theme/message_bubble.dart` | مؤشر كتابة بثلاث نقاط عبر AnimationController متكرر. |

## 3. الحركة — ما كان غير موصول وتم إصلاحه

### `lib/features/setrize/screens/set_screen.dart`

قبل التعديل:
- شاشة الخلاصة تستخدم `PageView.builder` عمودياً.
- الحركة كانت تعتمد على `BouncingScrollPhysics` فقط.
- الانتقال البرمجي إلى الصفحة التالية يستخدم `Duration(milliseconds: 350)` محلياً.

بعد التعديل:
- رُبطت الشاشة بـ`CustomSnapPhysics` من `app_physics.dart` مع الاحتفاظ بارتداد الحواف عبر `BouncingScrollPhysics` كأب للفيزياء.
- أصبح الانتقال البرمجي يستخدم `AuroraMotion.emphasized` و`AuroraMotion.emphasizedCurve`.
- لم تتغير طريقة بناء المنشور أو قائمة البيانات أو callbacks الخاصة بالإعجاب/التعليق/السحب أو `PageController`.

هذا توصيل فعلي لفيزياء وحركة موجودتين مسبقاً؛ ليس مجرد تعليق أو وصف. لا يعني ذلك أن كل تطبيق SetRise أصبح يستخدم نظام الحركة الموحد؛ لا تزال هناك وحدات تستخدم مدد/حركات محلية أو مجموعة `AvMotion`.

## 4. أنظمة متوازية يجب عدم توسيعها

وجد الفحص مجموعة ثانية داخل `lib/core/theme/aurora/`:

- `AvMotion` في `av_motion.dart`.
- `AvTheme` في `av_theme.dart`.
- `AvSnapPhysics` في `av_motion.dart`.

تستخدم بعض شاشات Date V2 هذه المجموعة، في حين تستخدم بقية المكونات `AuroraMotion` و`AuroraTheme`. هذا ازدواج فعلي في رموز الحركة والثيم. لم أدمج النظامين في هذه الدفعة حتى لا تتغير حركة/هوية شاشات Date دون تتبع كل استعمالاتها واختبارها.

كما أن `AuroraSpringTimeout` معرّف في `app_motion.dart` ولم يظهر له استعمال فعلي خارج تعريفه في هذه النسخة. لم أحتسب وجوده كحركة مطبّقة.

## 5. حدود التحقق

- تم فحص مسارات الملفات ومراجع الكود وفرق التعديل نصياً.
- بيئة التنفيذ الحالية لا تحتوي على `flutter` أو `dart` في PATH؛ لذلك لم أستطع تشغيل `dart format` أو `flutter analyze` أو اختبارات Flutter أو بناء APK.
- لم يتم تعديل الخطوط أو إضافة ملفات خطوط. سبب ذلك أن مجلد الخطوط فارغ حالياً، ولا يصح إضافة ملفات خطوط غير متحققة أو الادعاء بأنها مضمّنة.
- لم يتم تعديل أي خدمة أو قاعدة بيانات أو حالة Riverpod أو Route أو API في هذه الدفعة.

## 6. الملفات التي تغيرت في هذه الدفعة

1. `lib/features/setrize/screens/set_screen.dart` — ربط فيزياء الخلاصة والانتقال برموز Aurora الموجودة.
2. `UI_MOTION_FONT_TRACE_AR.md` — سجل هذا التتبع وحدود ما تم التحقق منه.
