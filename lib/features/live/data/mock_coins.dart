import '../models/gift_model.dart';

/// رصيد المستخدم التجريبي من العملات.
const int mockUserCoins = 1500;

/// باقات شراء العملات (تُستخدم كخرائط: pack['coins'], pack['price']).
const List<Map<String, dynamic>> coinPackages = [
  {'coins': 100, 'price': 0.99},
  {'coins': 500, 'price': 4.99},
  {'coins': 1200, 'price': 9.99},
  {'coins': 2500, 'price': 19.99},
  {'coins': 6000, 'price': 49.99},
];

/// قائمة الهدايا التجريبية.
const List<GiftModel> mockGifts = [
  GiftModel(id: 'g1', name: 'وردة', animationEmoji: '🌹', coinValue: 1, category: 'free'),
  GiftModel(id: 'g2', name: 'قلب', animationEmoji: '❤️', coinValue: 5, category: 'free'),
  GiftModel(id: 'g3', name: 'دبدوب', animationEmoji: '🧸', coinValue: 30, category: 'paid'),
  GiftModel(id: 'g4', name: 'سيارة', animationEmoji: '🚗', coinValue: 100, category: 'paid'),
  GiftModel(id: 'g5', name: 'ماس', animationEmoji: '💎', coinValue: 300, category: 'premium'),
  GiftModel(id: 'g6', name: 'تاج', animationEmoji: '👑', coinValue: 500, category: 'premium'),
  GiftModel(id: 'g7', name: 'صاروخ', animationEmoji: '🚀', coinValue: 1000, category: 'premium'),
];
