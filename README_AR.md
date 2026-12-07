# SetRise 3 — Comment Thread + Phase A Integration

**الفرع المرجعي:** `main`  
**Commit الذي بُنيت عليه خريطة الدمج:** `4774dc10bd1d0c09dcdf225051d5c14659b08ba6`  
**الاتجاه:** محرك تعليقات موحد، مع خيط ردود مرئي بخطوط L متصلة بين صور الحسابات.

## ماذا تضيف هذه الحزمة؟

تجمع هذه الحزمة بين محرك Phase A وواجهة Comment Thread:

- بيانات تعليقات موحدة لكل `CommentTarget`، مع `parentId` و`rootCommentId` لكل رد.
- مستودع تطوير InMemory قابل للاستبدال بمستودع API عند توفر عقد الخادم.
- Controller وRiverpod provider لجلب التعليقات والردود والصفحات والتفاعل والحفظ والحذف والتبليغ.
- واجهة خيط متداخلة: خط رأسي متصل من التعليق الأصلي، وفروع L دائرية تصل إلى صور أصحاب الردود، وتتكرر للمستويات الأعمق.
- اسم العرض، `@username`، صورة الحساب، شارة التوثيق، شارة Author، وعبارة Replying to.
- إعجاب بزر Like أو بالسحب الفيزيائي يميناً.
- السحب يساراً يفتح قائمة التفاعل ولا يسجل Dislike مباشرة.
- تفاعلات Emoji، وDislike خاص بلا عداد عام، وNot Interested كإشارة توصية منفصلة.
- رد على أي تعليق أو رد، فتح Thread مستقل، وتحميل الردود على صفحات.
- توليد رابط تعليق وقراءة بيانات الرابط مع `targetType`, `targetId`, `rootCommentId`, `commentId`.

## الملفات ومساراتها داخل المستودع

### Phase A — المحرك

- `lib/features/comment/domain/comment_target.dart`
- `lib/features/comment/domain/comment_item.dart`
- `lib/features/comment/domain/comment_engagement.dart`
- `lib/features/comment/domain/comment_page.dart`
- `lib/features/comment/domain/comment_repository.dart`
- `lib/features/comment/data/in_memory_comment_repository.dart`
- `lib/features/comment/controllers/comment_thread_controller.dart`
- `lib/features/comment/providers/comment_providers.dart`

### Thread UI وربط البيانات

- `lib/features/comment/models/comment_thread_node.dart`
- `lib/features/comment/adapters/comment_item_thread_mapper.dart`
- `lib/features/comment/adapters/comment_thread_node_mapper.dart` — محول توافق اختياري من `CommentVM` القديم.
- `lib/features/comment/widgets/comment_thread_view.dart`
- `lib/features/comment/widgets/comments_sheet.dart`
- `lib/features/comment/navigation/comment_launchers.dart`
- `lib/features/comment/navigation/comment_deep_link.dart`
- `lib/features/comment/screens/comment_thread_screen.dart`

### الاختبارات

- `test/features/comment/comment_repository_test.dart`
- `test/features/comment/comment_thread_controller_test.dart`
- `test/features/comment/adapters/comment_item_thread_mapper_test.dart`
- `test/features/comment/navigation/comment_deep_link_test.dart`
- `test/features/comment/screens/comment_thread_screen_test.dart`
- `test/features/comment/widgets/comment_thread_view_test.dart`

## دمج الحزمة

1. فك ضغط ZIP من جذر مستودع SetRise.
2. انسخ مجلدي `lib/` و`test/` إلى جذر التطبيق، مع الحفاظ على المسارات ودمج المجلدات (لا تستبدل المجلد كله).
3. لا تستبدل `lib/features/comment/models/comment_model.dart` أو `lib/features/comment/screens/comments_screen.dart` القديمين في هذه الخطوة.
4. الحزمة تضيف شاشة جديدة ومداخل تشغيل جديدة. بعد التحقق من البناء، بدّل استدعاءات التعليقات التي تريد ترحيلها إلى `CommentLaunchers`.
5. أبقِ Live Chat خارج هذا المحرك.

يوجد اعتمادان على ملفات موجودة مسبقاً في نسخة SetRise الحالية، ولا تعيد الحزمة إنشاءهما:

- `lib/features/comment/models/comment_model.dart` — يستخدمه محول التوافق الاختياري `comment_thread_node_mapper.dart`.
- `lib/features/user/screens/user_preview_sheet.dart` — تستخدمه شاشة Thread لفتح معاينة ملف صاحب التعليق.

## نوع الهدف لكل وحدة

كل شاشة تمرر نوعاً مستقلاً، لأن معرف منشور واحد قد يتكرر في أكثر من وحدة:

| الوحدة | نوع الهدف |
|---|---|
| Set Feed | `CommentTargetType.setPost` |
| Rize Feed / Rize Detail | `CommentTargetType.rizePost` |
| News القديم | `CommentTargetType.newsPost` |
| Shop Product Discussion | `CommentTargetType.productDiscussion` |
| Reel مستقل | `CommentTargetType.reel` |
| سياق تعليقات عام | `CommentTargetType.general` |
| Live Chat | يبقى في نظام Live الحالي |

