/// A user's single active engagement with one comment.
///
/// Dislike is stored as a private viewer state. The model intentionally has
/// no public dislike counter.
enum CommentEngagementKind {
  none,
  like,
  reaction,
  dislike,
}

class CommentEngagement {
  const CommentEngagement._(this.kind, this.emoji);

  const CommentEngagement.none()
      : this._(CommentEngagementKind.none, null);

  const CommentEngagement.like()
      : this._(CommentEngagementKind.like, null);

  const CommentEngagement.dislike()
      : this._(CommentEngagementKind.dislike, null);

  factory CommentEngagement.reaction(String emoji) {
    if (emoji.trim().isEmpty) {
      throw ArgumentError.value(emoji, 'emoji', 'Cannot be empty');
    }
    return CommentEngagement._(CommentEngagementKind.reaction, emoji);
  }

  final CommentEngagementKind kind;
  final String? emoji;

  @override
  bool operator ==(Object other) =>
      other is CommentEngagement &&
      other.kind == kind &&
      other.emoji == emoji;

  @override
  int get hashCode => Object.hash(kind, emoji);
}
