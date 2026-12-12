// كل شاشات البث في مكان واحد (بيانات تجريبية).

import 'package:flutter/material.dart';

import '../controllers/coin_controller.dart';
import '../controllers/follow_controller.dart';
import '../data/mock_voice_rooms.dart';
import '../theme/app_colors.dart';
import 'advanced_analytics_screen.dart';
import 'ai_recommendations_screen.dart';
import 'ar_filter_studio_screen.dart';
import 'coin_shop_screen.dart';
import 'collaborative_stream_screen.dart';
import 'create_audio_room_screen.dart';
import 'custom_emotes_screen.dart';
import 'daily_quests_screen.dart';
import 'daily_rewards_screen.dart';
import 'dispute_center_screen.dart';
import 'fan_live_screen.dart';
import 'giveaway_screen.dart';
import 'go_live_notification_screen.dart';
import 'group_gift_screen.dart';
import 'help_support_screen.dart';
import 'host_analytics_screen.dart';
import 'host_dashboard_screen.dart';
import 'interactive_countdown_screen.dart';
import 'leaderboard_screen.dart';
import 'live_battle_screen.dart';
import 'live_block_list_screen.dart';
import 'live_end_screen.dart';
import 'live_events_screen.dart';
import 'live_feedback_screen.dart';
import 'live_following_screen.dart';
import 'live_gift_sent_screen.dart';
import 'live_notification_screen.dart';
import 'live_privacy_screen.dart';
import 'live_ranking_screen.dart';
import 'live_replay_screen.dart';
import 'live_report_screen.dart';
import 'live_setrise_screen.dart';
import 'live_settings_screen.dart';
import 'live_shop_screen.dart';
import 'live_terms_screen.dart';
import 'live_translation_screen.dart';
import 'live_waiting_room_screen.dart';
import 'live_wallet_screen.dart';
import 'monthly_subscription_screen.dart';
import 'multi_angle_live_screen.dart';
import 'multi_angle_selector_screen.dart';
import 'multi_guest_screen.dart';
import 'multi_language_translation_screen.dart';
import 'pip_screen.dart';
import 'private_room_screen.dart';
import 'recurring_schedule_screen.dart';
import 'report_screen.dart';
import 'schedule_voice_room_screen.dart';
import 'stage_mode_screen.dart';
import 'stream_details_analytics_screen.dart';
import 'stream_reminder_screen.dart';
import 'stream_settings_screen.dart';
import 'subscription_screen.dart';
import 'ticket_purchase_screen.dart';
import 'viewer_badge_collection_screen.dart';
import 'viewer_challenge_screen.dart';
import 'viewer_progress_screen.dart';
import 'voice_reaction_screen.dart';
import 'voice_room_screen.dart';
import 'voice_rooms_feed_screen.dart';
import 'wall_of_fame_screen.dart';
import 'wallet_live_earnings_screen.dart';
import 'wallet_transfer_screen.dart';
import 'watch_party_screen.dart';
import 'withdraw_screen.dart';

