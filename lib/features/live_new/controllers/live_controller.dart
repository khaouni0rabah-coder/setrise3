import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/live_repository.dart';
import '../models/live_models.dart';
import '../models/live_moderation_models.dart';
import '../services/live_session.dart';

final liveRepoProvider = Provider<LiveRepository>((_) => LocalLiveRepository());
final liveControllerProvider = StateNotifierProvider<LiveController, LiveState>(
    (ref) => LiveController(ref.read(liveRepoProvider), ref.read(liveSessionEngineProvider)));

class LiveState {
  final LiveMode mode; final LiveRole role; final LiveConnection conn; final PermissionState perm;
  final String title, category, hostName; final Set<String> tags;
  final int seatCount, layoutIndex;
  final List<LiveSeat> seats;
  final List<LiveUser> viewers, waiting, moderators, followed, muted, blocked;
  final List<ChatEvent> chat; final List<GiftSend> giftSends, giftQueue;
  final List<ModLogEntry> modLog; final List<ModReport> reports;
  final List<String> blockedWords; final Map<String, int> mutedUntil;
  final String? pinnedAnnouncement;
  final int wallet, giftSeq, chatSeq, elapsed, views, giftsRecv, newFollowers,
      reactionSeq, lastSentAtMs, modSeq;
  final String lastReaction; final bool hostMicOn, hostCamOn, toolsExpanded, ended;
  final PkState pk; final LiveSettings settings;

  const LiveState({
    this.mode = LiveMode.camera, this.role = LiveRole.host,
    this.conn = LiveConnection.idle, this.perm = PermissionState.unknown,
    this.title = '', this.category = 'دردشة', this.hostName = '', this.tags = const {},
    this.seatCount = 4,
    this.layoutIndex = 5, this.seats = const [], this.viewers = const [], this.waiting = const [],
    this.moderators = const [], this.followed = const [], this.muted = const [],
    this.blocked = const [], this.chat = const [], this.giftSends = const [],
    this.giftQueue = const [], this.modLog = const [], this.reports = const [],
    this.blockedWords = const [], this.mutedUntil = const {}, this.pinnedAnnouncement,
    this.wallet = 0, this.giftSeq = 0, this.chatSeq = 0, this.elapsed = 0, this.views = 0,
    this.giftsRecv = 0, this.newFollowers = 0, this.reactionSeq = 0, this.lastSentAtMs = 0,
    this.modSeq = 0, this.lastReaction = '', this.hostMicOn = true, this.hostCamOn = true,
    this.toolsExpanded = true, this.ended = false, this.pk = const PkState(),
    this.settings = const LiveSettings(),
  });

  LivePermissions get permissions => LivePermissions.forRole(role);
  int get openReports => reports.where((r) => r.status == ReportStatus.open).length;
  String get displayHostName => hostName.isEmpty ? 'المضيف' : hostName;

  LiveState copyWith({
    LiveMode? mode, LiveRole? role, LiveConnection? conn, PermissionState? perm,
    String? title, String? category, String? hostName, Set<String>? tags,
    int? seatCount, int? layoutIndex,
    List<LiveSeat>? seats, List<LiveUser>? viewers, List<LiveUser>? waiting,
    List<LiveUser>? moderators, List<LiveUser>? followed, List<LiveUser>? muted,
    List<LiveUser>? blocked, List<ChatEvent>? chat, List<GiftSend>? giftSends,
    List<GiftSend>? giftQueue, List<ModLogEntry>? modLog, List<ModReport>? reports,
    List<String>? blockedWords, Map<String, int>? mutedUntil, String? pinnedAnnouncement,
    bool clearPin = false, int? wallet, int? giftSeq, int? chatSeq, int? elapsed, int? views,
    int? giftsRecv, int? newFollowers, int? reactionSeq, int? lastSentAtMs, int? modSeq,
    String? lastReaction, bool? hostMicOn, bool? hostCamOn, bool? toolsExpanded, bool? ended,
    PkState? pk, LiveSettings? settings,
  }) => LiveState(
    mode: mode ?? this.mode, role: role ?? this.role, conn: conn ?? this.conn,
    perm: perm ?? this.perm, title: title ?? this.title, category: category ?? this.category,
    hostName: hostName ?? this.hostName, tags: tags ?? this.tags, seatCount: seatCount ?? this.seatCount,
    layoutIndex: layoutIndex ?? this.layoutIndex, seats: seats ?? this.seats,
    viewers: viewers ?? this.viewers, waiting: waiting ?? this.waiting,
    moderators: moderators ?? this.moderators, followed: followed ?? this.followed,
    muted: muted ?? this.muted, blocked: blocked ?? this.blocked, chat: chat ?? this.chat,
    giftSends: giftSends ?? this.giftSends, giftQueue: giftQueue ?? this.giftQueue,
    modLog: modLog ?? this.modLog, reports: reports ?? this.reports,
    blockedWords: blockedWords ?? this.blockedWords, mutedUntil: mutedUntil ?? this.mutedUntil,
    pinnedAnnouncement: clearPin ? null : (pinnedAnnouncement ?? this.pinnedAnnouncement),
    wallet: wallet ?? this.wallet, giftSeq: giftSeq ?? this.giftSeq,
    chatSeq: chatSeq ?? this.chatSeq, elapsed: elapsed ?? this.elapsed,
    views: views ?? this.views, giftsRecv: giftsRecv ?? this.giftsRecv,
    newFollowers: newFollowers ?? this.newFollowers, reactionSeq: reactionSeq ?? this.reactionSeq,
    lastSentAtMs: lastSentAtMs ?? this.lastSentAtMs, modSeq: modSeq ?? this.modSeq,
    lastReaction: lastReaction ?? this.lastReaction, hostMicOn: hostMicOn ?? this.hostMicOn,
    hostCamOn: hostCamOn ?? this.hostCamOn, toolsExpanded: toolsExpanded ?? this.toolsExpanded,
    ended: ended ?? this.ended, pk: pk ?? this.pk, settings: settings ?? this.settings,
  );
}

