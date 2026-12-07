import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/comment/data/in_memory_comment_repository.dart';
import 'package:setrise/features/comment/domain/comment_engagement.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';

void main() {
  late InMemoryCommentRepository repository;
  late CommentTarget rizeTarget;
  late CommentTarget setTarget;

  setUp(() {
    repository = InMemoryCommentRepository(currentUserId: 'author-1');
    rizeTarget = const CommentTarget(
      type: CommentTargetType.rizePost,
      id: 'same-id',
      title: 'Rize post',
    );
    setTarget = const CommentTarget(
      type: CommentTargetType.setPost,
      id: 'same-id',
      title: 'Set post',
    );
  });

  test('isolates discussions by target type and ID', () async {
    await repository.createComment(
      rizeTarget,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Rize discussion',
    );
    await repository.createComment(
      setTarget,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Set discussion',
    );

    final rize = await repository.fetchComments(rizeTarget);
    final set = await repository.fetchComments(setTarget);

    expect(rize.items, hasLength(1));
    expect(set.items, hasLength(1));
    expect(rize.items.single.text, 'Rize discussion');
    expect(set.items.single.text, 'Set discussion');
  });

  test('replies are attached to the correct parent and root', () async {
    final root = await repository.createComment(
      rizeTarget,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Root',
    );
    final reply = await repository.createReply(
      rizeTarget,
      parentCommentId: root.id,
      authorId: 'author-2',
      authorName: 'B',
      username: '@b',
      text: 'First reply',
    );
    final nested = await repository.createReply(
      rizeTarget,
      parentCommentId: reply.id,
      authorId: 'author-3',
      authorName: 'C',
      username: '@c',
      text: 'Nested reply',
    );

    expect(reply.parentId, root.id);
    expect(reply.rootCommentId, root.id);
    expect(nested.parentId, reply.id);
    expect(nested.rootCommentId, root.id);

    final rootReplies = await repository.fetchReplies(rizeTarget, root.id);
    final nestedReplies = await repository.fetchReplies(rizeTarget, reply.id);
    expect(rootReplies.items.single.id, reply.id);
    expect(nestedReplies.items.single.id, nested.id);
  });

  test('like, reaction and dislike replace one another', () async {
    final comment = await repository.createComment(
      rizeTarget,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Engage with me',
    );

    var updated = await repository.setEngagement(
      rizeTarget,
      comment.id,
      const CommentEngagement.like(),
    );
    expect(updated.likeCount, 1);

    updated = await repository.setEngagement(
      rizeTarget,
      comment.id,
      CommentEngagement.reaction('🔥'),
    );
    expect(updated.likeCount, 0);
    expect(updated.reactionCounts['🔥'], 1);

    updated = await repository.setEngagement(
      rizeTarget,
      comment.id,
      const CommentEngagement.dislike(),
    );
    expect(updated.likeCount, 0);
    expect(updated.reactionCounts, isEmpty);
    expect(updated.viewerEngagement.kind, CommentEngagementKind.dislike);
    // Deliberately no public dislikeCount exists on CommentItem.
  });

  test('not interested is private and does not change engagement counts', () async {
    final comment = await repository.createComment(
      rizeTarget,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Recommendation signal',
    );

    await repository.markNotInterested(rizeTarget, comment.id);
    final unchanged = await repository.fetchComment(rizeTarget, comment.id);

    expect(repository.isNotInterested(rizeTarget, comment.id), isTrue);
    expect(unchanged!.likeCount, 0);
    expect(unchanged.reactionCounts, isEmpty);
    expect(unchanged.viewerEngagement.kind, CommentEngagementKind.none);
  });

  test('only the author can delete their own comment', () async {
    final comment = await repository.createComment(
      rizeTarget,
      authorId: 'another-user',
      authorName: 'B',
      username: '@b',
      text: 'Not mine',
    );

    await expectLater(
      repository.deleteOwnComment(rizeTarget, comment.id),
      throwsStateError,
    );
  });

  test('pagination uses valid cursors and returns non-overlapping pages', () async {
    for (var index = 0; index < 3; index++) {
      await repository.createComment(
        rizeTarget,
        authorId: 'author-1',
        authorName: 'A',
        username: '@a',
        text: 'Comment $index',
      );
    }

    final first = await repository.fetchComments(rizeTarget, limit: 2);
    final second = await repository.fetchComments(
      rizeTarget,
      cursor: first.nextCursor,
      limit: 2,
    );

    expect(first.items, hasLength(2));
    expect(first.hasMore, isTrue);
    expect(second.items, hasLength(1));
    expect(second.hasMore, isFalse);
    expect(
      first.items.map((item) => item.id).toSet().intersection(
            second.items.map((item) => item.id).toSet(),
          ),
      isEmpty,
    );

    await expectLater(
      repository.fetchComments(rizeTarget, cursor: 'not-a-cursor'),
      throwsArgumentError,
    );
  });

  test('soft-deleting a reply decrements its direct parent count only once', () async {
    final root = await repository.createComment(
      rizeTarget,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Root',
    );
    final reply = await repository.createReply(
      rizeTarget,
      parentCommentId: root.id,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Reply',
    );

    expect((await repository.fetchComment(rizeTarget, root.id))!.replyCount, 1);

    await repository.deleteOwnComment(rizeTarget, reply.id);
    expect((await repository.fetchComment(rizeTarget, root.id))!.replyCount, 0);
    expect((await repository.fetchComment(rizeTarget, reply.id))!.isDeleted, isTrue);
    expect(await repository.fetchDiscussionCount(rizeTarget), 1);

    await expectLater(
      repository.deleteOwnComment(rizeTarget, reply.id),
      throwsStateError,
    );
    expect((await repository.fetchComment(rizeTarget, root.id))!.replyCount, 0);
  });

  test('a deleted comment cannot be reported or used as a reply parent', () async {
    final root = await repository.createComment(
      rizeTarget,
      authorId: 'author-1',
      authorName: 'A',
      username: '@a',
      text: 'Root',
    );
    await repository.deleteOwnComment(rizeTarget, root.id);

    await expectLater(
      repository.reportComment(rizeTarget, root.id, reason: 'Spam'),
      throwsStateError,
    );
    await expectLater(
      repository.createReply(
        rizeTarget,
        parentCommentId: root.id,
        authorId: 'author-2',
        authorName: 'B',
        username: '@b',
        text: 'Reply to deleted comment',
      ),
      throwsStateError,
    );
  });

}
