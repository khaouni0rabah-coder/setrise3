import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LiveShoppingScreen extends StatefulWidget {
  const LiveShoppingScreen({super.key});

  @override
  State<LiveShoppingScreen> createState() => _LiveShoppingScreenState();
}

class _LiveShoppingScreenState extends State<LiveShoppingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Stack(
                children: [
                  Container(color: context.shopColors.surface, child: Center(child: Icon(Icons.live_tv, size: 120, color: context.shopColors.brandViolet))),
                  Positioned(
                    bottom: 16, left: 16, right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: context.shopColors.background.withOpacity(0.8), borderRadius: BorderRadius.circular(14)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: context.shopColors.social, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text('بث مباشر', style: TextStyle(color: context.shopColors.social, fontWeight: FontWeight.w600)),
                          const Spacer(),
                          Text('1.2K مشاهدة', style: TextStyle(color: context.shopColors.textSecondary)),
                        ]),
                        const SizedBox(height: 8),
                        Text('منتج اليوم: ساعة ذكية', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w700)),
                        Text('\$199 فقط اليوم', style: TextStyle(color: context.shopColors.brandViolet)),
                      ]),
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

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
      const SizedBox(width: 12),
      Text('تسوق مباشر', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