class LiveController extends StateNotifier<LiveState> {
  final LiveRepository repo; final LiveSessionEngine engine; Timer? _tick;
  LiveController(this.repo, this.engine) : super(LiveState(wallet: repo.initialWallet()));

  // ————— إعداد الردهة —————
  void setMode(LiveMode m) => state = state.copyWith(mode: m);
  void setTitle(String t) => state = state.copyWith(title: t);
  void setCategory(String c) => state = state.copyWith(category: c);
  void toggleTag(String t) { final s = {...state.tags}; s.contains(t) ? s.remove(t) : s.add(t); state = state.copyWith(tags: s); }
  void setSeatCount(int n) => state = state.copyWith(seatCount: n);
  void setLayout(int i) => state = state.copyWith(layoutIndex: i);
  void toggleTools() => state = state.copyWith(toolsExpanded: !state.toolsExpanded);
  void setSetting(LiveSettings s) => state = state.copyWith(settings: s);
  void toggleHostMic() => state = state.copyWith(hostMicOn: !state.hostMicOn);
  void toggleHostCam() => state = state.copyWith(hostCamOn: !state.hostCamOn);
  void flipCamera() => state = state.copyWith(settings: state.settings.copy(flip: !state.settings.flip));
  void toggleFillLight() => state = state.copyWith(settings: state.settings.copy(fillLight: !state.settings.fillLight));
  int get _guestSeats => state.mode == LiveMode.audio ? 8 : state.seatCount - 1;

  // ————— الأذونات والاتصال —————
  Future<void> requestPermissions() async {
    state = state.copyWith(conn: LiveConnection.initializing);
    final p = await engine.requestPermissions();
    if (!mounted) return;
    state = state.copyWith(perm: p,
        conn: p == PermissionState.granted ? LiveConnection.idle : LiveConnection.permissionDenied);
  }
  void simulatePermissionDeny() => state = state.copyWith(
      perm: PermissionState.denied, conn: LiveConnection.permissionDenied);
  Future<void> connect() async {
    state = state.copyWith(conn: LiveConnection.connecting);
    await engine.connect();
    if (!mounted) return;
    state = state.copyWith(conn: LiveConnection.connected);
  }

  List<LiveUser> _seedViewers() => [...repo.seedViewers(), const LiveUser('me', 'أنت (مشاهد)', 40)];

  void startLive() {
    final v = _seedViewers();
    state = state.copyWith(
      role: LiveRole.host, hostName: 'أنت (المضيف)', hostMicOn: true, hostCamOn: true,
      conn: LiveConnection.connected,
      ended: false, seats: List.generate(_guestSeats, (i) => LiveSeat(i + 1)),
      viewers: v, views: v.length, elapsed: 0, giftsRecv: 0, newFollowers: 0,
      chat: [const ChatEvent(0, ChatKind.system, 'sys', 'النظام',
          'البث محلي المعاينة — اربط مزود RTC للبث الحقيقي.')]);
    _startTick();
  }

