import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MapTrackingScreen extends StatelessWidget {
  const MapTrackingScreen({super.key});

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
                child: Center(child: Icon(Icons.map, size: 120, color: context.shopColors.brandViolet)),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: context.shopColors.surface, border: Border(top: BorderSide(color: context.shopColors.divider))),
              child: Row(children: [
                Icon(Icons.local_shipping, color: context.shopColors.brandViolet),
                SizedBox(width: 10),
                Text('في الطريق...', style: TextStyle(color: context.shopColors.textPrimary)),
                Spacer(),
                Text('2 كم متبقي', style: TextStyle(color: context.shopColors.textSecondary)),
              ]),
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
      Text('تتبع على الخريطة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
