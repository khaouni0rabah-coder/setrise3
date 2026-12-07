import 'comment_engagement.dart';
import 'comment_item.dart';
import 'comment_page.dart';
import 'comment_target.dart';

abstract interface class CommentRepository {
  Future<CommentPage> fetchComments(
    CommentTarget target, {
    String? cursor,
    int limit = 20,
  });

  Future<CommentPage> fetchReplies(
    CommentTarget target,
    String parentCommentId, {
    String? cursor,
    int limit = 20,
  });

  Future<CommentItem?> fetchComment(
    CommentTarget target,
    String commentId,
  );

  Future<CommentItem> createComment(
    CommentTarget target, {
    required String authorId,
    required String authorName,
    required String username,
    required String text,
    String? avatarUrl,
    List<CommentAttachment> attachments = const [],
  });

  Future<CommentItem> createReply(
    CommentTarget target, {
    required String parentCommentId,
    required String authorId,
    required String authorName,
    required String username,
    required String text,
    String? avatarUrl,
    List<CommentAttachment> attachments = const [],
  });

  Future<CommentItem> setEngagement(
    CommentTarget target,
    String commentId,
    CommentEngagement engagement,
  );

  /// Records a user-specific recommendation signal; it is not a reaction.
  Future<void> markNotInterested(
    CommentTarget target,
    String commentId,
  );

  Future<CommentItem> toggleSaved(CommentTarget target, String commentId);

  Future<void> deleteOwnComment(CommentTarget target, String commentId);

  Future<void> reportComment(
    CommentTarget target,
    String commentId, {
    required String reason,
  });

  Future<int> fetchDiscussionCount(CommentTarget target);
}
