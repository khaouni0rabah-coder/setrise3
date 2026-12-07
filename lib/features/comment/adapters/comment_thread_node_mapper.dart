import '../models/comment_model.dart';
import '../models/comment_thread_node.dart';

/// Adapts the current legacy CommentVM tree to the new thread presentation.
///
/// This keeps the existing CommentsScreen/model working during migration.
/// Verified/owner flags should be supplied from the real user/post data when
/// those fields are connected to the authenticated backend profile.
CommentThreadNode commentVmToThreadNode(
  CommentVM comment, {
  String? replyToUsername,
}) {
  return CommentThreadNode(
    id: comment.id,
    author: CommentThreadAuthor(
      id: comment.userId,
      displayName: comment.userName,
      username: comment.username,
      avatarUrl: comment.avatarUrl,
    ),
    text: comment.text ?? '',
    createdAt: comment.date,
    likeCount: comment.likes,
    replyCount: comment.repliesCount,
    isLiked: comment.liked,
    isSaved: comment.saved,
    isDeleted: comment.isDeleted,
    replyToUsername: replyToUsername,
    replies: comment.replies
        .map(
          (reply) => commentVmToThreadNode(
            reply,
            replyToUsername: comment.username,
          ),
        )
        .toList(growable: false),
  );
}

List<CommentThreadNode> commentVmsToThreadNodes(List<CommentVM> comments) {
  return comments
      .map(commentVmToThreadNode)
      .toList(growable: false);
}
