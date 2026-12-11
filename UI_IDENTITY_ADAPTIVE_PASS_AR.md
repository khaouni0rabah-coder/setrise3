# تقرير دفعة هوية SetRise — Aurora Hybrid Balanced

## مصدر النسخة وحدود التحقق

- التعديلات مبنية على ملف المشروع المرفوع `setrise3-main (1).zip`.
- ملف `BASE_COMMIT.txt` داخل ذلك الأرشيف يذكر Commit: `4774dc10bd1d0c09dcdf225051d5c14659b08ba6` بتاريخ 7 ديسمبر 2026.
- وثيقة التسليم `SETRISE3_AI_HANDOFF_AR.md` تشير إلى Commit أحدث للتحقق: `2380c75aa8d7d297d8a1ed0e187701c4b9755613` بتاريخ 8 ديسمبر 2026.
- جرت محاولة قراءة `main` من GitHub مباشرة، لكنها لم تنجح بسبب تعذر حل اسم المضيف في بيئة التنفيذ. لذلك لا أزعم أن ZIP يطابق أحدث `main`؛ إنه تعديل حقيقي على Snapshot المرفوع فقط.

## ما تم تغييره

### ألوان وهوية Aurora

- الإبقاء على Silver/Graphite كأساس محايد.
- إضافة/استخدام `brandViolet` و`onBrandViolet` للعلامة وحالة التحديد.
- استخدام Cyan للتفاعل والروابط، وPink/Coral للتفاصيل الاجتماعية.
- إضافة foreground tokens `onError` و`onWarning` حتى لا تكون نصوص الشارات ضعيفة التباين.
- ضبط قيم Light للـCyan/Social/Success/Error بدرجات أغمق لرفع قابلية القراءة.
- ربط ألوان Typography بالأدوار الدلالية، مع مساعدات `brand`, `interactive`, `social`.

### الخطوط

- Inter بقيت عائلة التصميم الأساسية، عبر `google_fonts` الموجودة أصلاً في `pubspec.yaml`.
- لا توجد ملفات TTF/OTF داخل `assets/fonts/`؛ الموجود `.gitkeep` فقط. لذلك لم أضف ملفات خطوط غير متوفرة أو أدّعِ تضمينها.
- عند الحروف العربية التي لا يغطيها Inter، يعتمد Flutter على خط النظام الاحتياطي. لم أغيّر إلى عائلة أخرى حتى لا أخالف قرار الوثيقة.

### الأيقونات

- `IconButtonTheme` شفاف افتراضياً ولا يرسم خلفية ثابتة خلف Glyph.
- `AuroraIcon` و`AvIconBtn` يعرضان الأيقونات مباشرة، مع لون خامل محايد ولون Violet للحالة النشطة.
- أزرار الإجراء مثل Create وAdd to Cart احتفظت بسطحها المقصود كزر؛ الذي أزلناه هو الخلفية الزخرفية الدائمة من أزرار الأيقونات العامة، وليس سطح عناصر الإجراء الفعلية.

### التكيف مع لون المحتوى

- أضيف ربط `ImageProvider` بمحرك `AuroraContentColor` الموجود، مع أخذ عينة thumbnail صغيرة، تخزين النتائج في الذاكرة ومشاركة الطلبات المتزامنة.
- رُبط الاستخراج بالمكونات المشتركة: Video وStory وPerson وShop عندما تُمرر لها صورة فعلية.
- لون الوسائط يؤثر محلياً على التدرج السفلي، وهج الصورة/الحافة أو لون نبضة الإعجاب؛ لا يغير لون النص أو ألوان الإجراءات الدلالية.
- `ProductCard` الحالي في المتجر ما زال يمرر Emoji placeholder ولا يمرر `ImageProvider` لصور منتجات فعلية؛ لذلك لن يظهر استخراج اللون في قائمة المتجر الحالية حتى تتوفر صور حقيقية. لم أغيّر نموذج المنتج أو API لاختراع مصدر صور.

### الحركة

- ربط انتقالات التدرج في Video/Story/Person/Shop بألوان المحتوى المستخرجة.
- توحيد واجهة `Av*` القديمة لتستهلك Aurora Tokens وMotion بدلاً من نظام ألوان/حركة موازٍ.
- إيقاف نبض Live/Online وحركات Skeleton المتكررة عند تفعيل `MediaQuery.disableAnimations`.
- تطبيق مدة صفرية عند تقليل الحركة على انتقالات صور ومكونات محددة.
- الإبقاء على callbacks والتنقل وسلوك السحب والإعجاب والإضافة كما هي؛ تعديل Shop يوقف حركة الزر فقط عند Reduce Motion ولا يمنع callback.

## الملفات البرمجية المعدّلة

1. `lib/core/theme/app_colors.dart`
2. `lib/core/theme/app_effects.dart`
3. `lib/core/theme/app_icons.dart`
4. `lib/core/theme/app_text_styles.dart`
5. `lib/core/theme/app_theme.dart`
6. `lib/core/theme/aurora/av_colors.dart`
7. `lib/core/theme/aurora/av_effects.dart`
8. `lib/core/theme/aurora/av_motion.dart`
9. `lib/core/theme/aurora/av_theme.dart`
10. `lib/core/theme/aurora/av_type_metrics.dart`
11. `lib/core/theme/aurora/av_ui.dart`
12. `lib/core/widgets/person_card.dart`
13. `lib/core/widgets/shop_card.dart`
14. `lib/core/widgets/story_card.dart`
15. `lib/core/widgets/video_card.dart`
16. `lib/features/home/screens/widgets/pull_down_panel.dart`
17. `lib/features/home/widgets/bottom_nav.dart`
18. `lib/features/home/widgets/top_bar.dart`
19. `lib/features/setrize/screens/set_screen.dart`

وتم تحديث `AURORA.md` لتوثيق الهوية الحالية. يتضمن المشروع أيضاً تقارير الدفعات السابقة.

## ما بقي كما هو

- لم أعدّل API أو نماذج البيانات أو قواعد البيانات.
- لم أغيّر منطق الإعجاب أو التعليقات أو المحادثات أو التنقل.
- لم أضف مكتبات جديدة.
- لم أضف خطوطاً أو صوراً غير موجودة في الأرشيف.

## الفحوصات

- فحص توازن `()`, `[]`, `{}` في 19 ملف Dart متغير: **19/19 متوازن**.
- فحص الاستيرادات النسبية للملفات المعدّلة: **لا توجد مسارات مفقودة**.
- فحص يدوي لمراجع Aurora الجديدة (`onWarning`, `onError`, `brandViolet`, `onBrandViolet`): متصلة بالتعريفات والاستخدامات.
- نسب تباين محسوبة لبعض ألوان النص/الخلفية والـforeground على الأسطح الملونة، ومنها: Violet في Dark 6.47:1، Violet في Light 5.83:1، Cyan في Light 4.56:1، Social في Light 5.46:1، Warning foreground في Light 5.96:1، Error foreground في Light 4.98:1.
- لم تتوفر أوامر `flutter` و`dart` في بيئة التنفيذ؛ لذلك **لم يُشغّل** `flutter pub get` أو `flutter analyze` أو `flutter test` أو Android build. هذه النسخة لم تُثبت بعد ببناء Flutter فعلي.
