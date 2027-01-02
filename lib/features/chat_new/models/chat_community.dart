import 'dart:math' as math;

import 'chat_conversation.dart';

/// Telegram-style community primitives shared by groups and channels.
///
/// A group is many-to-many conversation; a channel is one-to-many broadcast
/// where only admins publish. Both reuse [ChatConversation] as the single
/// entity (see `ConversationType.group` / `ConversationType.channel`) — this
/// file only adds the vocabulary the creation and admin flows need:
/// visibility, invite links, public usernames, and granular admin rights.
///
/// Everything here is local/mock until a SetRise backend exists: invite
/// links are generated on-device and resolve nowhere yet, and username
/// uniqueness is checked against the conversations already on this device.

/// Whether a group/channel can be found by its public `@username`,
/// or is reachable only through its invite link.
enum CommunityVisibility {
  public,
  private;

  bool get isPublic => this == CommunityVisibility.public;

  String get label => switch (this) {
    CommunityVisibility.public => 'عام',
    CommunityVisibility.private => 'خاص',
  };

  String get description => switch (this) {
    CommunityVisibility.public =>
      'يظهر في البحث ويمكن لأي شخص الانضمام عبر المعرّف العام.',
    CommunityVisibility.private =>
      'لا يظهر في البحث، والانضمام يكون برابط الدعوة فقط.',
  };
}

/// Granular rights an admin can hold inside a group or channel.
///
/// Rights are stored on [ChatConversation.adminRightsMask] as a bitmask per
/// user id, so the immutable conversation model stays serialization-friendly
/// without a nested object graph.
enum AdminRight {
  postMessages(1, 'نشر الرسائل', 'كتابة المنشورات في القناة'),
  deleteMessages(2, 'حذف الرسائل', 'حذف رسائل الأعضاء الآخرين'),
  banMembers(4, 'حظر الأعضاء', 'إزالة الأعضاء وحظرهم من الانضمام'),
  addMembers(8, 'إضافة أعضاء', 'دعوة أعضاء جدد مباشرة'),
  pinMessages(16, 'تثبيت الرسائل', 'تثبيت الرسائل في أعلى المحادثة'),
  editInfo(32, 'تعديل المعلومات', 'تغيير الاسم والوصف والصورة'),
  manageAdmins(64, 'إدارة المشرفين', 'تعيين مشرفين وتعديل صلاحياتهم');

  const AdminRight(this.bit, this.label, this.description);

  final int bit;
  final String label;
  final String description;

  /// Rights granted to a newly promoted admin before the owner tunes them.
  static const int defaultMask = 1 | 2 | 8 | 16; // post, delete, add, pin

  /// Every right — held implicitly by the community owner (first admin).
  static const int fullMask = 1 | 2 | 4 | 8 | 16 | 32 | 64;
}

extension ChatCommunityRights on ChatConversation {
  /// The owner is the first admin: the account that created the community.
  String? get ownerId => adminIds.isEmpty ? null : adminIds.first;

  bool isOwner(String userId) => ownerId == userId;

  bool isAdmin(String userId) => adminIds.contains(userId);

  /// Effective rights mask for [userId]. The owner always holds every
  /// right; other admins hold what was stored for them (or the default
  /// mask for admins seeded before rights existed); members hold none.
  int rightsMaskFor(String userId) {
    if (isOwner(userId)) return AdminRight.fullMask;
    if (!isAdmin(userId)) return 0;
    return adminRightsMask[userId] ?? AdminRight.defaultMask;
  }

  bool hasRight(String userId, AdminRight right) =>
      rightsMaskFor(userId) & right.bit != 0;

  CommunityVisibility get visibility =>
      isPublic ? CommunityVisibility.public : CommunityVisibility.private;

  /// Local mock invite link. Honest by construction: the host is the
  /// reserved `.local` domain because no SetRise invite service exists yet.
  String get inviteLink {
    if (isPublic && username.trim().isNotEmpty) {
      return 'https://setrise.local/${username.trim()}';
    }
    return 'https://setrise.local/join/$inviteCode';
  }

  /// Members/subscribers line used by headers and admin screens.
  String get audienceLabel {
    if (isChannel) {
      return subscriberCount <= 1 ? 'مشترك واحد' : '$subscriberCount مشترك';
    }
    return memberCount <= 1 ? 'عضو واحد' : '$memberCount أعضاء';
  }
}

/// Username + invite-code rules, mirroring Telegram's public-link rules:
/// 5–32 chars, letters/digits/underscore, must start with a letter.
abstract final class CommunityNames {
  static final RegExp _usernamePattern = RegExp(
    r'^[a-zA-Z][a-zA-Z0-9_]{4,31}$',
  );

  /// Returns an Arabic error message, or null when [raw] is acceptable.
  /// Uniqueness is checked by the caller against known conversations.
  static String? validateUsername(String raw) {
    final name = raw.trim().replaceFirst(RegExp(r'^@'), '');
    if (name.isEmpty) return 'أدخل معرّفًا عامًا.';
    if (name.length < 5) return 'المعرّف قصير: 5 أحرف على الأقل.';
    if (name.length > 32) return 'المعرّف طويل: 32 حرفًا كحد أقصى.';
    if (!_usernamePattern.hasMatch(name)) {
      return 'أحرف إنجليزية وأرقام و_ فقط، ويبدأ بحرف.';
    }
    return null;
  }

  static String normalizeUsername(String raw) =>
      raw.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();

  /// Random local invite code, e.g. `k7Qp2xW9ab`. Regenerating it is how
  /// an owner revokes every previously shared link.
  static String generateInviteCode([math.Random? random]) {
    final rng = random ?? math.Random.secure();
    const alphabet =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List<String>.generate(
      10,
      (_) => alphabet[rng.nextInt(alphabet.length)],
    ).join();
  }
}

/// Monochrome avatar signatures offered at creation time.
///
/// Chat chrome stays strictly monochrome (Aurora UI v4), so the "avatar
/// color" choice is a graphite ramp rather than a rainbow: each pair is a
/// [start, end] gradient in the same family as the seeded conversations.
abstract final class CommunityAvatarPalettes {
  static const List<List<int>> options = <List<int>>[
    <int>[0xFF2E333C, 0xFF14171D],
    <int>[0xFF3A404B, 0xFF1A1E24],
    <int>[0xFF23272F, 0xFF0F1216],
    <int>[0xFF454C58, 0xFF22262E],
    <int>[0xFF31363F, 0xFF171B21],
    <int>[0xFF505866, 0xFF2A2F38],
    <int>[0xFF1C1F24, 0xFF08090B],
    <int>[0xFF3D434E, 0xFF20242B],
  ];

  static const List<String> labels = <String>[
    'غرافيت',
    'رمادي دافئ',
    'أسود عميق',
    'فضي غامق',
    'كحلي رمادي',
    'رمادي فاتح',
    'أوبسيديان',
    'حجري',
  ];
}

/// Slow-mode choices for groups (seconds between member messages).
abstract final class CommunitySlowMode {
  static const List<int> optionsSeconds = <int>[0, 10, 30, 60, 300, 900];

  static String label(int seconds) => switch (seconds) {
    0 => 'بدون تقييد',
    10 => '10 ثوانٍ',
    30 => '30 ثانية',
    60 => 'دقيقة',
    300 => '5 دقائق',
    900 => '15 دقيقة',
    _ => '$seconds ثانية',
  };
}
