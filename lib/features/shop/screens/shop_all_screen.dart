// كل شاشات المتجر في مكان واحد (بيانات تجريبية).

import 'package:flutter/material.dart';

import '../data/mock_auctions.dart';
import '../data/mock_marketplace.dart';
import '../data/mock_orders.dart';
import '../data/mock_products.dart';
import '../theme/app_colors.dart';
import 'add_product_screen.dart';
import 'add_review_screen.dart';
import 'add_video_review_screen.dart';
import 'advanced_cart_screen.dart';
import 'affiliate_dashboard_screen.dart';
import 'affiliate_screen.dart';
import 'auction_bid_screen.dart';
import 'back_in_stock_alert_screen.dart';
import 'back_in_stock_screen.dart';
import 'boost_product_screen.dart';
import 'bulk_order_screen.dart';
import 'bundles_screen.dart';
import 'buy_again_screen.dart';
import 'buy_together_screen.dart';
import 'cars_screen.dart';
import 'cart_with_installments.dart';
import 'chat_with_seller_screen.dart';
import 'compare_screen.dart';
import 'coupon_screen.dart';
import 'craftsmen_screen.dart';
import 'daily_deals_screen.dart';
import 'delivery_address_screen.dart';
import 'delivery_insurance_screen.dart';
import 'delivery_tracking_screen.dart';
import 'dispute_screen.dart';
import 'electronics_screen.dart';
import 'flash_sale_screen.dart';
import 'followed_stores_screen.dart';
import 'freelance_services_screen.dart';
import 'gift_cards_screen.dart';
import 'help_center_screen.dart';
import 'image_search_screen.dart';
import 'installment_payment_screen.dart';
import 'live_auction_screen.dart';
import 'live_shopping_screen.dart';
import 'loyalty_program_screen.dart';
import 'map_tracking_screen.dart';
import 'marketplace_listing_detail.dart';
import 'notification_shop_screen.dart';
import 'order_confirmation_screen.dart';
import 'order_issue_chat.dart';
import 'order_issue_screen.dart';
import 'order_tracking_screen.dart';
import 'photo_reviews_screen.dart';
import 'price_alert_screen.dart';
import 'price_alerts_screen.dart';
import 'price_history_screen.dart';
import 'product_reviews_screen.dart';
import 'promo_codes_screen.dart';
import 'qna_screen.dart';
import 'recently_viewed_screen.dart';
import 'recommended_screen.dart';
import 'return_order_screen.dart';
import 'reviews_screen.dart';
import 'search_history_screen.dart';
import 'sell_faster_screen.dart';
import 'sell_on_setrise_screen.dart';
import 'seller_analytics_screen.dart';
import 'seller_chat_list_screen.dart';
import 'seller_dashboard_screen.dart';
import 'seller_profile_screen.dart';
import 'seller_reviews_screen.dart';
import 'shipping_info_screen.dart';
import 'shop_profile_screen.dart';
import 'shopping_lists_screen.dart';
import 'trending_now_screen.dart';
import 'user_shop_screen.dart';
import 'video_product_screen.dart';
import 'wallet_payment_screen.dart';
import 'warranty_info_screen.dart';

