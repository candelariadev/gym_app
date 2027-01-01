import 'gym_product.dart';

/// Read-only catalogue of the gym in the current session.
abstract interface class GymProducts {
  Future<GymProductCatalog> catalog();
  Future<GymProductPage> search(GymProductFilter filter, {int page = 0});
  Future<int> count(GymProductFilter filter);
}

class ProductAccessException implements Exception {
  const ProductAccessException();

  @override
  String toString() => 'A gym client session is required';
}
