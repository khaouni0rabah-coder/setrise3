import 'package:flutter/foundation.dart';

import '../domain/comment_engagement.dart';
import '../domain/comment_item.dart';
import '../domain/comment_repository.dart';
import '../domain/comment_target.dart';

enum CommentLoadStatus { idle, loading, loaded, empty, error }

/// State controller scoped to one [CommentTarget].
///
/// Each provider instance owns exactly one typed target. In particular,
/// `setPost:same-id` and `rizePost:same-id` never share a list or reply cache.
class CommentThreadController extends ChangeNotifier {
  CommentThreadController({
    required this.repository,
    required this.target,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUsername,
    this.currentUserAvatarUrl,
  });

  final CommentRepository repository;
  final CommentTarget target;
  final String currentUserId;
  final String currentUserName;
  final String currentUsername;
  final String? currentUserAvatarUrl;

  final List<CommentItem> _comments = [];
  final Map<String, List<CommentItem>> _replies = {};
  final Map<String, String?> _replyCursors = {};
  final Map<String, bool> _replyHasMore = {};
  final Map<String, int> _replyGenerations = {};
  final Set<String> _loadingReplies = {};
  final Set<String> _busyEngagement = {};
  final Set<String> _busySave = {};

  List<CommentItem> get comments => List.unmodifiable(_comments);
  Map<String, List<CommentItem>> get replies =>
      Map<String, List<CommentItem>>.unmodifiable(<String, List<CommentItem>>{
        for (final entry in _replies.entries)
          entry.key: List<CommentItem>.unmodifiable(entry.value),
      });

  CommentLoadStatus status = CommentLoadStatus.idle;
  String? errorMessage;
  String? _nextCursor;
  bool hasMore = false;
  bool isLoadingMore = false;
  bool _disposed = false;
  int _loadGeneration = 0;
  Future<void>? _initialLoadFuture;

  bool isLoadingReplies(String parentCommentId) =>
      _loadingReplies.contains(parentCommentId);

  bool hasMoreReplies(String parentCommentId) =>
      _replyHasMore[parentCommentId] ?? false;

  bool isEngagementBusy(String commentId) =>
      _busyEngagement.contains(commentId);

  bool isSaveBusy(String commentId) => _busySave.contains(commentId);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Loads the first page, coalescing concurrent initial requests.
  ///
  /// The screen provider may start loading before a deep-link screen asks for
  /// the same data. Sharing the in-flight future avoids a duplicate request
  /// and prevents the second response from overwriting a cached deep-link path.
  Future<void> loadInitial() {
    if (_disposed) return Future<void>.value();
    final pending = _initialLoadFuture;
    if (pending != null) return pending;

    final future = _performInitialLoad();
    _initialLoadFuture = future;
    return future.whenComplete(() {
      if (identical(_initialLoadFuture, future)) {
        _initialLoadFuture = null;
      }
    });
  }

  /// Ensures the first page is available without refetching an already loaded
  /// target. It also waits for the provider's in-flight initial load.
  Future<void> ensureInitialLoaded() {
    if (status == CommentLoadStatus.loaded || status == CommentLoadStatus.empty) {
      return Future<void>.value();
    }
    return loadInitial();
  }

  Future<void> _performInitialLoad() async {
    if (_disposed) return;
    final generation = ++_loadGeneration;
    // Any in-flight page request belongs to the previous load snapshot.
    isLoadingMore = false;
    status = CommentLoadStatus.loading;
    errorMessage = null;
    _notify();

    try {
      final page = await repository.fetchComments(target);
      if (_disposed || generation != _loadGeneration) return;

      _comments
        ..clear()
        ..addAll(page.items);
      _nextCursor = page.nextCursor;
      hasMore = page.hasMore;
      status = _comments.isEmpty
          ? CommentLoadStatus.empty
          : CommentLoadStatus.loaded;
      _notify();
    } catch (error) {
      if (_disposed || generation != _loadGeneration) return;
      status = CommentLoadStatus.error;
      errorMessage = error.toString();
      _notify();
    }
  }

  Future<void> loadMore() async {
    if (_disposed || isLoadingMore || !hasMore || _nextCursor == null) return;

    final generation = _loadGeneration;
    isLoadingMore = true;
    _notify();

    try {
      final page = await repository.fetchComments(
        target,
        cursor: _nextCursor,
      );
      if (_disposed || generation != _loadGeneration) return;

      final known = _comments.map((item) => item.id).toSet();
      for (final item in page.items) {
        if (known.add(item.id)) _comments.add(item);
      }
      _nextCursor = page.nextCursor;
      hasMore = page.hasMore;
      errorMessage = null;
    } catch (error) {
      if (_disposed || generation != _loadGeneration) return;
      errorMessage = error.toString();
    } finally {
      if (!_disposed && generation == _loadGeneration) {
        isLoadingMore = false;
        _notify();
      }
    }
  }