class ShopAllScreen extends StatelessWidget {
  const ShopAllScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = mockProducts.first;
    final sections = <Widget>[
    _section(context, 'الشراء والطلبات', [
      _Item('سلة متقدمة', (_) => AdvancedCartScreen()),
      _Item('سلة بالتقسيط', (_) => CartWithInstallments()),
      _Item('عنوان التوصيل', (_) => DeliveryAddressScreen()),
      _Item('معلومات الشحن', (_) => ShippingInfoScreen()),
      _Item('تأمين التوصيل', (_) => DeliveryInsuranceScreen()),
      _Item('الدفع بالمحفظة', (_) => WalletPaymentScreen(amount: p.price)),
      _Item('الدفع بالتقسيط', (_) => InstallmentPaymentScreen(totalAmount: p.price)),
      _Item('تأكيد الطلب', (_) => OrderConfirmationScreen(orderId: mockOrders.first.id)),
      _Item('تتبع الطلب', (_) => OrderTrackingScreen(order: mockOrders.first)),
      _Item('تتبع التوصيل', (_) => DeliveryTrackingScreen()),
      _Item('التتبع على الخريطة', (_) => MapTrackingScreen()),
      _Item('إرجاع طلب', (_) => ReturnOrderScreen()),
      _Item('مشكلة في الطلب', (_) => OrderIssueScreen()),
      _Item('محادثة المشكلة', (_) => OrderIssueChat()),
      _Item('نزاع', (_) => DisputeScreen()),
      _Item('الضمان', (_) => WarrantyInfoScreen()),
      _Item('اشتر مجدداً', (_) => BuyAgainScreen()),
      _Item('طلب بالجملة', (_) => BulkOrderScreen()),
    ]),
    _section(context, 'العروض', [
      _Item('عروض اليوم', (_) => DailyDealsScreen()),
      _Item('تخفيضات سريعة', (_) => FlashSaleScreen()),
      _Item('الكوبونات', (_) => CouponScreen()),
      _Item('أكواد الخصم', (_) => PromoCodesScreen()),
      _Item('الحزم', (_) => BundlesScreen()),
      _Item('اشتر معاً', (_) => BuyTogetherScreen()),
      _Item('بطاقات الهدايا', (_) => GiftCardsScreen()),
      _Item('برنامج الولاء', (_) => LoyaltyProgramScreen()),
      _Item('الرائج الآن', (_) => TrendingNowScreen()),
      _Item('مقترحات', (_) => RecommendedScreen()),
    ]),
    _section(context, 'الأقسام', [
      _Item('إلكترونيات', (_) => ElectronicsScreen()),
      _Item('سيارات', (_) => CarsScreen()),
      _Item('حرفيون', (_) => CraftsmenScreen()),
      _Item('خدمات حرة', (_) => FreelanceServicesScreen()),
      _Item('تسوق مباشر', (_) => LiveShoppingScreen()),
      _Item('مزاد مباشر', (_) => LiveAuctionScreen()),
      _Item('المزايدة', (_) => AuctionBidScreen(auction: mockAuctions.first)),
      _Item('تفاصيل إعلان', (_) => MarketplaceListingDetail(listing: mockMarketplace.first)),
      _Item('فيديو المنتج', (_) => VideoProductScreen(productName: p.name, videoUrl: '')),
    ]),
    _section(context, 'البحث والمتابعة', [
      _Item('بحث بالصورة', (_) => ImageSearchScreen()),
      _Item('سجل البحث', (_) => SearchHistoryScreen()),
      _Item('شوهد مؤخراً', (_) => RecentlyViewedScreen()),
      _Item('المقارنة', (_) => CompareScreen()),
      _Item('سجل الأسعار', (_) => PriceHistoryScreen()),
      _Item('إنشاء تنبيه سعر', (_) => PriceAlertScreen(currentPrice: p.price)),
      _Item('تنبيهات الأسعار', (_) => PriceAlertsScreen()),
      _Item('عاد للمخزون', (_) => BackInStockScreen()),
      _Item('تنبيه المخزون', (_) => BackInStockAlertScreen()),
      _Item('قوائم التسوق', (_) => ShoppingListsScreen()),
      _Item('متاجر أتابعها', (_) => FollowedStoresScreen()),
      _Item('إشعارات المتجر', (_) => NotificationShopScreen()),
    ]),
    _section(context, 'التقييمات والأسئلة', [
      _Item('إضافة تقييم', (_) => AddReviewScreen(productId: p.id)),
      _Item('تقييم بالفيديو', (_) => AddVideoReviewScreen()),
      _Item('التقييمات', (_) => ReviewsScreen(productId: p.id)),
      _Item('تقييمات المنتج', (_) => ProductReviewsScreen(productId: p.id)),
      _Item('تقييمات بالصور', (_) => PhotoReviewsScreen(productId: p.id)),
      _Item('تقييمات البائع', (_) => SellerReviewsScreen(sellerId: p.sellerId)),
      _Item('أسئلة وأجوبة', (_) => QnaScreen(productId: p.id)),
    ]),
    _section(context, 'البائع', [
      _Item('البيع على SetRise', (_) => SellOnSetRiseScreen()),
      _Item('إضافة منتج', (_) => AddProductScreen()),
      _Item('لوحة البائع', (_) => SellerDashboardScreen()),
      _Item('إحصائيات البائع', (_) => SellerAnalyticsScreen()),
      _Item('ملف البائع', (_) => SellerProfileScreen(sellerName: p.sellerName, rating: p.rating, productCount: 12, followers: 340)),
      _Item('صفحة المتجر', (_) => ShopProfileScreen(sellerName: p.sellerName)),
      _Item('متجر مستخدم', (_) => UserShopScreen(userName: p.sellerName)),
      _Item('محادثات البائعين', (_) => SellerChatListScreen()),
      _Item('محادثة البائع', (_) => ChatWithSellerScreen(sellerId: p.sellerId, sellerName: p.sellerName, sellerAvatar: '🏪')),
      _Item('ترويج منتج', (_) => BoostProductScreen()),
      _Item('بع أسرع', (_) => SellFasterScreen()),
      _Item('التسويق بالعمولة', (_) => AffiliateScreen()),
      _Item('أرباح العمولة', (_) => AffiliateDashboardScreen()),
    ]),
    _section(context, 'المساعدة', [
      _Item('مركز المساعدة', (_) => HelpCenterScreen()),
    ]),
    ];
    return Scaffold(
      backgroundColor: context.shopColors.background,
      appBar: AppBar(
        backgroundColor: context.shopColors.background,
        foregroundColor: context.shopColors.textPrimary,
        title: const Text('كل أقسام المتجر'),
      ),
      body: ListView(children: sections),
    );
  }

  Widget _section(BuildContext context, String title, List<_Item> items) {
    return ExpansionTile(
      title: Text(title, style: TextStyle(color: context.shopColors.textPrimary)),
      iconColor: context.shopColors.brandViolet,
      collapsedIconColor: context.shopColors.textSecondary,
      children: [
        for (final item in items)
          Builder(
            builder: (context) => ListTile(
              title: Text(item.label,
                  style: TextStyle(color: context.shopColors.textSecondary)),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: item.builder),
              ),
            ),
          ),
      ],
    );
  }
}

class _Item {
  const _Item(this.label, this.builder);
  final String label;
  final WidgetBuilder builder;
}
