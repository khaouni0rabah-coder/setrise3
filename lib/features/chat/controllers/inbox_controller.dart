// lib/features/chat/controllers/inbox_controller.dart
//
// متحكم صندوق الوارد — Singleton + ChangeNotifier
// يجلب المحادثات ويتيح: الأرشفة/إلغاء الأرشفة، الكتم/إلغاء الكتم،
// تعليم كمقروء، البحث، الحذف.
//
// الإصلاح: استبدال MediaService (نسخة خاطئة من media_service.dart)
// بـ InboxController الفعلي

import 'package:flutter/material.dart';
import '../models/models.dart';
import '../data/conversations.dart';

class InboxController extends ChangeNotifier {
  static final InboxController _instance = InboxController._();
  factory InboxController() => _instance;
  InboxController._();

  List<Conversation> _conversations = [];
  bool _isLoading = false;
  String? _error;
  bool get isPreviewData => true;

  List<Conversation> get conversations => List.unmodifiable(_conversations);
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// المحادثات النشطة (غير المؤرشفة)
  List<Conversation> get activeConversations =>
      _conversations.where((c) => !c.isArchived).toList();

  /// المحادثات المؤرشفة
  List<Conversation> get archivedConversations =>
      _conversations.where((c) => c.isArchived).toList();

  /// المحادثات المكتومة
  List<Conversation> get mutedConversations =>
      _conversations.where((c) => c.isMuted).toList();

  /// تحميل المحادثات
  Future<void> loadConversations() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      // Local fixture data only; no remote sync is performed here.
      _conversations = mockConversations();
    } catch (e) {
      _error = 'فشل تحميل المحادثات.';
      debugPrint('InboxController.loadConversations error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Conversation _rebuild(
    Conversation c, {
    int? unread,
    bool? isArchived,
    bool? isMuted,
    bool? isPinned,
  }) {
    return Conversation(
      id: c.id,
      user: c.user,
      type: c.type,
      groupName: c.groupName,
      groupAvatar: c.groupAvatar,
      membersCount: c.membersCount,
      lastMessage: c.lastMessage,
      unread: unread ?? c.unread,
      isArchived: isArchived ?? c.isArchived,
      isMuted: isMuted ?? c.isMuted,
      isPinned: isPinned ?? c.isPinned,
      updatedAt: c.updatedAt,
    );
  }

  void _update(String conversationId, Conversation Function(Conversation) f) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx != -1) {
      _conversations[idx] = f(_conversations[idx]);
      notifyListeners();
    }
  }

  /// أرشفة محادثة
  void archive(String conversationId) =>
      _update(conversationId, (c) => _rebuild(c, isArchived: true));

  /// إلغاء أرشفة محادثة
  void unarchive(String conversationId) =>
      _update(conversationId, (c) => _rebuild(c, isArchived: false));

  /// كتم/إلغاء كتم محادثة
  void toggleMute(String conversationId) =>
      _update(conversationId, (c) => _rebuild(c, isMuted: !c.isMuted));

  /// تثبيت/إلغاء تثبيت محادثة
  void togglePin(String conversationId) =>
      _update(conversationId, (c) => _rebuild(c, isPinned: !c.isPinned));

  /// تعليم محادثة كمقروءة
  void markAsRead(String conversationId) =>
      _update(conversationId, (c) => _rebuild(c, unread: 0));

  /// حذف محادثة
  void delete(String conversationId) {
    _conversations.removeWhere((c) => c.id == conversationId);
    notifyListeners();
  }

  /// البحث في المحادثات
  List<Conversation> search(String query) {
    if (query.isEmpty) return _conversations;
    final q = query.toLowerCase();
    return _conversations
        .where((c) => c.displayName.toLowerCase().contains(q))
        .toList();
  }

  /// إجمالي عدد الرسائل غير المقروءة
  int get totalUnread => _conversations.fold(0, (sum, c) => sum + c.unread);
}
