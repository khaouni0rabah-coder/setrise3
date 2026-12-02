/// نموذج الهدية المرسلة في البث المباشر.
class GiftModel {
  final String id;
  final String name;
  final String animationEmoji; // الإيموجي المعروض عند الإرسال
  final int coinValue;
  final String category; // 'free' | 'paid' | 'premium'

  const GiftModel({
    required this.id, required this.name, required this.animationEmoji,
    required this.coinValue, this.category = 'paid',
  });
}
