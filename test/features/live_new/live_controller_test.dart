import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/live_new/controllers/live_controller.dart';
import 'package:setrise/features/live_new/models/live_models.dart';

void main() {
  late ProviderContainer container;
  late LiveController ctl;

  setUp(() {
    container = ProviderContainer();
    ctl = container.read(liveControllerProvider.notifier);
  });
  tearDown(() => container.dispose());

  LiveState s() => container.read(liveControllerProvider);
  const viewerMe = LiveUser('me', 'أنت (مشاهد)', 40);

  group('دورة حياة الجلسة', () {
    testWidgets('startLive ينشئ جلسة نظيفة ويبدأ المؤقت', (t) async {
      ctl.startLive();
      expect(s().conn, LiveConnection.connected);
      expect(s().role, LiveRole.host);
      expect(s().chat.length, 1);
      expect(s().elapsed, 0);
      await t.pump(const Duration(seconds: 3));
      expect(s().elapsed, 3);
      ctl.leaveRoom();
    });

    testWidgets('leaveRoom يوقف المؤقت ويصفّر الجلسة', (t) async {
      ctl.startLive();
      await t.pump(const Duration(seconds: 2));
      ctl.leaveRoom();
      final after = s().elapsed;
      await t.pump(const Duration(seconds: 5));
      expect(s().elapsed, after, reason: 'المؤقت يجب أن يتوقف بعد المغادرة');
      expect(s().conn, LiveConnection.idle);
      expect(s().chat, isEmpty);
      expect(s().seats, isEmpty);
    });

    testWidgets('leaveRoom idempotent ولا يمس المحفظة', (t) async {
      ctl.startLive();
      final wallet = s().wallet;
      ctl.leaveRoom();
      final first = s();
      ctl.leaveRoom();
      expect(s().conn, first.conn);
      expect(s().wallet, wallet);
    });

    testWidgets('الانضمام لغرفة جديدة لا يسرّب دردشة السابقة', (t) async {
      ctl.startLive();
      final f = ctl.sendChat('رسالة قديمة');
      await t.pump(const Duration(milliseconds: 200));
      await f;
      ctl.joinAsViewer(hostName: 'مضيف جديد', title: 'غرفة', viewers: 5);
      expect(s().chat.length, 1);
      expect(s().chat.first.text, isNot(contains('رسالة قديمة')));
      expect(s().hostName, 'مضيف جديد');
      ctl.leaveRoom();
    });
  });

  group('مصفوفة الصلاحيات', () {
    test('المشاهد لا يملك أي صلاحية إشراف', () {
      ctl.joinAsViewer(hostName: 'ه', title: 'غ', viewers: 1);
      final p = s().permissions;
      expect(p.mute, isFalse);
      expect(p.kick, isFalse);
      expect(p.endBroadcast, isFalse);
      expect(p.startPk, isFalse);
      expect(p.manageSeats, isFalse);
      expect(p.report, isTrue);
    });

    test('المشرف يكتم ويطرد ولا ينهي البث ولا يبدأ PK', () {
      ctl.joinAsModerator(hostName: 'ه', viewers: 1);
      final p = s().permissions;
      expect(p.mute, isTrue);
      expect(p.kick, isTrue);
      expect(p.endBroadcast, isFalse);
      expect(p.startPk, isFalse);
      expect(p.manageSeats, isFalse);
      expect(p.assignModerators, isFalse);
    });

    testWidgets('endLive محجوب على غير المضيف', (t) async {
      ctl.joinAsViewer(hostName: 'ه', title: 'غ', viewers: 1);
      ctl.endLive();
      expect(s().ended, isFalse);
      ctl.leaveRoom();
    });

    testWidgets('الصلاحيات مفروضة في المتحكم لا في الواجهة فقط', (t) async {
      ctl.joinAsViewer(hostName: 'ه', title: 'غ', viewers: 1);
      expect(ctl.muteUser(viewerMe), isFalse);
      expect(ctl.kickUser(viewerMe), isFalse);
      expect(ctl.setSlowMode(true), isFalse);
      expect(ctl.addBlockedWord('كلمة'), isFalse);
      expect(ctl.pinAnnouncement('إعلان'), isFalse);
      expect(s().muted, isEmpty);
      expect(s().settings.slowMode, isFalse);
      ctl.leaveRoom();
    });
  });

  group('الدردشة', () {
    testWidgets('إرسال عادي يرجع sent', (t) async {
      ctl.startLive();
      final f = ctl.sendChat('مرحبا');
      await t.pump(const Duration(milliseconds: 200));
      expect(await f, ChatSendResult.sent);
      expect(s().chat.last.status, ChatStatus.sent);
      ctl.leaveRoom();
    });

    testWidgets('الكتم يمنع الإرسال ويرجع سبباً', (t) async {
      ctl.startLive();
      ctl.muteUser(viewerMe);
      ctl.switchRolePreview(LiveRole.viewer);
      expect(ctl.canChat, isFalse);
      final f = ctl.sendChat('محاولة');
      await t.pump(const Duration(milliseconds: 200));
      expect(await f, ChatSendResult.mutedOrBlocked);
      ctl.leaveRoom();
    });

    testWidgets('إلغاء الكتم يعيد القدرة', (t) async {
      ctl.startLive();
      ctl.muteUser(viewerMe);
      ctl.unmuteUser(viewerMe);
      ctl.switchRolePreview(LiveRole.viewer);
      expect(ctl.canChat, isTrue);
      ctl.leaveRoom();
    });

    testWidgets('الكلمة المحظورة تحجب الرسالة', (t) async {
      ctl.startLive();
      expect(ctl.addBlockedWord('ممنوع'), isTrue);
      final f = ctl.sendChat('هذا نص ممنوع هنا');
      await t.pump(const Duration(milliseconds: 200));
      expect(await f, ChatSendResult.blockedWord);
      ctl.leaveRoom();
    });

    testWidgets('الوضع البطيء يمنع الرسالة الثانية مباشرة', (t) async {
      ctl.startLive();
      ctl.setSlowMode(true);
      final a = ctl.sendChat('أولى');
      await t.pump(const Duration(milliseconds: 200));
      expect(await a, ChatSendResult.sent);
      final b = ctl.sendChat('ثانية');
      await t.pump(const Duration(milliseconds: 200));
      expect(await b, ChatSendResult.rateLimited);
      ctl.leaveRoom();
    });

    testWidgets('الدردشة محدودة بـ200 حدث', (t) async {
      ctl.startLive();
      for (var i = 0; i < 230; i++) {
        final f = ctl.sendChat('رسالة $i');
        await t.pump(const Duration(milliseconds: 130));
        await f;
      }
      expect(s().chat.length, lessThanOrEqualTo(200));
      ctl.leaveRoom();
    });
  });

  group('الهدايا', () {
    testWidgets('الخصم يحدث عند التأكيد فقط', (t) async {
      ctl.startLive();
      final before = s().wallet;
      final rose = container.read(liveRepoProvider).gifts().first;
      final f = ctl.sendGift(rose);
      expect(s().giftQueue, isEmpty, reason: 'لا حركة قبل التأكيد');
      await t.pump(const Duration(milliseconds: 200));
      expect(await f, isTrue);
      expect(s().wallet, before - rose.cost);
      expect(s().giftsRecv, 1);
      expect(s().giftQueue.length, 1);
      ctl.leaveRoom();
    });

    testWidgets('الرصيد غير الكافٍ يرفض ولا يخصم', (t) async {
      ctl.startLive();
      final castle = container.read(liveRepoProvider).gifts().last;
      final first = ctl.sendGift(castle);
      await t.pump(const Duration(milliseconds: 200));
      await first;
      final wallet = s().wallet;
      final second = ctl.sendGift(castle);
      await t.pump(const Duration(milliseconds: 200));
      expect(await second, isFalse);
      expect(s().wallet, wallet);
      ctl.leaveRoom();
    });

    testWidgets('طابور الحركة محدود بـ3', (t) async {
      ctl.startLive();
      final rose = container.read(liveRepoProvider).gifts().first;
      for (var i = 0; i < 5; i++) {
        final f = ctl.sendGift(rose);
        await t.pump(const Duration(milliseconds: 200));
        await f;
      }
      expect(s().giftQueue.length, lessThanOrEqualTo(3));
      ctl.leaveRoom();
    });
  });

  group('المقاعد والانتظار', () {
    testWidgets('طلب المشاهد يصل للمضيف ويُقبل في مقعد', (t) async {
      ctl.joinAsViewer(hostName: 'ه', title: 'غ', viewers: 3);
      ctl.requestJoin();
      expect(s().waiting.length, 1);
      ctl.switchRolePreview(LiveRole.host);
      ctl.acceptWaiting(s().waiting.first);
      expect(s().waiting, isEmpty);
      expect(s().seats.where((x) => x.user != null).length, 1);
      ctl.leaveRoom();
    });

    test('المشاهد لا يدير المقاعد', () {
      ctl.joinAsViewer(hostName: 'ه', title: 'غ', viewers: 3);
      ctl.requestJoin();
      ctl.acceptWaiting(s().waiting.first);
      expect(s().seats.where((x) => x.user != null), isEmpty);
    });

    testWidgets('كتم المقعد وإزالته', (t) async {
      ctl.startLive();
      ctl.inviteViewerToSeat(s().viewers.first);
      final seat = s().seats.firstWhere((x) => x.user != null);
      ctl.toggleSeatMute(seat.index);
      expect(s().seats.firstWhere((x) => x.index == seat.index).status,
          SeatStatus.muted);
      ctl.removeSeat(seat.index);
      expect(s().seats.firstWhere((x) => x.index == seat.index).user, isNull);
      ctl.leaveRoom();
    });
  });

  group('PK والبلاغات', () {
    testWidgets('مؤقت PK يعدّ تنازلياً وينتهي', (t) async {
      ctl.startLive();
      final op = container.read(liveRepoProvider).suggestedOpponents().first;
      ctl.startPk(PkMode.oneVOne, op, 1);
      expect(s().pk.active, isTrue);
      expect(s().pk.remainSec, 60);
      await t.pump(const Duration(seconds: 5));
      expect(s().pk.remainSec, 55);
      ctl.endPk();
      expect(s().pk.active, isFalse);
      ctl.leaveRoom();
    });

    testWidgets('البلاغ يُسجّل ثم يُعالَج', (t) async {
      ctl.joinAsViewer(hostName: 'ه', title: 'غ', viewers: 1);
      ctl.reportUser(const LiveUser('host', 'المضيف', 210));
      expect(s().openReports, 1);
      ctl.switchRolePreview(LiveRole.moderator);
      expect(ctl.resolveReport(s().reports.first.id), isTrue);
      expect(s().openReports, 0);
      ctl.leaveRoom();
    });
  });
}
