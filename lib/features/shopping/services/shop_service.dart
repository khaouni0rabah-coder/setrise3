import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/shop_seed.dart';
import '../models/catalog_models.dart';
import '../models/commerce_models.dart';

class ProductPage {
  const ProductPage({
    required this.items,
    required this.page,
    required this.hasMore,
    required this.total,
  });

  final List<Product> items;
  final int page;
  final bool hasMore;
  final int total;
}

class ReviewPage {
  const ReviewPage({
    required this.items,
    required this.hasMore,
    required this.average,
    required this.counts,
    required this.total,
  });

  final List<Review> items;
  final bool hasMore;
  final double average;
  final Map<int, int> counts;
  final int total;
}

/// مستودع الكتالوج — مصدر الحقيقة للمنتجات والتقييمات والمفضلة.
/// بيانات محلية مزروعة بصدق مع زمن استجابة محاكى؛ لا انتحال شبكة حقيقية.
class ShopService extends ChangeNotifier {
  ShopService() : _seed = ShopSeed.build() {
    _products = List.of(_seed.products);
    _reviews = List.of(_seed.reviews);
  }

  final ShopSeedData _seed;
  late final List<Product> _products;
  late final List<Review> _reviews;
  final Set<String> _wishlist = {'p01', 'p15', 'p21'};
  final Set<String> _helpfulMarked = {};
  final Random _rng = Random(7);

  // ── مزامنة للواجهات ──
  List<ShopCategory> get categories => UnmodifiableListView(_seed.categories);
  List<PromoBanner> get banners => UnmodifiableListView(_seed.banners);
  List<Coupon> get coupons => UnmodifiableListView(_seed.coupons);
  List<Address> get seedAddresses => UnmodifiableListView(_seed.addresses);
  int get wishlistCount => _wishlist.length;
  List<Product> get wishlistProducts => UnmodifiableListView(
      _products.where((p) => _wishlist.contains(p.id)).toList());