class LiveAllScreen extends StatelessWidget {
  const LiveAllScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LiveColors.bg,
      appBar: AppBar(
        backgroundColor: LiveColors.bg,
        foregroundColor: LiveColors.text,
        title: const Text('كل شاشات البث'),
      ),
      body: ListView(
        children: [
          _section('المحفظة والعملات', [
            _Item('متجر العملات', (_) => CoinShopScreen()),
            _Item('المحفظة', (_) => LiveWalletScreen(coinController: CoinController())),
            _Item('تحويل', (_) => WalletTransferScreen()),
            _Item('سحب', (_) => WithdrawScreen()),
            _Item('أرباح البث', (_) => WalletLiveEarningsScreen()),
            _Item('مكافآت يومية', (_) => DailyRewardsScreen()),
            _Item('مهام يومية', (_) => DailyQuestsScreen()),
            _Item('هدية جماعية', (_) => GroupGiftScreen()),
            _Item('هدية مرسلة', (_) => LiveGiftSentScreen()),
          ]),
          _section('المذيع', [
            _Item('لوحة المذيع', (_) => HostDashboardScreen()),
            _Item('تحليلات المذيع', (_) => HostAnalyticsScreen()),
            _Item('تحليلات متقدمة', (_) => AdvancedAnalyticsScreen()),
            _Item('تفاصيل البث', (_) => StreamDetailsAnalyticsScreen()),
            _Item('إعدادات البث', (_) => StreamSettingsScreen()),
            _Item('وضع المسرح', (_) => StageModeScreen()),
            _Item('بث تعاوني', (_) => CollaborativeStreamScreen()),
            _Item('ضيوف متعددون', (_) => MultiGuestScreen()),
            _Item('زوايا متعددة', (_) => MultiAngleLiveScreen()),
            _Item('اختيار الزاوية', (_) => MultiAngleSelectorScreen()),
            _Item('فلاتر AR', (_) => ArFilterStudioScreen()),
            _Item('رموز مخصصة', (_) => CustomEmotesScreen()),
            _Item('سحوبات', (_) => GiveawayScreen()),
            _Item('نهاية البث', (_) => LiveEndScreen(viewers: 1200, gifts: 85, durationMinutes: 47)),
          ]),
          _section('الغرف الصوتية', [
            _Item('قائمة الغرف الصوتية', (_) => VoiceRoomsFeedScreen()),
            _Item('غرفة صوتية', (_) => VoiceRoomScreen(room: mockVoiceRooms.first)),
            _Item('إنشاء غرفة', (_) => CreateAudioRoomScreen()),
            _Item('جدولة غرفة', (_) => ScheduleVoiceRoomScreen()),
            _Item('جدول متكرر', (_) => RecurringScheduleScreen()),
            _Item('غرفة خاصة', (_) => PrivateRoomScreen()),
            _Item('شراء تذكرة', (_) => TicketPurchaseScreen(roomTitle: 'غرفة VIP', price: 5.0)),
            _Item('تفاعل صوتي', (_) => VoiceReactionScreen()),
          ]),
          _section('المشاهد', [
            _Item('SetRise Live', (_) => LiveSetRiseScreen()),
            _Item('المتابَعون', (_) => LiveFollowingScreen(followCtrl: FollowController())),
            _Item('بث المعجبين', (_) => FanLiveScreen()),
            _Item('فعاليات', (_) => LiveEventsScreen()),
            _Item('معارك', (_) => LiveBattleScreen()),
            _Item('تحديات المشاهدين', (_) => ViewerChallengeScreen()),
            _Item('تقدمي', (_) => ViewerProgressScreen()),
            _Item('الشارات', (_) => ViewerBadgeCollectionScreen()),
            _Item('مشاهدة جماعية', (_) => WatchPartyScreen()),
            _Item('صورة في صورة', (_) => PipScreen()),
            _Item('إعادة بث', (_) => LiveReplayScreen(title: 'إعادة بث')),
            _Item('غرفة انتظار', (_) => LiveWaitingRoomScreen(hostName: 'أحمد', startTime: DateTime.now().add(const Duration(minutes: 30)))),
            _Item('عد تنازلي', (_) => InteractiveCountdownScreen(eventName: 'حدث مباشر', targetTime: DateTime.now().add(const Duration(hours: 2)))),
            _Item('تذكير بالبث', (_) => StreamReminderScreen()),
            _Item('إشعار بدء البث', (_) => GoLiveNotificationScreen()),
            _Item('اقتراحات ذكية', (_) => AiRecommendationsScreen()),
            _Item('متجر البث', (_) => LiveShopScreen()),
          ]),
          _section('الترتيب والاشتراكات', [
            _Item('المتصدرون', (_) => LeaderboardScreen()),
            _Item('الترتيب', (_) => LiveRankingScreen()),
            _Item('لوحة الشرف', (_) => WallOfFameScreen()),
            _Item('الاشتراك', (_) => SubscriptionScreen()),
            _Item('اشتراك شهري', (_) => MonthlySubscriptionScreen()),
          ]),
          _section('الترجمة', [
            _Item('ترجمة البث', (_) => LiveTranslationScreen()),
            _Item('ترجمة متعددة', (_) => MultiLanguageTranslationScreen()),
          ]),
          _section('الإعدادات والمساعدة', [
            _Item('إعدادات', (_) => LiveSettingsScreen()),
            _Item('إشعارات', (_) => LiveNotificationScreen()),
            _Item('الخصوصية', (_) => LivePrivacyScreen()),
            _Item('قائمة الحظر', (_) => LiveBlockListScreen()),
            _Item('بلاغ بث', (_) => LiveReportScreen()),
            _Item('إبلاغ', (_) => ReportScreen()),
            _Item('مركز النزاعات', (_) => DisputeCenterScreen()),
            _Item('ملاحظات', (_) => LiveFeedbackScreen()),
            _Item('مساعدة', (_) => HelpSupportScreen()),
            _Item('الشروط', (_) => LiveTermsScreen()),
          ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<_Item> items) {
    return ExpansionTile(
      title: Text(title, style: const TextStyle(color: LiveColors.text)),
      iconColor: LiveColors.accent,
      collapsedIconColor: LiveColors.text2,
      children: [
        for (final item in items)
          Builder(
            builder: (context) => ListTile(
              title: Text(item.label,
                  style: const TextStyle(color: LiveColors.text2)),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: item.builder),
              ),
            ),
          ),
      ],
    );
  }
}

class _Item {
  const _Item(this.label, this.builder);
  final String label;
  final WidgetBuilder builder;
}

