# حالة دمج SetRise Comment Thread

## أساس العمل
- Repository: `khaouni0rabah-coder/setrise3`
- Branch: `main`
- Base commit verified: `4774dc10bd1d0c09dcdf225051d5c14659b08ba6`

## ما تحتويه الحزمة
- Phase A domain/repository/controller/Riverpod.
- عزل حسب نوع الهدف ومعرف المحتوى.
- تحميل التعليقات والردود مع Pagination.
- حماية الطلبات المتزامنة والطلبات القديمة.
- Cache لإدراج عناصر روابط التعليقات العميقة.
- `CommentViewerIdentity` قابل للربط بحساب المستخدم الفعلي، مع avatar URL.
- Tree mapper يحول نموذج البيانات المسطح إلى شجرة عرض متداخلة.
- خط رأسي وفروع L متصلة بصور الحسابات.
- Display Name / @handle / Verified / Author / Replying to.
- Composer للتعليق والرد على أي مستوى.
- Like بالسحب يميناً، وقائمة التفاعل بالسحب يساراً.
- Reaction / Dislike خاص / Not Interested / Save / Share / Report / Delete.
- صفحة Thread مستقلة لفتح تعليق أو رد محدد.
- Deep-link URI builder وparser.
- اختبارات Domain/Controller/Mapper/Thread UI/Swipe/Deep links.

## ما لم يتم
- لم تُستبدل المداخل القديمة تلقائياً في شاشات News / Rize / Set / Shop.
- لم تُزل `mockReplies` من Rize Detail في `main` بعد؛ يتطلب ذلك دمج المداخل ضمن نسخة المشروع وفحص الاستدعاءات.
- لم تتم إضافة route العميق إلى `studio_router.dart`.
- لا يوجد API production adapter ولا عقد مرفقات موثق في المصدر.
- Live Chat لم يتغير.
- لم يتم تشغيل Flutter Analyzer أو Tests أو Build لعدم توفر SDK في بيئة التنفيذ.
- لم يتم دفع أي Commit إلى GitHub بسبب صلاحية القراءة فقط.

## إضافات تحسين الاستقرار الأخيرة
- `loadInitial()` يجمع الطلبات الأولية المتزامنة حتى لا يتكرر جلب الصفحة الأولى عند فتح deep link.
- `ensureInitialLoaded()` ينتظر أو يستعمل حالة التحميل الحالية.
- تمرير avatar URL الخاص بالمستخدم الحالي من `CommentViewerIdentity` إلى التعليق والرد.
- إضافة `reel` و`general` كنوعي هدف إلى جانب Set/Rize/News/Shop.
- إضافة parser واختبارات لروابط التعليقات.
