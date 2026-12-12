import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/marketplace_listing_model.dart';
import '../../chat/screens/chat.dart';
import '../../chat/models/models.dart' as chat;

class MarketplaceListingDetail extends StatelessWidget {
  final MarketplaceListingModel listing;
  const MarketplaceListingDetail({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildTopBar(context),
            const SizedBox(height: 16),
            Text(listing.title, style: TextStyle(color: context.shopColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('\$${listing.price}', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(listing.description, style: TextStyle(color: context.shopColors.textSecondary)),
            const SizedBox(height: 12),
            Row(children: [
              Icon(Icons.person, color: context.shopColors.textSecondary, size: 16),
              const SizedBox(width: 4),
              Text(listing.sellerName, style: TextStyle(color: context.shopColors.textSecondary)),
              const Spacer(),
              Text(listing.location, style: TextStyle(color: context.shopColors.textSecondary)),
            ]),
            const Spacer(),
            GestureDetector(
              onTap: () {
                final conv = chat.Conversation(
                  id: 'market_${listing.id}',
                  user: chat.User(id: listing.sellerId, name: listing.sellerName, username: '@${listing.sellerName}', avatar: '🏪', type: chat.ConvType.friend),
                  type: chat.ConvType.friend,
                  lastMessage: null, unread: 0, isArchived: false, isMuted: false, updatedAt: DateTime.now(),
                );
                Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(conversation: conv)));
              },
              child: Container(
                width: double.infinity, height: 52,
                decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                child: Center(child: Text('مراسلة البائع', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
  ]);
}