### Rize Feed وRize Detail

```dart
await CommentLaunchers.openScreen(
  context,
  target: CommentTarget(
    type: CommentTargetType.rizePost,
    id: post.id,
    title: post.username,
    ownerId: post.userId,
  ),
);
```

يجب أن تستعمل كل مداخل Rize نفس `rizePost + post.id`. بعد الترحيل لا تعرض `mockReplies` كنظام نقاش موازٍ في `RizePostDetailScreen`.

### News legacy

```dart
await CommentLaunchers.openSheet(
  context,
  target: CommentTarget(
    type: CommentTargetType.newsPost,
    id: post.id,
    title: post.username,
  ),
);
```

### Set Feed

```dart
await CommentLaunchers.openScreen(
  context,
  target: CommentTarget(
    type: CommentTargetType.setPost,
    id: post.id,
    title: post.username,
    ownerId: post.userId,
  ),
);
```

### Shop Product Discussion

```dart
await CommentLaunchers.openSheet(
  context,
  target: CommentTarget(
    type: CommentTargetType.productDiscussion,
    id: product.id,
    title: product.name,
  ),
);
```

لا تخلط مراجعات النجوم الشرائية داخل Product Discussion.

## هوية صاحب التعليق والملف الشخصي

`CommentItem` يحمل `authorId`, `authorName`, `username`, و`avatarUrl`.

- اربط `commentViewerIdentityProvider` ببيانات المستخدم المسجل، بما فيها رابط الصورة.
- اربط `commentRepositoryProvider` بمستودع API عندما يتوفر عقد الخادم.
- مرر `isVerifiedUser` من مصدر التوثيق الحقيقي لإظهار شارة Verified.
- مرر `contentOwnerId` أو استخدم `CommentTarget.ownerId` لإظهار Author.
- عند الضغط على الاسم أو الصورة، تفتح الواجهة `showUserPreviewSheet` الموجودة في المشروع. لم نضع إحصائيات متابعين أو منشورات افتراضية.

مثال override من `ProviderScope` (توضيحي، يربط المصدرين الفعليين للتطبيق):

```dart
ProviderScope(
  overrides: [
    commentViewerIdentityProvider.overrideWithValue(
      CommentViewerIdentity(
        id: signedInUser.id,
        displayName: signedInUser.name,
        username: signedInUser.username,
        avatarUrl: signedInUser.avatarUrl,
      ),
    ),
    commentRepositoryProvider.overrideWithValue(apiCommentRepository),
  ],
  child: const SetRiseApp(),
);
```

## الروابط العميقة

`CommentDeepLink.forComment` ينشئ رابطاً يحمل نوع المحتوى والمعرف ومعرف الجذر والتعليق المحدد. أضف route في `studio_router.dart` أو معالج الروابط الحالي في التطبيق، ثم:

1. حلّل `state.uri` بواسطة `CommentDeepLink.parse`.
2. استرجع عنوان المنشور و`ownerId` من وحدة المحتوى المطابقة لنوع الهدف.
3. أنشئ `CommentTarget` عبر `CommentDeepLinkData.toTarget(...)`.
4. افتح `CommentThreadScreen(target: target, focusCommentId: data.commentId)`.

هذه الحزمة توفر إنشاء الرابط وتحليله وشاشة الهدف، لكنها لا تضيف route إلى Router الحالي تلقائياً.

## الحدود الحالية — مهم قبل الإنتاج

- `InMemoryCommentRepository` للتطوير والاختبارات فقط؛ لا يحفظ البيانات بعد إغلاق العملية وليس Backend إنتاجياً.
- `commentViewerIdentityProvider` افتراضياً يعرض `local-viewer` و`You`. يجب override بالمستخدم المصادق قبل النشر.
- لم يظهر في ملفات المستودع عقد API موثق للتعليقات أو رفع المرفقات؛ لم نخترع endpoints أو payloads.
- الـ Composer الحالي يرسل نصاً فقط. نموذج Repository يدعم attachments، لكن رفع الصور/الفيديو/الصوت وتجهيز واجهة اختيارها يحتاجان عقد رفع حقيقياً.
- هذه الحزمة لا تستبدل مداخل `CommentsScreen` القديمة تلقائياً داخل News / Rize / Set / Shop.
- لم نغيّر Live Chat.
- اتصال GitHub المتاح قراءة فقط؛ لم يُنشأ Commit ولم يُدفع شيء إلى `main`.

## التحقق في بيئة Flutter

من جذر التطبيق:

```bash
flutter pub get
dart format --set-exit-if-changed lib/features/comment test/features/comment
flutter analyze
flutter test test/features/comment
flutter build apk --debug
```

لم تُشغّل هذه الأوامر في بيئة إنشاء الحزمة لعدم توفر Flutter/Dart SDK. يجب تشغيلها في جهاز التطوير أو CI قبل اعتبار الدمج ناجحاً.
