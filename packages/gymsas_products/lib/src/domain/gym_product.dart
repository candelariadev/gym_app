import 'dart:typed_data';

class GymProduct {
  const GymProduct({
    required this.id,
    required this.name,
    required this.priceMinor,
    required this.image,
    this.category,
    this.type,
  });

  final String id;
  final String name;

  /// Price in Mexican cents.
  final int priceMinor;
  final Uint8List image;
  final String? category;
  final String? type;
}

class GymProductCategory {
  const GymProductCategory(this.name, this.types);

  final String name;
  final List<String> types;
}

/// Whether the gym publishes products, and the values available to filter them.
class GymProductCatalog {
  const GymProductCatalog({
    required this.available,
    this.maxPriceMinor = 0,
    this.categories = const [],
  });

  final bool available;
  final int maxPriceMinor;
  final List<GymProductCategory> categories;
}

enum GymProductOrder { recent, lowestPrice, highestPrice }

class GymProductFilter {
  const GymProductFilter({
    this.search = '',
    this.category,
    this.type,
    this.maxPriceMinor,
    this.order = GymProductOrder.recent,
  });

  final String search;
  final String? category;
  final String? type;
  final int? maxPriceMinor;
  final GymProductOrder order;

  GymProductFilter withSearch(String value) => GymProductFilter(
    search: value,
    category: category,
    type: type,
    maxPriceMinor: maxPriceMinor,
    order: order,
  );

  /// Keeps the type only when it belongs to the new category.
  GymProductFilter withCategory(GymProductCategory? value) => GymProductFilter(
    search: search,
    category: value?.name,
    type: value == null || value.types.contains(type) ? type : null,
    maxPriceMinor: maxPriceMinor,
    order: order,
  );

  GymProductFilter withType(String? value) => GymProductFilter(
    search: search,
    category: category,
    type: value,
    maxPriceMinor: maxPriceMinor,
    order: order,
  );

  GymProductFilter withMaxPrice(int? value) => GymProductFilter(
    search: search,
    category: category,
    type: type,
    maxPriceMinor: value,
    order: order,
  );

  GymProductFilter withOrder(GymProductOrder value) => GymProductFilter(
    search: search,
    category: category,
    type: type,
    maxPriceMinor: maxPriceMinor,
    order: value,
  );
}

class GymProductPage {
  const GymProductPage({
    required this.items,
    required this.total,
    required this.hasNext,
  });

  final List<GymProduct> items;
  final int total;
  final bool hasNext;
}
