import 'package:flutter/material.dart';

import '../controllers/library_controller.dart';
import '../theme/app_colors.dart';

class CreatePlaylistScreen extends StatefulWidget {
  const CreatePlaylistScreen({super.key});

  @override
  State<CreatePlaylistScreen> createState() => _CreatePlaylistScreenState();
}

class _CreatePlaylistScreenState extends State<CreatePlaylistScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final LibraryController _library = LibraryController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _library.dispose();
    super.dispose();
  }

  void _create() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب اسماً لقائمة التشغيل أولاً.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final playlist = _library.createPlaylist(name);
      Navigator.pop(context, playlist);
    } catch (error) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MusicColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(children: [
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: MusicColors.text),
                ),
                const SizedBox(width: 8),
                const Text('قائمة تشغيل جديدة',
                    style: TextStyle(color: MusicColors.text,
                        fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 24),
              TextField(
                controller: _nameCtrl,
                autofocus: true,
                maxLength: 40,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _create(),
                style: const TextStyle(color: MusicColors.text),
                decoration: InputDecoration(
                  hintText: 'اسم القائمة',
                  hintStyle: TextStyle(color: MusicColors.text2.withOpacity(0.7)),
                  filled: true,
                  fillColor: MusicColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _create,
                  style: FilledButton.styleFrom(
                    backgroundColor: MusicColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2,
                              color: Colors.white))
                      : const Text('إنشاء القائمة',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
