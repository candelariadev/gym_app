import 'package:flutter/foundation.dart';
import 'package:gymsas_products/gymsas_products.dart';

/// Decides whether Home offers Products. Without a confirmed catalogue the
/// access stays hidden, so gyms without products keep their current Home.
class ProductAvailabilityController extends ChangeNotifier {
  ProductAvailabilityController(this._products);

  final GymProducts _products;
  bool _available = false;
  bool _disposed = false;
  int _version = 0;

  bool get available => _available;

  Future<void> load() async {
    final version = ++_version;
    try {
      final catalog = await _products.catalog();
      if (version == _version) _set(catalog.available);
    } on Object {
      // Keep the last confirmed answer when the connection fails.
    }
  }

  void accountChanged() {
    _version++;
    _set(false);
  }

  void _set(bool value) {
    if (_disposed || value == _available) return;
    _available = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
