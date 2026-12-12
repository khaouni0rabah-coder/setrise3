import '../models/rize_post_model.dart';

/// Filters a local Rize feed by the selected hashtag.
///
/// Matching is case-insensitive because existing posts and trending tags use
/// inconsistent hashtag casing (for example #flutter and #Flutter).
List<RizePostModel> filterRizePostsByHashtag(
  Iterable<RizePostModel> posts,
  String? selectedHashtag,
) {
  final hashtag = selectedHashtag?.trim().toLowerCase();
  if (hashtag == null || hashtag.isEmpty) return posts.toList(growable: false);

  final normalized = hashtag.startsWith('#') ? hashtag : '#$hashtag';
  final matcher = RegExp(
    '${RegExp.escape(normalized)}(?![A-Za-z0-9_])',
    caseSensitive: false,
  );
  return posts
      .where((post) => matcher.hasMatch(post.text))
      .toList(growable: false);
}
