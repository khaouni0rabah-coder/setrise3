import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/live/models/live_room_model.dart';
import 'package:setrise/features/live/widgets/swipe_card.dart';

void main() {
  final room = LiveRoomModel(
    id: 'live-test-1',
    hostId: 'host-test-1',
    hostName: 'Test Host',
    hostAvatar: '🎧',
    title: 'Test live room',
    viewerCount: 42,
    isLive: true,
    thumbnailEmoji: '🎵',
  );

  Future<void> pumpCard(
    WidgetTester tester, {
    required bool isTop,
    required VoidCallback onSwipeRight,
    required VoidCallback onSwipeLeft,
    required VoidCallback onTap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: 460,
              child: SwipeCard(
                room: room,
                isTop: isTop,
                onSwipeRight: onSwipeRight,
                onSwipeLeft: onSwipeLeft,
                onTap: onTap,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('front card responds to a horizontal swipe', (tester) async {
    var rightSwipes = 0;
    var leftSwipes = 0;
    var taps = 0;

    await pumpCard(
      tester,
      isTop: true,
      onSwipeRight: () => rightSwipes++,
      onSwipeLeft: () => leftSwipes++,
      onTap: () => taps++,
    );

    await tester.drag(find.byType(SwipeCard), const Offset(280, 0));
    await tester.pump();

    expect(rightSwipes, 1);
    expect(leftSwipes, 0);
    expect(taps, 0);
  });

  testWidgets('background card ignores swipe and tap gestures', (tester) async {
    var swipes = 0;
    var taps = 0;

    await pumpCard(
      tester,
      isTop: false,
      onSwipeRight: () => swipes++,
      onSwipeLeft: () => swipes++,
      onTap: () => taps++,
    );

    await tester.drag(find.byType(SwipeCard), const Offset(280, 0));
    await tester.tap(find.byType(SwipeCard));
    await tester.pump();

    expect(swipes, 0);
    expect(taps, 0);
  });
}
