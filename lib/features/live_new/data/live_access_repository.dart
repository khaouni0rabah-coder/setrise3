import '../models/live_access_models.dart';

/// عقد المال الحقيقي. استبدله بمتجر/Backend عند الربط.
/// التنفيذ المحلي يخصم رصيداً محلياً فعلياً ويسجّل دفتراً، ولا يدّعي دفعاً شبكياً.
abstract class LiveAccessRepository {
  List<LiveContact> contacts();
  List<PrivateRoom> rooms();
  int wallet();
  Future<TicketPurchase> purchase({
    required String purchaseId, required String roomId,
    required int amount, bool simulateLostResponse = false,
  });
  Future<TicketPurchase> reconcile(String purchaseId);
}

class LocalLiveAccessRepository implements LiveAccessRepository {
  int _wallet = 5000;
  final Map<String, TicketPurchase> _ledger = {};

  @override
  List<LiveContact> contacts() => const [
    LiveContact('c1', 'أحمد', '@ahmed'), LiveContact('c2', 'سارة', '@sara'),
    LiveContact('c3', 'يوسف', '@youssef'), LiveContact('c4', 'ليلى', '@laila'),
    LiveContact('c5', 'Katalia', '@katalia'), LiveContact('c6', 'Amine', '@amine'),
  ];

  @override
  List<PrivateRoom> rooms() => const [
    PrivateRoom(id: 'pr1', title: 'جلسة خاصة — أسئلة وأجوبة', hostId: 'h1',
        hostName: 'Rabah', kind: PrivateRoomKind.video,
        mode: LiveAccessMode.ticket, price: 120, capacity: 50),
    PrivateRoom(id: 'pr2', title: 'غرفة صوتية للمدعوين', hostId: 'h2',
        hostName: 'Sara', kind: PrivateRoomKind.audio,
        mode: LiveAccessMode.invite, capacity: 12, meInvited: true),
    PrivateRoom(id: 'pr3', title: 'ورشة مصغّرة (ممتلئة)', hostId: 'h3',
        hostName: 'Amine', kind: PrivateRoomKind.video,
        mode: LiveAccessMode.ticket, price: 300, capacity: 2, seedGranted: 2),
  ];

  @override
  int wallet() => _wallet;

  @override
  Future<TicketPurchase> purchase({
    required String purchaseId, required String roomId,
    required int amount, bool simulateLostResponse = false,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (amount > _wallet) {
      final p = TicketPurchase(purchaseId, roomId, amount,
          TicketPurchaseStatus.failed, message: 'الرصيد غير كافٍ');
      _ledger[purchaseId] = p;
      return p;
    }
    _wallet -= amount;
    final confirmed = TicketPurchase(purchaseId, roomId, amount,
        TicketPurchaseStatus.confirmed, message: 'مؤكد محلياً');
    _ledger[purchaseId] = confirmed;
    // فقدان الاستجابة لا يعني فشل الدفع: النتيجة تبقى غير معروفة للعميل.
    return simulateLostResponse
        ? confirmed.copy(status: TicketPurchaseStatus.unknown,
            message: 'انقطع الرد قبل التأكيد')
        : confirmed;
  }

  @override
  Future<TicketPurchase> reconcile(String purchaseId) async {
    await Future<void>.delayed(const Duration(milliseconds: 140));
    return _ledger[purchaseId] ??
        TicketPurchase(purchaseId, '', 0, TicketPurchaseStatus.failed,
            message: 'لا توجد عملية بهذا المعرّف');
  }
}
