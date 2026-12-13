import 'package:flutter/material.dart';

import '../models/playlist_model.dart';
import '../services/library_service.dart';

/// Local in-memory playlist controller. Shared across screens for this app
/// session; cloud sync and durable persistence require a backend/storage layer.
class PlaylistController extends ChangeNotifier {
  final LibraryService _service = LibraryService.instance;

  List<PlaylistModel> get playlists => _service.playlists;

  void create(String name) {
    _service.createPlaylist(name);
    notifyListeners();
  }
}
