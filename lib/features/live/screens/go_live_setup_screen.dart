import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/live_audio_room_model.dart';
import '../models/live_room_model.dart';
import 'live_audio_room_screen.dart';
import 'live_room_screen.dart';
import 'schedule_live_screen.dart';
import 'stream_settings_screen.dart';

/// شاشة بدء البث: اختيار النوع والعنوان والوسوم قبل الدخول.
/// معاينة محلية حتى يتصل مزوّد بث وسيرفر.
class GoLiveSetupScreen extends StatefulWidget {
  const GoLiveSetupScreen({super.key});

  @override
  State<GoLiveSetupScreen> createState() => _GoLiveSetupScreenState();
}

class _GoLiveSetupScreenState extends State<GoLiveSetupScreen> {
  static const _types = <(String, IconData, String)>[
    ('فردي', Icons.person_outline, 'أنت وحدك أمام الكاميرا'),
    ('ضيوف متعددين', Icons.groups_outlined, 'مقاعد 4 أو 6 أو 9 للضيوف'),
    ('ألعاب', Icons.sports_esports_outlined, 'بث شاشة اللعب مع الجمهور'),
    ('صوتي', Icons.mic_outlined, 'غرفة صوتية بلا كاميرا'),
  ];
  static const _covers = ['🔴', '🎵', '🎮', '🎨', '💬', '🍳', '⚽', '📚'];
  static const _allTags = [
    'موسيقى',
    'ألعاب',
    'حوار',
    'فن',
    'طبخ',
    'رياضة',
    'تعليم',
    'تفاعل',
  ];

  final _titleCtrl = TextEditingController();
  String _type = 'فردي';
  String _cover = '🔴';
  final Set<String> _tags = {};
  bool _beauty = false;
  bool _privacy = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _start() {
    HapticFeedback.mediumImpact();
    final title =
        _titleCtrl.text.trim().isEmpty ? 'بثي المباشر' : _titleCtrl.text.trim();
    if (_type == 'صوتي') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LiveAudioRoomScreen(
            isHost: true,
            room: LiveAudioRoomModel(
              id: 'my_audio_live',
              hostId: 'u1',
              hostName: 'Ahmed K.',
              hostAvatar: '🧑',
              title: title,
              category: _tags.isEmpty ? null : _tags.first,
            ),
          ),
        ),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LiveRoomScreen(
          isHost: true,
          room: LiveRoomModel(
            id: 'my_live',
            hostId: 'u1',
            hostName: 'Ahmed K.',
            hostAvatar: '🧑',
            title: title,
            category: _type,
            tags: _tags.toList(),
            thumbnailEmoji: _cover,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('بدء بث مباشر'),
        actions: [
          IconButton(
            tooltip: 'جدولة بث قادم',
            icon: const Icon(Icons.schedule_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScheduleLiveScreen()),
            ),
          ),
          IconButton(
            tooltip: 'إعدادات البث',
            icon: const Icon(Icons.tune),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const StreamSettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'نوع البث',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.55,
              children: [
                for (final (label, icon, hint) in _types)
                  _TypeCard(
                    label: label,
                    icon: icon,
                    hint: hint,
                    selected: _type == label,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _type = label);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleCtrl,
              maxLength: 60,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'عنوان البث',
                labelStyle: TextStyle(color: Colors.white70),
                counterStyle: TextStyle(color: Colors.white38),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'صورة الغلاف',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final cover in _covers)
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _cover = cover);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutBack,
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            _cover == cover ? Colors.white : Colors.white10,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Text(cover,
                          style: const TextStyle(fontSize: 26)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'الوسوم',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in _allTags)
                  FilterChip(
                    label: Text(tag),
                    selected: _tags.contains(tag),
                    selectedColor: Colors.white,
                    checkmarkColor: Colors.black,
                    labelStyle: TextStyle(
                      color:
                          _tags.contains(tag) ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                    backgroundColor: Colors.white10,
                    side: const BorderSide(color: Colors.white12),
                    onSelected: (on) => setState(() {
                      if (on) {
                        _tags.add(tag);
                      } else {
                        _tags.remove(tag);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('فلتر تجميل',
                  style: TextStyle(color: Colors.white)),
              subtitle: const Text('يحتاج كاميرا ومزوّد بث حقيقيين',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
              value: _beauty,
              activeThumbColor: Colors.white,
              onChanged: (v) => setState(() => _beauty = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('وضع الخصوصية',
                  style: TextStyle(color: Colors.white)),
              subtitle: const Text('إخفاء الموقع من قسم القريب',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
              value: _privacy,
              activeThumbColor: Colors.white,
              onChanged: (v) => setState(() => _privacy = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(54),
              ),
              icon: const Icon(Icons.videocam),
              label: Text('ابدأ بث $_type (معاينة)'),
              onPressed: _start,
            ),
            const SizedBox(height: 10),
            const Text(
              'معاينة محلية. البث الحقيقي يحتاج مزوّد بث وسيرفر للتوكن.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.label,
    required this.icon,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.white10,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? Colors.white : Colors.white12,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.18 : 1,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? Colors.black : Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.black : Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.black54 : Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