  Future<void> loadReplies(String parentCommentId) async {
    if (_disposed || _loadingReplies.contains(parentCommentId)) return;

    final generation = (_replyGenerations[parentCommentId] ?? 0) + 1;
    _replyGenerations[parentCommentId] = generation;
    _loadingReplies.add(parentCommentId);
    _notify();

    try {
      final page = await repository.fetchReplies(target, parentCommentId);
      if (_disposed || _replyGenerations[parentCommentId] != generation) return;

      _replies[parentCommentId] = List<CommentItem>.from(page.items);
      _replyCursors[parentCommentId] = page.nextCursor;
      _replyHasMore[parentCommentId] = page.hasMore;
      errorMessage = null;
    } catch (error) {
      if (_disposed || _replyGenerations[parentCommentId] != generation) return;
      errorMessage = error.toString();
    } finally {
      if (!_disposed && _replyGenerations[parentCommentId] == generation) {
        _loadingReplies.remove(parentCommentId);
        _notify();
      }
    }
  }

  Future<void> loadMoreReplies(String parentCommentId) async {
    if (_disposed ||
        _loadingReplies.contains(parentCommentId) ||
        !hasMoreReplies(parentCommentId)) {
      return;
    }

    final cursor = _replyCursors[parentCommentId];
    if (cursor == null) return;

    final generation = _replyGenerations[parentCommentId] ?? 0;
    _loadingReplies.add(parentCommentId);
    _notify();

    try {
      final page = await repository.fetchReplies(
        target,
        parentCommentId,
        cursor: cursor,
      );
      if (_disposed || _replyGenerations[parentCommentId] != generation) return;

      final current = List<CommentItem>.from(_replies[parentCommentId] ?? const []);
      final known = current.map((item) => item.id).toSet();
      for (final item in page.items) {
        if (known.add(item.id)) current.add(item);
      }
      _replies[parentCommentId] = current;
      _replyCursors[parentCommentId] = page.nextCursor;
      _replyHasMore[parentCommentId] = page.hasMore;
      errorMessage = null;
    } catch (error) {
      if (_disposed || _replyGenerations[parentCommentId] != generation) return;
      errorMessage = error.toString();
    } finally {
      if (!_disposed && _replyGenerations[parentCommentId] == generation) {
        _loadingReplies.remove(parentCommentId);
        _notify();
      }
    }
  }

  Future<CommentItem?> fetchComment(String commentId) async {
    try {
      return await repository.fetchComment(target, commentId);
    } catch (error) {
      if (!_disposed) {
        errorMessage = error.toString();
        _notify();
      }
      rethrow;
    }
  }

  Future<CommentItem> createComment(
    String text, {
    List<CommentAttachment> attachments = const [],
  }) async {
    final item = await repository.createComment(
      target,
      authorId: currentUserId,
      authorName: currentUserName,
      username: currentUsername,
      text: text,
      avatarUrl: currentUserAvatarUrl,
      attachments: attachments,
    );

    if (!_disposed) {
      if (_comments.every((existing) => existing.id != item.id)) {
        _comments.insert(0, item);
      }
      status = CommentLoadStatus.loaded;
      errorMessage = null;
      _notify();
    }
    return item;
  }

  Future<CommentItem> createReply(
    String parentCommentId,
    String text, {
    List<CommentAttachment> attachments = const [],
  }) async {
    final item = await repository.createReply(
      target,
      parentCommentId: parentCommentId,
      authorId: currentUserId,
      authorName: currentUserName,
      username: currentUsername,
      text: text,
      avatarUrl: currentUserAvatarUrl,
      attachments: attachments,
    );

    if (!_disposed) {
      final current = List<CommentItem>.from(_replies[parentCommentId] ?? const []);
      if (current.every((existing) => existing.id != item.id)) {
        current.add(item);
      }
      _replies[parentCommentId] = current;
      _replaceLoadedItem(
        parentCommentId,
        (parent) => parent.copyWith(replyCount: parent.replyCount + 1),
      );
      errorMessage = null;
      _notify();
    }
    return item;
  }

  Future<void> setEngagement(
    String commentId,
    CommentEngagement engagement,
  ) async {
    if (_disposed || _busyEngagement.contains(commentId)) return;
    final old = _findLoaded(commentId);
    if (old == null) return;

    _busyEngagement.add(commentId);
    final optimistic = _applyLocalEngagement(old, engagement);
    _replaceLoaded(optimistic);
    errorMessage = null;
    _notify();

    try {
      final saved = await repository.setEngagement(target, commentId, engagement);
      if (!_disposed) _replaceLoaded(saved);
    } catch (error) {
      if (!_disposed) {
        _replaceLoaded(old);
        errorMessage = error.toString();
      }
    } finally {
      if (!_disposed) {
        _busyEngagement.remove(commentId);
        _notify();
      }
    }
  }

