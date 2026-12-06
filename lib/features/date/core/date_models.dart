import 'package:flutter/material.dart';

enum DateGender { woman, man, other }
enum DateSeek { women, men, everyone }
enum DateTier { free, plus, gold, platinum }
enum SwipeKind { like, nope, superLike }
enum VerifyState { none, pending, approved, rejected }
enum MatchSource { discover, superLike, live }
enum MsgKind { text, gift, system }

extension DateGenderX on DateGender {
  String get label => switch (this) {
        DateGender.woman => 'امرأة', DateGender.man => 'رجل', DateGender.other => 'آخر',
      };
}

extension DateSeekX on DateSeek {
  String get label => switch (this) {
        DateSeek.women => 'نساء', DateSeek.men => 'رجال', DateSeek.everyone => 'الجميع',
      };
}

extension DateTierX on DateTier {
  String get label => switch (this) {
        DateTier.free => 'مجاني', DateTier.plus => 'Plus',
        DateTier.gold => 'Gold', DateTier.platinum => 'Platinum',
      };
  String get price => switch (this) {
        DateTier.free => '0\$', DateTier.plus => '4.99\$/شهر',
        DateTier.gold => '9.99\$/شهر', DateTier.platinum => '14.99\$/شهر',
      };
}

@immutable
class DateProfile {
  final String id, name, bio, job, school, city, flag, goal;
  final int age;
  final DateGender gender;
  final List<String> photos, interests;
  final Map<String, String> prompts;
  final double distanceKm;
  final bool verified, online, likesYou;
  final DateTime lastActive;

  const DateProfile({
    required this.id, required this.name, required this.age, required this.gender,
    required this.photos, required this.city, required this.lastActive,
    this.flag = '🇩🇿', this.bio = '', this.job = '', this.school = '',
    this.goal = 'علاقة جدية', this.interests = const [], this.prompts = const {},
    this.distanceKm = 3, this.verified = false, this.online = true, this.likesYou = false,
  });

  String get cover => photos.isEmpty ? '🙂' : photos.first;

  int get completeness {
    var s = photos.length >= 3 ? 30 : photos.length * 10;
    if (bio.length > 24) s += 20;
    if (interests.length >= 3) s += 20;
    if (job.isNotEmpty) s += 10;
    if (school.isNotEmpty) s += 5;
    if (prompts.isNotEmpty) s += 10;
    if (verified) s += 5;
    return s > 100 ? 100 : s;
  }

  DateProfile copyWith({
    String? name, int? age, String? bio, String? job, String? school, String? city,
    String? flag, String? goal, DateGender? gender, List<String>? photos,
    List<String>? interests, Map<String, String>? prompts, double? distanceKm,
    bool? verified, bool? online, bool? likesYou,
  }) => DateProfile(
        id: id, name: name ?? this.name, age: age ?? this.age,
        gender: gender ?? this.gender, photos: photos ?? this.photos,
        city: city ?? this.city, flag: flag ?? this.flag, bio: bio ?? this.bio,
        job: job ?? this.job, school: school ?? this.school, goal: goal ?? this.goal,
        interests: interests ?? this.interests, prompts: prompts ?? this.prompts,
        distanceKm: distanceKm ?? this.distanceKm, verified: verified ?? this.verified,
        online: online ?? this.online, likesYou: likesYou ?? this.likesYou,
        lastActive: lastActive,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'age': age, 'gender': gender.index, 'photos': photos,
        'city': city, 'flag': flag, 'bio': bio, 'job': job, 'school': school,
        'goal': goal, 'interests': interests, 'prompts': prompts, 'verified': verified,
      };
}

@immutable
class DatePrefs {
  final DateSeek seek;
  final int minAge, maxAge, maxDistance;
  final bool verifiedOnly, global;
  final Set<String> interests;
  const DatePrefs({this.seek = DateSeek.everyone, this.minAge = 20, this.maxAge = 34,
      this.maxDistance = 40, this.verifiedOnly = false, this.global = false,
      this.interests = const {}});

  DatePrefs copyWith({DateSeek? seek, int? minAge, int? maxAge, int? maxDistance,
          bool? verifiedOnly, bool? global, Set<String>? interests}) =>
      DatePrefs(
        seek: seek ?? this.seek, minAge: minAge ?? this.minAge,
        maxAge: maxAge ?? this.maxAge, maxDistance: maxDistance ?? this.maxDistance,
        verifiedOnly: verifiedOnly ?? this.verifiedOnly, global: global ?? this.global,
        interests: interests ?? this.interests,
      );

  bool accepts(DateProfile p) {
    if (seek == DateSeek.women && p.gender != DateGender.woman) return false;
    if (seek == DateSeek.men && p.gender != DateGender.man) return false;
    if (p.age < minAge || p.age > maxAge) return false;
    if (!global && p.distanceKm > maxDistance) return false;
    if (verifiedOnly && !p.verified) return false;
    if (interests.isNotEmpty && !p.interests.any(interests.contains)) return false;
    return true;
  }

  String get summary =>
      '${seek.label} • $minAge-$maxAge • ${global ? 'عالمي' : '$maxDistance كم'}${verifiedOnly ? ' • موثّق' : ''}';
}

class DateMsg {
  final String id, text;
  final bool mine;
  final MsgKind kind;
  final DateTime at;
  bool seen;
  DateMsg({required this.id, required this.text, required this.mine,
      this.kind = MsgKind.text, DateTime? at, this.seen = false}) : at = at ?? DateTime.now();
}

class DateMatch {
  final String id;
  final DateProfile profile;
  final DateTime at;
  final MatchSource source;
  final List<DateMsg> messages;
  bool archived, typing;
  int unread;
  DateMatch({required this.id, required this.profile, required this.source,
      DateTime? at, List<DateMsg>? messages, this.archived = false,
      this.typing = false, this.unread = 0})
      : at = at ?? DateTime.now(), messages = messages ?? <DateMsg>[];
  DateMsg? get last => messages.isEmpty ? null : messages.last;
}

@immutable
class DateGift {
  final String id, emoji, name;
  final int cost;
  const DateGift(this.id, this.emoji, this.name, this.cost);
}

@immutable
class CoinPack {
  final int coins;
  final String price, tag;
  const CoinPack(this.coins, this.price, [this.tag = '']);
}

@immutable
class SafetyContact {
  final String name, phone;
  final bool emergency;
  const SafetyContact(this.name, this.phone, {this.emergency = false});
}

class DateReport {
  final String profileId, profileName, reason;
  final DateTime at;
  DateReport(this.profileId, this.profileName, this.reason) : at = DateTime.now();
}

class SwipeRecord {
  final DateProfile profile;
  final SwipeKind kind;
  SwipeRecord(this.profile, this.kind);
}
