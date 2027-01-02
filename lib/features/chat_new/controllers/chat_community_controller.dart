import '../models/chat_community.dart';
import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import 'chat_controller.dart';

/// Result of a community operation: either the updated conversation,
/// or an Arabic error message the UI can show verbatim.
class CommunityResult {
  const CommunityResult.ok(this.conversation) : error = null;
  const CommunityResult.failure(this.error) : conversation = null;

  final ChatConversation? conversation;
  final String? error;

  bool get isOk => error == null;
}

/// Business logic for Telegram-style groups and channels.
///
/// Sits on top of [ChatController] (the single source of truth for
/// conversations) and owns every rule the creation/admin screens need:
/// username validation + local uniqueness, invite codes, member and
/// admin management, granular rights, visibility, slow mode, leaving
/// and deleting. Screens stay dumb: they collect input, call here,
/// and render [CommunityResult].
///
/// Local/mock honesty: there is no backend yet, so "public" discovery,
/// invite links, and subscriber counts live on this device only.
class ChatCommunityController {
  ChatCommunityController(this._chat);

  final ChatController _chat;

  String get currentUserId => _chat.currentUserId;

  // ── Creation ──────────────────────────────────────────────────────────

  Future<CommunityResult> createGroup({
    required String title,
    String description = '',
    required CommunityVisibility visibility,
    String username = '',
    required List<int> avatarSignature,
    List<String> memberIds = const <String>[],
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      return const CommunityResult.failure('أدخل اسم المجموعة.');
    }
    final nameError = _validatePublicName(visibility, username);
    if (nameError != null) return CommunityResult.failure(nameError);

    final created = await _chat.createConversation(
      type: ConversationType.group,
      title: cleanTitle,
      username: visibility.isPublic
          ? CommunityNames.normalizeUsername(username)
          : '',
      bio: description.trim(),
      memberIds: memberIds,
      avatarSignature: avatarSignature,
      isPublic: visibility.isPublic,
      inviteCode: CommunityNames.generateInviteCode(),
    );
    return CommunityResult.ok(created);
  }

  /// Creates a channel. When [withDiscussionGroup] is set, a linked
  /// discussion group is created first and attached to the channel —
  /// Telegram's "comments" model. Subscribers start as the picked
  /// members plus the owner; only admins can publish
  /// (`canPostInChannel` stays true for the owner/admins and the
  /// conversation screen already gates composing by admin rights).
  Future<CommunityResult> createChannel({
    required String title,
    String description = '',
    required CommunityVisibility visibility,
    String username = '',
    required List<int> avatarSignature,
    List<String> memberIds = const <String>[],
    bool withDiscussionGroup = false,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      return const CommunityResult.failure('أدخل اسم القناة.');
    }
    final nameError = _validatePublicName(visibility, username);
    if (nameError != null) return CommunityResult.failure(nameError);

    String? discussionId;
    if (withDiscussionGroup) {
      final discussion = await _chat.createConversation(
        type: ConversationType.group,
        title: '$cleanTitle · نقاش',
        bio: 'مجموعة نقاش مرتبطة بقناة $cleanTitle',
        memberIds: memberIds,
        avatarSignature: avatarSignature,
        inviteCode: CommunityNames.generateInviteCode(),
      );
      discussionId = discussion.id;
    }

    final created = await _chat.createConversation(
      type: ConversationType.channel,
      title: cleanTitle,
      username: visibility.isPublic
          ? CommunityNames.normalizeUsername(username)
          : '',
      bio: description.trim(),
      memberIds: memberIds,
      canPostInChannel: true,
      avatarSignature: avatarSignature,
      isPublic: visibility.isPublic,
      inviteCode: CommunityNames.generateInviteCode(),
      linkedDiscussionId: discussionId,
    );
    return CommunityResult.ok(created);
  }

  String? _validatePublicName(CommunityVisibility visibility, String username) {
    if (!visibility.isPublic) return null;
    final error = CommunityNames.validateUsername(username);
    if (error != null) return error;
    if (_chat.isUsernameTaken(username)) {
      return 'هذا المعرّف مستخدم محليًا، جرّب غيره.';
    }
    return null;
  }

