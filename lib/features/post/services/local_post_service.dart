import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalPost {
  final String id;
  final String path;
  final bool isVideo;
  final String caption;
  final String? music;
  final DateTime createdAt;

  const LocalPost({
    required this.id,
    required this.path,
    required this.isVideo,
    required this.caption,
    required this.createdAt,
    this.music,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'isVideo': isVideo,
        'caption': caption,
        'music': music,
        'createdAt': createdAt.toIso8601String(),
      };

  static LocalPost? fromJson(Map<String, dynamic> j) {
    final id = j['id'];
    final path = j['path'];
    if (id is! String || path is! String) return null;
    return LocalPost(
      id: id,
      path: path,
      isVideo: j['isVideo'] == true,
      caption: (j['caption'] as String?) ?? '',
      music: j['music'] as String?,
      createdAt: DateTime.tryParse((j['createdAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Device-only posts: the media is copied into app documents and the list is
/// kept in SharedPreferences. Nothing is uploaded.
class LocalPostService {
  LocalPostService._();
  static final LocalPostService instance = LocalPostService._();
  static const String _key = 'setrise.local_posts.v1';

  /// Bumped after every add/remove so screens (e.g. the profile) can reload.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<List<LocalPost>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final posts = <LocalPost>[];
      for (final e in decoded) {
        if (e is Map) {
          final post = LocalPost.fromJson(Map<String, dynamic>.from(e));
          if (post != null && await File(post.path).exists()) posts.add(post);
        }
      }
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return posts;
    } on FormatException {
      return [];
    }
  }

  Future<LocalPost> add({
    required String sourcePath,
    required bool isVideo,
    String caption = '',
    String? music,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('Media file not found', sourcePath);
    }
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'setrise_posts'));
    await dir.create(recursive: true);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final target = p.join(dir.path, '$id${p.extension(sourcePath)}');
    await source.copy(target);
    final post = LocalPost(
      id: id,
      path: target,
      isVideo: isVideo,
      caption: caption,
      music: music,
      createdAt: DateTime.now(),
    );
    final all = await load();
    await _save([post, ...all]);
    revision.value++;
    return post;
  }

  Future<void> remove(String id) async {
    final all = await load();
    for (final post in all.where((x) => x.id == id)) {
      final f = File(post.path);
      if (await f.exists()) await f.delete();
    }
    await _save(all.where((x) => x.id != id).toList());
    revision.value++;
  }

  Future<void> _save(List<LocalPost> posts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(posts.map((e) => e.toJson()).toList()));
  }
}
