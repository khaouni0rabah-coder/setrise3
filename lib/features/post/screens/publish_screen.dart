import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../models/draft_model.dart';
import '../data/filters_data.dart';
import '../services/draft_service.dart';
import '../services/local_post_service.dart';
import 'local_post_viewer_screen.dart';

class PublishScreen extends StatefulWidget {
  final String mediaPath;
  final bool isVideo;
  final PostFilter filter;
  final double filterIntensity;
  final String? musicTrack;
  final String? product;
  final String? location;
  final String? mentionedUser;

  const PublishScreen({
    super.key,
    required this.mediaPath,
    required this.isVideo,
    required this.filter,
    required this.filterIntensity,
    this.musicTrack,
    this.product,
    this.location,
    this.mentionedUser,
  });

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _captionCtrl = TextEditingController();
  String _hashtags = '';
  String _privacy = 'Public'; // Public, Friends, Private
  bool _shareToRize = false;
  DateTime? _scheduledTime;

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    HapticFeedback.selectionClick();
    // Device-only publish: saved on this phone, nothing is uploaded yet.
    final caption = _captionCtrl.text.trim();
    try {
      final post = await LocalPostService.instance.add(
        sourcePath: widget.mediaPath,
        isVideo: widget.isVideo,
        caption: caption,
        music: widget.musicTrack,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LocalPostViewerScreen(
            mediaPath: post.path,
            isVideo: post.isVideo,
            caption: post.caption,
            musicTrack: post.music,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ المنشور: $e')),
      );
    }
  }

  Future<void> _schedulePost() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (!mounted || time == null) return;
    setState(() {
      _scheduledTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم اختيار موعد مقترح فقط؛ لم تتم جدولة النشر فعلياً.')),
    );
  }

  Future<void> _saveDraft() async {
    final draft = DraftModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      mediaPath: widget.mediaPath,
      caption: _captionCtrl.text.trim(),
      hashtags: _hashtags,
      musicTrackId: widget.musicTrack,
      productId: widget.product,
      location: widget.location,
      savedAt: DateTime.now(),
      filterSettings: <String, dynamic>{
        'filter': widget.filter.name,
        'intensity': widget.filterIntensity,
        'scheduledTimePreview': _scheduledTime?.toIso8601String(),
        'privacy': _privacy,
        'shareToRize': _shareToRize,
      },
    );
    try {
      await DraftService.instance.saveDraft(draft);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ المسودة محلياً على هذا الجهاز.')),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذّر حفظ المسودة: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PostColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios, color: PostColors.textPrimary, size: 22),
                  ),
                  const Spacer(),
                  const Text('New Post', style: TextStyle(color: PostColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _saveDraft,
                    child: const Text('Draft', style: TextStyle(color: PostColors.textSecondary, fontSize: 14)),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Caption
              TextField(
                controller: _captionCtrl,
                maxLines: 4,
                style: const TextStyle(color: PostColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Write a caption...',
                  hintStyle: TextStyle(color: PostColors.textSecondary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: PostColors.surface,
                ),
              ),
              const SizedBox(height: 12),

              // Hashtags
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: PostColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _hashtags.isEmpty ? '#trending #setrise' : _hashtags,
                        style: TextStyle(color: _hashtags.isEmpty ? PostColors.textSecondary : PostColors.textPrimary),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _hashtags = '#trending #explore #setrise');
                    },
                    child: const Text('Suggest', style: TextStyle(color: PostColors.accent)),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Privacy
              Row(
                children: [
                  const Text('Privacy: ', style: TextStyle(color: PostColors.textPrimary)),
                  DropdownButton<String>(
                    value: _privacy,
                    dropdownColor: PostColors.surface,
                    style: const TextStyle(color: PostColors.textPrimary),
                    onChanged: (v) => setState(() => _privacy = v!),
                    items: const [
                      DropdownMenuItem(value: 'Public', child: Text('Public')),
                      DropdownMenuItem(value: 'Friends', child: Text('Friends')),
                      DropdownMenuItem(value: 'Private', child: Text('Private')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Share to Rize toggle
              Row(
                children: [
                  const Text('Also post to Rize', style: TextStyle(color: PostColors.textPrimary)),
                  const Spacer(),
                  Switch(
                    value: _shareToRize,
                    onChanged: (v) => setState(() => _shareToRize = v),
                    activeColor: PostColors.accent,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Schedule
              GestureDetector(
                onTap: _schedulePost,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PostColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule, color: PostColors.textPrimary),
                      const SizedBox(width: 10),
                      Text(
                        _scheduledTime == null
                            ? 'Schedule for later'
                            : 'موعد مقترح (غير مجدول): ${_scheduledTime!.toLocal().toString().substring(0, 16)}',
                        style: TextStyle(color: _scheduledTime == null ? PostColors.textSecondary : PostColors.accent),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Publish button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PostColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _publish,
                  child: const Text('Publish Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