  CommentItem _applyLocalEngagement(
    CommentItem item,
    CommentEngagement next,
  ) {
    var likes = item.likeCount;
    final reactions = Map<String, int>.from(item.reactionCounts);
    final previous = item.viewerEngagement;

    if (previous.kind == CommentEngagementKind.like) {
      likes = (likes - 1).clamp(0, 1 << 31).toInt();
    } else if (previous.kind == CommentEngagementKind.reaction &&
        previous.emoji != null) {
      final count = (reactions[previous.emoji!] ?? 0) - 1;
      if (count <= 0) {
        reactions.remove(previous.emoji);
      } else {
        reactions[previous.emoji!] = count;
      }
    }

    if (next.kind == CommentEngagementKind.like) {
      likes++;
    } else if (next.kind == CommentEngagementKind.reaction &&
        next.emoji != null) {
      reactions[next.emoji!] = (reactions[next.emoji!] ?? 0) + 1;
    }

    return item.copyWith(
      likeCount: likes,
      reactionCounts: reactions,
      viewerEngagement: next,
    );
  }

  Future<void> markNotInterested(String commentId) async {
    try {
      await repository.markNotInterested(target, commentId);
      if (!_disposed) errorMessage = null;
    } catch (error) {
      if (!_disposed) errorMessage = error.toString();
      rethrow;
    } finally {
      _notify();
    }
  }

  Future<void> toggleSaved(String commentId) async {
    if (_disposed || _busySave.contains(commentId)) return;
    final old = _findLoaded(commentId);
    if (old == null) return;

    _busySave.add(commentId);
    final optimistic = old.copyWith(isSaved: !old.isSaved);
    _replaceLoaded(optimistic);
    _notify();

    try {
      final updated = await repository.toggleSaved(target, commentId);
      if (!_disposed) _replaceLoaded(updated);
    } catch (error) {
      if (!_disposed) {
        _replaceLoaded(old);
        errorMessage = error.toString();
      }
      rethrow;
    } finally {
      if (!_disposed) {
        _busySave.remove(commentId);
        _notify();
      }
    }
  }

  Future<void> deleteOwnComment(String commentId) async {
    final existing = _findLoaded(commentId);
    final parentId = existing?.parentId;
    try {
      await repository.deleteOwnComment(target, commentId);
      if (_disposed) return;
      _replaceLoadedItem(
        commentId,
        (item) => item.copyWith(
          text: 'تم حذف هذا التعليق',
          isDeleted: true,
        ),
      );
      if (parentId != null) {
        _replaceLoadedItem(
          parentId,
          (parent) => parent.copyWith(
            replyCount: (parent.replyCount - 1).clamp(0, 1 << 31).toInt(),
          ),
        );
      }
      errorMessage = null;
      _notify();
    } catch (error) {
      if (!_disposed) {
        errorMessage = error.toString();
        _notify();
      }
      rethrow;
    }
  }

  Future<void> reportComment(String commentId, {required String reason}) async {
    try {
      await repository.reportComment(target, commentId, reason: reason);
      if (!_disposed) errorMessage = null;
    } catch (error) {
      if (!_disposed) errorMessage = error.toString();
      rethrow;
    } finally {
      _notify();
    }
  }

  Future<int> fetchDiscussionCount() => repository.fetchDiscussionCount(target);

  /// Finds an item in the root page or any currently loaded reply page.
  /// This is intentionally a loaded-cache lookup; use [fetchComment] for a
  /// repository lookup when opening a deep link to an unloaded comment.
  CommentItem? findLoadedComment(String id) => _findLoaded(id);

  /// Inserts a repository-fetched item into the corresponding local cache.
  /// Used when opening a deep link to an item outside the currently loaded
  /// root/reply page, so its actions can still update controller state.
  void cacheFetchedComment(CommentItem item) {
    if (_disposed || item.target != target) return;
    if (item.parentId == null) {
      final index = _comments.indexWhere((existing) => existing.id == item.id);
      if (index < 0) {
        _comments.add(item);
      } else {
        _comments[index] = item;
      }
    } else {
      final current = List<CommentItem>.from(_replies[item.parentId] ?? const []);
      final index = current.indexWhere((existing) => existing.id == item.id);
      if (index < 0) {
        current.add(item);
      } else {
        current[index] = item;
      }
      _replies[item.parentId!] = current;
    }
    _notify();
  }

  CommentItem? _findLoaded(String id) {
    for (final item in _comments) {
      if (item.id == id) return item;
    }
    for (final list in _replies.values) {
      for (final item in list) {
        if (item.id == id) return item;
      }
    }
    return null;
  }

  void _replaceLoaded(CommentItem replacement) =>
      _replaceLoadedItem(replacement.id, (_) => replacement);

  void _replaceLoadedItem(
    String id,
    CommentItem Function(CommentItem current) update,
  ) {
    final rootIndex = _comments.indexWhere((item) => item.id == id);
    if (rootIndex >= 0) {
      _comments[rootIndex] = update(_comments[rootIndex]);
      return;
    }

    for (final entry in _replies.entries) {
      final index = entry.value.indexWhere((item) => item.id == id);
      if (index >= 0) {
        entry.value[index] = update(entry.value[index]);
        return;
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _loadGeneration++;
    for (final parentId in _replyGenerations.keys.toList()) {
      _replyGenerations[parentId] = (_replyGenerations[parentId] ?? 0) + 1;
    }
    super.dispose();
  }
}
