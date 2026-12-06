// كل شاشات الدردشة الإضافية في مكان واحد (بيانات تجريبية).

import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../controllers/block_controller.dart';
import '../controllers/sync_controller.dart';
import '../data/conversations.dart';
import '../data/mock_bots.dart';
import 'advanced_search.dart';
import 'backup_screen.dart';
import 'blocked_users.dart';
import 'bots/bot_chat.dart';
import 'bots/bot_list.dart';
import 'broadcast.dart';
import 'calls/group_call.dart';
import 'channel_info.dart';
import 'chat_backup_info.dart';
import 'chat_lock.dart';
import 'chat_settings.dart';
import 'chat_statistics_screen.dart';
import 'conversations_screen.dart';
import 'data_storage.dart';
import 'disappearing_messages.dart';
import 'disappearing_timer.dart';
import 'export_chat.dart';
import 'group_info.dart';
import 'linked_devices.dart';
import 'muted_conversations.dart';
import 'privacy_settings.dart';
import 'quick_replies.dart';
import 'schedule_message.dart';
import 'starred_messages.dart';
import 'sync_screen.dart';
import 'voice_search.dart';
import 'wallpaper.dart';

class ChatAllScreen extends StatelessWidget {
  const ChatAllScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.bg,
      appBar: AppBar(
        backgroundColor: ChatColors.bg,
        foregroundColor: ChatColors.text,
        title: const Text('كل خيارات الدردشة'),
      ),
      body: ListView(
        children: [
          _section('الإعدادات والخصوصية', [
            _Item('إعدادات الدردشة', (_) => ChatSettingsScreen()),
            _Item('الخصوصية', (_) => PrivacySettingsScreen()),
            _Item('قفل الدردشة', (_) => ChatLockScreen()),
            _Item('الأجهزة المرتبطة', (_) => LinkedDevicesScreen()),
            _Item('التخزين والبيانات', (_) => DataStorageScreen()),
            _Item('الخلفية', (_) => WallpaperScreen()),
            _Item('الرسائل المختفية', (_) => DisappearingScreen()),
            _Item('مؤقت الاختفاء', (_) => DisappearingTimerScreen(onSet: (_) {})),
            _Item('المستخدمون المحظورون', (_) => BlockedUsersScreen(controller: BlockController())),
          ]),
          _section('النسخ والمزامنة', [
            _Item('النسخ الاحتياطي', (_) => BackupScreen()),
            _Item('معلومات النسخ الاحتياطي', (_) => ChatBackupInfoScreen()),
            _Item('المزامنة', (_) => SyncScreen(controller: SyncController())),
            _Item('تصدير المحادثة', (_) => ExportChatScreen()),
            _Item('إحصائيات الدردشة', (_) => ChatStatisticsScreen()),
          ]),
          _section('الرسائل والبحث', [
            _Item('كل المحادثات', (_) => ConversationsScreen()),
            _Item('محادثات مكتومة', (_) => MutedConversationsScreen(muted: mockConversations().where((c) => c.isMuted).toList())),
            _Item('رسائل مميزة', (_) => StarredScreen(starred: const [])),
            _Item('جدولة رسالة', (_) => ScheduleMessageScreen(onScheduled: (_, __) {})),
            _Item('ردود سريعة', (_) => QuickRepliesScreen()),
            _Item('بحث متقدم', (_) => AdvancedSearchScreen()),
            _Item('بحث صوتي', (_) => VoiceSearchScreen()),
            _Item('رسالة جماعية', (_) => BroadcastScreen()),
          ]),
          _section('المجموعات والقنوات', [
            _Item('معلومات مجموعة', (_) => GroupInfoScreen(conversation: mockConversations()[2])),
            _Item('معلومات قناة', (_) => ChannelInfoScreen(conversation: mockConversations()[3])),
            _Item('مكالمة جماعية', (_) => GroupCallScreen(groupName: 'Flutter Devs', participants: const ['Ahmed', 'Sara', 'Omar'])),
          ]),
          _section('البوتات', [
            _Item('قائمة البوتات', (_) => BotListScreen()),
            _Item('محادثة بوت', (_) => BotChatScreen(bot: mockBots.first)),
          ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<_Item> items) {
    return ExpansionTile(
      title: Text(title, style: const TextStyle(color: ChatColors.text)),
      iconColor: ChatColors.accent,
      collapsedIconColor: ChatColors.text2,
      children: [
        for (final item in items)
          Builder(
            builder: (context) => ListTile(
              title: Text(item.label,
                  style: const TextStyle(color: ChatColors.text2)),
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
