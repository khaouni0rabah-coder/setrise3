import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class VideoProductScreen extends StatelessWidget {
  final String productName;
  final String videoUrl;
  const VideoProductScreen({super.key, required this.productName, required this.videoUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Container(
                color: context.shopColors.surface,
                child: Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.play_circle_fill, color: context.shopColors.brandViolet, size: 80),
                    const SizedBox(height: 16),
                    Text(productName, style: TextStyle(color: context.shopColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('اضغط للتشغيل', style: TextStyle(color: context.shopColors.textSecondary)),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
      const SizedBox(width: 12),
      Text(productName, style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
