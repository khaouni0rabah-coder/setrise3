import 'package:setrise/features/comment/domain/comment_item.dart';
import 'package:setrise/features/comment/domain/comment_engagement.dart';
import 'package:setrise/features/comment/models/comment_thread_node.dart';

/// Builds the recursive visual tree from the Phase A flat records + reply cache.
///
/// The repository remains normalized (`parentId` per reply). The UI receives a
/// recursive immutable projection so each reply can draw its own L connector.
List<CommentThreadNode> commentItemsToThreadNodes(
  List<CommentItem> roots,
  Map<String, List<CommentItem>> repliesByParent, {
  String? contentOwnerId,
  bool Function(String userId)? isVerifiedUser,
}) {
  return roots
      .map(
        (item) => _mapItem(
          item,
          repliesByParent,
          contentOwnerId: contentOwnerId,
          isVerifiedUser: isVerifiedUser,
          parentUsername: null,
          ancestorIds: const <String>{},
        ),
      )
      .toList(growable: false);
}

CommentThreadNode _mapItem(
  CommentItem item,
  Map<String, List<CommentItem>> repliesByParent, {
  required String? contentOwnerId,
  required bool Function(String userId)? isVerifiedUser,
  required String? parentUsername,
  required Set<String> ancestorIds,
}) {
  // A malformed cyclic reply graph must never recurse forever in the UI.
  if (ancestorIds.contains(item.id)) {
    return CommentThreadNode(
      id: item.id,
      author: _mapAuthor(
        item,
        contentOwnerId: contentOwnerId,
        isVerifiedUser: isVerifiedUser,
      ),
      text: item.text,
      createdAt: item.createdAt,
      likeCount: item.likeCount,
      replyCount: item.replyCount,
      isLiked: item.viewerEngagement.kind == CommentEngagementKind.like,
      isSaved: item.isSaved,
      isEdited: item.editedAt != null,
      isDeleted: item.isDeleted,
      replyToUsername: parentUsername,
    );
  }

  final nextAncestors = <String>{...ancestorIds, item.id};
  final children = repliesByParent[item.id] ?? const <CommentItem>[];

  return CommentThreadNode(
    id: item.id,
    author: _mapAuthor(
      item,
      contentOwnerId: contentOwnerId,
      isVerifiedUser: isVerifiedUser,
    ),
    text: item.text,
    createdAt: item.createdAt,
    likeCount: item.likeCount,
    replyCount: item.replyCount,
    isLiked: item.viewerEngagement.kind == CommentEngagementKind.like,
    isSaved: item.isSaved,
    isEdited: item.editedAt != null,
    isDeleted: item.isDeleted,
    replyToUsername: parentUsername,
    replies: children
        .map(
          (child) => _mapItem(
            child,
            repliesByParent,
            contentOwnerId: contentOwnerId,
            isVerifiedUser: isVerifiedUser,
            parentUsername: item.username,
            ancestorIds: nextAncestors,
          ),
        )
        .toList(growable: false),
  );
}

CommentThreadAuthor _mapAuthor(
  CommentItem item, {
  required String? contentOwnerId,
  required bool Function(String userId)? isVerifiedUser,
}) {
  return CommentThreadAuthor(
    id: item.authorId,
    displayName: item.authorName,
    username: item.username,
    avatarUrl: item.avatarUrl,
    isVerified: isVerifiedUser?.call(item.authorId) ?? false,
    isContentOwner: (contentOwnerId ?? item.target.ownerId) != null &&
        item.authorId == (contentOwnerId ?? item.target.ownerId),
  );
}
