import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_reviews.dart';
import '../widgets/review_card.dart';

class ProductReviewsScreen extends StatelessWidget {
  final String productId;
  const ProductReviewsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final reviews = mockReviews.where((r) => r.productId == productId).toList();
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: reviews.isEmpty
                  ? Center(child: Text('لا توجد تقييمات بعد', style: TextStyle(color: context.shopColors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: reviews.length,
                      itemBuilder: (_, i) => ReviewCard(review: reviews[i]),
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
      Text('التقييمات', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
