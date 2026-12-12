import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PriceHistoryScreen extends StatelessWidget {
  const PriceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('📈', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text('سجل الأسعار', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('أدنى سعر خلال 30 يوم: \$150\nأعلى سعر: \$200', style: TextStyle(color: context.shopColors.textSecondary)),
                ]),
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
      Text('تاريخ السعر', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
