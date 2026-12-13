import 'package:flutter/material.dart';
import '../services/sync_service.dart';

class SyncController extends ChangeNotifier {
  final SyncService _service = SyncService();
  bool _syncing = false;
  String? _error;

  bool get syncing => _syncing;
  String? get error => _error;
  bool get isConfigured => _service.isConfigured;

  Future<bool> sync() async {
    if (_syncing) return false;
    _syncing = true;
    _error = null;
    notifyListeners();
    try {
      await _service.syncNow();
      return true;
    } catch (error) {
      _error = error.toString().replaceFirst('UnsupportedError: ', '');
      return false;
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }
}
