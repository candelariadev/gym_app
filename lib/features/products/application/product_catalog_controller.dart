import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gymsas_products/gymsas_products.dart';

/// Search, filters and pages of the open catalogue.
class ProductCatalogController extends ChangeNotifier {
  ProductCatalogController(this._products);

  static const searchDelay = Duration(milliseconds: 300);

  final GymProducts _products;
  Timer? _searchTimer;
  GymProductCatalog? _catalog;
  GymProductFilter _filter = const GymProductFilter();
  List<GymProduct> _items = const [];
  int _total = 0, _page = 0, _version = 0;
  bool _loading = false, _failed = false, _hasNext = false;
  bool _loadingMore = false, _moreFailed = false, _disposed = false;

  GymProductCatalog? get catalog => _catalog;
  GymProductFilter get filter => _filter;
  List<GymProduct> get items => _items;
  int get total => _total;
  bool get loading => _loading;
  bool get failed => _failed;
  bool get loadingMore => _loadingMore;
  bool get moreFailed => _moreFailed;

  int get activeFilters =>
      (_filter.type == null ? 0 : 1) +
      (_filter.maxPriceMinor == null ? 0 : 1) +
      (_filter.order == GymProductOrder.recent ? 0 : 1);

  /// Loads the first page again, together with the available filters.
  Future<void> load() => _fetch(refreshCatalog: true);

  void search(String text) {
    if (text.trim() == _filter.search.trim()) return;
    _filter = _filter.withSearch(text);
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, _fetch);
  }

  void apply(GymProductFilter filter) {
    _searchTimer?.cancel();
    _filter = filter;
    _fetch();
  }

  Future<int> count(GymProductFilter filter) => _products.count(filter);

  Future<void> _fetch({bool refreshCatalog = false}) async {
    final version = ++_version;
    _loading = true;
    _failed = _loadingMore = _moreFailed = false;
    _notify();
    try {
      final needsCatalog = refreshCatalog || _catalog == null;
      final (catalog, page) = await (
        needsCatalog ? _products.catalog() : Future.value(_catalog!),
        _products.search(_filter),
      ).wait;
      if (version != _version) return;
      _catalog = catalog;
      _items = page.items;
      _total = page.total;
      _hasNext = page.hasNext;
      _page = 0;
    } on Object {
      if (version == _version) _failed = true;
    }
    if (version != _version) return;
    _loading = false;
    _notify();
  }

  Future<void> loadMore({bool retry = false}) async {
    if (!_hasNext || _loading || _loadingMore || _failed) return;
    if (_moreFailed && !retry) return;
    final version = _version;
    _loadingMore = true;
    _moreFailed = false;
    _notify();
    try {
      final page = await _products.search(_filter, page: _page + 1);
      if (version != _version) return;
      // A product added meanwhile moves the pages, so an id can come again.
      final known = {for (final item in _items) item.id};
      _items = [
        ..._items,
        ...page.items.where((item) => !known.contains(item.id)),
      ];
      _total = page.total;
      _hasNext = page.hasNext;
      _page++;
    } on Object {
      if (version == _version) _moreFailed = true;
    }
    if (version != _version) return;
    _loadingMore = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _version++;
    _searchTimer?.cancel();
    super.dispose();
  }
}
