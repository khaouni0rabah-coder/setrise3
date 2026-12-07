import 'package:setrise/features/comment/domain/comment_item.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';

/// Encodes enough context to resolve a comment directly and return to its
/// original content item.
class CommentDeepLink {
  const CommentDeepLink._();

  static Uri forComment({
    required CommentTarget target,
    required CommentItem comment,
  }) {
    if (comment.target != target) {
      throw ArgumentError('Comment does not belong to the supplied target');
    }

    return Uri.https(
      'setrise.app',
      '/comment/thread',
      <String, String>{
        'targetType': target.type.name,
        'targetId': target.id,
        'rootCommentId': comment.rootCommentId ?? comment.id,
        'commentId': comment.id,
      },
    );
  }

  /// Parses a SetRise comment URL. Returns null for unrelated or malformed
  /// links so the app router can continue to its normal not-found handling.
  static CommentDeepLinkData? parse(Uri uri) {
    if (uri.host != 'setrise.app' || uri.path != '/comment/thread') {
      return null;
    }

    final typeName = uri.queryParameters['targetType'];
    final targetId = uri.queryParameters['targetId'];
    final rootCommentId = uri.queryParameters['rootCommentId'];
    final commentId = uri.queryParameters['commentId'];
    if (typeName == null ||
        targetId == null || targetId.isEmpty ||
        rootCommentId == null || rootCommentId.isEmpty ||
        commentId == null || commentId.isEmpty) {
      return null;
    }

    CommentTargetType? targetType;
    for (final candidate in CommentTargetType.values) {
      if (candidate.name == typeName) {
        targetType = candidate;
        break;
      }
    }
    if (targetType == null) return null;

    return CommentDeepLinkData(
      targetType: targetType,
      targetId: targetId,
      rootCommentId: rootCommentId,
      commentId: commentId,
    );
  }
}

/// Parsed route data. The app supplies the display title and owner ID from the
/// matching content provider before building [CommentThreadScreen].
class CommentDeepLinkData {
  const CommentDeepLinkData({
    required this.targetType,
    required this.targetId,
    required this.rootCommentId,
    required this.commentId,
  });

  final CommentTargetType targetType;
  final String targetId;
  final String rootCommentId;
  final String commentId;

  CommentTarget toTarget({
    required String title,
    String? ownerId,
    String? deepLink,
  }) {
    return CommentTarget(
      type: targetType,
      id: targetId,
      title: title,
      ownerId: ownerId,
      deepLink: deepLink,
    );
  }
}
