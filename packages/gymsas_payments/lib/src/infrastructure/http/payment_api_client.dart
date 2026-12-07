import 'package:gymsas_api_client/gymsas_api_client.dart';

import '../../domain/payment_models.dart';
import '../../ports/checkout_session_repository.dart';
import '../../ports/plan_catalog.dart';

typedef AccessTokenProvider = String? Function();
typedef CheckoutSessionDecoder =
    CheckoutSession Function(Map<String, dynamic> data);

class PaymentException implements Exception {
  const PaymentException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PaymentApiClient implements CheckoutSessionRepository, PlanCatalog {
  PaymentApiClient(
    String graphQlUrl,
    this._accessTokenProvider,
    this._checkoutSessionDecoder, {
    GraphQlClient? graphQlClient,
  }) : _client = graphQlClient ?? HttpGraphQlClient(endpoint: graphQlUrl),
       assert(graphQlUrl != '');

  final GraphQlClient _client;
  final AccessTokenProvider _accessTokenProvider;
  final CheckoutSessionDecoder _checkoutSessionDecoder;

  @override
  Future<List<PlanOffer>> list({
    String country = 'MX',
    String currency = 'MXN',
    String language = 'es',
  }) async {
    final response = await _execute(
      r'''
        query Plans($country: String!, $currency: String!, $language: String!) {
          plans(country: $country, currency: $currency, language: $language) {
            id
            name
            description
            isCurrent
            limits {
              maxWorkouts
              maxDaysPerWorkout
              historyMonths
            }
            price {
              amountMinor
              currency
              taxIncluded
            }
          }
        }
      ''',
      variables: {
        'country': country,
        'currency': currency,
        'language': language,
      },
    );
    final data = response['plans'];
    if (data is! List) {
      throw const PaymentException('Catálogo de planes inválido');
    }
    return data
        .map((item) {
          final json = item as Map<String, dynamic>;
          final price = json['price'] as Map<String, dynamic>;
          final limits = json['limits'] as Map<String, dynamic>?;
          return PlanOffer(
            id: json['id'] as String,
            name: json['name'] as String,
            description: json['description'] as String,
            amountMinor: (price['amountMinor'] as num).toInt(),
            currency: price['currency'] as String,
            taxIncluded: price['taxIncluded'] as bool? ?? false,
            isCurrent: json['isCurrent'] as bool? ?? false,
            maxWorkouts: limits?['maxWorkouts'] as int?,
            maxDaysPerWorkout: limits?['maxDaysPerWorkout'] as int?,
            historyMonths: limits?['historyMonths'] as int?,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<CheckoutSession> create(
    CheckoutRequest request, {
    required String idempotencyKey,
  }) async {
    final response = await _execute(
      r'''
        mutation CreateCheckout($input: CreateCheckoutInput!) {
          createCheckout(input: $input) {
            id
            providerOrderId
            clientToken
            status
          }
        }
      ''',
      variables: {
        'input': {
          'idempotencyKey': idempotencyKey,
          'planId': request.planId,
          'country': request.country,
          'currency': request.currency,
          'payerEmail': request.payerEmail,
        },
      },
    );
    final data = response['createCheckout'];
    if (data is! Map<String, dynamic>) {
      throw const PaymentException('Sesión de pago inválida');
    }
    return _checkoutSessionDecoder(data);
  }

  Future<String> confirmCheckout(String checkoutId) async {
    final data = await _execute(
      r'''mutation ConfirmCheckout($checkoutId: ID!) {
        confirmCheckout(checkoutId: $checkoutId)
      }''',
      variables: {'checkoutId': checkoutId},
    );
    return data['confirmCheckout'] as String;
  }

  Future<MobileStoreCatalog> mobileStoreCatalog(String store) async {
    final data = await _execute(
      r'''query MobileStoreCatalog($store: String!) {
        mobileStoreCatalog(store: $store) { accountToken individualProductId premiumProductId }
      }''',
      variables: {'store': store},
    );
    final catalog = data['mobileStoreCatalog'] as Map<String, dynamic>;
    return MobileStoreCatalog(
      accountToken: catalog['accountToken'] as String,
      products: {
        'individual': catalog['individualProductId'] as String,
        'premium': catalog['premiumProductId'] as String,
      },
    );
  }

  Future<bool> confirmMobileStorePurchase(
    String store,
    String reference,
  ) async {
    final data = await _execute(
      r'''mutation ConfirmMobileStorePurchase($store: String!, $reference: String!) {
        confirmMobileStorePurchase(store: $store, reference: $reference)
      }''',
      variables: {'store': store, 'reference': reference},
    );
    return data['confirmMobileStorePurchase'] as bool;
  }

  Future<Map<String, dynamic>> _execute(
    String query, {
    required Map<String, Object?> variables,
  }) async {
    final token = _accessTokenProvider()?.trim();
    if (token == null || token.isEmpty) {
      throw const PaymentException('La sesión de usuario no está disponible');
    }
    try {
      return await _client.execute(
        document: query,
        variables: variables,
        accessToken: token,
      );
    } on GraphQlException catch (error) {
      final message = error.errors.isEmpty ? null : error.errors.first.message;
      throw PaymentException(
        message?.isNotEmpty == true ? message! : 'No se pudo procesar el pago',
      );
    } on ApiClientException catch (error) {
      throw PaymentException(
        error.statusCode == 401
            ? 'La sesión de usuario expiró'
            : 'No se pudo conectar con el BFF',
      );
    }
  }

  void close() => _client.close();
}
