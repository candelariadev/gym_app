import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';

import 'application/checkout_payment.dart';
import 'domain/payment_models.dart';
import 'infrastructure/http/payment_api_client.dart';
import 'infrastructure/mercado_pago/mercado_pago_gateway.dart';
import 'infrastructure/mercado_pago/mercado_pago_session_decoder.dart';
import 'infrastructure/store/mobile_store_checkout.dart';
import 'ports/checkout_session_repository.dart';
import 'ports/payment_gateway.dart';
import 'ports/plan_catalog.dart';

class PaymentsModule {
  factory PaymentsModule.custom({
    required PlanCatalog plans,
    required CheckoutSessionRepository sessions,
    required PaymentGateway gateway,
    IdempotencyKeyFactory idempotencyKeyFactory = _newIdempotencyKey,
    Future<String> Function(String)? confirmCheckout,
    void Function()? onDispose,
    MobileStoreCheckout? mobileStore,
  }) => PaymentsModule._(
    plans,
    sessions,
    gateway,
    idempotencyKeyFactory,
    confirmCheckout,
    onDispose,
    mobileStore,
  );

  PaymentsModule._(
    this._plans,
    CheckoutSessionRepository sessions,
    PaymentGateway gateway,
    IdempotencyKeyFactory idempotencyKeyFactory,
    this.confirmCheckout,
    this._onDispose,
    this.mobileStore,
  ) : checkoutPayment = CheckoutPayment(
        sessions,
        gateway,
        idempotencyKeyFactory,
      );

  factory PaymentsModule.mercadoPago({
    required String graphQlUrl,
    required String publicKey,
    required AccessTokenProvider accessTokenProvider,
    GraphQlClient? graphQlClient,
    bool useMobileStore = false,
  }) {
    final api = PaymentApiClient(
      graphQlUrl,
      accessTokenProvider,
      const MercadoPagoSessionDecoder().call,
      graphQlClient: graphQlClient,
    );
    final store = !useMobileStore || kIsWeb
        ? null
        : switch (defaultTargetPlatform) {
            TargetPlatform.iOS => 'APPLE',
            TargetPlatform.android => 'GOOGLE',
            _ => null,
          };
    return PaymentsModule.custom(
      mobileStore: store == null ? null : MobileStoreCheckout(api, store),
      plans: api,
      sessions: api,
      gateway: MercadoPagoGateway(publicKey: publicKey),
      confirmCheckout: api.confirmCheckout,
      onDispose: api.close,
    );
  }

  final MobileStoreCheckout? mobileStore;
  final PlanCatalog _plans;
  final void Function()? _onDispose;
  final CheckoutPayment checkoutPayment;
  final Future<String> Function(String)? confirmCheckout;

  Future<List<PlanOffer>> listPlans({String language = 'es'}) =>
      _plans.list(language: language);

  void dispose() {
    mobileStore?.dispose();
    _onDispose?.call();
  }

  static String _newIdempotencyKey() {
    final random = Random.secure();
    final entropy = List<int>.generate(16, (_) => random.nextInt(256));
    final suffix = entropy
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${DateTime.now().microsecondsSinceEpoch}-$suffix';
  }
}
