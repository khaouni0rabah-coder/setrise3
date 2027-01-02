import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/shop_motion.dart';

/// تفضيلات المستخدم وسجل البحث — حالة جلسة واحدة صادقة.
/// themeMode يعيش هنا ويملكه ShopScope؛ تعطيل الاهتزاز يسري فورًا
/// على ShopHaptics لأن كل ودجات المتجر تمر عبره.
class UserPrefsService extends ChangeNotifier {
  UserPrefsService() {
    ShopHaptics.enabled = _hapticsEnabled;
  }

  final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  bool _hapticsEnabled = true;
  bool get hapticsEnabled => _hapticsEnabled;
  set hapticsEnabled(bool value) {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    ShopHaptics.enabled = value;
    if (value) ShopHaptics.select(); // تأكيد محسوس عند التفعيل
    notifyListeners();
  }

  static const int maxRecentSearches = 8;
  final List<String> _recentSearches = ['سماعات', 'قدور', 'سيروم'];
  List<String> get recentSearches => UnmodifiableListView(_recentSearches);

  void addSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    _recentSearches.removeWhere(
        (s) => s.toLowerCase() == q.toLowerCase());
    _recentSearches.insert(0, q);
    if (_recentSearches.length > maxRecentSearches) {
      _recentSearches.removeRange(
          maxRecentSearches, _recentSearches.length);
    }
    notifyListeners();
  }

  void removeSearch(String query) {
    if (_recentSearches.remove(query)) notifyListeners();
  }

  void clearSearches() {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    themeMode.dispose();
    super.dispose();
  }
}
