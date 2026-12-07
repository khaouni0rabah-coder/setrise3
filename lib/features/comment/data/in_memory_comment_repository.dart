import '../domain/comment_engagement.dart';
import '../domain/comment_item.dart';
import '../domain/comment_page.dart';
import '../domain/comment_repository.dart';
import '../domain/comment_target.dart';

/// Target-scoped development repository.
///
/// This is deliberately an in-memory adapter, not a production backend.
/// Replace it with an API-backed repository only after the backend contract
/// (routes, payloads, auth and pagination) is confirmed.
class InMemoryCommentRepository implements CommentRepository {
  InMemoryCommentRepository({this.currentUserId = 'local-viewer'});

  final String currentUserId;
  final Map<String, Map<String, CommentItem>> _items = {};
  final Set<String> _notInterested = {};
  final List<Map<String, String>> _reports = [];
  int _sequence = 0;

  Map<String, CommentItem> _forTarget(CommentTarget target) =>
      _items.putIfAbsent(target.storageKey, () => <String, CommentItem>{});

  String _newId() =>
      'comment_${DateTime.now().microsecondsSinceEpoch}_${_sequence++}';

  @override
  Future<CommentPage> fetchComments(
    CommentTarget target, {
    String? cursor,
    int limit = 20,
  }) async {
    return _page(
      _forTarget(target).values.where((item) => item.parentId == null && !item.isDeleted).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      cursor: cursor,
      limit: limit,
    );
  }

  @override
  Future<CommentPage> fetchReplies(
    CommentTarget target,
    String parentCommentId, {
    String? cursor,
    int limit = 20,
  }) async {
    final parent = await fetchComment(target, parentCommentId);
    if (parent == null) {
      throw StateError('Parent comment not found for ${target.storageKey}');
    }
    return _page(
      _forTarget(target).values
          .where((item) => item.parentId == parentCommentId && !item.isDeleted)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
      cursor: cursor,
      limit: limit,
    );
  }

  CommentPage _page(
    List<CommentItem> source, {
    required String? cursor,
    required int limit,
  }) {
    if (limit <= 0) throw ArgumentError.value(limit, 'limit');
    final offset = cursor == null ? 0 : int.tryParse(cursor);
    if (offset == null) {
      throw ArgumentError.value(cursor, 'cursor', 'Invalid offset cursor');
    }
    if (offset < 0 || offset > source.length) {
      throw ArgumentError.value(cursor, 'cursor', 'Invalid offset cursor');
    }
    final end = (offset + limit).clamp(0, source.length).toInt();
    final items = source.sublist(offset, end);
    final hasMore = end < source.length;
    return CommentPage(
      items: List.unmodifiable(items),
      nextCursor: hasMore ? '$end' : null,
      hasMore: hasMore,
    );
  }

  @override
  Future<CommentItem?> fetchComment(
    CommentTarget target,
    String commentId,
  ) async =>
      _forTarget(target)[commentId];

  @override
  Future<CommentItem> createComment(
    CommentTarget target, {
    required String authorId,
    required String authorName,
    required String username,
    required String text,
    String? avatarUrl,
    List<CommentAttachment> attachments = const [],
  }) async {
    _validateContent(text, attachments);
    final item = CommentItem(
      id: _newId(),
      target: target,
      authorId: authorId,
      authorName: authorName,
      username: username,
      avatarUrl: avatarUrl,
      text: text.trim(),
      attachments: attachments,
      createdAt: DateTime.now(),
    );
    _forTarget(target)[item.id] = item;
    return item;
  }

  @override
  Future<CommentItem> createReply(
    CommentTarget target, {
    required String parentCommentId,
    required String authorId,
    required String authorName,
    required String username,
    required String text,
    String? avatarUrl,
    List<CommentAttachment> attachments = const [],
  }) async {
    _validateContent(text, attachments);
    final store = _forTarget(target);
    final parent = store[parentCommentId];
    if (parent == null || parent.isDeleted) {
      throw StateError('Cannot reply to a missing or deleted comment');
    }
    final reply = CommentItem(
      id: _newId(),
      target: target,
      authorId: authorId,
      authorName: authorName,
      username: username,
      avatarUrl: avatarUrl,
      text: text.trim(),
      attachments: attachments,
      parentId: parent.id,
      rootCommentId: parent.rootCommentId ?? parent.id,
      createdAt: DateTime.now(),
    );
    store[reply.id] = reply;
    store[parent.id] = parent.copyWith(replyCount: parent.replyCount + 1);
    return reply;
  }

