import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/live_discovery_repository.dart';
import '../models/live_discovery_models.dart';

final liveDiscoveryRepoProvider =
    Provider<LiveDiscoveryRepository>((_) => LiveDiscoveryRepository());
final liveDiscoveryProvider =
    StateNotifierProvider<LiveDiscoveryController, LiveDiscoveryState>(
        (ref) => LiveDiscoveryController(ref.read(liveDiscoveryRepoProvider)));

class LiveDiscoveryState {
  final String category, query;
  final List<LiveRoom> rooms;
  final bool loading, loadingMore, hasMore, error;
  final int cursor;
  final Set<String> followed;
  const LiveDiscoveryState({
    this.category = 'المميزات', this.query = '', this.rooms = const [],
    this.loading = false, this.loadingMore = false, this.hasMore = true,
    this.error = false, this.cursor = 0, this.followed = const {},
  });
  LiveDiscoveryState copyWith({
    String? category, String? query, List<LiveRoom>? rooms, bool? loading,
    bool? loadingMore, bool? hasMore, bool? error, int? cursor, Set<String>? followed,
  }) => LiveDiscoveryState(
    category: category ?? this.category, query: query ?? this.query,
    rooms: rooms ?? this.rooms, loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore, hasMore: hasMore ?? this.hasMore,
    error: error ?? this.error, cursor: cursor ?? this.cursor,
    followed: followed ?? this.followed,
  );
}

class LiveDiscoveryController extends StateNotifier<LiveDiscoveryState> {
  final LiveDiscoveryRepository repo;
  static const _pageSize = 8;
  int _gen = 0;
  List<LiveRoom> _source = [];

  LiveDiscoveryController(this.repo) : super(const LiveDiscoveryState()) {
    load(state.category, refresh: true);
  }

  List<LiveRoom> _filtered() {
    final q = state.query.trim();
    if (q.isEmpty) return _source;
    return _source.where((e) => e.title.contains(q) || e.hostName.contains(q)).toList();
  }

  Future<void> load(String category, {bool refresh = false}) async {
    final gen = ++_gen;
    state = state.copyWith(category: category, loading: true, error: false, rooms: []);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (gen != _gen || !mounted) return;
    _source = repo.page(category, 0, size: 24);
    final f = _filtered();
    final take = f.length < _pageSize ? f.length : _pageSize;
    state = state.copyWith(rooms: f.take(take).toList(), cursor: take,
        hasMore: f.length > take, loading: false);
  }

  void search(String q) {
    state = state.copyWith(query: q);
    final f = _filtered();
    final take = f.length < _pageSize ? f.length : _pageSize;
    state = state.copyWith(rooms: f.take(take).toList(), cursor: take, hasMore: f.length > take);
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore || state.loading) return;
    final gen = _gen;
    state = state.copyWith(loadingMore: true);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (gen != _gen || !mounted) return;
    final f = _filtered();
    final next = state.cursor + _pageSize;
    final take = next > f.length ? f.length : next;
    final seen = state.rooms.map((e) => e.id).toSet();
    final merged = [...state.rooms, ...f.take(take).where((e) => !seen.contains(e.id))];
    state = state.copyWith(rooms: merged, cursor: take,
        hasMore: take < f.length, loadingMore: false);
  }

  void toggleFollow(String hostId) {
    final s = {...state.followed};
    s.contains(hostId) ? s.remove(hostId) : s.add(hostId);
    state = state.copyWith(followed: s);
  }
}