  Product? byIdSync(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool isWishlisted(String id) => _wishlist.contains(id);

  void toggleWishlist(String id) {
    if (!_wishlist.remove(id)) _wishlist.add(id);
    notifyListeners();
  }

  Future<T> _respond<T>(T Function() work) async {
    await Future<void>.delayed(
        Duration(milliseconds: 160 + _rng.nextInt(220)));
    return work();
  }

  /// تطبيع عربي خفيف للبحث: همزات/تاء مربوطة/ألف مقصورة.
  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();

  bool _matches(Product p, String q) {
    if (q.isEmpty) return true;
    final nq = _norm(q);
    return _norm(p.title).contains(nq) ||
        _norm(p.brand).contains(nq) ||
        p.tags.any((t) => _norm(t).contains(nq));
  }

  Future<ProductPage> fetchProducts({
    String query = '',
    String? categoryId,
    ShopFilters filters = const ShopFilters(),
    SortOption sort = SortOption.popular,
    int page = 0,
    int pageSize = 10,
  }) {
    return _respond(() {
      var list = _products.where((p) {
        if (categoryId != null && p.categoryId != categoryId) return false;
        if (!_matches(p, query)) return false;
        if (filters.freeShippingOnly && !p.freeShipping) return false;
        if (filters.codOnly && !p.codAvailable) return false;
        if (filters.dealsOnly && !p.hasDiscount) return false;
        if (filters.minRating != null && p.rating < filters.minRating!) {
          return false;
        }
        if (filters.priceMin != null && p.price < filters.priceMin!) {
          return false;
        }
        if (filters.priceMax != null && p.price > filters.priceMax!) {
          return false;
        }
        return true;
      }).toList();

      switch (sort) {
        case SortOption.popular:
          list.sort((a, b) => b.soldCount.compareTo(a.soldCount));
        case SortOption.newest:
          list.sort((a, b) => b.id.compareTo(a.id));
        case SortOption.priceLow:
          list.sort((a, b) => a.price.compareTo(b.price));
        case SortOption.priceHigh:
          list.sort((a, b) => b.price.compareTo(a.price));
        case SortOption.rating:
          list.sort((a, b) {
            final r = b.rating.compareTo(a.rating);
            return r != 0 ? r : b.reviewCount.compareTo(a.reviewCount);
          });
        case SortOption.discount:
          list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
      }

      final start = page * pageSize;
      if (start >= list.length) {
        return ProductPage(items: const [], page: page, hasMore: false, total: list.length);
      }
      final end = (start + pageSize).clamp(0, list.length);
      return ProductPage(
        items: list.sublist(start, end),
        page: page,
        hasMore: end < list.length,
        total: list.length,
      );
    });
  }

  Future<List<String>> suggestions(String query) {
    return _respond(() {
      if (query.trim().isEmpty) return const <String>[];
      final nq = _norm(query);
      final out = <String>{};
      for (final p in _products) {
        if (_norm(p.brand).contains(nq)) out.add(p.brand);
        for (final t in p.tags) {
          if (_norm(t).contains(nq)) out.add(t);
        }
        if (_norm(p.title).contains(nq)) {
          out.add(p.title.length > 42
              ? '${p.title.substring(0, 42)}…'
              : p.title);
        }
        if (out.length >= 6) break;
      }
      return out.take(6).toList();
    });
  }

  Future<Product?> product(String id) => _respond(() => byIdSync(id));

  Future<List<Product>> flashDeals() => _respond(() => _products
      .where((p) =>
          p.isFlashDeal &&
          p.flashEndsAt != null &&
          p.flashEndsAt!.isAfter(DateTime.now()))
      .toList());

  Future<List<Product>> related(String productId) => _respond(() {
    final origin = byIdSync(productId);
    if (origin == null) return const [];
    final list = _products
        .where((p) => p.categoryId == origin.categoryId && p.id != productId)
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return list.take(6).toList();
  });

  Future<ReviewPage> reviews(
    String productId, {
    int? starFilter,
    bool withPhotos = false,
    ReviewSort sort = ReviewSort.helpful,
    int page = 0,
    int pageSize = 6,
  }) {
    return _respond(() {
      final product = byIdSync(productId);
      var list = _reviews.where((r) {
        if (r.productId != productId) return false;
        if (starFilter != null && r.rating != starFilter) return false;
        if (withPhotos && r.photos == 0) return false;
        return true;
      }).toList();

      switch (sort) {
        case ReviewSort.newest:
          list.sort((a, b) => b.date.compareTo(a.date));
        case ReviewSort.helpful:
          list.sort((a, b) => b.helpfulCount.compareTo(a.helpfulCount));
        case ReviewSort.highest:
          list.sort((a, b) => b.rating.compareTo(a.rating));
        case ReviewSort.lowest:
          list.sort((a, b) => a.rating.compareTo(b.rating));
      }

      final start = page * pageSize;
      final end = (start + pageSize).clamp(0, list.length);
      return ReviewPage(
        items: start >= list.length ? const [] : list.sublist(start, end),
        hasMore: end < list.length,
        average: product?.rating ?? 0,
        counts: product?.ratingCounts ?? const {},
        total: product?.reviewCount ?? list.length,
      );
    });
  }

  bool isHelpfulMarked(String reviewId) => _helpfulMarked.contains(reviewId);

  /// تبديل "مفيد" — مرة واحدة لكل جلسة، قابل للإلغاء، يحدّث المصدر.
  bool toggleHelpful(String reviewId) {
    final index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index == -1) return false;
    final marked = _helpfulMarked.remove(reviewId);
    final current = _reviews[index];
    _reviews[index] = current.copyWith(
      helpfulCount:
          (current.helpfulCount + (marked ? -1 : 1)).clamp(0, 1 << 31),
    );
    if (!marked) _helpfulMarked.add(reviewId);
    notifyListeners();
    return !marked;
  }

  Future<Review> submitReview({
    required String productId,
    required int rating,
    required String text,
    required String author,
  }) {
    return _respond(() {
      final review = Review(
        id: 'r${DateTime.now().millisecondsSinceEpoch}',
        productId: productId,
        author: author.trim().isEmpty ? 'مستخدم SetRise' : author.trim(),
        rating: rating.clamp(1, 5),
        text: text.trim(),
        date: DateTime.now(),
        verifiedPurchase: false,
        helpfulCount: 0,
      );
      _reviews.insert(0, review);

      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        final p = _products[index];
        final newCount = p.reviewCount + 1;
        final newAvg = (p.rating * p.reviewCount + review.rating) / newCount;
        final counts = Map<int, int>.of(p.ratingCounts);
        counts[review.rating] = (counts[review.rating] ?? 0) + 1;
        _products[index] = p.copyWith(
          rating: newAvg,
          reviewCount: newCount,
          ratingCounts: counts,
        );
      }
      notifyListeners();
      return review;
    });
  }

  /// خصم المخزون بعد طلب مؤكد — الحالة تعيش عبر الجلسة كلها.
  void reserveStock(String productId, int quantity) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return;
    final p = _products[index];
    _products[index] =
        p.copyWith(stock: (p.stock - quantity).clamp(0, 1 << 31));
    notifyListeners();
  }
}
