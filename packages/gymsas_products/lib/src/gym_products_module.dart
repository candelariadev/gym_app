import 'package:gymsas_api_client/gymsas_api_client.dart';

import 'domain/gym_products.dart';
import 'infrastructure/gym_products_graphql.dart';

class GymProductsModule {
  GymProductsModule.production({
    required GraphQlClient graphQlClient,
    required String? Function() accessTokenProvider,
  }) : _client = graphQlClient,
       products = GymProductsGraphQl(graphQlClient, accessTokenProvider);

  final GymProducts products;
  final GraphQlClient _client;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _client.close();
  }
}
