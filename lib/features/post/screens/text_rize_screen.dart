import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../widgets/hashtag_suggestion.dart';
import '../widgets/privacy_selector.dart';
import '../widgets/publish_button.dart';
import '../services/hashtag_service.dart';
import '../services/draft_service.dart';
import '../models/draft_model.dart';
import 'package:setrise/core/widgets/feature_notice.dart';

class TextRizeScreen extends StatefulWidget {
  const TextRizeScreen({super.key});

  @override
  State<TextRizeScreen> createState() => _TextRizeScreenState();
}

class _TextRizeScreenState extends State<TextRizeScreen> {
  final _textCtrl = TextEditingController();
  String _hashtags = '';
  String _privacy = 'Public';
  bool _isSavingDraft = false;

  final _hashtagService = HashtagService();

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  void _publish() {
    if (_textCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب نصاً قبل محاولة النشر.')),
      );
      return;
    }
    HapticFeedback.selectionClick();
    FeatureNotice.unavailable(context, 'نشر Rize وربطه بخادم المحتوى');
  }

  Future<void> _saveDraft() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty && _hashtags.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف نصاً أو وسمًا قبل حفظ المسودة.')),
      );
      return;
    }
    setState(() => _isSavingDraft = true);
    try {
      await DraftService.instance.saveDraft(
        DraftModel(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          caption: text,
          hashtags: _hashtags.trim(),
          savedAt: DateTime.now(),
          filterSettings: <String, dynamic>{'privacy': _privacy},
        ),
      );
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
    } finally {
      if (mounted) setState(() => _isSavingDraft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PostColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: PostColors.textPrimary, size: 28),
                  ),
                  const Spacer(),
                  const Text(
                    'Text Rize',
                    style: TextStyle(
                      color: PostColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _isSavingDraft ? null : _saveDraft,
                    child: Text(_isSavingDraft ? 'جارٍ الحفظ…' : 'حفظ مسودة'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Text Field
              Expanded(
                child: TextField(
                  controller: _textCtrl,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(
                    color: PostColors.textPrimary,
                    fontSize: 16,
                    height: 1.6,
                  ),
                  decoration: InputDecoration(
                    hintText: 'What\'s on your mind?',
                    hintStyle: TextStyle(
                      color: PostColors.textSecondary.withOpacity(0.5),
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Hashtags
              HashtagSuggestion(
                suggestions: _hashtagService.getTrendingHashtags(),
                onHashtagSelected: (tag) {
                  setState(() {
                    _hashtags += ' $tag';
                  });
                },
              ),
              const SizedBox(height: 16),

              // Privacy
              Row(
                children: [
                  const Text('Privacy: ', style: TextStyle(color: PostColors.textPrimary)),
                  const SizedBox(width: 10),
                  PrivacySelector(
                    selectedPrivacy: _privacy,
                    onPrivacyChanged: (p) => setState(() => _privacy = p),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Publish Button
              PublishButton(
                onPressed: _publish,
                label: 'النشر غير متاح حالياً',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
