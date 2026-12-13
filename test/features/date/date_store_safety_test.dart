import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/date/core/date_models.dart';
import 'package:setrise/features/date/core/date_store.dart';

void main() {
  test('verification never approves an account without a verification service', () {
    final store = DateStore.I;
    final oldVerify = store.verify;
    final oldMe = store.me;
    addTearDown(() { store.verify = oldVerify; store.me = oldMe; });
    store.verify = VerifyState.none;
    store.me = store.me.copyWith(verified: false);

    store.startVerify();

    expect(store.verify, VerifyState.none);
    expect(store.me.verified, isFalse);
    expect(store.takeFlash(), contains('غير متصلة'));
  });

  test('purchase preview does not grant paid tiers or mint coins', () {
    final store = DateStore.I;
    final oldTier = store.tier;
    final originalCoins = store.coins;
    addTearDown(() { store.tier = oldTier; store.coins = originalCoins; });
    store.tier = DateTier.free;

    store.buyTier(DateTier.gold);
    expect(store.tier, DateTier.free);
    expect(store.takeFlash(), contains('غير متاح'));

    store.topUp(const CoinPack(100, '1.99\$'));
    expect(store.coins, originalCoins);
    expect(store.takeFlash(), contains('غير متاح'));
  });

  test('a report blocks and removes the target match in the local session', () {
    final store = DateStore.I;
    const targetId = 'test_date_report_target';
    final profile = DateProfile(
      id: targetId,
      name: 'اختبار',
      age: 24,
      gender: DateGender.woman,
      photos: const ['🙂'],
      city: 'الجزائر',
      lastActive: DateTime(2026, 1, 1),
    );

    store.pool.add(profile);
    final match = store.createLiveMatch(profile);
    store.report(targetId, 'اختبار');

    expect(store.blocked.contains(targetId), isTrue);
    expect(store.matchById(match.id), isNull);
    expect(store.reports.any((r) => r.profileId == targetId), isTrue);
    expect(store.takeFlash(), contains('الجلسة الحالية'));

    store.pool.removeWhere((p) => p.id == targetId);
    store.matches.removeWhere((m) => m.profile.id == targetId);
    store.blocked.remove(targetId);
    store.liked.remove(targetId);
    store.passed.remove(targetId);
    store.superLiked.remove(targetId);
    store.reports.removeWhere((r) => r.profileId == targetId);
  });

  test('local preview statistics never grant coins', () {
    final store = DateStore.I;
    final oldCoins = store.coins;
    final oldSessions = store.liveSessions;
    final oldSeconds = store.liveSeconds;
    final oldMatches = store.liveMatches;

    store.registerLive(seconds: 45, matched: true);

    expect(store.coins, oldCoins);
    expect(store.liveSessions, oldSessions + 1);
    expect(store.liveSeconds, oldSeconds + 45);
    expect(store.liveMatches, oldMatches + 1);

    store.liveSessions = oldSessions;
    store.liveSeconds = oldSeconds;
    store.liveMatches = oldMatches;
  });

  test('profile store rejects invalid age and blank name', () {
    final store = DateStore.I;
    final original = store.me;

    store.updateMe(age: 17);
    expect(store.me.age, original.age);
    expect(store.takeFlash(), contains('18 و100'));

    store.updateMe(name: '   ');
    expect(store.me.name, original.name);
    expect(store.takeFlash(), contains('اسم فارغ'));
  });

  test('safety contacts reject invalid and duplicate numbers', () {
    final store = DateStore.I;
    final original = store.contacts;
    store.contacts = [];

    expect(store.addContact('جهة اختبار', '12'), isFalse);
    expect(store.contacts, isEmpty);
    expect(store.takeFlash(), contains('رقم هاتف صحيح'));

    expect(store.addContact('جهة اختبار', '+213 555 123 456'), isTrue);
    expect(store.contacts, hasLength(1));
    store.takeFlash();

    expect(store.addContact('تكرار', '+213555123456'), isFalse);
    expect(store.contacts, hasLength(1));
    expect(store.takeFlash(), contains('موجودة بالفعل'));

    store.contacts = original;
  });
}