  void joinAsViewer({required String hostName, required String title,
      required int viewers, LiveMode mode = LiveMode.camera}) {
    final v = _seedViewers();
    state = state.copyWith(role: LiveRole.viewer, mode: mode, title: title,
      hostName: hostName, conn: LiveConnection.connected, ended: false,
      seats: List.generate(mode == LiveMode.audio ? 8 : 3, (i) => LiveSeat(i + 1)),
      viewers: v, views: viewers, elapsed: 0,
      chat: [const ChatEvent(0, ChatKind.system, 'sys', 'النظام', 'انضممت كمشاهد — معاينة محلية.')]);
    _startTick();
  }

  /// دخول بشاشة المشرف (معاينة محلية للدور؛ التعيين الحقيقي يأتي من المضيف/الخدمة).
  void joinAsModerator({required String hostName, required int viewers}) {
    final v = _seedViewers();
    state = state.copyWith(role: LiveRole.moderator, hostName: hostName, title: '',
      conn: LiveConnection.connected, ended: false, viewers: v, views: viewers,
      seats: List.generate(3, (i) => LiveSeat(i + 1)),
      chat: [const ChatEvent(0, ChatKind.system, 'sys', 'النظام',
          'أنت مشرف — صلاحيات الإشراف فقط، بلا إنهاء البث.')]);
    _startTick();
  }

  void switchRolePreview(LiveRole r) => state = state.copyWith(role: r);

