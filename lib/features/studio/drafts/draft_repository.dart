library;

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../entities/project.dart';

/// مستودع المسودات — تخزين JSON على القرص في مجلد مستندات التطبيق
/// (بديل مباشر عن جدول drift: نفس الواجهة
/// initialize/save/list/load/delete/dispose).
class DraftRepository {
  DraftRepository();

  static const String _filePrefix = 'studio_draft_';
  late final Future<Directory> _dir = _lazyDir();

  static Future<Directory> _lazyDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'studio_drafts'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<File> _fileFor(String id) async =>
      File(p.join((await _dir).path, '$_filePrefix$id.json'));

  Future<void> initialize() async => await _dir;

  Future<void> save(StudioProject project) async {
    final f = await _fileFor(project.id);
    final payload = {
      'id': project.id,
      'name': project.name,
      'json': jsonEncode(project.toJson()),
      'coverPath': project.coverPath,
      'stage': project.stage.index,
      'createdAt': project.createdAt.toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    await f.writeAsString(jsonEncode(payload), flush: true);
  }

  Future<List<StudioProject>> list() async {
    final dir = await _dir;
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => p.basename(f.path).startsWith(_filePrefix))
        .toList()
      ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files
        .map((f) => _decode(f.readAsStringSync()))
        .whereType<StudioProject>()
        .toList();
  }

  Future<StudioProject?> load(String id) async {
    final f = await _fileFor(id);
    if (!f.existsSync()) return null;
    return _decode(f.readAsStringSync());
  }

  Future<void> delete(String id) async {
    final f = await _fileFor(id);
    if (f.existsSync()) await f.delete();
  }

  StudioProject? _decode(String raw) {
    try {
      final payload = jsonDecode(raw) as Map<String, dynamic>;
      // 'json' محفوظة كنص JSON (jsonEncode) — نفكّها قبل fromJson
      // الذي يتوقع Map<String, dynamic>.
      final inner = payload['json'];
      final map = inner is String
          ? jsonDecode(inner) as Map<String, dynamic>
          : inner as Map<String, dynamic>;
      return StudioProject.fromJson(map);
    } on Object {
      return null;
    }
  }

  Future<void> dispose() async {
    // لا شيء للإغلاق — ملفات فقط.
  }
}
