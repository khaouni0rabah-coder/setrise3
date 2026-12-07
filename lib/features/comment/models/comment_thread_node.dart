import 'package:flutter/foundation.dart';

/// Public profile identity used by the comment thread UI.
///
/// Keep [username] without the leading @ when possible. [handle] normalizes
/// values that already contain @, so the UI never renders @@username.
@immutable
class CommentThreadAuthor {
  const CommentThreadAuthor({
    required this.id,
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.isVerified = false,
    this.isContentOwner = false,
  });

  final String id;
  final String displayName;
  final String username;
  final String? avatarUrl;
  final bool isVerified;
  final bool isContentOwner;

  String get handle {
    final value = username.trim();
    if (value.isEmpty) return '';
    return value.startsWith('@') ? value : '@$value';
  }
}

/// Immutable UI/domain projection for one comment or reply.
///
/// The tree is recursive: each reply has its own [replies]. The backend model
/// can be mapped to this projection without coupling the widget to an API.
@immutable
class CommentThreadNode {
  factory CommentThreadNode({
    required String id,
    required CommentThreadAuthor author,
    required String text,
    required DateTime createdAt,
    int likeCount = 0,
    int replyCount = 0,
    bool isLiked = false,
    bool isSaved = false,
    bool isEdited = false,
    bool isDeleted = false,
    String? replyToUsername,
    List<CommentThreadNode> replies = const <CommentThreadNode>[],
  }) {
    return CommentThreadNode._(
      id: id,
      author: author,
      text: text,
      createdAt: createdAt,
      likeCount: likeCount < 0 ? 0 : likeCount,
      replyCount: replyCount < 0 ? 0 : replyCount,
      isLiked: isLiked,
      isSaved: isSaved,
      isEdited: isEdited,
      isDeleted: isDeleted,
      replyToUsername: replyToUsername,
      replies: List<CommentThreadNode>.unmodifiable(replies),
    );
  }

  const CommentThreadNode._({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
    required this.likeCount,
    required this.replyCount,
    required this.isLiked,
    required this.isSaved,
    required this.isEdited,
    required this.isDeleted,
    required this.replyToUsername,
    required this.replies,
  });

  final String id;
  final CommentThreadAuthor author;
  final String text;
  final DateTime createdAt;
  final int likeCount;
  final int replyCount;
  final bool isLiked;
  final bool isSaved;
  final bool isEdited;
  final bool isDeleted;
  final String? replyToUsername;
  final List<CommentThreadNode> replies;

  /// Trust the larger value: the backend count may include unloaded replies.
  int get effectiveReplyCount =>
      replyCount > replies.length ? replyCount : replies.length;

  CommentThreadNode copyWith({
    CommentThreadAuthor? author,
    String? text,
    DateTime? createdAt,
    int? likeCount,
    int? replyCount,
    bool? isLiked,
    bool? isSaved,
    bool? isEdited,
    bool? isDeleted,
    String? replyToUsername,
    List<CommentThreadNode>? replies,
  }) {
    return CommentThreadNode(
      id: id,
      author: author ?? this.author,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      replyCount: replyCount ?? this.replyCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      isEdited: isEdited ?? this.isEdited,
      isDeleted: isDeleted ?? this.isDeleted,
      replyToUsername: replyToUsername ?? this.replyToUsername,
      replies: replies ?? this.replies,
    );
  }
}
