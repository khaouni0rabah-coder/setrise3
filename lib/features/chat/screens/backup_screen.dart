import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../services/cloud_service.dart';
import '../widgets/chat_backup_tile.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final CloudService _cloud = CloudService();
  String _lastBackup = 'لا توجد نسخة سحابية';
  bool _isBackingUp = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child:
                          const Icon(Icons.arrow_back, color: ChatColors.text)),
                  const SizedBox(width: 12),
                  const Text('النسخ الاحتياطي',
                      style: TextStyle(
                          color: ChatColors.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ChatBackupTile(
                      lastBackup: _lastBackup,
                      onBackup: () async {
                        if (_isBackingUp) return;
                        setState(() => _isBackingUp = true);
                        try {
                          await _cloud.backup();
                        } catch (error) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error.toString().replaceFirst('Unsupported operation: ', ''))),
                          );
                        } finally {
                          if (mounted) setState(() => _isBackingUp = false);
                        }
                      }),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'الرسائل النصية تحفظ محلياً على هذا الجهاز. النسخ السحابي والاستعادة غير متاحين حتى ربط مزود تخزين موثوق.',
                      style: TextStyle(color: ChatColors.text2, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
