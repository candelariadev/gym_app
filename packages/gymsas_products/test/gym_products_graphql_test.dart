import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_products/gymsas_products.dart';
import 'package:test/test.dart';

class _Client implements GraphQlClient {
  _Client(this.data);
  final Map<String, dynamic> data;
  Map<String, dynamic>? variables;

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    this.variables = variables;
    return data;
  }

  @override
  void close() {}
}

GymProducts _products(_Client client, {String? token = 'token'}) =>
    GymProductsModule.production(
      graphQlClient: client,
      accessTokenProvider: () => token,
    ).products;

void main() {
  test('sends only the active filters and reads products', () async {
    final client = _Client({
      'myGymProducts': {
        'total': 1,
        'hasNext': false,
        'items': [
          {
            'id': 'p1',
            'name': 'Toalla',
            'priceMinor': 12900,
            'category': null,
            'productType': null,
            'imageJpeg': '/9j/',
          },
        ],
      },
    });
    final page = await _products(client).search(
      const GymProductFilter(
        search: ' toalla ',
        order: GymProductOrder.lowestPrice,
      ),
    );

    expect(client.variables, {
      'filter': {'search': 'toalla', 'order': 'PRICE_ASC'},
      'page': 0,
    });
    expect(page.items.single.priceMinor, 12900);
    expect(page.items.single.category, isNull);
    expect(page.items.single.image, isNotEmpty);
  });

  test('changing category drops a type that does not belong to it', () {
    const filter = GymProductFilter(category: 'Ropa', type: 'Playeras');
    const supplements = GymProductCategory('Suplementos', ['Creatina']);
    expect(filter.withCategory(supplements).type, isNull);
    expect(filter.withCategory(null).type, 'Playeras');
  });

  test('requires a session', () {
    expect(
      _products(_Client({}), token: null).catalog(),
      throwsA(isA<ProductAccessException>()),
    );
  });
}
