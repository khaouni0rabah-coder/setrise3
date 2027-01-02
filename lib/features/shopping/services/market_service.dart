import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../controllers/checkout_controller.dart';
import '../data/market_seed.dart';
import '../models/market_models.dart';
import 'cart_service.dart';

/// مصدر حقيقة الماركت بليس: الأدوار، ملف البائع، الإعلانات (نشر/تعديل/
/// إيقاف/بيع/حذف بتراجع)، والمشاهدات المحلية الحقيقية.
/// يراقب CheckoutController: أي طلب مؤكد يحتوي سطر mk_ يعلّم الإعلان
/// مباعًا ويزيله من السلة — بلا تعديل مسار الدفع الحالي.
class MarketService extends ChangeNotifier {
  MarketService(this._cart, this._checkout) {
    final seed = MarketSeed.build();
    _sellers = List.of(seed.sellers);
    _listings = List.of(seed.listings);
    _checkout.addListener(_syncSoldFromOrders);
  }

  final CartService _cart;
  final CheckoutController _checkout;

  late final List<SellerProfile> _sellers;
  late final List<MarketListing> _listings;
  final Set<String> _seenOrderIds = {};

  bool _disposed = false;
  bool _onboarded = false;
  final Set<MarketRole> _roles = {};
  MarketRole _activeRole = MarketRole.buyer;
  SellerProfile? _mySeller;

  MarketListing? _deletedSnapshot;
  int _deletedIndex = -1;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // ── الأدوار ──
  bool get onboarded => _onboarded;
  MarketRole get activeRole => _activeRole;
  Set<MarketRole> get roles => Set.unmodifiable(_roles);
  bool get isSellerEnabled => _roles.contains(MarketRole.seller);
  SellerProfile? get mySellerProfile => _mySeller;

  void chooseBuyer() {
    _roles.add(MarketRole.buyer);
    _activeRole = MarketRole.buyer;
    _onboarded = true;
    _notify();
  }

  SellerProfile createSellerProfile({
    required String displayName,
    required String wilaya,
    String bio = '',
  }) {
    final profile = SellerProfile(
      id: 'me_seller',
      displayName: displayName.trim(),
      wilaya: wilaya,
      bio: bio.trim(),
      rating: 0,
      ratingCount: 0,
      salesCount: 0,
      joinedAt: DateTime.now(),
    );
    _mySeller = profile;
    _sellers.add(profile);
    _roles
      ..add(MarketRole.buyer)
      ..add(MarketRole.seller);
    _activeRole = MarketRole.seller;
    _onboarded = true;
    _notify();
    return profile;
  }

  void updateMyProfile({
    required String displayName,
    required String wilaya,
    required String bio,
  }) {
    final me = _mySeller;
    if (me == null) return;
    final updated = me.copyWith(
      displayName: displayName.trim(),
      wilaya: wilaya,
      bio: bio.trim(),
    );
    _mySeller = updated;
    final i = _sellers.indexWhere((s) => s.id == me.id);
    if (i != -1) _sellers[i] = updated;
    _notify();
  }

  bool switchRole(MarketRole role) {
    if (!_roles.contains(role)) return false;
    if (_activeRole == role) return true;
    _activeRole = role;
    _notify();
    return true;
  }

  // ── الكتالوج ──
  List<SellerProfile> get sellers => UnmodifiableListView(_sellers);

  SellerProfile? sellerById(String id) {
    for (final s in _sellers) {
      if (s.id == id) return s;
    }
    return null;
  }

  MarketListing? byId(String id) {
    for (final l in _listings) {
      if (l.id == id) return l;
    }
    return null;
  }

  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();

