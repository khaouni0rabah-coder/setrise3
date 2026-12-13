import 'package:flutter/material.dart';
import '../../../core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../models/auction_model.dart';

class AuctionDetailScreen extends StatelessWidget {
  final AuctionModel auction;
  const AuctionDetailScreen({super.key, required this.auction});

  @override
  Widget build(BuildContext context) {
    final colors = context.shopColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                IconButton(
                  tooltip: 'رجوع',
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                ),
                const SizedBox(width: 8),
                Text('تفاصيل المزاد', style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.warning.withOpacity(0.45)),
                      ),
                      child: Text(
                        'بيانات المزاد تجريبية. المزايدة الحقيقية تحتاج خادم مزادات متصلاً.',
                        style: TextStyle(color: colors.textSecondary, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(auction.image, style: const TextStyle(fontSize: 100)),
                    const SizedBox(height: 16),
                    Text(auction.productName, style: TextStyle(color: colors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('السعر المعروض: \$${auction.currentBid}', style: TextStyle(color: colors.brandViolet, fontSize: 28, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text('عدد المزايدين في بيانات المعاينة: ${auction.bidderIds.length}', style: TextStyle(color: colors.textSecondary)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () => FeatureNotice.unavailable(context, 'المزايدة'),
                        child: const Text('المزايدة غير متاحة حالياً'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
