import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig({
    required this.graphQlUrl,
    this.mercadoPagoPublicKey = '',
    this.useStoreBilling = false,
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      graphQlUrl: String.fromEnvironment(
        'GYMSAS_CORE_GRAPHQL_URL',
        defaultValue: String.fromEnvironment(
          'BFF_GRAPHQL_URL',
          defaultValue: kReleaseMode
              ? 'https://api.gymzas.com/graphql'
              : 'http://10.0.2.2:8080/graphql',
        ),
      ),
      useStoreBilling: bool.fromEnvironment(
        'GYMZAS_STORE_BILLING',
        defaultValue: kReleaseMode,
      ),
      mercadoPagoPublicKey: kReleaseMode
          ? ''
          : String.fromEnvironment('MERCADO_PAGO_PUBLIC_KEY'),
    );
  }

  final String graphQlUrl;
  final String mercadoPagoPublicKey;
  final bool useStoreBilling;
}
