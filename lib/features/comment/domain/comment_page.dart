import 'comment_item.dart';

class CommentPage {
  const CommentPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<CommentItem> items;
  final String? nextCursor;
  final bool hasMore;
}
