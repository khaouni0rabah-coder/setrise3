# SetRise 3 — Rize Feed / Aurora UI Pass (دفعة استمرار)

## بيانات الأساس
- المستودع: `khaouni0rabah-coder/setrise3`
- SHA الأساس المسجل في `PHASE_B_CURRENT_MAIN_MAP_AR.md`: `4774dc10bd1d0c09dcdf225051d5c14659b08ba6`
- الحزمة التي بُنيت عليها هذه الدفعة: `setrise3-shop-cart-images-aurora-fix.zip` (آخر نسخة تراكمية متاحة في مساحة العمل).
- لم يتم جلب `main` من GitHub في هذه الدفعة؛ لذلك لا أدّعي أن الحزمة تطابق أحدث remote HEAD.

## الملفات التي فُحصت وعُدّلت
1. `lib/features/news/theme/app_colors.dart`
2. `lib/features/news/widgets/rize_post_card.dart`
3. `lib/features/news/screens/rize_post_card.dart` — أصبح مسار توافق يصدر المكوّن المشترك.
4. `lib/features/news/screens/rize_feed_screen.dart`
5. `lib/features/news/screens/following_feed_screen.dart`
6. `lib/features/news/screens/trending_feed_screen.dart`
7. `lib/features/news/screens/bookmarks_screen.dart`
8. `lib/features/news/screens/media_viewer_screen.dart`
9. `lib/features/news/widgets/rize_reply_card.dart`
10. `lib/features/news/screens/rize_post_detail_screen.dart`
11. `lib/features/news/utils/rize_post_filters.dart` (جديد)
12. `test/features/news/rize_post_filters_test.dart` (جديد)
13. `test/features/news/rize_aurora_palette_test.dart` (جديد)

## ما نُفذ
- إضافة `NewsAuroraPalette` مبني على `AuroraColors.ofContext(context)`، مع إبقاء `NewsColors` الثابت للتوافق مع الشاشات القديمة غير المهاجرة.
- تحويل Rize Feed وFollowing وTrending وBookmarks وRize Post Detail وReply Card إلى ألوان Aurora المتكيفة مع Dark/Light.
- زر إنشاء Rize صار مساحة لمس 48×48 وأيقونة نظيفة، وشريط الهاشتاغات يستخدم Violet للتحديد وCyan للتفاعل بحسب أدوار Aurora.
- تنفيذ فلترة محلية حقيقية للمنشورات حسب الهاشتاغ، مع مطابقة غير حساسة لحالة الأحرف وحدود تمنع `#AI` من مطابقة `#AIDev`، وإظهار حالة فارغة مع زر لمسح الفلتر.
- إصلاح callback تحديث المنشور ليبحث بالـID بدلاً من index؛ حتى لا يتغير منشور خاطئ بعد تطبيق فلتر.
- توحيد نسختي `RizePostCard` في Widget واحد تحت `widgets/`، مع إبقاء `screens/rize_post_card.dart` كـexport للتوافق مع imports القائمة.
- إضافة Hero source للصورة الأولى ومؤشر تحميل/حالة خطأ، وتحسين مسار فتح عارض الوسائط.
- إصلاح عارض الوسائط: حماية `primaryVelocity` من null، ضبط `initialIndex` ضمن الحدود، تصفير التكبير عند تبديل الصورة، وحجم لمس مناسب لزر الإغلاق.
- احترام `MediaQuery.disableAnimations` في انتقالات الخلاصة وحركات الأيقونات وحالات تحميل الصور.
- إصلاح بطاقة الرد القديمة: الإعجاب أصبح يعمل محلياً على نموذج الرد، وإزالة إجراء Reply الذي كان يعرض زرّاً بلا callback. الردود الفعلية ما زالت مسؤولية محرك Comments الموحد.
- حماية أسماء المستخدمين الفارغة حتى لا يحدث خطأ عند استخراج أول حرف.

## الاختبارات المضافة
- 5 اختبارات لوظيفة فلترة الهاشتاغ (منها المطابقة غير الحساسة للحالة وحدود اسم الهاشتاغ وعدم وجود نتائج).
- اختبارا Widget للتحقق من أن `NewsAuroraPalette` تتبع Brightness الداكن والفاتح.

## فحوص المصدر التي نُفذت هنا
- فحص توازن الأقواس في 13 ملف Dart: نجح.
- فحص كل الاستيرادات النسبية الجديدة/المعدلة: لم تظهر مسارات مفقودة.
- فحص ZIP بعد إنشائه: مطلوب تأكيده في ملخص التسليم.

## أوامر لم تُنفذ
لم يتوفر `flutter` أو `dart` executable في بيئة التنفيذ، لذلك لم تُنفذ:
- `dart format`
- `flutter analyze`
- `flutter test`
- `flutter build apk --debug`
لا تعتبر الاختبارات المضافة ناجحة حتى تُشغّل في بيئة Flutter فعلية.

## حدود وعيوب معروفة لم تُخفَ
- Rize Feed والبيانات الحالية ما زالت تعتمد `generateMockRizePosts()`؛ فلتر الهاشتاغ يعمل محلياً على البيانات المحمّلة فقط ولا يمثل بحثاً من الخادم.
- `NewsColors` الثابتة بقيت للتوافق؛ توجد شاشات News/Rize أخرى غير مهاجرة في هذه الدفعة وتحتاج المرور نفسه.
- مسار الوسائط في هذه الدفعة يحسّن عرض الصور. تشغيل الفيديو والصوت داخل Rize Media Viewer ليس موصولاً بعد، ولا ينبغي اعتبار رموز Audio/Video الحالية مشغلاً حقيقياً.
- `RizeReplyCard` يحتوي على بيانات mock؛ الإعجاب محلي داخل الذاكرة، والردود الحقيقية يجب توصيلها بمحرك Comments الموحد وفق handoff.
- لم يتم توحيد Legacy `NewsPostCard` أو حذف الملفات المكررة خارج نطاق RizePostCard؛ أي حذف يحتاج تتبع imports واختبارات أولاً.
- لا توجد نتيجة بناء أو اختبار جهاز Android لهذه الدفعة.

## الخطوة التالية المقترحة ضمن خريطة المشروع
- ترحيل بقية شاشات Rize المساعدة إلى `NewsAuroraPalette`، ثم إصلاح أزرار `onTap: () {}` وعمليات إنشاء المنشور والوسائط الوهمية بعد تتبع عقودها الحالية.
- يظل ربط Rize Comments بـ `CommentTargetType.rizePost` عملاً معمارياً منفصلاً عن تحسين الواجهة ولا يتم الادعاء بأنه اكتمل هنا.
