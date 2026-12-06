// SINGLE SOURCE OF TRUTH — profile · discovery · matches · chat · live · safety · coins.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'date_models.dart';
import 'date_seed.dart';

class DateStore extends ChangeNotifier {
  DateStore._();
  static final DateStore I = DateStore._();

  final math.Random _rnd = math.Random();
  final List<Timer> _timers = [];
  bool _disposed = false;

  DateProfile me = seedMe();
  DatePrefs prefs = const DatePrefs();
  DateTier tier = DateTier.free;
  VerifyState verify = VerifyState.none;
  ThemeMode themeMode = ThemeMode.system;

  List<DateProfile> pool = seedPool();
  final Set<String> liked = {}, passed = {}, superLiked = {}, blocked = {};
  final List<SwipeRecord> history = [];
  final List<DateMatch> matches = [];
  final List<DateReport> reports = [];

  List<SafetyContact> contacts = const [
    SafetyContact('أمي', '+213 555 123 456', emergency: true),
    SafetyContact('أخي', '+213 555 789 012'),
  ];
  bool locationSharing = false, panicButton = true;

  int coins = 240, likesUsed = 0, superUsed = 0, giftsSent = 0;
  int liveSessions = 0, liveSeconds = 0, liveMatches = 0;
  DateTime _day = DateTime.now();
  DateTime? boostUntil;
  final Set<String> spotLikes = {};
  final Map<String, int> questionVotes = {};

  String? _flash;
  String? takeFlash() { final f = _flash; _flash = null; return f; }
  void say(String m) => _flash = m;
  void _n() { if (!_disposed) notifyListeners(); }

  void _rollDay() {
    final now = DateTime.now();
    if (now.day != _day.day || now.month != _day.month) {
      _day = now; likesUsed = 0; superUsed = 0;
    }
  }

  bool get unlimitedLikes => tier != DateTier.free;
  bool get canRewind => tier != DateTier.free;
  bool get canSeeLikes => tier == DateTier.gold || tier == DateTier.platinum;
  bool get canPassport => tier != DateTier.free;
  int get likesRemaining => unlimitedLikes ? 999 : math.max(0, 25 - likesUsed);
  int get superRemaining => tier == DateTier.free
      ? math.max(0, 1 - superUsed) : math.max(0, 5 - superUsed);
  bool get boostActive => boostUntil != null && DateTime.now().isBefore(boostUntil!);

  double score(DateProfile p) {
    final shared = p.interests.where(me.interests.contains).length;
    final proximity = prefs.global ? 12.0 : math.max(0.0, 26 - p.distanceKm * 0.5);
    final activity = p.online
        ? 18.0
        : math.max(0.0, 14 - DateTime.now().difference(p.lastActive).inMinutes / 30);
    return shared * 9 + proximity + activity + (p.verified ? 7 : 0) +
        (p.prompts.isNotEmpty ? 4 : 0) + (boostActive ? 6 : 0);
  }

  List<DateProfile> get deck {
    _rollDay();
    final out = pool.where((p) =>
        p.id != me.id && !blocked.contains(p.id) && !liked.contains(p.id) &&
        !passed.contains(p.id) && !superLiked.contains(p.id) && prefs.accepts(p)).toList();
    out.sort((a, b) => score(b).compareTo(score(a)));
    return out;
  }

  List<DateProfile> get likesYouList => pool
      .where((p) => p.likesYou && !blocked.contains(p.id) && !liked.contains(p.id)).toList();
  List<DateProfile> get superLikesList => pool.where((p) => superLiked.contains(p.id)).toList();
  List<DateMatch> get inbox => matches.where((m) => !m.archived).toList()
    ..sort((a, b) => (b.last?.at ?? b.at).compareTo(a.last?.at ?? a.at));
  List<DateMatch> get archived => matches.where((m) => m.archived).toList();
  List<DateMatch> get newMatches => matches.where((m) => m.messages.isEmpty && !m.archived).toList();
  int get unreadTotal => matches.fold(0, (s, m) => s + m.unread);

  // ---------------------------------------------------------------- swiping
  void swipe(DateProfile p, SwipeKind kind) {
    _rollDay();
    if (kind != SwipeKind.nope && !unlimitedLikes && likesRemaining <= 0) {
      say('انتهت إعجابات اليوم — رقّ إلى Plus'); _n(); return;
    }
    if (kind == SwipeKind.superLike && superRemaining <= 0) {
      say('لا توجد Super Likes متبقية اليوم'); _n(); return;
    }
    history.add(SwipeRecord(p, kind));
    if (history.length > 30) history.removeAt(0);

    if (kind == SwipeKind.nope) { passed.add(p.id); _n(); return; }

    liked.add(p.id);
    likesUsed++;
    if (kind == SwipeKind.superLike) { superLiked.add(p.id); superUsed++; }
    if (p.likesYou || kind == SwipeKind.superLike) {
      _createMatch(p, kind == SwipeKind.superLike ? MatchSource.superLike : MatchSource.discover);
    }
    _n();
  }

