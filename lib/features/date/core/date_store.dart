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
  final Map<String, int> _replyEpochs = {};
  final Map<String, int> _pendingReplyCounts = {};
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

  // Start empty: never ship fabricated emergency contacts or claim that
  // emergency actions are active before a real service is connected.
  List<SafetyContact> contacts = const [];
  bool locationSharing = false, panicButton = false;

  int coins = 240, likesUsed = 0, superUsed = 0, giftsSent = 0;
  int liveSessions = 0, liveSeconds = 0, liveMatches = 0;
  DateTime _day = DateTime.now();
  DateTime? boostUntil;
  final Set<String> spotLikes = {};
  final Map<String, int> questionVotes = {};

  String? _flash;
  String? takeFlash() { final f = _flash; _flash = null; return f; }
  void say(String m) => _flash = m;

  /// Publishes a user-facing message through the shared DateShell listener.
  void showMessage(String message) {
    say(message);
    _n();
  }

  void _n() { if (!_disposed) notifyListeners(); }

  void _rollDay() {
    final now = DateTime.now();
    if (now.year != _day.year || now.month != _day.month || now.day != _day.day) {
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
    // Ignore stale or repeated cards so rapid taps cannot spend quotas twice.
    if (p.id == me.id || blocked.contains(p.id) || liked.contains(p.id) ||
        passed.contains(p.id) || superLiked.contains(p.id)) return;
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
    for (final match in matches.where((m) => m.profile.id == r.profile.id)) {
      _invalidateReplies(match.id);
    }
    matches.removeWhere((m) => m.profile.id == r.profile.id);
    if (r.kind != SwipeKind.nope && likesUsed > 0) likesUsed--;
    if (r.kind == SwipeKind.superLike && superUsed > 0) superUsed--;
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
    // No payment provider is connected. Never grant a paid tier locally.
    showMessage('شراء ${t.label} غير متاح حتى ربط بوابة دفع آمنة.');
  }

  bool spendCoins(int amount) {
    if (amount <= 0 || coins < amount) return false;
    coins -= amount; _n(); return true;
  }

  void topUp(CoinPack p) {
    // No payment provider is connected. Do not mint coins from a UI tap.
    showMessage('شراء حزمة ${p.coins} عملة غير متاح حتى ربط بوابة دفع آمنة.');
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
    final cleanText = text.trim();
    if (m == null || cleanText.isEmpty) return;

    // Each message gets one local demo reply. A generation token invalidates
    // replies only when the match ends/gets blocked, not when another message
    // is sent, so rapid consecutive messages are not silently dropped.
    final epoch = _replyEpochs[matchId] ?? 0;
    _pendingReplyCounts[matchId] = (_pendingReplyCounts[matchId] ?? 0) + 1;
    m.messages.add(DateMsg(
        id: 'me_${DateTime.now().microsecondsSinceEpoch}',
        text: cleanText, mine: true));
    _n();

    _later(const Duration(milliseconds: 600), () {
      if ((_replyEpochs[matchId] ?? 0) != epoch || matchById(matchId) == null) return;
      m.typing = true;
      _n();
    });
    _later(Duration(milliseconds: 1600 + _rnd.nextInt(900)), () {
      if ((_replyEpochs[matchId] ?? 0) != epoch || matchById(matchId) == null) return;
      final lines = liveReplyLines[m.profile.id.hashCode.abs() % liveReplyLines.length];
      m.messages.add(DateMsg(
          id: 'th_${DateTime.now().microsecondsSinceEpoch}',
          text: lines[m.messages.length % lines.length], mine: false));
      for (final x in m.messages.where((x) => x.mine)) { x.seen = true; }
      final pending = math.max(0, (_pendingReplyCounts[matchId] ?? 1) - 1).toInt();
      if (pending == 0) {
        _pendingReplyCounts.remove(matchId);
        _replyEpochs.remove(matchId);
      } else {
        _pendingReplyCounts[matchId] = pending;
      }
      m.typing = pending > 0;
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
      if (matchById(matchId) == null) return;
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
    _invalidateReplies(matchId);
    matches.removeWhere((x) => x.id == matchId);
    liked.remove(m.profile.id); passed.add(m.profile.id);
    say('تم إلغاء التطابق مع ${m.profile.name}'); _n();
  }

  void _invalidateReplies(String matchId) {
    final hadPendingReplies = _pendingReplyCounts.remove(matchId) != null;
    final match = matchById(matchId);
    if (match != null) match.typing = false;

    if (!hadPendingReplies) {
      _replyEpochs.remove(matchId);
      return;
    }

    // Keep a short-lived tombstone so delayed callbacks can detect that this
    // conversation ended, then release it after the longest preview delay.
    final invalidatedEpoch = (_replyEpochs[matchId] ?? 0) + 1;
    _replyEpochs[matchId] = invalidatedEpoch;
    _later(const Duration(seconds: 3), () {
      if (_replyEpochs[matchId] == invalidatedEpoch) {
        _replyEpochs.remove(matchId);
      }
    });
  }

  // ---------------------------------------------------------------- safety
  void block(String id) {
    final f = pool.where((x) => x.id == id);
    blocked.add(id);
    liked.remove(id);
    passed.remove(id);
    superLiked.remove(id);
    for (final m in matches.where((m) => m.profile.id == id)) {
      _invalidateReplies(m.id);
    }
    matches.removeWhere((m) => m.profile.id == id);
    say('حُظر ${f.isEmpty ? 'الحساب' : f.first.name} محلياً خلال الجلسة الحالية'); _n();
  }

  void unblock(String id) { blocked.remove(id); say('تم رفع الحظر'); _n(); }

  void report(String id, String reason) {
    final f = pool.where((x) => x.id == id);
    reports.add(DateReport(id, f.isEmpty ? id : f.first.name, reason));
    blocked.add(id);
    liked.remove(id);
    passed.remove(id);
    superLiked.remove(id);
    for (final m in matches.where((m) => m.profile.id == id)) {
      _invalidateReplies(m.id);
    }
    matches.removeWhere((m) => m.profile.id == id);
    // This is in-memory only until a moderation endpoint is integrated.
    showMessage('سُجّل البلاغ في الجلسة الحالية وحُظر الحساب محلياً.');
  }

  bool addContact(String name, String phone) {
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    final digits = cleanPhone.replaceAll(RegExp(r'\D'), '');
    if (cleanName.isEmpty || digits.length < 7 || digits.length > 15) {
      showMessage('أدخل اسماً ورقم هاتف صحيحاً من 7 إلى 15 رقماً.');
      return false;
    }
    if (contacts.length >= 5) {
      showMessage('يمكن إضافة 5 جهات اتصال كحد أقصى.');
      return false;
    }
    if (contacts.any((c) => c.phone.replaceAll(RegExp(r'\D'), '') == digits)) {
      showMessage('جهة الاتصال موجودة بالفعل.');
      return false;
    }
    contacts = [...contacts, SafetyContact(cleanName, cleanPhone)];
    showMessage('أُضيفت جهة الاتصال إلى جلسة التطبيق الحالية.');
    return true;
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
    if (name != null && name.trim().isEmpty) {
      showMessage('لا يمكن حفظ اسم فارغ.');
      return;
    }
    if (age != null && (age < 18 || age > 100)) {
      showMessage('العمر يجب أن يكون بين 18 و100 سنة.');
      return;
    }
    me = me.copyWith(
        name: name, age: age, bio: bio, job: job, school: school, city: city,
        flag: city == null ? null : dateCities[city], goal: goal, gender: gender,
        interests: interests, prompts: prompts, photos: photos);
    _n();
  }

  void addPhoto(String glyph) {
    if (glyph.trim().isEmpty) { showMessage('اختر صورة صالحة.'); return; }
    if (me.photos.length >= 6) { say('الحد الأقصى 6 صور'); _n(); return; }
    me = me.copyWith(photos: [...me.photos, glyph]); _n();
  }

  void removePhoto(int i) {
    final l = [...me.photos];
    if (i < 0 || i >= l.length) return;
    if (l.length <= 1) { say('يجب أن تبقى صورة واحدة'); _n(); return; }
    l.removeAt(i); me = me.copyWith(photos: l); _n();
  }

  void reorderPhoto(int oldI, int newI) {
    final l = [...me.photos];
    if (oldI < 0 || oldI >= l.length) return;
    final g = l.removeAt(oldI);
    final target = newI.clamp(0, l.length).toInt();
    l.insert(target, g);
    me = me.copyWith(photos: l); _n();
  }

  void setPrompt(String q, String a) {
    final map = Map<String, String>.from(me.prompts);
    if (a.trim().isEmpty) { map.remove(q); } else { map[q] = a.trim(); }
    me = me.copyWith(prompts: map); _n();
  }

  void startVerify() {
    // Verification must never be granted without image capture, upload,
    // and server-side review. Keep the current state unchanged.
    showMessage('خدمة التوثيق غير متصلة؛ لم يتم إرسال صورة أو توثيق الحساب.');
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
      // Passport means a global discovery radius, not just a cosmetic city label.
      prefs = prefs.copyWith(global: true);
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

  /// Stores local preview counters only. No coins are granted for simulated calls.
  void registerLive({required int seconds, required bool matched}) {
    liveSessions++;
    liveSeconds += seconds;
    if (matched) liveMatches++;
    _n();
  }

  void _later(Duration d, VoidCallback fn) {
    late final Timer timer;
    timer = Timer(d, () {
      _timers.remove(timer);
      if (!_disposed) fn();
    });
    _timers.add(timer);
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
    _replyEpochs.clear();
    _pendingReplyCounts.clear();
    super.dispose();
  }
}
