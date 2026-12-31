import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/live_discovery_repository.dart';
import '../models/live_discovery_models.dart';

final liveDiscoveryRepoProvider =
    Provider<LiveDiscoveryRepository>((_) => LiveDiscoveryRepository());
final liveDiscoveryProvider =
    StateNotifierProvider<LiveDiscoveryController, LiveDiscoveryState>(
        (ref) => LiveDiscoveryController(ref.read(liveDiscoveryRepoProvider)));

class LiveDiscoveryState {
  final String category;
  final String query;
  final List<LiveRoom> rooms;
  final bool loading, loadingMore, hasMore, error;
  final int cursor;
  final Set<String> followed;
  const LiveDiscoveryState({
    this.category = 'المميزات', this.query = '', this.rooms = const [], this.loading = false,
    this.loadingMore = false, this.hasMore = true, this.error = false,
    this.cursor = 0, this.followed = const {},
  });
  LiveDiscoveryState copyWith({
    String? category, String? query, List<LiveRoom>? rooms, bool? loading, bool? loadingMore,
    bool? hasMore, bool? error, int? cursor, Set<String>? followed,
  }) => LiveDiscoveryState(
    category: category ?? this.category, query: query ?? this.query, rooms: rooms ?? this.rooms,
    loading: loading ?? this.loading, loadingMore: loadingMore ?? this.loadingMore,
    hasMore: hasMore ?? this.hasMore, error: error ?? this.error,
    cursor: cursor ?? this.cursor, followed: followed ?? this.followed,
  );
}

class LiveDiscoveryController extends StateNotifier<LiveDiscoveryState> {
  final LiveDiscoveryRepository repo;
  int _gen = 0; // génération refresh pour ignorer les réponses périmées
  LiveDiscoveryController(this.repo) : super(const LiveDiscoveryState()) {
    load(state.category, refresh: true);
  }

  Future<void> load(String category, {bool refresh = false}) async {
    final gen = ++_gen;
    state = state.copyWith(
      category: category, loading: true, error: false,
      rooms: refresh ? [] : state.rooms, cursor: refresh ? 0 : state.cursor,
    );
    await Future<void>.delayed(const Duration(milliseconds: 250)); // local async réel
    if (gen != _gen || !mounted) return;
    final items = repo.page(category, 0);
    final filtered = state.query.isEmpty ? items
      : items.where((e) => e.title.contains(state.query) || e.hostName.contains(state.query)).toList();
    state = state.copyWith(
      rooms: filtered, cursor: items.length, loading: false,
      hasMore: repo.hasMore(category, items.length),
    );
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore || state.loading) return;
    final gen = _gen;
    state = state.copyWith(loadingMore: true);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (gen != _gen || !mounted) return;
    final items = repo.page(state.category, state.cursor);
    final filtered = state.query.isEmpty ? items
      : items.where((e) => e.title.contains(state.query) || e.hostName.contains(state.query)).toList();
    final seen = state.rooms.map((e) => e.id).toSet();
    final merged = [...state.rooms, ...filtered.where((e) => !seen.contains(e.id))];
    final nextCursor = state.cursor + items.length;
    state = state.copyWith(
      rooms: merged, cursor: nextCursor, loadingMore: false,
      hasMore: repo.hasMore(state.category, nextCursor),
    );
  }

  void search(String q) {
    state = state.copyWith(query: q);
    load(state.category, refresh: true);
  }

  void toggleFollow(String hostId) {
    final s = {...state.followed};
    s.contains(hostId) ? s.remove(hostId) : s.add(hostId);
    state = state.copyWith(followed: s);
  }
}
