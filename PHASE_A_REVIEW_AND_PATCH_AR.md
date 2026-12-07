# SetRise 3 — مراجعة وPatch الدفعة A

## قاعدة المراجعة
- المستودع: `https://github.com/khaouni0rabah-coder/setrise3.git`
- الفرع: `main`
- آخر Commit تحققنا منه عند إعداد هذه الحزمة: `4774dc10bd1d0c09dcdf225051d5c14659b08ba6`
- الملفات المضافة هنا لا تحذف ولا تستبدل شاشة التعليقات الحالية أو نماذج RizeReply القديمة.

## ما تضيفه الحزمة
- CommentTarget بهوية نوع + ID.
- CommentItem وCommentAttachment غير قابلين للتعديل من الخارج.
- CommentEngagement: none / like / reaction / dislike؛ لا يوجد public dislike count.
- CommentRepository وInMemoryCommentRepository للتطوير فقط.
- CommentThreadController مع عزل الحالة حسب الهدف، pagination، تحميل الردود، حماية من النتائج القديمة، وoptimistic engagement/save.
- Riverpod provider منفصل لكل CommentTarget.
- اختبارات للمستودع والـ controller.

## مراجعات وتصحيحات أضيفت في هذه النسخة
1. رفض cursor غير صالح بدلاً من إرجاع أول صفحة بصمت.
2. إزالة التكرار أثناء pagination حتى لو تكرر ID داخل الصفحة الواحدة.
3. إبطال طلبات pagination القديمة عند إعادة التحميل، ومنعها من تعديل الحالة الحديثة.
4. إضافة pagination مستقلة لردود كل تعليق.
5. منع تداخل عمليات like/reaction/save على العنصر نفسه قبل انتهاء الطلب.
6. إضافة مسارات controller لفتح تعليق محدد وإرسال report.
7. عند soft-delete لرد، ينقص عداد الردود المباشرة للأب مرة واحدة، مع إبقاء الـ thread محفوظاً.
8. منع الرد على تعليق محذوف أو التبليغ عنه بعد حذفه.
9. احتساب طول النص بوحدات Unicode code points.
10. إضافة اختبارات pagination، الحذف، التفاعلات، وإنشاء الردود وعزل الأهداف.

## حدود ما تم إثباته
- هذا Patch إضافي للدفعة A، وليس نسخة كاملة من التطبيق.
- لا يحتوي أي endpoint backend أو رفع ملفات فعلي.
- لا يزال `local-viewer` وهوية `You` مؤقتين إلى أن نربط مزود المستخدم المسجل.
- `InMemoryCommentRepository` يفقد بياناته عند إعادة تشغيل التطبيق، ولا يمثل تخزيناً إنتاجياً.
- لم يتم تشغيل `dart format` أو `flutter analyze` أو `flutter test` أو APK build؛ بيئة التنفيذ المتاحة هنا لا تحتوي Flutter/Dart SDK.
- صلاحية GitHub المتاحة في هذه الجلسة قراءة فقط (`push: false`)، لذلك لم يُنشأ Commit ولا تم تعديل `main`.

## نقاط توحيد قبل/أثناء الدفعة B
وثيقة هندسة التعليقات الأحدث تسمي بعض عمليات العقد `setCommentEngagement`, `toggleSave`, `deleteComment`, `getCounts`، بينما كود Phase A الأولي يسميها `setEngagement`, `toggleSaved`, `deleteOwnComment`, `fetchDiscussionCount`. أبقيت أسماء Phase A في هذا Patch لتقليل كسر الحزمة الحالية؛ يجب حسم هذه التسمية مرة واحدة قبل ربط الواجهات.

## الخطوة التالية
الحصول على Snapshot كامل وحديث من المستودع أو العمل في بيئة clone قابلة للكتابة، ثم تطبيق ملفات Phase A، وفحص imports والمداخل، وبعدها ربط News/Rize أولاً.
