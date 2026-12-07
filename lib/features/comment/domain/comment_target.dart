/// Identifies the exact content item that owns a discussion.
///
/// The target type is part of the identity. A Set post and an Rize post may
/// share the same string ID without sharing comments.
enum CommentTargetType {
  setPost,
  rizePost,
  newsPost,
  productDiscussion,
  reel,
  general,
}

class CommentTarget {
  const CommentTarget({
    required this.type,
    required this.id,
    required this.title,
    this.ownerId,
    this.deepLink,
  }) : assert(id != '');

  final CommentTargetType type;
  final String id;
  final String title;
  final String? ownerId;
  final String? deepLink;

  String get storageKey => '${type.name}:$id';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommentTarget && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);

  @override
  String toString() => 'CommentTarget(${type.name}, $id)';
}
