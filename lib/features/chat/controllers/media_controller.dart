import 'package:flutter/material.dart';
import '../services/media_service.dart';

class MediaController extends ChangeNotifier {
  final MediaService _service = MediaService();
  double _progress = 0;
  String? _error;

  double get progress => _progress;
  String? get error => _error;
  bool get isConfigured => _service.isConfigured;

  Future<String?> upload(String path) async {
    _progress = 0;
    _error = null;
    notifyListeners();
    try {
      final url = await _service.uploadMedia(path);
      _progress = 1;
      notifyListeners();
      return url;
    } catch (error) {
      _progress = 0;
      _error = error.toString().replaceFirst('UnsupportedError: ', '');
      notifyListeners();
      rethrow;
    }
  }
}