  void _startTick() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      var pk = state.pk;
      if (pk.active) {
        final r = pk.remainSec - 1;
        pk = r <= 0 ? pk.copy(active: false, remainSec: 0) : pk.copy(remainSec: r);
        if (r <= 0) _push(ChatKind.system, 'sys', 'النظام',
            'انتهى التحدي: ${pk.myScore} مقابل ${pk.opScore}.');
      }
      final expired = state.mutedUntil.entries
          .where((e) => e.value > 0 && now >= e.value).map((e) => e.key).toList();
      if (expired.isEmpty) {
        state = state.copyWith(elapsed: state.elapsed + 1, pk: pk);
        return;
      }
      final m = {...state.mutedUntil};
      for (final id in expired) { m.remove(id); }
      final names = state.muted.where((u) => expired.contains(u.id)).map((u) => u.name).toList();
      state = state.copyWith(
        elapsed: state.elapsed + 1, pk: pk, mutedUntil: m,
        muted: state.muted.where((u) => !expired.contains(u.id)).toList());
      for (final n in names) { _push(ChatKind.system, 'sys', 'النظام', 'انتهى كتم $n.'); }
    });
  }

  void endLive() {
    if (!state.permissions.endBroadcast) return;
    _tick?.cancel();
    state = state.copyWith(conn: LiveConnection.ended, ended: true,
        pk: state.pk.copy(active: false));
  }

  /// مغادرة الغرفة (مشاهد/مشرف/مضيف): توقف المؤقت وتصفّر الجلسة
  /// دون المساس بالمحفظة أو الإعدادات. آمنة عند التكرار (idempotent).
  void leaveRoom() {
    _tick?.cancel();
    _tick = null;
    state = state.copyWith(conn: LiveConnection.idle, ended: false,
        chat: const [], seats: const [], waiting: const [], giftQueue: const [],
        pk: state.pk.copy(active: false));
  }

  // ————— الدردشة —————
  void _push(ChatKind k, String uid, String name, String text,
      {String? giftId, ChatStatus status = ChatStatus.sent}) {
    final id = state.chatSeq + 1;
    final list = [...state.chat, ChatEvent(id, k, uid, name, text, giftId: giftId, status: status)];
    state = state.copyWith(chatSeq: id,
        chat: list.length > 200 ? list.sublist(list.length - 200) : list);
  }
  void _setChatStatus(int id, ChatStatus s) =>
      state = state.copyWith(chat: state.chat.map((e) => e.id == id ? e.withStatus(s) : e).toList());

  LiveUser _me() => switch (state.role) {
    LiveRole.host => const LiveUser('host', 'أنت (المضيف)', 210),
    LiveRole.moderator => const LiveUser('mod', 'أنت (مشرف)', 160),
    LiveRole.viewer => const LiveUser('me', 'أنت (مشاهد)', 40),
  };

  bool get canChat {
    final id = _me().id;
    if (state.blocked.any((u) => u.id == id)) return false;
    final until = state.mutedUntil[id];
    if (until != null && (until == 0 || DateTime.now().millisecondsSinceEpoch < until)) return false;
    return true;
  }

  String? _blockedHit(String text) {
    final t = text.toLowerCase();
    for (final w in state.blockedWords) {
      if (w.trim().isNotEmpty && t.contains(w.toLowerCase())) return w;
    }
    return null;
  }

  Future<ChatSendResult> sendChat(String text) async {
    final me = _me();
    if (!canChat) {
      _push(ChatKind.mod, me.id, me.name, 'أنت مكتوم أو محظور.', status: ChatStatus.blocked);
      return ChatSendResult.mutedOrBlocked;
    }
    if (_blockedHit(text) != null) {
      _push(ChatKind.mod, 'sys', 'النظام', 'حُجبت رسالة لمخالفتها الكلمات المحظورة.',
          status: ChatStatus.blocked);
      return ChatSendResult.blockedWord;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (state.settings.slowMode && now - state.lastSentAtMs < 3000) return ChatSendResult.rateLimited;
    final id = state.chatSeq + 1;
    final list = [...state.chat,
      ChatEvent(id, ChatKind.message, me.id, me.name, text, status: ChatStatus.sending)];
    state = state.copyWith(chatSeq: id, lastSentAtMs: now,
        chat: list.length > 200 ? list.sublist(list.length - 200) : list);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return ChatSendResult.mutedOrBlocked;
    _setChatStatus(id, ChatStatus.sent);
    return ChatSendResult.sent;
  }

  Future<void> retryChat(int id) async {
    _setChatStatus(id, ChatStatus.sending);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    _setChatStatus(id, canChat ? ChatStatus.sent : ChatStatus.failed);
  }

  bool deleteMessage(int id) {
    if (!state.permissions.deleteMessages) return false;
    final e = state.chat.firstWhere((x) => x.id == id, orElse: () => const ChatEvent(-1, ChatKind.system, '', '', ''));
    if (e.id < 0) return false;
    state = state.copyWith(chat: state.chat.where((x) => x.id != id).toList());
    _log(ModActionKind.deleteMessage, e.name);
    return true;
  }

  // ————— الإشراف —————
  void _log(ModActionKind k, String target, {String? reason}) {
    final id = state.modSeq + 1;
    final entry = ModLogEntry(id, k, _me().name, target,
        DateTime.now().millisecondsSinceEpoch, reason: reason);
    final list = [...state.modLog, entry];
    state = state.copyWith(modSeq: id,
        modLog: list.length > 120 ? list.sublist(list.length - 120) : list);
  }

  bool muteUser(LiveUser u, {int seconds = 0}) {
    if (!state.permissions.mute) return false;
    final until = seconds <= 0 ? 0 : DateTime.now().millisecondsSinceEpoch + seconds * 1000;
    state = state.copyWith(
      mutedUntil: {...state.mutedUntil, u.id: until},
      muted: state.muted.any((m) => m.id == u.id) ? state.muted : [...state.muted, u]);
    _log(ModActionKind.mute, u.name, reason: seconds <= 0 ? 'دائم' : '$seconds ثانية');
    _push(ChatKind.mod, 'sys', 'النظام',
        seconds <= 0 ? 'كُتم ${u.name}.' : 'كُتم ${u.name} لمدة $seconds ثانية.');
    return true;
  }

  bool unmuteUser(LiveUser u) {
    if (!state.permissions.mute) return false;
    final m = {...state.mutedUntil}..remove(u.id);
    state = state.copyWith(mutedUntil: m, muted: state.muted.where((x) => x.id != u.id).toList());
    _log(ModActionKind.unmute, u.name);
    return true;
  }

  bool kickUser(LiveUser u, {String? reason}) {
    if (!state.permissions.kick) return false;
    state = state.copyWith(
      viewers: state.viewers.where((v) => v.id != u.id).toList(),
      waiting: state.waiting.where((v) => v.id != u.id).toList(),
      seats: state.seats.map((s) => s.user?.id == u.id ? LiveSeat(s.index) : s).toList(),
      views: state.views - 1 < 0 ? 0 : state.views - 1);
    _log(ModActionKind.kick, u.name, reason: reason);
    _push(ChatKind.mod, 'sys', 'النظام', 'طُرد ${u.name}.');
    return true;
  }

  bool blockUser(LiveUser u) {
    if (!state.permissions.block) return false;
    if (state.blocked.any((b) => b.id == u.id)) return false;
    state = state.copyWith(blocked: [...state.blocked, u]);
    _log(ModActionKind.block, u.name);
    _push(ChatKind.mod, 'sys', 'النظام', 'حُظر ${u.name}.');
    return true;
  }

  bool unblockUser(LiveUser u) {
    if (!state.permissions.block) return false;
    state = state.copyWith(blocked: state.blocked.where((b) => b.id != u.id).toList());
    _log(ModActionKind.unblock, u.name);
    return true;
  }

  bool assignModerator(LiveUser u) {
    if (!state.permissions.assignModerators) return false;
    if (state.moderators.any((m) => m.id == u.id)) return false;
    state = state.copyWith(moderators: [...state.moderators, u]);
    _log(ModActionKind.assignMod, u.name);
    _push(ChatKind.mod, 'sys', 'النظام', 'أصبح ${u.name} مشرفاً.');
    return true;
  }

  bool revokeModerator(LiveUser u) {
    if (!state.permissions.assignModerators) return false;
    state = state.copyWith(moderators: state.moderators.where((m) => m.id != u.id).toList());
    _log(ModActionKind.revokeMod, u.name);
    return true;
  }

  bool setSlowMode(bool v) {
    if (!state.permissions.slowMode) return false;
    state = state.copyWith(settings: state.settings.copy(slowMode: v));
    _log(ModActionKind.slowMode, v ? 'تشغيل' : 'إيقاف');
    return true;
  }

  bool addBlockedWord(String w) {
    if (!state.permissions.blockedWords) return false;
    final t = w.trim();
    if (t.isEmpty || state.blockedWords.contains(t)) return false;
    state = state.copyWith(blockedWords: [...state.blockedWords, t]);
    _log(ModActionKind.blockedWords, t);
    return true;
  }

  bool removeBlockedWord(String w) {
    if (!state.permissions.blockedWords) return false;
    state = state.copyWith(blockedWords: state.blockedWords.where((x) => x != w).toList());
    _log(ModActionKind.blockedWords, 'إزالة: $w');
    return true;
  }

  bool pinAnnouncement(String text) {
    if (!state.permissions.pin) return false;
    final t = text.trim();
    if (t.isEmpty) return false;
    state = state.copyWith(pinnedAnnouncement: t);
    _log(ModActionKind.pin, t);
    _push(ChatKind.system, 'sys', 'النظام', 'إعلان مثبّت: $t');
    return true;
  }

  bool clearPin() {
    if (!state.permissions.pin) return false;
    state = state.copyWith(clearPin: true);
    return true;
  }

  void reportUser(LiveUser u, {String reason = 'مخالفة محتوى'}) {
    final id = 'r-${state.modSeq + 1}';
    final r = ModReport(id: id, reporterName: _me().name, targetId: u.id,
        targetName: u.name, reason: reason, atMs: DateTime.now().millisecondsSinceEpoch);
    state = state.copyWith(reports: [...state.reports, r]);
    _log(ModActionKind.report, u.name, reason: reason);
  }

  bool resolveReport(String id) {
    if (!state.permissions.viewReports) return false;
    state = state.copyWith(reports: state.reports
        .map((r) => r.id == id ? r.withStatus(ReportStatus.resolved) : r).toList());
    return true;
  }

  bool dismissReport(String id) {
    if (!state.permissions.viewReports) return false;
    state = state.copyWith(reports: state.reports
        .map((r) => r.id == id ? r.withStatus(ReportStatus.dismissed) : r).toList());
    return true;
  }

  // ————— المقاعد —————
  void requestJoin() {
    final me = _me();
    if (state.waiting.any((u) => u.id == me.id)) return;
    state = state.copyWith(waiting: [...state.waiting, me]);
    _push(ChatKind.join, me.id, me.name, 'طلب الانضمام إلى مقعد.');
  }

  void acceptWaiting(LiveUser u) {
    if (!state.permissions.manageSeats) return;
    final idx = state.seats.indexWhere((s) => s.status == SeatStatus.empty);
    if (idx < 0) return;
    final seats = [...state.seats];
    seats[idx] = seats[idx].copy(user: u, status: SeatStatus.occupied);
    state = state.copyWith(seats: seats, waiting: state.waiting.where((w) => w.id != u.id).toList());
    _push(ChatKind.join, u.id, u.name, 'انضم إلى المقعد ${seats[idx].index}.');
  }

  void rejectWaiting(LiveUser u) {
    if (!state.permissions.manageSeats) return;
    state = state.copyWith(waiting: state.waiting.where((w) => w.id != u.id).toList());
  }

  void inviteViewerToSeat(LiveUser u) {
    if (!state.permissions.manageSeats) return;
    final idx = state.seats.indexWhere((s) => s.status == SeatStatus.empty);
    if (idx < 0) return;
    final seats = [...state.seats];
    seats[idx] = seats[idx].copy(user: u, status: SeatStatus.occupied);
    state = state.copyWith(seats: seats,
        viewers: state.viewers.where((v) => v.id != u.id).toList());
    _push(ChatKind.join, u.id, u.name, 'دُعي إلى المقعد ${seats[idx].index}.');
  }

  void removeSeat(int index) {
    if (!state.permissions.manageSeats) return;
    final seats = [...state.seats];
    final i = seats.indexWhere((s) => s.index == index);
    if (i < 0) return;
    final u = seats[i].user;
    seats[i] = LiveSeat(index);
    state = state.copyWith(seats: seats);
    if (u != null) { _log(ModActionKind.removeSeat, u.name);
      _push(ChatKind.mod, 'sys', 'النظام', 'أُزيل ${u.name} من المقعد.'); }
  }

  void toggleSeatMute(int index) {
    if (!state.permissions.manageSeats) return;
    final seats = [...state.seats];
    final i = seats.indexWhere((s) => s.index == index);
    if (i < 0 || seats[i].user == null) return;
    seats[i] = seats[i].copy(
        status: seats[i].status == SeatStatus.muted ? SeatStatus.occupied : SeatStatus.muted);
    state = state.copyWith(seats: seats);
    _log(ModActionKind.seatMute, seats[i].user!.name);
  }

  // ————— الهدايا والتفاعل —————
  void followHost() {
    if (state.followed.any((f) => f.id == 'host')) return;
    state = state.copyWith(
        followed: [...state.followed, LiveUser('host', state.displayHostName, 210)],
        newFollowers: state.newFollowers + 1);
  }

  Future<bool> sendGift(Gift g) async {
    if (state.wallet < g.cost) return false;
    final id = state.giftSeq + 1;
    final send = GiftSend(id, g, GiftSendStatus.pending);
    state = state.copyWith(giftSeq: id, giftSends: [...state.giftSends, send],
        wallet: state.wallet - g.cost);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted) return false;
    final ack = send.copy(status: GiftSendStatus.acknowledged);
    final queue = [...state.giftQueue, ack];
    state = state.copyWith(
      giftSends: state.giftSends.map((s) => s.id == id ? ack : s).toList(),
      giftQueue: queue.length > 3 ? queue.sublist(queue.length - 3) : queue,
      giftsRecv: state.giftsRecv + 1);
    _push(ChatKind.gift, _me().id, _me().name, 'أرسل ${g.name}', giftId: g.id);
    if (state.pk.active) {
      state = state.copyWith(pk: state.pk.copy(myScore: state.pk.myScore + g.cost));
    }
    return true;
  }

  Future<void> retryGift(int id) async {
    final s = state.giftSends.firstWhere((e) => e.id == id);
    state = state.copyWith(giftSends: state.giftSends
        .map((e) => e.id == id ? e.copy(status: GiftSendStatus.pending, attempts: e.attempts + 1) : e).toList());
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    final ack = s.copy(status: GiftSendStatus.acknowledged);
    state = state.copyWith(
      giftSends: state.giftSends.map((e) => e.id == id ? ack : e).toList(),
      giftQueue: [...state.giftQueue, ack], giftsRecv: state.giftsRecv + 1);
  }

  void dismissGiftAnimation(int id) =>
      state = state.copyWith(giftQueue: state.giftQueue.where((e) => e.id != id).toList());

  void sendReaction(String emoji) {
    state = state.copyWith(reactionSeq: state.reactionSeq + 1, lastReaction: emoji);
    _push(ChatKind.message, _me().id, _me().name, emoji);
  }

  void startPk(PkMode mode, LiveUser op, int minutes) {
    if (!state.permissions.startPk) return;
    state = state.copyWith(pk: PkState(active: true, mode: mode, opponent: op,
        totalSec: minutes * 60, remainSec: minutes * 60));
    _push(ChatKind.system, 'sys', 'النظام', 'بدأ التحدي ضد ${op.name}.');
  }

  void endPk() {
    if (!state.permissions.startPk) return;
    state = state.copyWith(pk: state.pk.copy(active: false));
  }

  @override
  void dispose() { _tick?.cancel(); super.dispose(); }
}
