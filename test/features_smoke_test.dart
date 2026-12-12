// اختبار دخاني لميزات date + news + live — يبني الشاشات الأساسية بدون استثناءات.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:setrise/features/date/screens/date_home_screen.dart';
import 'package:setrise/features/date/screens/tabs/discover_tab.dart';
import 'package:setrise/features/date/screens/tabs/matches_tab.dart';
import 'package:setrise/features/news/screens/badges_screen.dart';
import 'package:setrise/features/news/screens/communities_screen.dart';
import 'package:setrise/features/news/screens/explore_screen.dart';
import 'package:setrise/features/news/screens/monetization_screen.dart';
import 'package:setrise/features/news/screens/polls_screen.dart';
import 'package:setrise/features/news/screens/rize_lists_screen.dart';
import 'package:setrise/features/news/screens/voice_rize_screen.dart';
import 'package:setrise/features/live/controllers/follow_controller.dart';
import 'package:setrise/features/live/screens/coin_shop_screen.dart';
import 'package:setrise/features/live/screens/audio_rooms_feed_screen.dart';
import 'package:setrise/features/live/screens/ai_recommendations_screen.dart';
import 'package:setrise/features/live/screens/following_streamers_screen.dart';
import 'package:setrise/features/live/screens/game_live_screen.dart';
import 'package:setrise/features/live/screens/gift_bundle_shop_screen.dart';
import 'package:setrise/features/live/screens/gift_collection_screen.dart';
import 'package:setrise/features/live/screens/live_feed_screen.dart';
import 'package:setrise/features/live/screens/live_main_tab_screen.dart';
import 'package:setrise/features/live/screens/live_map_integration_screen.dart';
import 'package:setrise/features/live/screens/map_discovery_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {});
  });

  final screens = <String, Widget Function()>{
    'DateHomeScreen': () => const DateHomeScreen(),
    'DiscoverTab': () => const DiscoverTab(),
    'MatchesTab': () => const MatchesTab(),
    'BadgesScreen': () => const BadgesScreen(),
    'CommunitiesScreen': () => const CommunitiesScreen(),
    'ExploreScreen': () => const ExploreScreen(),
    'MonetizationScreen': () => const MonetizationScreen(),
    'PollsScreen': () => const PollsScreen(),
    'RizeListsScreen': () => const RizeListsScreen(),
    'VoiceRizeScreen': () => const VoiceRizeScreen(),
    'CoinShopScreen': () => const CoinShopScreen(),
    'FollowingStreamersScreen': () =>
        FollowingStreamersScreen(controller: FollowController()),
    'GameLiveScreen': () => const GameLiveScreen(),
    'GiftBundleShopScreen': () => const GiftBundleShopScreen(),
    'GiftCollectionScreen': () => const GiftCollectionScreen(),
    'LiveFeedScreen': () => const LiveFeedScreen(),
    'AudioRoomsFeedScreen': () => const AudioRoomsFeedScreen(),
    'AiRecommendationsScreen': () => const AiRecommendationsScreen(),
    'LiveMainTabScreen': () => const LiveMainTabScreen(),
    'LiveMapIntegrationScreen': () => const LiveMapIntegrationScreen(),
    'MapDiscoveryScreen': () => const MapDiscoveryScreen(),
  };

  group('شاشات date/news/live تُبنى بدون استثناء', () {
    for (final entry in screens.entries) {
      testWidgets(entry.key, (tester) async {
        await tester.pumpWidget(MaterialApp(
          theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
          home: entry.value(),
        ));
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });
    }
  });
}