  void rewind() {
    if (!canRewind) { say('الإرجاع لمشتركي Plus وأكثر'); _n(); return; }
    if (history.isEmpty) { say('لا يوجد إجراء للإرجاع'); _n(); return; }
    final r = history.removeLast();
    liked.remove(r.profile.id); passed.remove(r.profile.id); superLiked.remove(r.profile.id);
    matches.removeWhere((m) => m.profile.id == r.profile.id);
    if (r.kind != SwipeKind.nope && likesUsed > 0) likesUsed--;
    say('تم إرجاع ${r.profile.name}'); _n();
  }

  void activateBoost() {
    if (boostActive) { say('الـ Boost يعمل بالفعل'); _n(); return; }
    if (!spendCoins(60)) { say('تحتاج 60 عملة للـ Boost'); _n(); return; }
    boostUntil = DateTime.now().add(const Duration(minutes: 30));
    say('تم تفعيل Boost لمدة 30 دقيقة ⚡');
    _later(const Duration(minutes: 30), () { boostUntil = null; _n(); });
    _n();
  }

  void buyTier(DateTier t) {
    tier = t;
    say(t == DateTier.free ? 'تم إلغاء الاشتراك' : 'تم تفعيل ${t.label} (محاكاة شراء)');
    _n();
  }

  bool spendCoins(int amount) {
    if (amount <= 0 || coins < amount) return false;
    coins -= amount; _n(); return true;
  }

  void topUp(CoinPack p) {
    coins += p.coins;
    say('تم شحن ${p.coins} عملة (محاكاة شراء)'); _n();
  }

  // ---------------------------------------------------------------- matches
  DateMatch _createMatch(DateProfile p, MatchSource source) {
    final existing = matches.where((m) => m.profile.id == p.id);
    if (existing.isNotEmpty) return existing.first;
    final m = DateMatch(
        id: 'mt_${p.id}_${DateTime.now().millisecondsSinceEpoch}', profile: p, source: source);
    matches.insert(0, m);
    return m;
  }

  DateMatch createLiveMatch(DateProfile p) {
    final m = _createMatch(p, MatchSource.live);
    liked.add(p.id);
    say('تطابق جديد مع ${p.name} 🎉');
    _n();
    return m;
  }

  DateMatch? matchById(String id) {
    final f = matches.where((m) => m.id == id);
    return f.isEmpty ? null : f.first;
  }

  void markSeen(String id) { final m = matchById(id); if (m == null) return; m.unread = 0; _n(); }

  void sendMessage(String matchId, String text) {
    final m = matchById(matchId);
    if (m == null || text.trim().isEmpty) return;
    m.messages.add(DateMsg(
        id: 'me_${DateTime.now().microsecondsSinceEpoch}', text: text.trim(), mine: true));
    _n();
    _later(const Duration(milliseconds: 600), () { m.typing = true; _n(); });
    _later(Duration(milliseconds: 1600 + _rnd.nextInt(900)), () {
      m.typing = false;
      final lines = liveReplyLines[m.profile.id.hashCode.abs() % liveReplyLines.length];
      m.messages.add(DateMsg(
          id: 'th_${DateTime.now().microsecondsSinceEpoch}',
          text: lines[m.messages.length % lines.length], mine: false));
      for (final x in m.messages.where((x) => x.mine)) { x.seen = true; }
      _n();
    });
  }

  void sendGiftToMatch(String matchId, DateGift g) {
    final m = matchById(matchId);
    if (m == null) return;
    if (!spendCoins(g.cost)) { say('رصيدك لا يكفي لـ${g.name}'); _n(); return; }
    giftsSent++;
    m.messages.add(DateMsg(
        id: 'gf_${DateTime.now().microsecondsSinceEpoch}',
        text: 'أرسلت ${g.emoji} ${g.name}', mine: true, kind: MsgKind.gift));
    _later(const Duration(milliseconds: 1300), () {
      m.messages.add(DateMsg(
          id: 'gt_${DateTime.now().microsecondsSinceEpoch}',
          text: 'شكراً على ${g.name} ${g.emoji}!', mine: false));
      _n();
    });
    _n();
  }

  void archive(String matchId, bool v) {
    final m = matchById(matchId);
    if (m == null) return;
    m.archived = v; say(v ? 'تم أرشفة المحادثة' : 'تم إلغاء الأرشفة'); _n();
  }

  void unmatch(String matchId) {
    final m = matchById(matchId);
    if (m == null) return;
    matches.removeWhere((x) => x.id == matchId);
    liked.remove(m.profile.id); passed.add(m.profile.id);
    say('تم إلغاء التطابق مع ${m.profile.name}'); _n();
  }

