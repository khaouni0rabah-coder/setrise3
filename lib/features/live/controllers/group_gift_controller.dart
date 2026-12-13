import 'package:flutter/material.dart';
import '../models/group_gift_model.dart';

/// Group-gift data is currently a read-only preview until the server ledger
/// and contribution endpoint are connected.
class GroupGiftController extends ChangeNotifier {
  GroupGiftModel? _currentGift;
  GroupGiftModel? get currentGift => _currentGift;
  bool get isPreviewData => true;

  void startGroupGift(GroupGiftModel gift) {
    _currentGift = gift;
    notifyListeners();
  }

  void contribute() {
    throw UnsupportedError(
      'المساهمات الجماعية غير متصلة بالخادم. لم تُسجّل مساهمة.',
    );
  }
}
