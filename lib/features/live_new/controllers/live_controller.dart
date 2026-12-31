import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/live_repository.dart';
import '../models/live_models.dart';

final liveRepoProvider = Provider<LiveRepository>((_) => LocalLiveRepository());
final liveControllerProvider =
    StateNotifierProvider<LiveController, LiveState>((ref) =>
        LiveController(ref.read(liveRepoProvider)));

class LiveState {
  final LiveMode mode;
  final LiveRole role;
  final LiveConnection conn;
  final String title, category;
  final Set<String> tags;
  final int seatCount, layoutIndex;
  final List<LiveSeat> seats;
  final List<LiveUser> viewers, waiting, moderators, followed, muted, blocked;
  final List<ChatEvent> chat;
  final int wallet, giftSeq, chatSeq, lastGiftId, elapsed, views, giftsRecv,
      newFollowers, reactionSeq;
  final String lastReaction;
  final bool hostMicOn, hostCamOn;
  final PkState pk;
  final LiveSettings settings;
  final bool toolsExpanded, ended;
  const LiveState({
    this.mode = LiveMode.camera, this.role = LiveRole.host, this.conn = LiveConnection.idle,
    this.title = '', this.category = 'دردشة', this.tags = const {},
    this.seatCount = 4, this.layoutIndex = 5, this.seats = const [],
    this.viewers = const [], this.waiting = const [], this.moderators = const [],
    this.followed = const [], this.muted = const [], this.blocked = const [],
    this.chat = const [], this.wallet = 0, this.giftSeq = 0, this.chatSeq = 0,
    this.lastGiftId = 0, this.elapsed = 0, this.views = 0, this.giftsRecv = 0,
    this.newFollowers = 0, this.reactionSeq = 0, this.lastReaction = '',
    this.hostMicOn = true, this.hostCamOn = true,
    this.pk = const PkState(), this.settings = const LiveSettings(),
    this.toolsExpanded = true, this.ended = false,
  });
  LiveState copyWith({
    LiveMode? mode, LiveRole? role, LiveConnection? conn, String? title,
    String? category, Set<String>? tags, int? seatCount, int? layoutIndex,
    List<LiveSeat>? seats, List<LiveUser>? viewers, List<LiveUser>? waiting,
    List<LiveUser>? moderators, List<LiveUser>? followed, List<LiveUser>? muted,
    List<LiveUser>? blocked, List<ChatEvent>? chat, int? wallet, int? giftSeq,
    int? chatSeq, int? lastGiftId, int? elapsed, int? views, int? giftsRecv,
    int? newFollowers, int? reactionSeq, String? lastReaction,
    bool? hostMicOn, bool? hostCamOn, PkState? pk, LiveSettings? settings,
    bool? toolsExpanded, bool? ended,
  }) => LiveState(
    mode: mode ?? this.mode, role: role ?? this.role, conn: conn ?? this.conn,
    title: title ?? this.title, category: category ?? this.category,
    tags: tags ?? this.tags, seatCount: seatCount ?? this.seatCount,
    layoutIndex: layoutIndex ?? this.layoutIndex, seats: seats ?? this.seats,
    viewers: viewers ?? this.viewers, waiting: waiting ?? this.waiting,
    moderators: moderators ?? this.moderators, followed: followed ?? this.followed,
    muted: muted ?? this.muted, blocked: blocked ?? this.blocked,
    chat: chat ?? this.chat, wallet: wallet ?? this.wallet,
    giftSeq: giftSeq ?? this.giftSeq, chatSeq: chatSeq ?? this.chatSeq,
    lastGiftId: lastGiftId ?? this.lastGiftId, elapsed: elapsed ?? this.elapsed,
    views: views ?? this.views, giftsRecv: giftsRecv ?? this.giftsRecv,
    newFollowers: newFollowers ?? this.newFollowers,
    reactionSeq: reactionSeq ?? this.reactionSeq, lastReaction: lastReaction ?? this.lastReaction,
    hostMicOn: hostMicOn ?? this.hostMicOn, hostCamOn: hostCamOn ?? this.hostCamOn,
    pk: pk ?? this.pk, settings: settings ?? this.settings,
    toolsExpanded: toolsExpanded ?? this.toolsExpanded, ended: ended ?? this.ended,
  );
}

class LiveController extends StateNotifier<LiveState> {
  final LiveRepository repo;
  Timer? _tick;
  LiveController(this.repo) : super(LiveState(wallet: repo.initialWallet()));

