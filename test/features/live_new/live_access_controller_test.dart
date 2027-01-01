import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/live_new/controllers/live_access_controller.dart';
import 'package:setrise/features/live_new/models/live_access_models.dart';

void main() {
  late ProviderContainer container;
  late LiveAccessController ctl;

  setUp(() {
    container = ProviderContainer();
    ctl = container.read(liveAccessProvider.notifier);
  });
  tearDown(() => container.dispose());

  LiveAccessState s() => container.read(liveAccessProvider);
  PrivateRoom room(String id) =>
      container.read(liveAccessRepoProvider).rooms().firstWhere((r) => r.id == id);

  group('شراء التذكرة', () {
    testWidgets('المسار الكامل ينتهي بمنح وصول واحد', (t) async {
      ctl.openRoom(room('pr1'));
      expect(s().meHasAccess, isFalse);
      final f = ctl.buyTicket();
      await t.pump(const Duration(milliseconds: 300));
      await f;
      expect(s().purchases.values.last.status, TicketPurchaseStatus.confirmed);
      expect(s().meHasAccess, isTrue);
      expect(s().grants.length, 1);
      expect(s().revenue, room('pr1').price);
    });

    testWidgets('انقطاع الرد = unknown، لا نجاح ولا فشل ولا منح', (t) async {
      ctl.openRoom(room('pr1'));
      ctl.setSimulateLost(true);
      final f = ctl.buyTicket();
      await t.pump(const Duration(milliseconds: 300));
      await f;
      expect(s().purchases.values.last.status, TicketPurchaseStatus.unknown);
      expect(s().meHasAccess, isFalse, reason: 'لا منح قبل تأكيد معروف');
    });

    testWidgets('الاستعلام يحسم unknown ويمنح مرة واحدة فقط', (t) async {
      ctl.openRoom(room('pr1'));
      ctl.setSimulateLost(true);
      final buy = ctl.buyTicket();
      await t.pump(const Duration(milliseconds: 300));
      await buy;
      final id = s().purchases.values.last.id;

      final rec = ctl.reconcile(id);
      await t.pump(const Duration(milliseconds: 250));
      await rec;
      expect(s().purchases[id]!.status, TicketPurchaseStatus.confirmed);
      expect(s().grants.length, 1);

      final again = ctl.reconcile(id);
      await t.pump(const Duration(milliseconds: 250));
      await again;
      expect(s().grants.length, 1, reason: 'الاستعلام المكرر لا يمنح مرتين');
    });

    testWidgets('الرصيد غير الكافٍ = failed بلا منح', (t) async {
      ctl.openRoom(room('pr1'));
      ctl.setPrice(5000);
      final a = ctl.buyTicket();
      await t.pump(const Duration(milliseconds: 300));
      await a;
      expect(s().wallet, 0);

      final b = ctl.buyTicket();
      await t.pump(const Duration(milliseconds: 300));
      await b;
      expect(s().purchases.values.last.status, TicketPurchaseStatus.failed);
      expect(s().grants.length, 1);
    });

    testWidgets('الغرفة الممتلئة تمنع الشراء أصلاً', (t) async {
      ctl.openRoom(room('pr3'));
      expect(s().isFull, isTrue);
      final f = ctl.buyTicket();
      await t.pump(const Duration(milliseconds: 300));
      await f;
      expect(s().purchases, isEmpty);
    });
  });

  group('الدعوة والانتظار', () {
    testWidgets('المدعوون يحصلون على وصول عند الإنشاء', (t) async {
      ctl.toggleInvite('c1');
      ctl.toggleInvite('c2');
      ctl.startPrivateRoom();
      expect(s().grants.length, 2);
      expect(s().grants.every((g) => g.source == GrantSource.invite), isTrue);
      expect(s().revenue, 0);
    });

    testWidgets('طلب الوصول ثم الموافقة يمنح', (t) async {
      ctl.openRoom(room('pr1'));
      ctl.requestAccess();
      expect(s().myRequest, isNotNull);
      ctl.approve(s().myRequest!.id);
      expect(s().meHasAccess, isTrue);
      expect(s().grants.first.source, GrantSource.approval);
    });

    testWidgets('الموافقة محجوبة عند الامتلاء', (t) async {
      ctl.openRoom(room('pr3'));
      ctl.requestAccess();
      final before = s().grants.length;
      ctl.approve(s().myRequest!.id);
      expect(s().grants.length, before);
    });

    testWidgets('إلغاء الوصول يعمل', (t) async {
      ctl.openRoom(room('pr2'));
      expect(s().meHasAccess, isTrue);
      ctl.revoke(kMeId);
      expect(s().meHasAccess, isFalse);
    });
  });
}