  void _validateContent(String text, List<CommentAttachment> attachments) {
    if (text.trim().isEmpty && attachments.isEmpty) {
      throw ArgumentError('A comment needs text or at least one attachment');
    }
    if (text.runes.length > 5000) {
      throw ArgumentError('Comment text exceeds the 5000 character limit');
    }
  }

  @override
  Future<CommentItem> setEngagement(
    CommentTarget target,
    String commentId,
    CommentEngagement engagement,
  ) async {
    final store = _forTarget(target);
    final current = store[commentId];
    if (current == null || current.isDeleted) {
      throw StateError('Comment not found');
    }

    var likeCount = current.likeCount;
    final reactions = Map<String, int>.from(current.reactionCounts);
    final previous = current.viewerEngagement;

    if (previous.kind == CommentEngagementKind.like) {
      likeCount = (likeCount - 1).clamp(0, 1 << 31).toInt();
    } else if (previous.kind == CommentEngagementKind.reaction &&
        previous.emoji != null) {
      final value = (reactions[previous.emoji!] ?? 0) - 1;
      if (value <= 0) {
        reactions.remove(previous.emoji);
      } else {
        reactions[previous.emoji!] = value;
      }
    }

    if (engagement.kind == CommentEngagementKind.like) {
      likeCount += 1;
    } else if (engagement.kind == CommentEngagementKind.reaction &&
        engagement.emoji != null) {
      reactions[engagement.emoji!] = (reactions[engagement.emoji!] ?? 0) + 1;
    }

    // Dislike has no public aggregate counter. Only viewerEngagement changes.
    final updated = current.copyWith(
      likeCount: likeCount,
      reactionCounts: reactions,
      viewerEngagement: engagement,
    );
    store[commentId] = updated;
    return updated;
  }

  @override
  Future<void> markNotInterested(
    CommentTarget target,
    String commentId,
  ) async {
    if (!_forTarget(target).containsKey(commentId)) {
      throw StateError('Comment not found');
    }
    _notInterested.add('${currentUserId}|${target.storageKey}|$commentId');
  }

  bool isNotInterested(CommentTarget target, String commentId) =>
      _notInterested.contains('${currentUserId}|${target.storageKey}|$commentId');

  @override
  Future<CommentItem> toggleSaved(
    CommentTarget target,
    String commentId,
  ) async {
    final store = _forTarget(target);
    final current = store[commentId];
    if (current == null || current.isDeleted) {
      throw StateError('Comment not found');
    }
    final updated = current.copyWith(isSaved: !current.isSaved);
    store[commentId] = updated;
    return updated;
  }

  @override
  Future<void> deleteOwnComment(
    CommentTarget target,
    String commentId,
  ) async {
    final store = _forTarget(target);
    final current = store[commentId];
    if (current == null || current.isDeleted) {
      throw StateError('Comment not found');
    }
    if (current.authorId != currentUserId) {
      throw StateError('Only the author may delete this comment');
    }
    store[commentId] = current.copyWith(
      text: 'تم حذف هذا التعليق',
      isDeleted: true,
    );

    // Keep the thread and descendant replies intact, but correct the direct
    // parent's visible reply count when a reply is soft-deleted.
    final parentId = current.parentId;
    if (parentId != null) {
      final parent = store[parentId];
      if (parent != null && parent.replyCount > 0) {
        store[parentId] = parent.copyWith(replyCount: parent.replyCount - 1);
      }
    }
  }

  @override
  Future<void> reportComment(
    CommentTarget target,
    String commentId, {
    required String reason,
  }) async {
    final comment = _forTarget(target)[commentId];
    if (comment == null || comment.isDeleted) {
      throw StateError('Comment not found');
    }
    if (reason.trim().isEmpty) throw ArgumentError('A report reason is required');
    _reports.add({
      'target': target.storageKey,
      'commentId': commentId,
      'reporterId': currentUserId,
      'reason': reason.trim(),
    });
  }

  @override
  Future<int> fetchDiscussionCount(CommentTarget target) async {
    return _forTarget(target).values.where((item) => !item.isDeleted).length;
  }
}
