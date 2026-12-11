# تقرير دفعة تحسين التنقل والحركة — SetRise

## الملفات المعدلة فعلياً

1. `lib/features/home/widgets/bottom_nav.dart`
   - إضافة Press feedback عبر `AnimatedScale` بسرعة Aurora micro.
   - انتقال Fade بين الأيقونة outline وfilled عند تغيير الاختيار.
   - مؤشر اختيار صغير متحرك أسفل الأيقونة.
   - تحسين زر الإنشاء مع شكل أكثر اتساقاً واستجابة ضغط.
   - الحفاظ على أرقام التنقل والـ callback كما هي: 0 Home، 1 Chat، 2 Create، 3 Alerts، 4 Profile.

2. `lib/features/home/widgets/top_bar.dart`
   - استبدال المدة الثابتة بمدة `AuroraMotion.standard` ومنحنى Aurora.
   - انتقال Fade + Slide عند تغيير اسم القسم.
   - دوران سهم القائمة باستخدام Aurora motion token.
   - استخدام IconButton بأهداف لمس 44×44 مع Tooltip للأيقونات.
   - احترام `MediaQuery.disableAnimations` في الحركات الضمنية.
   - جعل `showSearchIcon` يعمل فعلياً مع وجود `onSearchTap`.
   - الحفاظ على callbacks الحالية للقائمة والعنوان والبحث.

3. `lib/features/home/screens/widgets/pull_down_panel.dart`
   - توحيد مدة انتقال النص والمؤشر مع `AuroraMotion.standard`.
   - استبدال GestureDetector بـ InkWell لإضافة استجابة لمس مادية.
   - إضافة Semantics للتبويب المحدد.
   - استخدام EdgeInsetsDirectional لدعم RTL/LTR.
   - احترام `MediaQuery.disableAnimations`.
   - الحفاظ على قائمة labels و`onTabSelect(index)` دون تغيير.

## حدود التغيير

- لم يتم تعديل `MainScreen` أو منطق التنقل أو Riverpod أو الخدمات أو قواعد البيانات.
- لم تتم إضافة مكتبات أو Dependencies.
- الحركات مرتبطة بتغير الحالة أو تفاعل المستخدم، وليست حركة زخرفية مستمرة.
- هذه الدفعة مبنية فوق ملف المشروع السابق الذي يتضمن دفعات Set Feed والأزرار السابقة.

## التحقق

- فحص توازن الأقواس والاقتباسات والتعليقات في ملفات Dart الثلاثة: ناجح.
- التحقق يدوياً من أن `MainScreen` يستورد مكونات التنقل المعدلة: ناجح.
- لم يتوفر Dart SDK أو Flutter SDK في بيئة التنفيذ؛ لذلك لم يتم تشغيل `dart format` أو `flutter analyze` أو `flutter test` أو بناء APK. لا تعتبر هذه الدفعة مجتازة لاختبار البناء حتى تشغيل هذه الأوامر في بيئة Flutter.
