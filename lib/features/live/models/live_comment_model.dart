/// تعليق في غرفة البث المباشر (chat/هدية).
class LiveCommentModel {
  final String id;
  final String userId;
  final String userName;
  final String text;
  final bool isGift;
  final String? giftEmoji;
  final DateTime sentAt;

  LiveCommentModel({
    required this.id, required this.userId, required this.userName,
    required this.text, this.isGift = false, this.giftEmoji,
    required this.sentAt,
  });
}
