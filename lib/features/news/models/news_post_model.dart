// نموذج منشور الأخبار لبطاقة NewsPostCard (screens/widgets/news_post_card.dart).

class NewsPostModel {
  final String id;
  final String userId;
  final String name;          // الاسم المعروض للناشر
  final String username;      // @username
  final String userAvatar;    // رابط الصورة أو emoji
  final String title;
  final String body;
  final String? mediaType;    // 'video' | 'audio' | 'image' | null
  final List<String> mediaUrls;
  final int views, upvotes, comments, shares;
  final bool isUpvoted, isBookmarked, isFollowing;
  final DateTime createdAt;

  bool get hasMedia => mediaUrls.isNotEmpty;

  NewsPostModel({
    required this.id, required this.userId, required this.name,
    required this.username, required this.userAvatar, required this.title,
    required this.body, this.mediaType, this.mediaUrls = const [],
    this.views = 0, this.upvotes = 0, this.comments = 0, this.shares = 0,
    this.isUpvoted = false, this.isBookmarked = false, this.isFollowing = false,
    required this.createdAt,
  });

  NewsPostModel copyWith({
    String? id, userId, name, username, userAvatar, title, body, mediaType,
    List<String>? mediaUrls,
    int? views, upvotes, comments, shares,
    bool? isUpvoted, isBookmarked, isFollowing,
    DateTime? createdAt,
  }) => NewsPostModel(
    id: id ?? this.id, userId: userId ?? this.userId,
    name: name ?? this.name, username: username ?? this.username,
    userAvatar: userAvatar ?? this.userAvatar, title: title ?? this.title,
    body: body ?? this.body, mediaType: mediaType ?? this.mediaType,
    mediaUrls: mediaUrls ?? this.mediaUrls, views: views ?? this.views,
    upvotes: upvotes ?? this.upvotes, comments: comments ?? this.comments,
    shares: shares ?? this.shares, isUpvoted: isUpvoted ?? this.isUpvoted,
    isBookmarked: isBookmarked ?? this.isBookmarked,
    isFollowing: isFollowing ?? this.isFollowing,
    createdAt: createdAt ?? this.createdAt,
  );
}