  // ---------------------------------------------------------------- safety
  void block(String id) {
    final f = pool.where((x) => x.id == id);
    blocked.add(id);
    matches.removeWhere((m) => m.profile.id == id);
    say('تم حظر ${f.isEmpty ? 'المستخدم' : f.first.name}'); _n();
  }

  void unblock(String id) { blocked.remove(id); say('تم رفع الحظر'); _n(); }

  void report(String id, String reason) {
    final f = pool.where((x) => x.id == id);
    reports.add(DateReport(id, f.isEmpty ? id : f.first.name, reason));
    block(id);
    say('تم إرسال البلاغ — لن يظهر لك هذا الحساب'); _n();
  }

  void addContact(String name, String phone) {
    if (name.trim().isEmpty || phone.trim().isEmpty) { say('أدخل الاسم والهاتف'); _n(); return; }
    contacts = [...contacts, SafetyContact(name.trim(), phone.trim())];
    _n();
  }

  void removeContact(int i) {
    final l = [...contacts];
    if (i >= 0 && i < l.length) l.removeAt(i);
    contacts = l; _n();
  }

  void setSafety({bool? location, bool? panic}) {
    locationSharing = location ?? locationSharing;
    panicButton = panic ?? panicButton;
    _n();
  }

  // ---------------------------------------------------------------- profile
  void updateMe({String? name, int? age, String? bio, String? job, String? school,
      String? city, String? goal, DateGender? gender, List<String>? interests,
      Map<String, String>? prompts, List<String>? photos}) {
    me = me.copyWith(
        name: name, age: age, bio: bio, job: job, school: school, city: city,
        flag: city == null ? null : dateCities[city], goal: goal, gender: gender,
        interests: interests, prompts: prompts, photos: photos);
    _n();
  }

  void addPhoto(String glyph) {
    if (me.photos.length >= 6) { say('الحد الأقصى 6 صور'); _n(); return; }
    me = me.copyWith(photos: [...me.photos, glyph]); _n();
  }

  void removePhoto(int i) {
    final l = [...me.photos];
    if (l.length <= 1) { say('يجب أن تبقى صورة واحدة'); _n(); return; }
    l.removeAt(i); me = me.copyWith(photos: l); _n();
  }

  void reorderPhoto(int oldI, int newI) {
    final l = [...me.photos];
    if (oldI < 0 || oldI >= l.length) return;
    final g = l.removeAt(oldI);
    l.insert(newI > l.length ? l.length : newI, g);
    me = me.copyWith(photos: l); _n();
  }

  void setPrompt(String q, String a) {
    final map = Map<String, String>.from(me.prompts);
    if (a.trim().isEmpty) { map.remove(q); } else { map[q] = a.trim(); }
    me = me.copyWith(prompts: map); _n();
  }

  void startVerify() {
    verify = VerifyState.pending;
    say('تم إرسال صورة التحقق — المراجعة ثوانٍ'); _n();
    _later(const Duration(seconds: 3), () {
      verify = VerifyState.approved;
      me = me.copyWith(verified: true);
      say('تم توثيق حسابك ✅'); _n();
    });
  }

  void setPrefs(DatePrefs p) { prefs = p; _n(); }

  void setPassport(String? city) {
    if (city == null) {
      me = me.copyWith(city: 'الجزائر', flag: '🇩🇿', distanceKm: 0);
      prefs = prefs.copyWith(global: false);
      say('عدت إلى مدينتك الأصلية');
    } else {
      if (!canPassport) { say('Passport لمشتركي Plus وأكثر'); _n(); return; }
      me = me.copyWith(city: city, flag: dateCities[city]);
      say('أنت الآن في $city ✈️');
    }
    _n();
  }

  void setThemeMode(ThemeMode m) { themeMode = m; _n(); }

  // ---------------------------------------------------------------- extras
  void toggleSpot(String id) {
    if (spotLikes.contains(id)) { spotLikes.remove(id); } else { spotLikes.add(id); }
    _n();
  }

  void voteQuestion(String id, int option) { questionVotes[id] = option; say('تم تسجيل صوتك'); _n(); }

  void registerLive({required int seconds, required bool matched}) {
    liveSessions++;
    liveSeconds += seconds;
    if (matched) liveMatches++;
    if (seconds >= 20) { coins += 5; say('+5 عملة على المكالمة الطويلة 🪙'); }
    _n();
  }

  void _later(Duration d, VoidCallback fn) {
    _timers.add(Timer(d, () { if (!_disposed) fn(); }));
  }

  Map<String, dynamic> toJson() => {
        'me': me.toJson(), 'tier': tier.index, 'coins': coins, 'verify': verify.index,
        'liked': liked.toList(), 'passed': passed.toList(), 'blocked': blocked.toList(),
      };

  @override
  void dispose() {
    _disposed = true;
    for (final t in _timers) { t.cancel(); }
    _timers.clear();
    super.dispose();
  }
}
