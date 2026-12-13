import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../data/mock_date_users.dart';
import 'blind_date_screen.dart';
import 'daily_questions_screen.dart';
import 'date_preferences_screen.dart';
import 'date_profile_screen.dart';
import 'date_safety_screen.dart';
import 'date_spots_screen.dart';
import 'date_stories_screen.dart';
import 'date_verification_screen.dart';
import 'edit_date_profile_screen.dart';
import 'match_screen.dart';
import 'my_date_profile_screen.dart';
import 'speed_date_screen.dart';
import 'travel_mode_screen.dart';
import 'tabs/discover_tab.dart';
import 'tabs/matches_tab.dart';

/// مركز يربط كل شاشات المواعدة (النسخة القديمة v1) بالتطبيق.
class DateAllScreen extends StatelessWidget {
  const DateAllScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final user = mockDateUsers.first;
    final sections = <String, List<(String, IconData, Widget)>>{
      'أنماط المواعدة': [
        ('موعد أعمى', Icons.visibility_off, const BlindDateScreen()),
        ('موعد سريع', Icons.flash_on, const SpeedDateScreen()),
        ('اكتشاف (قديم)', Icons.explore, Scaffold(body: DiscoverTab(onNewMatch: () => FeatureNotice.unavailable(context, 'فتح محادثة التطابق')))),
        ('التطابقات (قديم)', Icons.favorite, const Scaffold(body: MatchesTab())),
        ('شاشة تطابق', Icons.celebration, MatchScreen(matchedUser: user)),
      ],
      'الملف الشخصي': [
        ('ملفي', Icons.person, const MyDateProfileScreen()),
        ('تعديل الملف', Icons.edit, const EditDateProfileScreen()),
        ('ملف ${user.name}', Icons.badge, DateProfileScreen(user: user)),
        ('التفضيلات', Icons.tune, const DatePreferencesScreen()),
        ('التوثيق', Icons.verified_user, const DateVerificationScreen()),
      ],
      'الأمان والسفر': [
        ('الأمان', Icons.shield, const DateSafetyScreen()),
        ('وضع السفر', Icons.flight_takeoff, const TravelModeScreen()),
      ],
      'استكشاف': [
        ('القصص', Icons.auto_stories, const DateStoriesScreen()),
        ('أماكن المواعدة', Icons.place, const DateSpotsScreen()),
        ('الأسئلة اليومية', Icons.help_outline, const DailyQuestionsScreen()),
      ],
    };

    return Scaffold(
      appBar: AppBar(title: const Text('كل شاشات المواعدة')),
      body: ListView(
        children: [
          for (final e in sections.entries)
            ExpansionTile(
              initiallyExpanded: true,
              title: Text(e.key),
              children: [
                for (final s in e.value)
                  ListTile(
                    leading: Icon(s.$2),
                    title: Text(s.$1),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => _open(context, s.$3),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
