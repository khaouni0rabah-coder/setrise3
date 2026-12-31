import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/live_access_repository.dart';
import '../models/live_access_models.dart';

const kMeId = 'me';
const kMeName = 'أنت';

final liveAccessRepoProvider =
    Provider<LiveAccessRepository>((_) => LocalLiveAccessRepository());
final liveAccessProvider =
    StateNotifierProvider<LiveAccessController, LiveAccessState>(
        (ref) => LiveAccessController(ref.read(liveAccessRepoProvider)));

class LiveAccessState {
  final LiveAccessMode mode;
  final PrivateRoomKind kind;
  final String title;
  final int price, capacity, wallet;
  final Set<String> invited;
  final List<AccessRequest> requests;
  final List<AccessGrant> grants;
  final Map<String, TicketPurchase> purchases;
  final String? activeRoomId;
  final bool simulateLostResponse;

  const LiveAccessState({
    this.mode = LiveAccessMode.ticket, this.kind = PrivateRoomKind.video,
    this.title = '', this.price = 120, this.capacity = 50, this.wallet = 0,
    this.invited = const {}, this.requests = const [], this.grants = const [],
    this.purchases = const {}, this.activeRoomId, this.simulateLostResponse = false,
  });

  int get revenue => grants.fold(0, (a, g) => a + g.paid);
  bool get isFull => grants.length >= capacity;
  bool get meHasAccess => grants.any((g) => g.userId == kMeId);
  AccessRequest? get myRequest {
    for (final r in requests) {
      if (r.user.id == kMeId && r.status == AccessRequestStatus.pending) return r;
    }
    return null;
  }

  LiveAccessState copyWith({
    LiveAccessMode? mode, PrivateRoomKind? kind, String? title, int? price,
    int? capacity, int? wallet, Set<String>? invited,
    List<AccessRequest>? requests, List<AccessGrant>? grants,
    Map<String, TicketPurchase>? purchases, String? activeRoomId,
    bool? simulateLostResponse,
  }) => LiveAccessState(
    mode: mode ?? this.mode, kind: kind ?? this.kind, title: title ?? this.title,
    price: price ?? this.price, capacity: capacity ?? this.capacity,
    wallet: wallet ?? this.wallet, invited: invited ?? this.invited,
    requests: requests ?? this.requests, grants: grants ?? this.grants,
    purchases: purchases ?? this.purchases,
    activeRoomId: activeRoomId ?? this.activeRoomId,
    simulateLostResponse: simulateLostResponse ?? this.simulateLostResponse,
  );
}

class LiveAccessController extends StateNotifier<LiveAccessState> {
  final LiveAccessRepository repo;
  int _seq = 0;
  LiveAccessController(this.repo)
      : super(LiveAccessState(wallet: repo.wallet()));

  void setMode(LiveAccessMode m) => state = state.copyWith(mode: m);
  void setKind(PrivateRoomKind k) => state = state.copyWith(kind: k);
  void setTitle(String t) => state = state.copyWith(title: t);
  void setPrice(int p) => state = state.copyWith(price: p.clamp(10, 5000));
  void setCapacity(int c) => state = state.copyWith(capacity: c.clamp(2, 500));
  void setSimulateLost(bool v) => state = state.copyWith(simulateLostResponse: v);

  void toggleInvite(String id) {
    final s = {...state.invited};
    s.contains(id) ? s.remove(id) : s.add(id);
    state = state.copyWith(invited: s);
  }

  /// بدء غرفة خاصة: المدعوون يحصلون على وصول حقيقي فور الإنشاء.
  String startPrivateRoom() {
    final id = 'own-${++_seq}';
    final now = DateTime.now().millisecondsSinceEpoch;
    final contacts = {for (final c in repo.contacts()) c.id: c};
    final grants = [
      for (final uid in state.invited)
        if (contacts[uid] != null)
          AccessGrant(uid, contacts[uid]!.name, GrantSource.invite, now),
    ];
    state = state.copyWith(activeRoomId: id, grants: grants, requests: []);
    return id;
  }

