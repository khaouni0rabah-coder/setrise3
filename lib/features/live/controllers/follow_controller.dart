import 'package:flutter/material.dart';

/// متحكم قائمة "المتابَعين" — يخزّن المضيفين المتابَعين كخرائط:
/// {'id', 'name', 'avatar', 'live'}.
class FollowController extends ChangeNotifier {
  final List<Map<String, dynamic>> _followedHosts = [
    {'id': 'u1', 'name': 'أحمد', 'avatar': '🎧', 'live': true},
    {'id': 'u2', 'name': 'سارة', 'avatar': '🎮', 'live': false},
    {'id': 'u3', 'name': 'ليلى', 'avatar': '🎨', 'live': true},
    {'id': 'u5', 'name': 'نور', 'avatar': '🍳', 'live': false},
  ];

  List<Map<String, dynamic>> get followedHosts => _followedHosts;

  bool isFollowing(String hostId) =>
      _followedHosts.any((h) => h['id'] == hostId);

  void unfollow(String hostId) {
    _followedHosts.removeWhere((h) => h['id'] == hostId);
    notifyListeners();
  }

  void follow(Map<String, dynamic> host) {
    if (!_followedHosts.any((h) => h['id'] == host['id'])) {
      _followedHosts.add(host);
      notifyListeners();
    }
  }
}
