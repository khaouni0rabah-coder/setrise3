import 'package:flutter/material.dart';

/// نماذج الكتالوج: منتج، تقييم، فئة، خيارات، بانر — كلها immutable.
/// بيانات العرض (اسم/صورة/شارة) منفصلة عن الهوية الثابتة (id).

class ShopCategory {
  const ShopCategory({
    required this.id,
    required this.name,
    required this.icon,
  });

  final String id;
  final String name;
  final IconData icon;
}

class VariantOption {
  const VariantOption({
    required this.id,
    required this.label,
    this.priceDelta = 0,
    this.swatch,
  });

  final String id;
  final String label;
  final double priceDelta;
  final Color? swatch;
}

class VariantGroup {
  const VariantGroup({
    required this.id,
    required this.name,
    required this.options,
  });

  final String id;
  final String name;
  final List<VariantOption> options;
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.categoryId,
    required this.price,
    this.compareAtPrice,
    required this.rating,
    required this.reviewCount,
    required this.ratingCounts,
    required this.soldCount,
    required this.stock,
    required this.freeShipping,
    required this.codAvailable,
    required this.shipsInDays,
    required this.description,
    required this.specs,
    required this.tags,
    required this.artIcon,
    required this.artSeed,
    required this.galleryCount,
    required this.variantGroups,
    this.isFlashDeal = false,
    this.flashEndsAt,
  });

  final String id;
  final String title;
  final String brand;
  final String categoryId;
  final double price;
  final double? compareAtPrice;
  final double rating;
  final int reviewCount;
  final Map<int, int> ratingCounts; // 5→1 : عدد التقييمات لكل نجمة
  final int soldCount;
  final int stock;
  final bool freeShipping;
  final bool codAvailable; // الدفع عند الاستلام متاح لهذا المنتج؟
  final int shipsInDays;
  final String description;
  final Map<String, String> specs;
  final List<String> tags;

  /// نظام الرسم التجاري: كل منتج يحمل فنًا متجهيًا مولّدًا من بذرته —
  /// هوية بصرية متسقة بدل صور عشوائية لا تمثل المنتج.
  final IconData artIcon;
  final int artSeed;
  final int galleryCount;

  final List<VariantGroup> variantGroups;
  final bool isFlashDeal;
  final DateTime? flashEndsAt;

  bool get hasDiscount =>
      compareAtPrice != null && compareAtPrice! > price;

  int get discountPercent => hasDiscount
      ? ((1 - price / compareAtPrice!) * 100).round()
      : 0;

  String get discountLabel => '-$discountPercent%';

  bool get lowStock => stock > 0 && stock <= 10;
  bool get outOfStock => stock <= 0;

  Product copyWith({
    double? rating,
    int? reviewCount,
    Map<int, int>? ratingCounts,
    int? stock,
  }) {
    return Product(
      id: id,
      title: title,
      brand: brand,
      categoryId: categoryId,
      price: price,
      compareAtPrice: compareAtPrice,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      ratingCounts: ratingCounts ?? this.ratingCounts,
      soldCount: soldCount,
      stock: stock ?? this.stock,
      freeShipping: freeShipping,
      codAvailable: codAvailable,
      shipsInDays: shipsInDays,
      description: description,
      specs: specs,
      tags: tags,
      artIcon: artIcon,
      artSeed: artSeed,
      galleryCount: galleryCount,
      variantGroups: variantGroups,
      isFlashDeal: isFlashDeal,
      flashEndsAt: flashEndsAt,
    );
  }
}

class Review {
  const Review({
    required this.id,
    required this.productId,
    required this.author,
    required this.rating,
    required this.text,
    required this.date,
    required this.verifiedPurchase,
    required this.helpfulCount,
    this.photos = 0,
    this.variantLabel,
  });

  final String id;
  final String productId;
  final String author;
  final int rating; // 1..5
  final String text;
  final DateTime date;
  final bool verifiedPurchase;
  final int helpfulCount;
  final int photos;
  final String? variantLabel;

  Review copyWith({int? helpfulCount}) => Review(
        id: id,
        productId: productId,
        author: author,
        rating: rating,
        text: text,
        date: date,
        verifiedPurchase: verifiedPurchase,
        helpfulCount: helpfulCount ?? this.helpfulCount,
        photos: photos,
        variantLabel: variantLabel,
      );
}

enum SortOption { popular, newest, priceLow, priceHigh, rating, discount }

extension SortOptionX on SortOption {
  String get label => switch (this) {
        SortOption.popular => 'الأكثر مبيعًا',
        SortOption.newest => 'الأحدث',
        SortOption.priceLow => 'السعر: الأقل أولًا',
        SortOption.priceHigh => 'السعر: الأعلى أولًا',
        SortOption.rating => 'الأعلى تقييمًا',
        SortOption.discount => 'أقوى خصم',
      };

  IconData get icon => switch (this) {
        SortOption.popular => Icons.local_fire_department_rounded,
        SortOption.newest => Icons.auto_awesome_rounded,
        SortOption.priceLow => Icons.south_rounded,
        SortOption.priceHigh => Icons.north_rounded,
        SortOption.rating => Icons.star_rounded,
        SortOption.discount => Icons.percent_rounded,
      };
}

enum ReviewSort { newest, helpful, highest, lowest }

extension ReviewSortX on ReviewSort {
  String get label => switch (this) {
        ReviewSort.newest => 'الأحدث',
        ReviewSort.helpful => 'الأكثر إفادة',
        ReviewSort.highest => 'الأعلى تقييمًا',
        ReviewSort.lowest => 'الأدنى تقييمًا',
      };
}

enum BannerKind { deal, coupon, cod }

class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.kind,
    this.code,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final BannerKind kind;
  final String? code;
}
