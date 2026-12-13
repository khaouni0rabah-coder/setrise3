import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../controllers/sync_controller.dart';

class SyncScreen extends StatelessWidget {
  final SyncController controller;
  const SyncScreen({super.key, required this.controller});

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
                  IconButton(
                    tooltip: 'رجوع',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: ChatColors.text),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'المزامنة',
                    style: TextStyle(color: ChatColors.text, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, color: ChatColors.text2, size: 42),
                        const SizedBox(height: 12),
                        const Text(
                          'المزامنة السحابية غير متصلة',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: ChatColors.text, fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.error ?? 'المحادثات الحالية معاينة محلية. لن ندّعي مزامنة البيانات قبل ربط خادم آمن.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: ChatColors.text2, height: 1.5),
                        ),
                        const SizedBox(height: 18),
                        OutlinedButton.icon(
                          onPressed: controller.syncing
                              ? null
                              : () async {
                                  await controller.sync();
                                  if (!context.mounted) return;
                                  final error = controller.error;
                                  if (error != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(error)),
                                    );
                                  }
                                },
                          icon: controller.syncing
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.sync),
                          label: Text(controller.syncing ? 'جارٍ التحقق…' : 'التحقق من حالة المزامنة'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
