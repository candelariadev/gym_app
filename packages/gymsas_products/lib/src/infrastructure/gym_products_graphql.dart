import 'dart:convert';

import 'package:gymsas_api_client/gymsas_api_client.dart';

import '../domain/gym_product.dart';
import '../domain/gym_products.dart';

class GymProductsGraphQl implements GymProducts {
  const GymProductsGraphQl(this._client, this._accessToken);

  static const _catalog = r'''
    query MyGymProductCatalog {
      myGymProductCatalog { available maxPriceMinor categories { name types } }
    }
  ''';
  static const _search = r'''
    query MyGymProducts($filter: GymProductFilter, $page: Int!) {
      myGymProducts(filter: $filter, page: $page) {
        total hasNext items { id name priceMinor category productType imageJpeg }
      }
    }
  ''';
  static const _count = r'''
    query CountMyGymProducts($filter: GymProductFilter) {
      myGymProducts(filter: $filter) { total }
    }
  ''';

  final GraphQlClient _client;
  final String? Function() _accessToken;

  @override
  Future<GymProductCatalog> catalog() async {
    final json = await _query(_catalog, 'myGymProductCatalog');
    return GymProductCatalog(
      available: json['available'] as bool,
      maxPriceMinor: json['maxPriceMinor'] as int,
      categories: [
        for (final item in json['categories'] as List)
          GymProductCategory(
            item['name'] as String,
            (item['types'] as List).cast<String>(),
          ),
      ],
    );
  }

  @override
  Future<GymProductPage> search(GymProductFilter filter, {int page = 0}) async {
    final json = await _query(_search, 'myGymProducts', {
      'filter': _input(filter),
      'page': page,
    });
    return GymProductPage(
      total: json['total'] as int,
      hasNext: json['hasNext'] as bool,
      items: [
        for (final item in json['items'] as List)
          GymProduct(
            id: item['id'] as String,
            name: item['name'] as String,
            priceMinor: item['priceMinor'] as int,
            category: item['category'] as String?,
            type: item['productType'] as String?,
            image: base64Decode(item['imageJpeg'] as String),
          ),
      ],
    );
  }

  @override
  Future<int> count(GymProductFilter filter) async {
    final json = await _query(_count, 'myGymProducts', {
      'filter': _input(filter),
    });
    return json['total'] as int;
  }

  Future<Map<String, dynamic>> _query(
    String document,
    String field, [
    Map<String, dynamic> variables = const {},
  ]) async {
    final token = _accessToken();
    if (token == null || token.isEmpty) throw const ProductAccessException();
    final data = await _client.execute(
      document: document,
      variables: variables,
      accessToken: token,
    );
    final value = data[field];
    if (value is! Map<String, dynamic>) throw FormatException(field);
    return value;
  }

  static Map<String, dynamic> _input(GymProductFilter filter) => {
    if (filter.search.trim().isNotEmpty) 'search': filter.search.trim(),
    'category': ?filter.category,
    'productType': ?filter.type,
    'maxPriceMinor': ?filter.maxPriceMinor,
    'order': switch (filter.order) {
      GymProductOrder.recent => 'RECENT',
      GymProductOrder.lowestPrice => 'PRICE_ASC',
      GymProductOrder.highestPrice => 'PRICE_DESC',
    },
  };
}