  // ── Members ───────────────────────────────────────────────────────────

  Future<CommunityResult> addMembers(
    ChatConversation conv,
    List<String> userIds,
  ) async {
    if (!conv.hasRight(currentUserId, AdminRight.addMembers) &&
        !conv.isOwner(currentUserId)) {
      return const CommunityResult.failure('ليست لديك صلاحية إضافة أعضاء.');
    }
    final members = <String>{...conv.memberIds, ...userIds}.toList();
    if (members.length == conv.memberIds.length) {
      return CommunityResult.ok(conv);
    }
    return _apply(
      conv.copyWith(
        memberIds: members,
        subscriberCount: conv.isChannel ? members.length : conv.subscriberCount,
      ),
    );
  }

  Future<CommunityResult> removeMember(
    ChatConversation conv,
    String userId,
  ) async {
    if (conv.isOwner(userId)) {
      return const CommunityResult.failure('لا يمكن إزالة مالك المجتمع.');
    }
    if (userId != currentUserId &&
        !conv.hasRight(currentUserId, AdminRight.banMembers)) {
      return const CommunityResult.failure('ليست لديك صلاحية إزالة الأعضاء.');
    }
    final members = conv.memberIds.where((id) => id != userId).toList();
    final admins = conv.adminIds.where((id) => id != userId).toList();
    final rights = Map<String, int>.of(conv.adminRightsMask)..remove(userId);
    return _apply(
      conv.copyWith(
        memberIds: members,
        adminIds: admins,
        adminRightsMask: rights,
        subscriberCount: conv.isChannel ? members.length : conv.subscriberCount,
      ),
    );
  }

  // ── Admins & rights ───────────────────────────────────────────────────

  Future<CommunityResult> setAdmin(
    ChatConversation conv,
    String userId, {
    required bool makeAdmin,
  }) async {
    if (!conv.hasRight(currentUserId, AdminRight.manageAdmins)) {
      return const CommunityResult.failure(
        'إدارة المشرفين للمالك أو لمن لديه الصلاحية.',
      );
    }
    if (conv.isOwner(userId)) {
      return const CommunityResult.failure('المالك مشرف دائمًا.');
    }
    if (!conv.memberIds.contains(userId)) {
      return const CommunityResult.failure('المستخدم ليس عضوًا هنا.');
    }
    final admins = List<String>.of(conv.adminIds);
    final rights = Map<String, int>.of(conv.adminRightsMask);
    if (makeAdmin) {
      if (!admins.contains(userId)) admins.add(userId);
      rights.putIfAbsent(userId, () => AdminRight.defaultMask);
    } else {
      admins.remove(userId);
      rights.remove(userId);
    }
    return _apply(conv.copyWith(adminIds: admins, adminRightsMask: rights));
  }

  Future<CommunityResult> setAdminRight(
    ChatConversation conv,
    String userId,
    AdminRight right, {
    required bool granted,
  }) async {
    if (!conv.hasRight(currentUserId, AdminRight.manageAdmins)) {
      return const CommunityResult.failure(
        'إدارة المشرفين للمالك أو لمن لديه الصلاحية.',
      );
    }
    if (conv.isOwner(userId)) {
      return const CommunityResult.failure('صلاحيات المالك كاملة دائمًا.');
    }
    if (!conv.isAdmin(userId)) {
      return const CommunityResult.failure('المستخدم ليس مشرفًا.');
    }
    final rights = Map<String, int>.of(conv.adminRightsMask);
    final current = rights[userId] ?? AdminRight.defaultMask;
    rights[userId] = granted ? current | right.bit : current & ~right.bit;
    return _apply(conv.copyWith(adminRightsMask: rights));
  }

  // ── Settings ──────────────────────────────────────────────────────────

