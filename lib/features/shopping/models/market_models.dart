import 'package:flutter/material.dart';

import 'catalog_models.dart';

/// نماذج السوق الموحّد: الأدوار، ملف البائع، إعلان الماركت بليس.
/// الإعلان يتحول لـ Product عبر toProduct() ليعبر نفس سلة/دفع/طلبات
/// المتجر الحالي — مصدر حقيقة واحد، بلا مسار شراء موازٍ.
/// ملاحظة عملة: العملة التجريبية موحّدة مع المتجر (ShopConstants.currency)
/// حتى لا تختلط عملتان في سلة واحدة؛ تُضبط نهائيًا مع الباك إند.

enum MarketRole { buyer, seller, merchant }

extension MarketRoleX on MarketRole {
  String get label => switch (this) {
        MarketRole.buyer => 'مشتري',
        MarketRole.seller => 'بائع',
        MarketRole.merchant => 'تاجر رسمي',
      };

  String get tagline => switch (this) {
        MarketRole.buyer => 'تصفح واشترِ من عوالم السوق الأربعة',
        MarketRole.seller => 'انشر إعلاناتك واستقبل العروض',
        MarketRole.merchant => 'لوحة متجر رسمية بمخزون وطلبات',
      };

  IconData get icon => switch (this) {
        MarketRole.buyer => Icons.storefront_rounded,
        MarketRole.seller => Icons.sell_rounded,
        MarketRole.merchant => Icons.verified_rounded,
      };
}

enum ListingCondition { brandNew, used, refurbished }

extension ListingConditionX on ListingCondition {
  String get label => switch (this) {
        ListingCondition.brandNew => 'جديد',
        ListingCondition.used => 'مستعمل',
        ListingCondition.refurbished => 'مجدّد',
      };

  IconData get icon => switch (this) {
        ListingCondition.brandNew => Icons.fiber_new_rounded,
        ListingCondition.used => Icons.history_rounded,
        ListingCondition.refurbished => Icons.autorenew_rounded,
      };
}

enum ListingStatus { active, paused, sold }

extension ListingStatusX on ListingStatus {
  String get label => switch (this) {
        ListingStatus.active => 'نشط',
        ListingStatus.paused => 'موقوف',
        ListingStatus.sold => 'مباع',
      };

  IconData get icon => switch (this) {
        ListingStatus.active => Icons.visibility_rounded,
        ListingStatus.paused => Icons.pause_circle_rounded,
        ListingStatus.sold => Icons.task_alt_rounded,
      };
}

enum MarketSort { newest, priceLow, priceHigh, popular }

extension MarketSortX on MarketSort {
  String get label => switch (this) {
        MarketSort.newest => 'الأحدث',
        MarketSort.priceLow => 'السعر: الأقل أولًا',
        MarketSort.priceHigh => 'السعر: الأعلى أولًا',
        MarketSort.popular => 'الأكثر مشاهدة',
      };

  IconData get icon => switch (this) {
        MarketSort.newest => Icons.auto_awesome_rounded,
        MarketSort.priceLow => Icons.south_rounded,
        MarketSort.priceHigh => Icons.north_rounded,
        MarketSort.popular => Icons.local_fire_department_rounded,
      };
}

/// ولايات جزائرية — موقع الإعلان تقريبي كما في الخطة.
const List<String> kWilayas = [
  'الجزائر العاصمة',
  'وهران',
  'قسنطينة',
  'عنابة',
  'سطيف',
  'باتنة',
  'بجاية',
  'تلمسان',
  'ورقلة',
  'البليدة',
];

class SellerProfile {
  const SellerProfile({
    required this.id,
    required this.displayName,
    required this.wilaya,
    required this.bio,
    required this.rating,
    required this.ratingCount,
    required this.salesCount,
    required this.joinedAt,
    this.isMerchant = false,
  });

  final String id;
  final String displayName;
  final String wilaya;
  final String bio;
  final double rating;
  final int ratingCount;
  final int salesCount;
  final DateTime joinedAt;
  final bool isMerchant;

  SellerProfile copyWith({
    String? displayName,
    String? wilaya,
    String? bio,
    double? rating,
    int? ratingCount,
    int? salesCount,
  }) =>
      SellerProfile(
        id: id,
        displayName: displayName ?? this.displayName,
        wilaya: wilaya ?? this.wilaya,
        bio: bio ?? this.bio,
        rating: rating ?? this.rating,
        ratingCount: ratingCount ?? this.ratingCount,
        salesCount: salesCount ?? this.salesCount,
        joinedAt: joinedAt,
        isMerchant: isMerchant,
      );
}

