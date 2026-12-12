# تقرير إصلاح المتجر — Cart + Product Images + Aurora Light/Dark

## أساس العمل

تم البناء على آخر نسخة تراكمية متاحة في المحادثة: `setrise3-ui-shop-home-aurora-pass.zip`، مع الاحتفاظ بتعديلات الدفعات السابقة. لم يتوفر اتصال موثّق بأحدث `main` على GitHub أثناء هذه الجولة.

## 1) ربط زر إضافة المنتج بالسلة

- أصبح زر الإضافة السريع داخل `ProductCard` يستدعي `CartService().addItem(product)` افتراضياً عند عدم تمرير callback مخصص.
- أُبقي خيار `onAddToCart` المخصص كما هو حتى لا تنكسر الشاشات التي قد تحتاج سلوكاً خاصاً.
- أضيف تحقق من المخزون: المنتج ذو `stock <= 0` لا يضاف وتظهر رسالة للمستخدم.
- أضيف تأكيد مرئي بعد الإضافة عبر `SnackBar`.
- رُبط زر **أضف للسلة** في `ProductDetailScreen` بالخدمة نفسها.
- `ShopHomeScreen` كان يستمع مسبقاً إلى Singleton `CartService` ويعرض `totalItems`؛ لذلك يتحدث عداد السلة من نفس المصدر بعد الإضافة.

## 2) استبدال صور Emoji بصور منتجات فعلية داخل الواجهة

أضيفت 6 صور منتجات مولّدة خصيصاً للمشروع ومحفوظة محلياً:

- `assets/images/shop/smartphone.jpg`
- `assets/images/shop/sneakers.jpg`
- `assets/images/shop/pizza.jpg`
- `assets/images/shop/headphones.jpg`
- `assets/images/shop/backpack.jpg`
- `assets/images/shop/tshirt.jpg`

التنفيذ:

- أضيف `ShopProductImage` لعرض مسارات الأصول المحلية أو روابط HTTP(S)، مع fallback آمن للبيانات القديمة.
- استُبدلت Emoji بمسارات الصور في `mock_products.dart` و`mock_recommended_products.dart` و`mock_flash_sales.dart` وبيانات الشاشات التجريبية ذات الصلة.
- عُدّلت واجهات بطاقة المنتج وتفاصيل المنتج والسلة وإعادة الشراء لعرض الصورة نفسها.
- أضيف مجلد الصور إلى `pubspec.yaml`.
- بطاقة `AuroraShopCard` تستقبل الآن `AssetImage` حقيقياً؛ لذلك يستعمل `AuroraAdaptiveContentMixin` محرك Aurora الموجود لاستخراج اللون الغالب للصورة وتلوين الحافة العلوية بهدوء. لم تتم كتابة محرك استخراج موازٍ.

## 3) توحيد ألوان جميع صفحات المتجر مع Aurora

- نُقلت 104 ملفات Dart في شاشات وWidgets المتجر من `ShopColors` الثابتة إلى `context.shopColors`.
- إجمالي استعمالات الرموز الجديدة في هذه الملفات: 776.
- الامتداد `ShopContextColors` يعيد `AuroraColors.ofContext(context)`؛ لذا يتبدل اللون بحسب Theme الفعلي، سواء Dark أو Light.

خريطة التحويل:

| الدور القديم | رمز Aurora |
|---|---|
| `bg` | `background` |
| `surface` | `surface` |
| `text` | `textPrimary` |
| `text2` | `textSecondary` |
| `accent` | `brandViolet` |
| `red` | `error` |
| `green` | `success` |
| `border` | `divider` |
| `gold` | `warning` |

