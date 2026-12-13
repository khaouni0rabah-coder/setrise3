import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/draft_model.dart';

/// Local-only draft storage. Media is copied into app documents so a draft
/// does not point at a temporary picker/cache file that may disappear.
class DraftService {
  DraftService._();

  static final DraftService instance = DraftService._();
  static const String _storageKey = 'setrise.post.drafts.v1';

  Future<List<DraftModel>> loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return <DraftModel>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <DraftModel>[];
      return decoded.whereType<Map>().map((entry) {
        final value = Map<String, dynamic>.from(entry);
        return DraftModel(
          id: value['id'] as String? ?? '',
          mediaPath: value['mediaPath'] as String?,
          caption: value['caption'] as String?,
          hashtags: value['hashtags'] as String?,
          musicTrackId: value['musicTrackId'] as String?,
          productId: value['productId'] as String?,
          location: value['location'] as String?,
          savedAt: DateTime.tryParse(value['savedAt'] as String? ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
          filterSettings: value['filterSettings'] is Map
              ? Map<String, dynamic>.from(value['filterSettings'] as Map)
              : null,
        );
      }).toList(growable: true);
    } on FormatException {
      return <DraftModel>[];
    } on TypeError {
      return <DraftModel>[];
    }
  }

  Future<DraftModel> saveDraft(DraftModel draft) async {
    String? stableMediaPath;
    final sourcePath = draft.mediaPath;
    if (sourcePath != null && sourcePath.trim().isNotEmpty) {
      final source = File(sourcePath);
      if (!await source.exists()) {
        throw FileSystemException('ملف الوسائط الأصلي غير موجود.', sourcePath);
      }
      final documents = await getApplicationDocumentsDirectory();
      final draftsDirectory = Directory(p.join(documents.path, 'setrise_drafts'));
      await draftsDirectory.create(recursive: true);
      final extension = p.extension(sourcePath);
      final destinationPath = p.join(
        draftsDirectory.path,
        '${_safeId(draft.id)}$extension',
      );
      if (p.normalize(source.path) != p.normalize(destinationPath)) {
        await source.copy(destinationPath);
      }
      stableMediaPath = destinationPath;
    }

    final stored = DraftModel(
      id: draft.id,
      mediaPath: stableMediaPath,
      caption: draft.caption,
      hashtags: draft.hashtags,
      musicTrackId: draft.musicTrackId,
      productId: draft.productId,
      location: draft.location,
      savedAt: draft.savedAt,
      filterSettings: draft.filterSettings,
    );

    final drafts = await loadDrafts();
    drafts.removeWhere((item) => item.id == stored.id);
    drafts.insert(0, stored);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(drafts.map(_toJson).toList(growable: false)),
    );
    return stored;
  }

  Future<void> deleteDraft(String id) async {
    final drafts = await loadDrafts();
    final removed = drafts.where((item) => item.id == id).toList();
    final remaining = drafts.where((item) => item.id != id).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(remaining.map(_toJson).toList(growable: false)),
    );
    for (final draft in removed) {
      final path = draft.mediaPath;
      if (path == null || path.isEmpty) continue;
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  Map<String, dynamic> _toJson(DraftModel draft) => <String, dynamic>{
        'id': draft.id,
        'mediaPath': draft.mediaPath,
        'caption': draft.caption,
        'hashtags': draft.hashtags,
        'musicTrackId': draft.musicTrackId,
        'productId': draft.productId,
        'location': draft.location,
        'savedAt': draft.savedAt.toIso8601String(),
        'filterSettings': draft.filterSettings,
      };

  String _safeId(String value) => value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
}