class MarketListing {
  const MarketListing({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.condition,
    required this.price,
    required this.quantity,
    required this.acceptsOffers,
    required this.wilaya,
    required this.handlingDays,
    required this.artIcon,
    required this.artSeed,
    required this.galleryCount,
    required this.specs,
    required this.createdAt,
    required this.views,
    this.status = ListingStatus.active,
  });

  final String id;
  final String sellerId;
  final String title;
  final String description;
  final String categoryId;
  final ListingCondition condition;
  final double price;
  final int quantity; // المستعمل قطعة واحدة دائمًا
  final bool acceptsOffers;
  final String wilaya;
  final int handlingDays;
  final IconData artIcon;
  final int artSeed;
  final int galleryCount;
  final Map<String, String> specs;
  final DateTime createdAt;
  final int views;
  final ListingStatus status;

  bool get isActive => status == ListingStatus.active;
  bool get isSold => status == ListingStatus.sold;
  int get availableStock => isActive ? quantity : 0;

  /// جسر إلى مسار الشراء الحالي: نفس السلة، نفس الدفع عند الاستلام،
  /// نفس الطلبات. المعرّف mk_ يميز سطر الإعلان في الطلبات.
  Product toProduct(String sellerName) => Product(
        id: 'mk_$id',
        title: title,
        brand: sellerName,
        categoryId: categoryId,
        price: price,
        rating: 0,
        reviewCount: 0,
        ratingCounts: const {},
        soldCount: 0,
        stock: availableStock,
        freeShipping: false,
        codAvailable: true,
        shipsInDays: handlingDays,
        description: description,
        specs: specs,
        tags: [condition.label, wilaya],
        artIcon: artIcon,
        artSeed: artSeed,
        galleryCount: galleryCount,
        variantGroups: const [],
      );

  MarketListing copyWith({
    String? title,
    String? description,
    String? categoryId,
    ListingCondition? condition,
    double? price,
    int? quantity,
    bool? acceptsOffers,
    String? wilaya,
    int? handlingDays,
    IconData? artIcon,
    int? artSeed,
    Map<String, String>? specs,
    ListingStatus? status,
    int? views,
  }) =>
      MarketListing(
        id: id,
        sellerId: sellerId,
        title: title ?? this.title,
        description: description ?? this.description,
        categoryId: categoryId ?? this.categoryId,
        condition: condition ?? this.condition,
        price: price ?? this.price,
        quantity: quantity ?? this.quantity,
        acceptsOffers: acceptsOffers ?? this.acceptsOffers,
        wilaya: wilaya ?? this.wilaya,
        handlingDays: handlingDays ?? this.handlingDays,
        artIcon: artIcon ?? this.artIcon,
        artSeed: artSeed ?? this.artSeed,
        galleryCount: galleryCount,
        specs: specs ?? this.specs,
        createdAt: createdAt,
        views: views ?? this.views,
        status: status ?? this.status,
      );
}

class MarketFilters {
  const MarketFilters({
    this.condition,
    this.wilaya,
    this.offersOnly = false,
    this.priceMin,
    this.priceMax,
  });

  final ListingCondition? condition;
  final String? wilaya;
  final bool offersOnly;
  final double? priceMin;
  final double? priceMax;

  int get activeCount {
    var n = 0;
    if (condition != null) n++;
    if (wilaya != null) n++;
    if (offersOnly) n++;
    if (priceMin != null || priceMax != null) n++;
    return n;
  }

  bool get isActive => activeCount > 0;

  MarketFilters copyWith({
    ListingCondition? condition,
    String? wilaya,
    bool? offersOnly,
    double? priceMin,
    double? priceMax,
    bool clearCondition = false,
    bool clearWilaya = false,
    bool clearPrice = false,
  }) =>
      MarketFilters(
        condition: clearCondition ? null : (condition ?? this.condition),
        wilaya: clearWilaya ? null : (wilaya ?? this.wilaya),
        offersOnly: offersOnly ?? this.offersOnly,
        priceMin: clearPrice ? null : (priceMin ?? this.priceMin),
        priceMax: clearPrice ? null : (priceMax ?? this.priceMax),
      );
}
