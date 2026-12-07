import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/comment/domain/comment_engagement.dart';
import 'package:setrise/features/comment/domain/comment_item.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';
import 'package:setrise/features/comment/adapters/comment_item_thread_mapper.dart';

void main() {
  const target = CommentTarget(
    type: CommentTargetType.rizePost,
    id: 'rize-1',
    title: 'Rize post',
    ownerId: 'owner-1',
  );
  final createdAt = DateTime(2026, 12, 8, 10);

  test('maps normalized Phase A records into an L-thread-ready tree', () {
    final root = CommentItem(
      id: 'root',
      target: target,
      authorId: 'owner-1',
      authorName: 'Rabah Khaouni',
      username: '@rabah8winner',
      text: 'Original comment',
      createdAt: createdAt,
      replyCount: 1,
    );
    final reply = CommentItem(
      id: 'reply',
      target: target,
      authorId: 'user-2',
      authorName: 'Sara',
      username: 'sara_creator',
      text: 'First reply',
      createdAt: createdAt.add(const Duration(minutes: 1)),
      parentId: 'root',
      rootCommentId: 'root',
      replyCount: 1,
      viewerEngagement: const CommentEngagement.like(),
      isSaved: true,
    );
    final nested = CommentItem(
      id: 'nested',
      target: target,
      authorId: 'user-3',
      authorName: 'Omar',
      username: 'omar_live',
      text: 'Nested reply',
      createdAt: createdAt.add(const Duration(minutes: 2)),
      parentId: 'reply',
      rootCommentId: 'root',
    );

    final tree = commentItemsToThreadNodes(
      [root],
      {
        'root': [reply],
        'reply': [nested],
      },
      isVerifiedUser: (id) => id == 'owner-1',
    );

    expect(tree, hasLength(1));
    expect(tree.single.author.isContentOwner, isTrue);
    expect(tree.single.author.isVerified, isTrue);
    expect(tree.single.author.handle, '@rabah8winner');
    expect(tree.single.replies.single.replyToUsername, '@rabah8winner');
    expect(tree.single.replies.single.isLiked, isTrue);
    expect(tree.single.replies.single.isSaved, isTrue);
    expect(tree.single.replies.single.replies.single.replyToUsername, 'sara_creator');
  });

  test('normalizes usernames that already have an at sign', () {
    final root = CommentItem(
      id: 'root',
      target: target,
      authorId: 'user-1',
      authorName: 'User',
      username: '@user_handle',
      text: 'Text',
      createdAt: createdAt,
    );

    final tree = commentItemsToThreadNodes([root], const {});
    expect(tree.single.author.handle, '@user_handle');
  });
}
