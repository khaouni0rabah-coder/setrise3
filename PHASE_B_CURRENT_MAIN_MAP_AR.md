# SetRise 3 — خريطة ربط الدفعة B من نسخة main المقروءة

المستودع: `khaouni0rabah-coder/setrise3`
الفرع: `main`
Commit الأساس: `4774dc10bd1d0c09dcdf225051d5c14659b08ba6`

## مداخل التعليقات التي تحققت منها

| الوحدة | الملف | السلوك الحالي | نوع CommentTarget المقصود |
|---|---|---|---|
| Rize Feed | `lib/features/news/screens/rize_post_card.dart` | يفتح CommentsScreen كصفحة ويمرر `post.id` و`CommentContextType.post` | `rizePost` |
| Rize Feed | `lib/features/news/screens/rize_feed_screen.dart` | يستورد `screens/rize_post_card.dart` مباشرة | `rizePost` |
| Rize duplicate | `lib/features/news/widgets/rize_post_card.dart` | تنفيذ مشابه يفتح CommentsScreen بالطريقة القديمة | لا تحذف قبل تتبع كل imports |
| Rize detail | `lib/features/news/screens/rize_post_detail_screen.dart` | يعرض `mockReplies` في الصفحة ويفتح CommentsScreen منفصلة | نفس `rizePost + post.id` |
| Legacy News | `lib/features/news/screens/widgets/news_post_card.dart` | يفتح CommentsScreen كـ BottomSheet ويمرر `CommentContextType.post` | `newsPost` |
| Set Feed | `lib/features/setrize/screens/post_card.dart` | يفتح CommentsScreen كصفحة ويمرر `CommentContextType.post` | `setPost` |
| Shop | `lib/features/shop/screens/product_detail_screen.dart` | يفتح CommentsScreen دون contextType؛ القيمة الافتراضية general | `productDiscussion` |

## قرارات دمج لا يجب كسرها

1. يجب أن تكون هوية الهدف مركبة من النوع + المعرف؛ لا يكفي `post.id` منفرداً.
2. Rize feed وRize detail يقرآن من نفس النقاش، ولا يبقى `mockReplies` مساراً موازياً بعد نجاح النقل.
3. News legacy له target مستقل عن Rize رغم وجود مفهوم post في الاثنين.
4. Set له target مستقل عن News/Rize.
5. Shop يستخدم Product Discussion، ولا يدمج تقييمات النجوم/المراجعات الشرائية ضمن نقاش التعليقات.
6. لا تعديل على Live Chat أو `LiveCommentModel`.
7. لا حذف لنماذج وخدمات RizeReply قبل تدقيق جميع المراجع.

## ملاحظة تقنية
الواجهة الحالية `CommentsScreen` مبنية على StatefulWidget/CommentVM و`generateMockComments()`، ولا تستخدم CommentThreadController. لذلك إضافة Phase A وحدها لا تغيّر سلوك التطبيق؛ يجب تنفيذ واجهة مشتركة جديدة أو ترحيل الشاشة القديمة بطريقة متوافقة، ثم تحديث كل المداخل أعلاه.
