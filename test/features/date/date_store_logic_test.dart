import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/date/core/date_models.dart';
import 'package:setrise/features/date/core/date_store.dart';

void main() {
  final store = DateStore.I;

  test('Passport updates discovery to global radius and reset returns it to local', () {
    final oldMe = store.me;
    final oldPrefs = store.prefs;
    final oldTier = store.tier;
    store.tier = DateTier.plus;

    store.setPassport('دبي');
    expect(store.me.city, 'دبي');
    expect(store.prefs.global, isTrue);

    store.setPassport(null);
    expect(store.me.city, 'الجزائر');
    expect(store.prefs.global, isFalse);

    store.me = oldMe;
    store.prefs = oldPrefs;
    store.tier = oldTier;
    store.takeFlash();
  });

  test('repeated swipe on the same profile cannot spend a second like', () {
    final beforeLikes = store.likesUsed;
    final profile = store.deck.first;

    store.swipe(profile, SwipeKind.like);
    final afterFirstSwipe = store.likesUsed;
    store.swipe(profile, SwipeKind.like);

    expect(afterFirstSwipe, beforeLikes + 1);
    expect(store.likesUsed, afterFirstSwipe);

    store.history.removeWhere((record) => record.profile.id == profile.id);
    store.matches.removeWhere((match) => match.profile.id == profile.id);
    store.liked.remove(profile.id);
    store.passed.remove(profile.id);
    store.superLiked.remove(profile.id);
    store.likesUsed = beforeLikes;
  });
  test('rewinding a Super Like restores its daily allowance', () {
    final oldTier = store.tier;
    final oldLikes = store.likesUsed;
    final oldSuperLikes = store.superUsed;
    store.tier = DateTier.plus;
    final profile = store.deck.first;

    store.swipe(profile, SwipeKind.superLike);
    expect(store.superUsed, oldSuperLikes + 1);
    store.rewind();
    expect(store.superUsed, oldSuperLikes);

    store.matches.removeWhere((match) => match.profile.id == profile.id);
    store.liked.remove(profile.id);
    store.passed.remove(profile.id);
    store.superLiked.remove(profile.id);
    store.history.removeWhere((record) => record.profile.id == profile.id);
    store.likesUsed = oldLikes;
    store.superUsed = oldSuperLikes;
    store.tier = oldTier;
    store.takeFlash();
  });


  testWidgets('rapid chat messages each receive their own local preview reply', (tester) async {
    final profile = DateProfile(
      id: 'date_chat_race_test',
      name: 'اختبار الرسائل',
      age: 25,
      gender: DateGender.woman,
      photos: const ['🙂'],
      city: 'الجزائر',
      lastActive: DateTime.now(),
    );
    final match = store.createLiveMatch(profile);

    await tester.pumpWidget(const SizedBox.shrink());
    store.sendMessage(match.id, 'الرسالة الأولى');
    store.sendMessage(match.id, 'الرسالة الثانية');
    expect(match.messages.where((message) => message.mine), hasLength(2));

    await tester.pump(const Duration(milliseconds: 650));
    expect(match.typing, isTrue);
    await tester.pump(const Duration(seconds: 3));

    expect(match.messages.where((message) => !message.mine), hasLength(2));
    store.unmatch(match.id);
    store.liked.remove(profile.id);
    store.passed.remove(profile.id);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('unmatching prevents a delayed local reply from returning', (tester) async {
    final profile = DateProfile(
      id: 'date_unmatch_reply_race_test',
      name: 'اختبار إنهاء المحادثة',
      age: 26,
      gender: DateGender.woman,
      photos: const ['🙂'],
      city: 'الجزائر',
      lastActive: DateTime.now(),
    );
    final match = store.createLiveMatch(profile);
    store.sendMessage(match.id, 'رسالة قبل إنهاء التطابق');
    store.unmatch(match.id);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump(const Duration(seconds: 3));

    expect(store.matchById(match.id), isNull);
    expect(match.messages.where((message) => !message.mine), isEmpty);
    store.liked.remove(profile.id);
    store.passed.remove(profile.id);
  });

  test('removing an invalid photo index is safely ignored', () {
    final oldMe = store.me;
    final before = List<String>.from(store.me.photos);

    store.removePhoto(-1);
    store.removePhoto(store.me.photos.length + 1);

    expect(store.me.photos, before);
    store.me = oldMe;
  });


  testWidgets('rewinding a matched profile invalidates its delayed reply', (tester) async {
    final oldTier = store.tier;
    final oldLikes = store.likesUsed;
    final oldSuperLikes = store.superUsed;
    store.tier = DateTier.plus;
    final profile = DateProfile(
      id: 'date_rewind_reply_race_test',
      name: 'اختبار الإرجاع',
      age: 27,
      gender: DateGender.woman,
      photos: const ['🙂'],
      city: 'الجزائر',
      lastActive: DateTime.now(),
      likesYou: true,
    );

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    store.swipe(profile, SwipeKind.like);
    final match = store.matches.firstWhere((m) => m.profile.id == profile.id);
    store.sendMessage(match.id, 'رسالة قبل الإرجاع');
    store.rewind();
    await tester.pump(const Duration(seconds: 3));

    expect(store.matchById(match.id), isNull);
    expect(match.messages.where((message) => !message.mine), isEmpty);
    store.liked.remove(profile.id);
    store.passed.remove(profile.id);
    store.superLiked.remove(profile.id);
    store.matches.removeWhere((m) => m.profile.id == profile.id);
    store.history.removeWhere((r) => r.profile.id == profile.id);
    store.likesUsed = oldLikes;
    store.superUsed = oldSuperLikes;
    store.tier = oldTier;
    await tester.pumpWidget(const SizedBox.shrink());
  });

}
