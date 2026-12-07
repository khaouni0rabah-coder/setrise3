import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/comment/domain/comment_item.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';
import 'package:setrise/features/comment/navigation/comment_deep_link.dart';

void main() {
  test('deep link preserves target, root thread and selected comment IDs', () {
    const target = CommentTarget(
      type: CommentTargetType.rizePost,
      id: 'rize/post 42',
      title: 'Rize post',
    );
    final reply = CommentItem(
      id: 'reply/9',
      target: target,
      authorId: 'user-1',
      authorName: 'User',
      username: '@user',
      text: 'Reply',
      createdAt: DateTime(2026, 12, 8),
      parentId: 'parent-4',
      rootCommentId: 'root-1',
    );

    final uri = CommentDeepLink.forComment(target: target, comment: reply);
    final parsed = CommentDeepLink.parse(uri);

    expect(uri.path, '/comment/thread');
    expect(parsed, isNotNull);
    expect(parsed!.targetType, CommentTargetType.rizePost);
    expect(parsed.targetId, 'rize/post 42');
    expect(parsed.rootCommentId, 'root-1');
    expect(parsed.commentId, 'reply/9');
    expect(parsed.toTarget(title: 'Rize post'), target);
  });

  test('returns null for unrelated or incomplete links', () {
    expect(CommentDeepLink.parse(Uri.parse('https://setrise.app/profile/user')), isNull);
    expect(
      CommentDeepLink.parse(Uri.parse('https://setrise.app/comment/thread?targetType=rizePost&targetId=1')),
      isNull,
    );
  });

  test('rejects a comment that belongs to another target', () {
    const target = CommentTarget(
      type: CommentTargetType.rizePost,
      id: 'rize-1',
      title: 'Rize post',
    );
    const otherTarget = CommentTarget(
      type: CommentTargetType.setPost,
      id: 'rize-1',
      title: 'Set post',
    );
    final comment = CommentItem(
      id: 'root-1',
      target: otherTarget,
      authorId: 'user-1',
      authorName: 'User',
      username: '@user',
      text: 'Wrong target',
      createdAt: DateTime(2026, 12, 8),
    );

    expect(
      () => CommentDeepLink.forComment(target: target, comment: comment),
      throwsArgumentError,
    );
  });
}
