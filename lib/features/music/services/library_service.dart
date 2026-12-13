import '../models/track_model.dart';
import '../models/playlist_model.dart';
import '../data/mock_playlists.dart';

class LibraryService {
  LibraryService._internal();
  static final LibraryService instance = LibraryService._internal();
  factory LibraryService() => instance;

  final List<TrackModel> _liked = [];
  final List<TrackModel> _recently = [];
  final List<PlaylistModel> _playlists = List.from(mockPlaylists);

  List<TrackModel> get likedSongs => _liked;
  List<TrackModel> get recentlyPlayed => _recently;
  List<PlaylistModel> get playlists => _playlists;

  void toggleLike(TrackModel track) {
    final exists = _liked.any((t) => t.id == track.id);
    if (exists) {
      _liked.removeWhere((t) => t.id == track.id);
      track.isLiked = false;
    } else {
      _liked.add(track);
      track.isLiked = true;
    }
  }

  PlaylistModel createPlaylist(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'اسم القائمة مطلوب.');
    }
    final playlist = PlaylistModel(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      name: normalized,
      coverEmoji: '🎵',
      creator: 'You',
      trackCount: 0,
    );
    _playlists.insert(0, playlist);
    return playlist;
  }

  void addToRecentlyPlayed(TrackModel track) {
    _recently.insert(0, track);
    if (_recently.length > 50) _recently.removeLast();
  }

  void removeLiked(String id) {
    final removed = _liked.where((track) => track.id == id).toList();
    for (final track in removed) {
      track.isLiked = false;
    }
    _liked.removeWhere((track) => track.id == id);
  }

  bool isLiked(String id) => _liked.any((t) => t.id == id);
}