  /// تصفح متزامن — بيانات محلية، لا تأخير مُختلق ولا شبكة.
  List<MarketListing> query({
    String query = '',
    MarketFilters filters = const MarketFilters(),
    MarketSort sort = MarketSort.newest,
    String? categoryId,
  }) {
    final nq = _norm(query);
    final list = _listings.where((l) {
      if (!l.isActive) return false;
      if (categoryId != null && l.categoryId != categoryId) return false;
      if (nq.isNotEmpty &&
          !_norm(l.title).contains(nq) &&
          !_norm(l.description).contains(nq)) {
        return false;
      }
      if (filters.condition != null && l.condition != filters.condition) {
        return false;
      }
      if (filters.wilaya != null && l.wilaya != filters.wilaya) return false;
      if (filters.offersOnly && !l.acceptsOffers) return false;
      if (filters.priceMin != null && l.price < filters.priceMin!) {
        return false;
      }
      if (filters.priceMax != null && l.price > filters.priceMax!) {
        return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case MarketSort.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case MarketSort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case MarketSort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case MarketSort.popular:
        list.sort((a, b) => b.views.compareTo(a.views));
    }
    return list;
  }

  List<MarketListing> myListings(String sellerId) {
    final list = _listings.where((l) => l.sellerId == sellerId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int activeCountFor(String sellerId) => _listings
      .where((l) => l.sellerId == sellerId && l.isActive)
      .length;

  int soldCountFor(String sellerId) => _listings
      .where((l) => l.sellerId == sellerId && l.isSold)
      .length;

  int viewsFor(String sellerId) => _listings
      .where((l) => l.sellerId == sellerId)
      .fold(0, (s, l) => s + l.views);

  // ── CRUD ──
  MarketListing publish({
    required String sellerId,
    required String title,
    required String description,
    required String categoryId,
    required ListingCondition condition,
    required double price,
    required int quantity,
    required bool acceptsOffers,
    required String wilaya,
    required int handlingDays,
    required IconData artIcon,
    required int artSeed,
    Map<String, String> specs = const {},
  }) {
    final listing = MarketListing(
      id: 'L${DateTime.now().millisecondsSinceEpoch % 100000000}',
      sellerId: sellerId,
      title: title.trim(),
      description: description.trim(),
      categoryId: categoryId,
      condition: condition,
      price: price,
      quantity: condition == ListingCondition.used ? 1 : quantity,
      acceptsOffers: acceptsOffers,
      wilaya: wilaya,
      handlingDays: handlingDays,
      artIcon: artIcon,
      artSeed: artSeed,
      galleryCount: 3,
      specs: {
        'الحالة': condition.label,
        'الموقع التقريبي': wilaya,
        'التجهيز': '$handlingDays أيام',
        ...specs,
      },
      createdAt: DateTime.now(),
      views: 0,
    );
    _listings.insert(0, listing);
    _notify();
    return listing;
  }

  void updateListing(MarketListing updated) {
    final i = _listings.indexWhere((l) => l.id == updated.id);
    if (i == -1) return;
    final old = _listings[i];
    _listings[i] = updated;
    if (old.isActive && !updated.isActive) {
      _purgeCartLines(updated.id);
    }
    _notify();
  }

  void setStatus(String id, ListingStatus status) {
    final l = byId(id);
    if (l == null || l.status == status) return;
    final wasSold = l.isSold;
    updateListing(l.copyWith(status: status));
    if (status == ListingStatus.sold && !wasSold) {
      final si = _sellers.indexWhere((s) => s.id == l.sellerId);
      if (si != -1) {
        _sellers[si] =
            _sellers[si].copyWith(salesCount: _sellers[si].salesCount + 1);
        if (_mySeller?.id == l.sellerId) _mySeller = _sellers[si];
        _notify();
      }
    }
  }

  bool get hasUndoDelete => _deletedSnapshot != null;

  void deleteListing(String id) {
    final i = _listings.indexWhere((l) => l.id == id);
    if (i == -1) return;
    _deletedSnapshot = _listings.removeAt(i);
    _deletedIndex = i;
    _purgeCartLines(id);
    _notify();
  }

  void undoDelete() {
    final snapshot = _deletedSnapshot;
    if (snapshot == null) return;
    _listings.insert(_deletedIndex.clamp(0, _listings.length), snapshot);
    _deletedSnapshot = null;
    _deletedIndex = -1;
    _notify();
  }

  void incrementView(String id) {
    final i = _listings.indexWhere((l) => l.id == id);
    if (i == -1 || !_listings[i].isActive) return;
    _listings[i] = _listings[i].copyWith(views: _listings[i].views + 1);
    _notify();
  }

  // ── ربط الدفع الحالي ──
  void _purgeCartLines(String listingId) {
    final pid = 'mk_$listingId';
    final ids = _cart.lines
        .where((l) => l.product.id == pid)
        .map((l) => l.id)
        .toList();
    if (ids.isEmpty) return;
    for (final id in ids) {
      _cart.remove(id);
    }
    // لا تراجع يعيد إعلانًا مباعًا/موقوفًا إلى السلة.
    _cart.clearUndo();
  }

  void _syncSoldFromOrders() {
    for (final order in _checkout.orders) {
      if (!_seenOrderIds.add(order.id)) continue;
      for (final line in order.lines) {
        if (!line.productId.startsWith('mk_')) continue;
        final listingId = line.productId.substring(3);
        final l = byId(listingId);
        if (l != null && !l.isSold) {
          setStatus(listingId, ListingStatus.sold);
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _checkout.removeListener(_syncSoldFromOrders);
    super.dispose();
  }
}
