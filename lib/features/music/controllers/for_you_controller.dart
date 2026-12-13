import 'package:flutter/material.dart';
import '../models/track_model.dart';
import '../services/recommendation_service.dart';

class ForYouController extends ChangeNotifier {
  final RecommendationService _service = RecommendationService();
  List<TrackModel> _tracks = [];
  bool _isLoading = false;
  bool _disposed = false;
  String? _error;

  List<TrackModel> get tracks => _tracks;
  bool get isLoading => _isLoading;
  bool get isPreviewData => true;
  String? get error => _error;

  void _notifySafely() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _notifySafely();
    try {
      _tracks = await _service.getRecommended([]);
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }
}
