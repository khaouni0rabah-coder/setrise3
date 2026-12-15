import 'comment_engagement.dart';
import 'comment_target.dart';

enum CommentAttachmentType { image, video, audio }

class CommentAttachment {
  const CommentAttachment({
    required this.type,
    required this.uri,
    this.mimeType,
  });

  final CommentAttachmentType type;
  final String uri;
  final String? mimeType;
}

/// Immutable discussion item. Root comments and replies use the same model.
class CommentItem {
  CommentItem({
    required this.id,
    required this.target,
    required this.authorId,
    required this.authorName,
    required this.username,
    required this.text,
    required this.createdAt,
    this.avatarUrl,
    this.parentId,
    this.rootCommentId,
    List<CommentAttachment> attachments = const [],
    this.editedAt,
    this.likeCount = 0,
    this.replyCount = 0,
    Map<String, int> reactionCounts = const {},
    this.viewerEngagement = const CommentEngagement.none(),
    this.isSaved = false,
    this.isDeleted = false,
  })  : attachments = List.unmodifiable(attachments),
        reactionCounts = Map.unmodifiable(reactionCounts);

  final String id;
  final CommentTarget target;
  final String authorId;
  final String authorName;
  final String username;
  final String? avatarUrl;
  final String text;
  final List<CommentAttachment> attachments;

  /// Null for a root comment; otherwise the direct parent comment ID.
  final String? parentId;

  /// Null for a root comment; all descendants point to the same root ID.
  final String? rootCommentId;

  final DateTime createdAt;
  final DateTime? editedAt;
  final int likeCount;
  final int replyCount;
  final Map<String, int> reactionCounts;

  /// This is the active engagement of the current viewer only.
  final CommentEngagement viewerEngagement;
  final bool isSaved;
  final bool isDeleted;

  bool get isRoot => parentId == null;

  CommentItem copyWith({
    String? text,
    List<CommentAttachment>? attachments,
    DateTime? editedAt,
    int? likeCount,
    int? replyCount,
    Map<String, int>? reactionCounts,
    CommentEngagement? viewerEngagement,
    bool? isSaved,
    bool? isDeleted,
  }) {
    return CommentItem(
      id: id,
      target: target,
      authorId: authorId,
      authorName: authorName,
      username: username,
      avatarUrl: avatarUrl,
      text: text ?? this.text,
      attachments: attachments ?? this.attachments,
      parentId: parentId,
      rootCommentId: rootCommentId,
      createdAt: createdAt,
      editedAt: editedAt ?? this.editedAt,
      likeCount: likeCount ?? this.likeCount,
      replyCount: replyCount ?? this.replyCount,
      reactionCounts: reactionCounts ?? this.reactionCounts,
      viewerEngagement: viewerEngagement ?? this.viewerEngagement,
      isSaved: isSaved ?? this.isSaved,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
