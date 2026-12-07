import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/comment/controllers/comment_thread_controller.dart';
import 'package:setrise/features/comment/data/in_memory_comment_repository.dart';
import 'package:setrise/features/comment/domain/comment_engagement.dart';
import 'package:setrise/features/comment/domain/comment_page.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';

void main() {
  late InMemoryCommentRepository repository;
  late CommentTarget target;

  setUp(() {
    repository = InMemoryCommentRepository(currentUserId: 'viewer-1');
    target = const CommentTarget(
      type: CommentTargetType.rizePost,
      id: 'post-1',
      title: 'Rize post',
    );
  });

  CommentThreadController createController() => CommentThreadController(
        repository: repository,
        target: target,
        currentUserId: 'viewer-1',
        currentUserName: 'Viewer',
        currentUsername: '@viewer',
      );

  test('loads initial comments and then the next page without duplicates', () async {
    for (var index = 0; index < 25; index++) {
      await repository.createComment(
        target,
        authorId: 'author',
        authorName: 'Author',
        username: '@author',
        text: 'Comment $index',
      );
    }

    final controller = createController();
    await controller.loadInitial();
    expect(controller.status, CommentLoadStatus.loaded);
    expect(controller.comments, hasLength(20));
    expect(controller.hasMore, isTrue);

    await controller.loadMore();
    expect(controller.comments, hasLength(25));
    expect(controller.comments.map((item) => item.id).toSet(), hasLength(25));
    expect(controller.hasMore, isFalse);
    controller.dispose();
  });

  test('creates a comment and reply under the correct parent', () async {
    final controller = createController();
    await controller.loadInitial();
    final root = await controller.createComment('Root comment');
    final reply = await controller.createReply(root.id, 'Reply comment');

    expect(controller.comments.first.id, root.id);
    expect(controller.replies[root.id]!.single.id, reply.id);
    expect(controller.comments.first.replyCount, 1);
    expect(reply.parentId, root.id);
    expect(reply.rootCommentId, root.id);
    controller.dispose();
  });

  test('engagement replacement keeps like count and reactions consistent', () async {
    final root = await repository.createComment(
      target,
      authorId: 'author',
      authorName: 'Author',
      username: '@author',
      text: 'Engage',
    );
    final controller = createController();
    await controller.loadInitial();

    await controller.setEngagement(root.id, const CommentEngagement.like());
    expect(controller.comments.single.likeCount, 1);

    await controller.setEngagement(root.id, CommentEngagement.reaction('🔥'));
    expect(controller.comments.single.likeCount, 0);
    expect(controller.comments.single.reactionCounts['🔥'], 1);

    await controller.setEngagement(root.id, const CommentEngagement.dislike());
    expect(controller.comments.single.likeCount, 0);
    expect(controller.comments.single.reactionCounts, isEmpty);
    expect(
      controller.comments.single.viewerEngagement.kind,
      CommentEngagementKind.dislike,
    );
    controller.dispose();
  });

  test('keeps target state isolated even when IDs match', () async {
    final otherTarget = const CommentTarget(
      type: CommentTargetType.setPost,
      id: 'post-1',
      title: 'Set post',
    );
    await repository.createComment(
      target,
      authorId: 'author',
      authorName: 'Author',
      username: '@author',
      text: 'Rize only',
    );
    await repository.createComment(
      otherTarget,
      authorId: 'author',
      authorName: 'Author',
      username: '@author',
      text: 'Set only',
    );

    final rizeController = createController();
    final setController = CommentThreadController(
      repository: repository,
      target: otherTarget,
      currentUserId: 'viewer-1',
      currentUserName: 'Viewer',
      currentUsername: '@viewer',
    );
    await Future.wait([
      rizeController.loadInitial(),
      setController.loadInitial(),
    ]);

    expect(rizeController.comments.single.text, 'Rize only');
    expect(setController.comments.single.text, 'Set only');
    rizeController.dispose();
    setController.dispose();
  });
  test('caches a fetched deep-link comment so actions and replies update state', () async {
    final controller = createController();
    await controller.loadInitial();
    final root = await repository.createComment(
      target,
      authorId: 'author',
      authorName: 'Author',
      username: '@author',
      text: 'Root outside the currently loaded feed page',
    );

    controller.cacheFetchedComment(root);

    expect(controller.findLoadedComment(root.id)?.id, root.id);
    final reply = await controller.createReply(root.id, 'Reply on focused thread');
    expect(controller.replies[root.id]!.single.id, reply.id);
    expect(controller.findLoadedComment(reply.id)?.parentId, root.id);
    controller.dispose();
  });


  test('coalesces a provider load with a concurrent deep-link ensure call', () async {
    final blockingRepository = _BlockingCommentRepository();
    final controller = CommentThreadController(
      repository: blockingRepository,
      target: target,
      currentUserId: 'viewer-1',
      currentUserName: 'Viewer',
      currentUsername: '@viewer',
    );

    final firstLoad = controller.loadInitial();
    final deepLinkEnsure = controller.ensureInitialLoaded();
    expect(blockingRepository.fetchCount, 1);

    blockingRepository.release.complete();
    await Future.wait([firstLoad, deepLinkEnsure]);
    expect(controller.status, CommentLoadStatus.empty);
    controller.dispose();
  });

  test('uses the authenticated viewer avatar when creating comments', () async {
    final controller = CommentThreadController(
      repository: repository,
      target: target,
      currentUserId: 'viewer-1',
      currentUserName: 'Viewer',
      currentUsername: '@viewer',
      currentUserAvatarUrl: 'https://cdn.setrise.app/avatars/viewer.png',
    );
    final created = await controller.createComment('Avatar identity');

    expect(
      created.avatarUrl,
      'https://cdn.setrise.app/avatars/viewer.png',
    );
    controller.dispose();
  });

}


class _BlockingCommentRepository extends InMemoryCommentRepository {
  final Completer<void> release = Completer<void>();
  int fetchCount = 0;

  @override
  Future<CommentPage> fetchComments(
    CommentTarget target, {
    String? cursor,
    int limit = 20,
  }) async {
    fetchCount++;
    await release.future;
    return super.fetchComments(target, cursor: cursor, limit: limit);
  }
}