  Future<CommunityResult> setVisibility(
    ChatConversation conv,
    CommunityVisibility visibility, {
    String username = '',
  }) async {
    if (!conv.hasRight(currentUserId, AdminRight.editInfo)) {
      return const CommunityResult.failure(
        'تعديل المعلومات يحتاج صلاحية المشرف.',
      );
    }
    if (visibility.isPublic) {
      final candidate = username.trim().isNotEmpty ? username : conv.username;
      final error = CommunityNames.validateUsername(candidate);
      if (error != null) return CommunityResult.failure(error);
      if (_chat.isUsernameTaken(candidate, excludingId: conv.id)) {
        return const CommunityResult.failure(
          'هذا المعرّف مستخدم محليًا، جرّب غيره.',
        );
      }
      return _apply(
        conv.copyWith(
          isPublic: true,
          username: CommunityNames.normalizeUsername(candidate),
        ),
      );
    }
    return _apply(
      conv.copyWith(
        isPublic: false,
        inviteCode: conv.inviteCode.isEmpty
            ? CommunityNames.generateInviteCode()
            : conv.inviteCode,
      ),
    );
  }

  /// Revokes every previously shared invite link by minting a new code.
  Future<CommunityResult> regenerateInviteCode(ChatConversation conv) async {
    if (!conv.hasRight(currentUserId, AdminRight.editInfo)) {
      return const CommunityResult.failure(
        'تعديل المعلومات يحتاج صلاحية المشرف.',
      );
    }
    return _apply(
      conv.copyWith(inviteCode: CommunityNames.generateInviteCode()),
    );
  }

  Future<CommunityResult> setSlowMode(
    ChatConversation conv,
    int seconds,
  ) async {
    if (!conv.isGroup) {
      return const CommunityResult.failure('الوضع البطيء للمجموعات فقط.');
    }
    if (!conv.hasRight(currentUserId, AdminRight.editInfo)) {
      return const CommunityResult.failure(
        'تعديل المعلومات يحتاج صلاحية المشرف.',
      );
    }
    return _apply(conv.copyWith(slowModeSeconds: seconds));
  }

  Future<CommunityResult> updateInfo(
    ChatConversation conv, {
    String? title,
    String? description,
    List<int>? avatarSignature,
  }) async {
    if (!conv.hasRight(currentUserId, AdminRight.editInfo)) {
      return const CommunityResult.failure(
        'تعديل المعلومات يحتاج صلاحية المشرف.',
      );
    }
    final cleanTitle = title?.trim();
    if (cleanTitle != null && cleanTitle.isEmpty) {
      return const CommunityResult.failure('الاسم لا يمكن أن يكون فارغًا.');
    }
    return _apply(
      conv.copyWith(
        title: cleanTitle,
        bio: description?.trim(),
        avatarSignature: avatarSignature,
      ),
    );
  }

  // ── Leave / delete ────────────────────────────────────────────────────

  /// Leaves the community. The owner must delete it or stay: silently
  /// orphaning a community with no admin is worse than blocking here.
  /// Returns the pre-leave snapshot in the result for undo.
  Future<CommunityResult> leave(ChatConversation conv) async {
    if (conv.isOwner(currentUserId)) {
      return const CommunityResult.failure(
        'أنت المالك: احذف المجتمع أو عيّن مالكًا جديدًا أولًا.',
      );
    }
    final result = await removeMember(conv, currentUserId);
    if (!result.isOk) return result;
    // Leaving also drops it from the inbox, like Telegram.
    await _chat.deleteConversation(conv.id);
    return CommunityResult.ok(conv);
  }

  /// Deletes the whole community (owner only). Returns the removed
  /// conversation so the UI can offer undo via [restore].
  Future<CommunityResult> delete(ChatConversation conv) async {
    if (!conv.isOwner(currentUserId)) {
      return const CommunityResult.failure(
        'حذف المجتمع للمالك فقط. يمكنك المغادرة بدلًا من ذلك.',
      );
    }
    final removed = await _chat.deleteConversation(conv.id);
    if (removed == null) {
      return const CommunityResult.failure('المجتمع غير موجود.');
    }
    return CommunityResult.ok(removed);
  }

  Future<void> restore(ChatConversation conv) =>
      _chat.restoreConversation(conv);

  Future<CommunityResult> _apply(ChatConversation updated) async {
    try {
      await _chat.updateConversation(updated);
      return CommunityResult.ok(updated);
    } catch (_) {
      return const CommunityResult.failure(
        'تعذّر حفظ التغيير محليًا، حاول مجددًا.',
      );
    }
  }
}
