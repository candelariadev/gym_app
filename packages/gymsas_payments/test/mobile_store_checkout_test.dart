import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_payments/src/domain/payment_models.dart';
import 'package:gymsas_payments/src/infrastructure/http/payment_api_client.dart';
import 'package:gymsas_payments/src/infrastructure/store/mobile_store_checkout.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

void main() {
  test(
    'la compra se verifica antes de finalizarla y puede reintentarse',
    () async {
      final store = _SandboxStore();
      final api = _StoreBillingApi();
      final checkout = MobileStoreCheckout(api, 'APPLE', client: store);
      addTearDown(() async {
        checkout.dispose();
        api.close();
        await store.updates.close();
      });

      await checkout.load();
      expect(checkout.price('individual'), r'$99.00');
      expect(checkout.price('premium'), r'$199.00');
      await checkout.buy('premium');
      expect(store.params?.productDetails.id, 'gymzas_premium');
      expect(store.params?.applicationUserName, _StoreBillingApi.accountToken);
      final purchase = PurchaseDetails(
        purchaseID: '1234',
        productID: 'gymzas_premium',
        verificationData: PurchaseVerificationData(
          localVerificationData: 'not trusted',
          serverVerificationData: 'not sent as Apple proof',
          source: 'app_store',
        ),
        transactionDate: null,
        status: PurchaseStatus.purchased,
      )..pendingCompletePurchase = true;
      store.updates.add([purchase]);
      await pumpEventQueue();
      expect(store.completed, isEmpty);
      expect(api.references, ['1234']);

      api.authorized = true;
      await checkout.load();
      await pumpEventQueue();
      expect(store.completed, [purchase]);
      expect(checkout.verifiedPurchases, 1);
    },
  );
}

class _StoreBillingApi extends PaymentApiClient {
  _StoreBillingApi()
    : super(
        'https://test.invalid/graphql',
        () => null,
        (_) => throw StateError('unused'),
      );
  static const accountToken = '00000000-0000-4000-8000-000000000001';
  final references = <String>[];
  bool authorized = false;

  @override
  Future<MobileStoreCatalog> mobileStoreCatalog(String store) async {
    return const MobileStoreCatalog(
      accountToken: accountToken,
      products: {
        'individual': 'gymzas_individual',
        'premium': 'gymzas_premium',
      },
    );
  }

  @override
  Future<bool> confirmMobileStorePurchase(
    String store,
    String reference,
  ) async {
    references.add(reference);
    if (!authorized) throw const PaymentException('Receipt rejected');
    return true;
  }
}

class _SandboxStore implements InAppPurchase {
  final updates = StreamController<List<PurchaseDetails>>();
  final completed = <PurchaseDetails>[];
  PurchaseParam? params;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => updates.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    return ProductDetailsResponse(
      notFoundIDs: [],
      productDetails: [
        for (final product in identifiers)
          ProductDetails(
            id: product,
            title: product,
            description: '',
            currencyCode: 'MXN',
            price: product == 'gymzas_premium' ? r'$199.00' : r'$99.00',
            rawPrice: product == 'gymzas_premium' ? 199 : 99,
          ),
      ],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    params = purchaseParam;
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      completed.add(purchase);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