- أصبحت نصوص وأيقونات الأزرار البنفسجية تستخدم `onBrandViolet` بدلاً من الأبيض الثابت لضمان تباين صحيح في الوضعين.
- لون البث الاجتماعي أصبح من رمز Aurora الاجتماعي، ومؤشر التسجيل من رمز الخطأ.
- بقي الأبيض الثابت في `video_review_card.dart` فقط لأنه overlay فوق صورة/فيديو، وليس نص زر على خلفية ثيم.
- أُبقيت ثوابت `ShopColors` القديمة داخل ملفها للتوافق مع أي استدعاء خارجي مستقبلي، لكنها موسومة Deprecated ولم تعد مستخدمة في شاشات أو Widgets المتجر.
- عُدّلت دوال مساعدة في StatelessWidgets لتستقبل `BuildContext` صراحةً، حتى لا توجد مراجع `context` غير معرّفة بعد التحويل.

## الملفات الجديدة أو المهمة

- `lib/features/shop/widgets/shop_product_image.dart`
- `lib/features/shop/widgets/product_card.dart`
- `lib/features/shop/theme/app_colors.dart`
- `lib/features/shop/screens/product_detail_screen.dart`
- `lib/features/shop/widgets/cart_item.dart`
- `lib/features/shop/screens/buy_again_screen.dart`
- ملفات بيانات المنتجات التجريبية الثلاثة
- `assets/images/shop/*`
- `test/features/shop/cart_service_test.dart`

## اختبارات أضيفت

في `test/features/shop/cart_service_test.dart`:

1. إضافة منتج إلى `CartService` وتحديث العدد.
2. زيادة كمية المنتج نفسه دون إنشاء صف مكرر.
3. اختبار أن زر `ProductCard` الافتراضي يضيف إلى `CartService`.
4. اختبار تمييز `AssetImage` و`NetworkImage` عن قيمة Emoji قديمة.
5. اختبار أن امتداد ألوان المتجر يتبع Aurora Light وDark.

## الفحوصات التي أُنجزت في بيئة التعديل

- تم تحليل `pubspec.yaml` بنجاح، والتحقق من تسجيل مجلد الصور.
- تم التحقق من وجود جميع مراجع الصور العشرة في ملفات Dart ومن وجود الصور الست فعلياً.
- لا توجد استدعاءات `ShopColors.*` متبقية في صفحات وWidgets المتجر؛ المتبقي تعريف الفئة القديمة فقط.
- لا توجد تعبيرات Widget `const` تحتوي على وصول وقت التشغيل إلى `context.shopColors`.
- فُحص توازن الأقواس في 111 ملف Dart تغيّر أو أضيف في هذه الدفعة.
- فُحصت استيرادات امتداد ألوان Aurora وتوقيعات دوال StatelessWidget التي تحتاج `BuildContext`.

## حدود التحقق وملاحظات ما زالت تحتاج عملاً

- Flutter SDK وDart SDK غير متوفرين في بيئة التنفيذ؛ لذلك لم أتمكن من تشغيل `dart format` أو `flutter analyze` أو `flutter test` أو بناء APK. الاختبارات أضيفت لكنها لم تُنفّذ هنا.
- `CartService` الحالي Singleton داخل الذاكرة؛ الإضافة وتحديث العداد يعملان خلال جلسة التطبيق، لكن الحفظ الدائم أو المزامنة مع الخادم غير موجودين في هذا العقد الحالي.
- زر **اشتري الآن** في تفاصيل المنتج لا يزال بلا مسار Checkout موصول، وكذلك توجد أزرار تجريبية أخرى في بعض صفحات المتجر. لم أخترع لها تنقلاً أو تدفق دفع غير موثق ضمن إصلاح هذه النقاط.
- الصور الجديدة صور كتالوج مولّدة محلياً لأغراض الواجهة؛ عند ربط بيانات البائعين الحقيقية يجب استخدام صور المنتجات التي يرفعها البائعون أو روابط CDN الخاصة بهم.

## ملاحظة الدفع (Muse)

الصور الستة محفوظة كـ base64 في `tool/shop_images/*.jpg.b64` لأن الدفع نصي فقط. قبل البناء شغّل `bash tool/restore_shop_images.sh` لاسترجاعها إلى `assets/images/shop/`؛ Codemagic يشغّله تلقائياً.
