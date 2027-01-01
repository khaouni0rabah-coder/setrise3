import 'package:flutter/foundation.dart';

/// Canonical user identity model.
///
/// [id] is the stable identity key; [username], [displayName], [avatarUrl],
/// [isVerified], and presence fields are mutable display attributes.
@immutable
class ChatUser {
  const ChatUser({
    required this.id,
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.avatarSignature = const <int>[0xFF23272F, 0xFF14171C],
    this.isVerified = false,
    this.isOnline = false,
    this.lastSeenAt,
    this.bio = '',
    this.isCreator = false,
    this.isBot = false,
    this.roleLabel = '',
  });

  final String id;
  final String displayName;
  final String username;
  final String? avatarUrl;
  final List<int> avatarSignature;
  final bool isVerified;
  final bool isOnline;
  final DateTime? lastSeenAt;
  final String bio;
  final bool isCreator;
  final bool isBot;
  final String roleLabel;

  String get initials {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      final handle = username.replaceAll('@', '').trim();
      return handle.isEmpty ? '?' : String.fromCharCode(handle.runes.first).toUpperCase();
    }
    final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) return _takeRunes(parts.first, 2);
    return '${_takeRunes(parts.first, 1)}${_takeRunes(parts.last, 1)}';
  }

  static String _takeRunes(String value, int count) {
    final buf = StringBuffer();
    var n = 0;
    for (final r in value.runes) {
      if (n >= count) break;
      buf.writeCharCode(r);
      n++;
    }
    return buf.toString();
  }

  String get normalizedHandle {
    final clean = username.replaceAll('@', '').trim();
    return clean.isEmpty ? '' : '@$clean';
  }

  /// Formats a human-readable presence label respecting online state & last seen.
  String presenceSummary({bool isArabic = true, DateTime? now}) {
    if (isBot) return isArabic ? 'بوت تفاعلي' : 'Bot';
    if (isOnline) return isArabic ? 'متصل الآن' : 'Active now';
    final seen = lastSeenAt;
    if (seen == null) return isArabic ? 'آخر ظهور مؤخراً' : 'Recently active';
    final diff = (now ?? DateTime.now()).difference(seen);
    if (diff.inMinutes < 1) return isArabic ? 'آخر ظهور الآن' : 'Active just now';
    if (diff.inHours < 1) {
      return isArabic
          ? 'آخر ظهور منذ ${diff.inMinutes} د'
          : 'Active ${diff.inMinutes}m ago';
    }
    if (diff.inDays < 1) {
      return isArabic
          ? 'آخر ظهور منذ ${diff.inHours} س'
          : 'Active ${diff.inHours}h ago';
    }
    return isArabic ? 'غير متصل حالياً' : 'Offline';
  }

  ChatUser copyWith({
    String? id,
    String? displayName,
    String? username,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    List<int>? avatarSignature,
    bool? isVerified,
    bool? isOnline,
    DateTime? lastSeenAt,
    bool clearLastSeenAt = false,
    String? bio,
    bool? isCreator,
    bool? isBot,
    String? roleLabel,
  }) {
    return ChatUser(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      avatarSignature: avatarSignature ?? this.avatarSignature,
      isVerified: isVerified ?? this.isVerified,
      isOnline: isOnline ?? this.isOnline,
      lastSeenAt: clearLastSeenAt ? null : (lastSeenAt ?? this.lastSeenAt),
      bio: bio ?? this.bio,
      isCreator: isCreator ?? this.isCreator,
      isBot: isBot ?? this.isBot,
      roleLabel: roleLabel ?? this.roleLabel,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'displayName': displayName,
        'username': username,
        'avatarUrl': avatarUrl,
        'avatarSignature': avatarSignature,
        'isVerified': isVerified,
        'isOnline': isOnline,
        'lastSeenAt': lastSeenAt?.toIso8601String(),
        'bio': bio,
        'isCreator': isCreator,
        'isBot': isBot,
        'roleLabel': roleLabel,
      };

  factory ChatUser.fromJson(Map<String, dynamic> json) => ChatUser(
        id: json['id'] as String? ?? '',
        displayName: json['displayName'] as String? ?? '',
        username: json['username'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
        avatarSignature: (json['avatarSignature'] as List<dynamic>?)
                ?.map((e) => e as int)
                .toList(growable: false) ??
            const <int>[0xFF23272F, 0xFF14171C],
        isVerified: json['isVerified'] as bool? ?? false,
        isOnline: json['isOnline'] as bool? ?? false,
        lastSeenAt: json['lastSeenAt'] != null
            ? DateTime.tryParse(json['lastSeenAt'] as String)
            : null,
        bio: json['bio'] as String? ?? '',
        isCreator: json['isCreator'] as bool? ?? false,
        isBot: json['isBot'] as bool? ?? false,
        roleLabel: json['roleLabel'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatUser &&
          other.id == id &&
          other.displayName == displayName &&
          other.username == username &&
          other.avatarUrl == avatarUrl &&
          other.isVerified == isVerified &&
          other.isOnline == isOnline &&
          other.lastSeenAt == lastSeenAt &&
          other.bio == bio &&
          other.isCreator == isCreator &&
          other.isBot == isBot &&
          other.roleLabel == roleLabel;

  @override
  int get hashCode => Object.hash(
        id,
        displayName,
        username,
        avatarUrl,
        isVerified,
        isOnline,
        lastSeenAt,
        bio,
        isCreator,
        isBot,
        roleLabel,
      );
}
