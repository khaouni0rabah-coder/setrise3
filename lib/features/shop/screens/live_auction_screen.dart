import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';

import '../theme/app_colors.dart';
import '../models/auction_model.dart';
import '../data/mock_auctions.dart';

class LiveAuctionScreen extends StatelessWidget {
  const LiveAuctionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.shopColors;
    final AuctionModel auction = mockAuctions.first;

    return Scaffold(
      backgroundColor: colors.background,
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
                    icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'مزاد مباشر',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.warning.withOpacity(0.45)),
              ),
              child: Text(
                'مزاد للمعاينة فقط. لا يتم تسجيل مزايدات أو تغيير أسعار حقيقية.',
                style: TextStyle(color: colors.textSecondary, height: 1.4),
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(auction.image, style: const TextStyle(fontSize: 80)),
                    const SizedBox(height: 16),
                    Text(
                      auction.productName,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'السعر المعروض: \$${auction.currentBid}',
                      style: TextStyle(
                        color: colors.brandViolet,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'المزايدون في بيانات المعاينة: ${auction.bidderIds.length}',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => FeatureNotice.unavailable(context, 'المزايدة'),
                      icon: const Icon(Icons.gavel),
                      label: const Text('المزايدة غير متاحة حالياً'),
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