  /// تحميل حالة غرفة من الاكتشاف (بذور محلية صادقة).
  void openRoom(PrivateRoom room) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final grants = <AccessGrant>[
      for (var i = 0; i < room.seedGranted; i++)
        AccessGrant('seed$i', 'مشاهد ${i + 1}', GrantSource.ticket, now,
            paid: room.price),
      if (room.meInvited)
        const AccessGrant(kMeId, kMeName, GrantSource.invite, 0),
    ];
    state = state.copyWith(
      activeRoomId: room.id, grants: grants, requests: [], purchases: {},
      mode: room.mode, capacity: room.capacity, price: room.price,
      kind: room.kind, title: room.title, wallet: repo.wallet(),
    );
  }

  void requestAccess() {
    if (state.myRequest != null || state.meHasAccess) return;
    final r = AccessRequest('req-${++_seq}', const LiveContact(kMeId, kMeName, '@me'));
    state = state.copyWith(requests: [...state.requests, r]);
  }

  void cancelMyRequest() {
    state = state.copyWith(requests: [
      for (final r in state.requests)
        if (r.user.id == kMeId && r.status == AccessRequestStatus.pending)
          r.withStatus(AccessRequestStatus.cancelled)
        else r,
    ]);
  }

  void approve(String requestId) {
    final idx = state.requests.indexWhere((r) => r.id == requestId);
    if (idx < 0 || state.isFull) return;
    final r = state.requests[idx];
    final list = [...state.requests];
    list[idx] = r.withStatus(AccessRequestStatus.approved);
    state = state.copyWith(requests: list, grants: [
      ...state.grants,
      AccessGrant(r.user.id, r.user.name, GrantSource.approval,
          DateTime.now().millisecondsSinceEpoch),
    ]);
  }

  void deny(String requestId) {
    state = state.copyWith(requests: [
      for (final r in state.requests)
        if (r.id == requestId) r.withStatus(AccessRequestStatus.denied) else r,
    ]);
  }

  void revoke(String userId) {
    state = state.copyWith(
        grants: state.grants.where((g) => g.userId != userId).toList());
  }

  void _put(TicketPurchase p) =>
      state = state.copyWith(purchases: {...state.purchases, p.id: p});

  /// شراء تذكرة. لا يُمنح الوصول إلا عند confirmed حقيقي.
  Future<void> buyTicket() async {
    if (state.isFull) return;
    final id = 'p-${++_seq}';
    final roomId = state.activeRoomId ?? '';
    _put(TicketPurchase(id, roomId, state.price, TicketPurchaseStatus.creating));
    _put(state.purchases[id]!.copy(status: TicketPurchaseStatus.awaitingConfirmation));
    final res = await repo.purchase(
      purchaseId: id, roomId: roomId, amount: state.price,
      simulateLostResponse: state.simulateLostResponse,
    );
    if (!mounted) return;
    _put(state.purchases[id]!.copy(status: TicketPurchaseStatus.confirming));
    _put(res);
    state = state.copyWith(wallet: repo.wallet());
    if (res.status == TicketPurchaseStatus.confirmed) _grantMe(GrantSource.ticket, res.amount);
  }

  /// استعلام عن نتيجة غير معروفة قبل أي إعادة محاولة (يمنع دفعاً مزدوجاً).
  Future<void> reconcile(String purchaseId) async {
    final cur = state.purchases[purchaseId];
    if (cur == null) return;
    _put(cur.copy(status: TicketPurchaseStatus.confirming));
    final res = await repo.reconcile(purchaseId);
    if (!mounted) return;
    _put(res);
    state = state.copyWith(wallet: repo.wallet());
    if (res.status == TicketPurchaseStatus.confirmed && !state.meHasAccess) {
      _grantMe(GrantSource.ticket, res.amount);
    }
  }

  void _grantMe(GrantSource src, int paid) {
    if (state.meHasAccess) return;
    state = state.copyWith(grants: [
      ...state.grants,
      AccessGrant(kMeId, kMeName, src, DateTime.now().millisecondsSinceEpoch, paid: paid),
    ]);
  }
}
