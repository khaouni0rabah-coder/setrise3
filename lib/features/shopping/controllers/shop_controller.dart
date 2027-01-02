import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/shop_service.dart';

/// متحكم الكتالوج: بحث مؤجل، فلاتر، فرز، وترقيم صفحات بحراسة كاملة
/// ضد السباقات والنتائج القديمة والطلبات المكررة (مهارة Infinite Feed).
class ShopController extends ChangeNotifier {
  ShopController(this._service) {
    _refresh();
    _loadFlashDeals();
  }

  final ShopService _service;

  String _query = '';
  String? _categoryId;
  SortOption _sort = SortOption.popular;
  ShopFilters _filters = const ShopFilters();

  List<Product> _items = [];
  List<Product> _flashDeals = [];
  List<String> _suggestions = [];
  bool _suggestionsVisible = false;

  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _failedLoadMore = false;
  int _page = 0;
  int _total = 0;
  String? _error;

  int _generation = 0;
  int _suggestionToken = 0;
  Timer? _debounce;
  bool _disposed = false;

  // ── قراءة الحالة ──
  String get query => _query;
  String? get categoryId => _categoryId;
  SortOption get sort => _sort;
  ShopFilters get filters => _filters;
  List<Product> get items => UnmodifiableListView(_items);
  List<Product> get flashDeals => UnmodifiableListView(_flashDeals);
  List<String> get suggestions => UnmodifiableListView(_suggestions);
  bool get suggestionsVisible => _suggestionsVisible && _suggestions.isNotEmpty;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  bool get hasError => _error != null;
  String? get error => _error;
  int get total => _total;
  bool get isEmptyResult =>
      !_isLoading && !_isRefreshing && _error == null && _items.isEmpty;
  List<ShopCategory> get categories => _service.categories;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _loadFlashDeals() async {
    final deals = await _service.flashDeals();
    if (_disposed) return;
    _flashDeals = deals;
    _safeNotify();
  }

  /// بحث حي: اقتراحات فورية + تحديث مؤجل 320ms مع إلغاء الطلبات القديمة.
  void search(String text) {
    _query = text;
    _debounce?.cancel();
    _suggestionToken++;
    _suggestionsVisible = text.trim().isNotEmpty;

    if (text.trim().isEmpty) {
      _suggestions = [];
      _safeNotify();
      _debounce = Timer(const Duration(milliseconds: 320), _refresh);
      return;
    }

    _safeNotify();
    final token = _suggestionToken;
    _service.suggestions(text).then((results) {
      if (_disposed || token != _suggestionToken) return;
      _suggestions = results;
      _safeNotify();
    });
    _debounce = Timer(const Duration(milliseconds: 320), _refresh);
  }

  void submitSearch([String? text]) {
    if (text != null) _query = text;
    _debounce?.cancel();
    _suggestionToken++;
    _suggestionsVisible = false;
    _suggestions = [];
    _refresh();
  }

  void hideSuggestions() {
    if (!_suggestionsVisible) return;
    _suggestionsVisible = false;
    _safeNotify();
  }

  void clearSearch() {
    _query = '';
    _debounce?.cancel();
    _suggestions = [];
    _suggestionsVisible = false;
    _refresh();
  }

  void setCategory(String? id) {
    if (_categoryId == id) return;
    _categoryId = id;
    _refresh();
  }

  void setSort(SortOption sort) {
    if (_sort == sort) return;
    _sort = sort;
    _refresh();
  }

  void setFilters(ShopFilters filters) {
    _filters = filters;
    _refresh();
  }

  void clearFilters() {
    if (!_filters.isActive) return;
    _filters = const ShopFilters();
    _refresh();
  }

  void retry() {
    if (_failedLoadMore) {
      loadMore();
    } else {
      _refresh();
    }
  }

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    final gen = ++_generation;
    _error = null;
    _failedLoadMore = false;
    _page = 0;
    if (_items.isEmpty) {
      _isLoading = true;
    } else {
      _isRefreshing = true; // نحافظ على المحتوى القديم أثناء التحديث
    }
    _safeNotify();

    try {
      final result = await _service.fetchProducts(
        query: _query,
        categoryId: _categoryId,
        filters: _filters,
        sort: _sort,
        page: 0,
      );
      if (_disposed || gen != _generation) return; // نتيجة قديمة ⇒ تجاهل
      _items = result.items;
      _hasMore = result.hasMore;
      _total = result.total;
    } catch (_) {
      if (_disposed || gen != _generation) return;
      _error = 'تعذر تحميل المنتجات. تحقق من الاتصال ثم أعد المحاولة.';
    } finally {
      if (!_disposed && gen == _generation) {
        _isLoading = false;
        _isRefreshing = false;
        _safeNotify();
      }
    }
  }

  /// تحميل المزيد — حراسة مزدوجة + إزالة تكرار بالمعرّف + إيقاف آمن.
  Future<void> loadMore() async {
    if (_disposed ||
        _isLoading ||
        _isLoadingMore ||
        !_hasMore ||
        _error != null) {
      return;
    }
    final gen = _generation;
    _isLoadingMore = true;
    _safeNotify();

    try {
      final result = await _service.fetchProducts(
        query: _query,
        categoryId: _categoryId,
        filters: _filters,
        sort: _sort,
        page: _page + 1,
      );
      if (_disposed || gen != _generation) return;

      if (result.items.isEmpty) {
        _hasMore = false; // صفحة فارغة مع hasMore ⇒ لا حلقة لا نهائية
      } else {
        final seen = _items.map((p) => p.id).toSet();
        final fresh =
            result.items.where((p) => !seen.contains(p.id)).toList();
        _items = [..._items, ...fresh]; // إلحاق بلا قفز تمرير
        _page = result.page;
        _hasMore = result.hasMore;
        _total = result.total;
      }
    } catch (_) {
      if (_disposed || gen != _generation) return;
      _failedLoadMore = true;
      _error = 'تعذر تحميل المزيد. المحتوى الحالي محفوظ — أعد المحاولة.';
    } finally {
      if (!_disposed && gen == _generation) {
        _isLoadingMore = false;
        _safeNotify();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _suggestionToken++;
    _debounce?.cancel();
    super.dispose();
  }
}
