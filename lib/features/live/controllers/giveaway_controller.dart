import 'package:flutter/material.dart';
import '../models/giveaway_model.dart';
import '../services/giveaway_service.dart';

class GiveawayController extends ChangeNotifier {
  final GiveawayService _service = GiveawayService();
  List<GiveawayModel> _giveaways = [];
  List<GiveawayModel> get giveaways => List.unmodifiable(_giveaways);
  bool get isPreviewData => true;

  Future<void> load() async {
    _giveaways = await _service.fetchGiveaways();
    notifyListeners();
  }

  Never pickWinner(String giveawayId) {
    throw UnsupportedError(
      'اختيار الفائز غير متاح قبل ربط خدمة سحوبات موثوقة على الخادم.',
    );
  }
}