  void setMode(LiveMode m) => state = state.copyWith(mode: m);
  void setTitle(String t) => state = state.copyWith(title: t);
  void setCategory(String c) => state = state.copyWith(category: c);
  void toggleTag(String t) {
    final s = {...state.tags};
    s.contains(t) ? s.remove(t) : s.add(t);
    state = state.copyWith(tags: s);
  }
  void setSeatCount(int n) => state = state.copyWith(seatCount: n);
  void setLayout(int i) => state = state.copyWith(layoutIndex: i);
  void toggleTools() => state = state.copyWith(toolsExpanded: !state.toolsExpanded);
  void setSetting(LiveSettings s) => state = state.copyWith(settings: s);
  void switchRolePreview(LiveRole r) => state = state.copyWith(role: r);
  void toggleHostMic() => state = state.copyWith(hostMicOn: !state.hostMicOn);
  void toggleHostCam() => state = state.copyWith(hostCamOn: !state.hostCamOn);

  int get _guestSeats => state.mode == LiveMode.audio ? 8 : state.seatCount - 1;

  void startLive() {
    final seats = List.generate(_guestSeats, (i) => LiveSeat(i + 1));
    final viewers = repo.seedViewers();
    state = state.copyWith(
      role: LiveRole.host, hostMicOn: true, hostCamOn: true,
      conn: LiveConnection.local, ended: false, seats: seats, viewers: viewers,
      views: viewers.length, elapsed: 0, giftsRecv: 0, newFollowers: 0,
      chat: [const ChatEvent(0, ChatKind.system, 'sys', 'النظام',
          'البث محلي المعاينة — اربط مزود RTC للبث الحقيقي.')],
    );
    _startTick();
  }

  void joinAsViewer({required String hostName, required String title,
      required int viewers, LiveMode mode = LiveMode.camera}) {
    _tick?.cancel();
    state = state.copyWith(
      role: LiveRole.viewer, mode: mode, title: title,
      conn: LiveConnection.local, ended: false,
      seats: List.generate(mode == LiveMode.audio ? 8 : 3, (i) => LiveSeat(i + 1)),
      viewers: repo.seedViewers(), views: viewers, elapsed: 0,
      chat: [const ChatEvent(0, ChatKind.system, 'sys', 'النظام',
          'انضممت كمشاهد — معاينة محلية.')],
    );
    _startTick();
  }

