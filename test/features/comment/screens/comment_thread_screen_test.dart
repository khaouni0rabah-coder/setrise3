import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/comment/data/in_memory_comment_repository.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';
import 'package:setrise/features/comment/providers/comment_providers.dart';
import 'package:setrise/features/comment/screens/comment_thread_screen.dart';

void main() {
  const target = CommentTarget(
    type: CommentTargetType.rizePost,
    id: 'rize-thread-screen-test',
    title: 'Rize test post',
    ownerId: 'owner-1',
  );

  testWidgets('loads Phase A comments, draws author identity and nested replies',
      (tester) async {
    final repository = InMemoryCommentRepository();
    final root = await repository.createComment(
      target,
      authorId: 'owner-1',
      authorName: 'Post Owner',
      username: '@post_owner',
      text: 'Original post comment',
    );
    await repository.createReply(
      target,
      parentCommentId: root.id,
      authorId: 'reply-user',
      authorName: 'Reply User',
      username: 'reply_user',
      text: 'First level reply',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [commentRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: CommentThreadScreen(
            target: target,
            isVerifiedUser: (id) => id == 'owner-1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Post Owner'), findsOneWidget);
    expect(find.text('@post_owner'), findsOneWidget);
    expect(find.text('Author'), findsOneWidget);
    expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
    expect(find.text('First level reply'), findsNothing);

    await tester.tap(find.text('Load more replies'));
    await tester.pumpAndSettle();
    expect(find.text('First level reply'), findsOneWidget);
    expect(find.text('Replying to @post_owner'), findsOneWidget);
  });

  testWidgets('composer creates a reply through the controller', (tester) async {
    final repository = InMemoryCommentRepository();
    await repository.createComment(
      target,
      authorId: 'owner-1',
      authorName: 'Post Owner',
      username: '@post_owner',
      text: 'Original comment',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [commentRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: CommentThreadScreen(target: target)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reply').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Reply created from composer');
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();

    expect(find.text('Reply created from composer'), findsOneWidget);
  });

  testWidgets('long press opens quick reactions and saves the chosen emoji',
      (tester) async {
    final repository = InMemoryCommentRepository();
    final root = await repository.createComment(
      target,
      authorId: 'owner-1',
      authorName: 'Post Owner',
      username: '@post_owner',
      text: 'Hold this comment for quick reactions',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [commentRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: CommentThreadScreen(target: target)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Hold this comment for quick reactions'));
    await tester.pumpAndSettle();
    expect(find.text('Quick reaction'), findsOneWidget);

    await tester.tap(find.text('🔥'));
    await tester.pumpAndSettle();

    final saved = await repository.fetchComment(target, root.id);
    expect(saved?.viewerEngagement.emoji, '🔥');
  });
}