  void _startTick() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      var pk = state.pk;
      if (pk.active) {
        final r = pk.remainSec - 1;
        pk = r <= 0 ? pk.copy(active: false, remainSec: 0) : pk.copy(remainSec: r);
        if (r <= 0) {
          _push(ChatKind.system, 'sys', 'النظام',
              'انتهى التحدي: ${pk.myScore} مقابل ${pk.opScore}.');
        }
      }
      state = state.copyWith(elapsed: state.elapsed + 1, pk: pk);
    });
  }

  void endLive() {
    _tick?.cancel();
    state = state.copyWith(conn: LiveConnection.ended, ended: true,
        pk: state.pk.copy(active: false));
  }

  void _push(ChatKind k, String uid, String name, String text, {String? giftId}) {
    final id = state.chatSeq + 1;
    final list = [...state.chat, ChatEvent(id, k, uid, name, text, giftId: giftId)];
    state = state.copyWith(chatSeq: id,
        chat: list.length > 200 ? list.sublist(list.length - 200) : list);
  }

  LiveUser _me() => state.role == LiveRole.host
      ? const LiveUser('host', 'أنت (المضيف)', 210)
      : state.role == LiveRole.moderator
          ? const LiveUser('mod', 'أنت (مشرف)', 160)
          : const LiveUser('me', 'أنت (مشاهد)', 40);

  bool sendChat(String text) {
    final me = _me();
    if (state.muted.any((u) => u.id == me.id)) return false;
    if (state.blocked.any((u) => u.id == me.id)) return false;
    _push(ChatKind.message, me.id, me.name, text);
    return true;
  }

  void requestJoin() {
    final me = _me();
    if (!state.waiting.any((u) => u.id == me.id)) {
      state = state.copyWith(waiting: [...state.waiting, me]);
      _push(ChatKind.join, me.id, me.name, 'طلب الانضمام إلى مقعد.');
    }
  }

  void acceptWaiting(LiveUser u) {
    final idx = state.seats.indexWhere((s) => s.status == SeatStatus.empty);
    if (idx < 0) return;
    final seats = [...state.seats];
    seats[idx] = seats[idx].copy(user: u, status: SeatStatus.occupied);
    state = state.copyWith(seats: seats,
        waiting: state.waiting.where((w) => w.id != u.id).toList());
    _push(ChatKind.join, u.id, u.name, 'انضم إلى المقعد ${seats[idx].index}.');
  }

  void rejectWaiting(LiveUser u) =>
      state = state.copyWith(waiting: state.waiting.where((w) => w.id != u.id).toList());

  void removeSeat(int index) {
    final seats = [...state.seats];
    final i = seats.indexWhere((s) => s.index == index);
    if (i < 0) return;
    final u = seats[i].user;
    seats[i] = LiveSeat(index);
    state = state.copyWith(seats: seats);
    if (u != null) _push(ChatKind.mod, 'host', 'النظام', 'أُزيل ${u.name} من المقعد.');
  }

  void toggleSeatMute(int index) {
    final seats = [...state.seats];
    final i = seats.indexWhere((s) => s.index == index);
    if (i < 0 || seats[i].user == null) return;
    seats[i] = seats[i].copy(
        status: seats[i].status == SeatStatus.muted ? SeatStatus.occupied : SeatStatus.muted);
    state = state.copyWith(seats: seats);
  }

  void assignModerator(LiveUser u) {
    if (!state.moderators.any((m) => m.id == u.id)) {
      state = state.copyWith(moderators: [...state.moderators, u]);
      _push(ChatKind.mod, 'host', 'النظام', 'أصبح ${u.name} مشرفاً.');
    }
  }

  void muteUser(LiveUser u) {
    if (!state.muted.any((m) => m.id == u.id)) {
      state = state.copyWith(muted: [...state.muted, u]);
      _push(ChatKind.mod, 'host', 'النظام', 'كُتم ${u.name}.');
    }
  }

  void kickUser(LiveUser u) {
    state = state.copyWith(
      viewers: state.viewers.where((v) => v.id != u.id).toList(),
      waiting: state.waiting.where((v) => v.id != u.id).toList(),
      seats: state.seats.map((s) => s.user?.id == u.id ? LiveSeat(s.index) : s).toList(),
      views: state.views - 1 < 0 ? 0 : state.views - 1,
    );
    _push(ChatKind.mod, 'host', 'النظام', 'طُرد ${u.name}.');
  }

  void blockUser(LiveUser u) {
    if (!state.blocked.any((b) => b.id == u.id)) {
      state = state.copyWith(blocked: [...state.blocked, u]);
      _push(ChatKind.mod, 'host', 'النظام', 'حُظر ${u.name}.');
    }
  }

  void reportUser(LiveUser u) =>
      _push(ChatKind.mod, 'me', 'النظام', 'تم تسجيل بلاغ ضد ${u.name} (محلي).');

  void followHost() {
    if (!state.followed.any((f) => f.id == 'host')) {
      state = state.copyWith(
          followed: [...state.followed, const LiveUser('host', 'المضيف', 210)],
          newFollowers: state.newFollowers + 1);
    }
  }

  bool sendGift(Gift g) {
    if (state.wallet < g.cost) return false;
    final me = _me();
    state = state.copyWith(wallet: state.wallet - g.cost,
        giftsRecv: state.giftsRecv + 1, giftSeq: state.giftSeq + 1, lastGiftId: g.cost);
    _push(ChatKind.gift, me.id, me.name, 'أرسل ${g.name}', giftId: g.id);
    if (state.pk.active) {
      state = state.copyWith(pk: state.pk.copy(myScore: state.pk.myScore + g.cost));
    }
    return true;
  }

  void sendReaction(String emoji) {
    state = state.copyWith(reactionSeq: state.reactionSeq + 1, lastReaction: emoji);
    _push(ChatKind.message, _me().id, _me().name, emoji);
  }

  void startPk(PkMode mode, LiveUser op, int minutes) {
    state = state.copyWith(pk: PkState(active: true, mode: mode, opponent: op,
        totalSec: minutes * 60, remainSec: minutes * 60));
    _push(ChatKind.system, 'sys', 'النظام', 'بدأ التحدي ضد ${op.name}.');
  }

  void endPk() => state = state.copyWith(pk: state.pk.copy(active: false));

  @override
  void dispose() { _tick?.cancel(); super.dispose(); }
}
