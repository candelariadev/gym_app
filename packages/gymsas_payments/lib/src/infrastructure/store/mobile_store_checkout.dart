import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

import '../../domain/payment_models.dart';
import '../http/payment_api_client.dart';

class MobileStoreCheckout extends ChangeNotifier {
  MobileStoreCheckout(this._api, this.store, {InAppPurchase? client})
    : _client = client ?? InAppPurchase.instance {
    _updates = _client.purchaseStream.listen(
      _receive,
      onError: (Object _) {
        _setOutcome(PaymentOutcome.failed);
      },
    );
  }

  final PaymentApiClient _api;
  final InAppPurchase _client;
  final String store;
  late final StreamSubscription<List<PurchaseDetails>> _updates;
  final _pending = <String, PurchaseDetails>{};
  Map<String, ProductDetails> _products = {};
  MobileStoreCatalog? _catalog;
  bool _processing = false;
  bool _disposed = false;
  int _generation = 0;
  int verifiedPurchases = 0;
  bool isBusy = false;
  PaymentOutcome? outcome;

  bool get isAvailable => _products.isNotEmpty;
  bool get canRestore => !isBusy && _catalog != null;
  bool canBuy(String planId) => !isBusy && _products.containsKey(planId);
  String? price(String planId) => _products[planId]?.price;

  Future<void> load() async {
    final generation = _generation;
    try {
      if (!await _client.isAvailable()) return;
      final catalog = await _api.mobileStoreCatalog(store);
      final result = await _client.queryProductDetails(
        catalog.products.values.toSet(),
      );
      if (result.error != null || _disposed || generation != _generation) {
        return;
      }
      _catalog = catalog;
      _products = {
        for (final entry in catalog.products.entries)
          entry.key: ?_findProduct(result.productDetails, entry.value),
      };
      if (!_disposed) notifyListeners();
      unawaited(_verifyPending());
    } on Object {
      // El catálogo de Gymzas sigue visible cuando la tienda está desconectada.
    }
  }

  ProductDetails? _findProduct(List<ProductDetails> products, String id) {
    for (final product in products) {
      if (product.id != id) continue;
      if (product is AppStoreProduct2Details) {
        final period = product.sk2Product.subscription?.subscriptionPeriod;
        if (period?.unit != SK2SubscriptionPeriodUnit.month ||
            period?.value != 1) {
          continue;
        }
      }
      if (product is GooglePlayProductDetails) {
        final index = product.subscriptionIndex;
        if (index == null) continue;
        final offer = product.productDetails.subscriptionOfferDetails?[index];
        if (offer?.offerId != null ||
            offer?.pricingPhases.length != 1 ||
            offer?.pricingPhases.single.billingPeriod != 'P1M') {
          continue;
        }
      }
      return product;
    }
    return null;
  }

  Future<void> buy(String planId) async {
    if (!canBuy(planId)) return;
    final product = _products[planId]!;
    final catalog = _catalog!;
    final generation = _generation;
    isBusy = true;
    outcome = null;
    notifyListeners();
    try {
      PurchaseParam params = PurchaseParam(
        productDetails: product,
        applicationUserName: catalog.accountToken,
      );
      if (product is GooglePlayProductDetails) {
        final platform = _client
            .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
        final past = await platform.queryPastPurchases();
        if (past.error != null) {
          throw StateError('Google Play purchases unavailable');
        }
        ChangeSubscriptionParam? replacement;
        for (final purchase in past.pastPurchases) {
          if (purchase.productID == product.id ||
              !catalog.products.containsValue(purchase.productID)) {
            continue;
          }
          if (purchase.billingClientPurchase.obfuscatedAccountId !=
              catalog.accountToken) {
            throw StateError(
              'Google Play purchase belongs to a different Gymzas account',
            );
          }
          replacement = ChangeSubscriptionParam(
            oldPurchaseDetails: purchase,
            replacementMode: planId == 'premium'
                ? ReplacementMode.withTimeProration
                : ReplacementMode.deferred,
          );
          break;
        }
        params = GooglePlayPurchaseParam(
          productDetails: product,
          applicationUserName: catalog.accountToken,
          offerToken: product.offerToken,
          changeSubscriptionParam: replacement,
        );
      }
      if (_disposed || generation != _generation) return;
      if (!await _client.buyNonConsumable(purchaseParam: params)) {
        _setOutcome(PaymentOutcome.failed);
      }
    } on Object {
      if (!_disposed && generation == _generation) {
        _setOutcome(PaymentOutcome.failed);
      }
    }
  }

  Future<void> restore() async {
    if (isBusy || _catalog == null) return;
    final generation = _generation;
    isBusy = true;
    outcome = null;
    notifyListeners();
    try {
      await _client.restorePurchases();
      if (!_disposed && generation == _generation) await _verifyPending();
    } on Object {
      if (!_disposed && generation == _generation) {
        _setOutcome(PaymentOutcome.failed);
      }
    } finally {
      if (!_disposed && generation == _generation && isBusy) {
        isBusy = false;
        notifyListeners();
      }
    }
  }

  void _receive(List<PurchaseDetails> purchases) {
    if (_disposed) return;
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _setOutcome(PaymentOutcome.submitted);
        case PurchaseStatus.canceled:
          _setOutcome(PaymentOutcome.cancelled);
        case PurchaseStatus.error:
          _setOutcome(PaymentOutcome.failed);
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final reference = store == 'APPLE'
              ? purchase.purchaseID
              : purchase.verificationData.serverVerificationData;
          if (reference != null && reference.isNotEmpty) {
            _pending[reference] = purchase;
          }
      }
    }
    unawaited(_verifyPending());
  }

  Future<void> _verifyPending() async {
    final catalog = _catalog;
    if (_disposed || catalog == null || _processing) return;
    final generation = _generation;
    _processing = true;
    final pending = Map.of(_pending);
    try {
      for (final entry in pending.entries) {
        if (_disposed || generation != _generation) return;
        final purchase = entry.value;
        if (!catalog.products.containsValue(purchase.productID)) continue;
        final ownerToken = switch (purchase) {
          SK2PurchaseDetails() => purchase.appAccountToken?.toLowerCase(),
          GooglePlayPurchaseDetails() =>
            purchase.billingClientPurchase.obfuscatedAccountId,
          _ => null,
        };
        if (ownerToken != null && ownerToken != catalog.accountToken) continue;
        try {
          final active = await _api.confirmMobileStorePurchase(
            store,
            entry.key,
          );
          if (_disposed || generation != _generation) return;
          // Google Play se confirma en el servidor con la credencial de Publisher.
          if (store == 'APPLE' && purchase.pendingCompletePurchase) {
            await _client.completePurchase(purchase);
          }
          _pending.remove(entry.key);
          if (active) verifiedPurchases++;
          _setOutcome(
            active ? PaymentOutcome.submitted : PaymentOutcome.failed,
          );
        } on Object {
          // No se finaliza una transacción que el servidor no pudo verificar.
          if (!_disposed && generation == _generation) {
            _setOutcome(PaymentOutcome.failed);
          }
        }
      }
    } finally {
      _processing = false;
      if (!_disposed &&
          (generation != _generation ||
              _pending.keys.any((key) => !pending.containsKey(key)))) {
        unawaited(_verifyPending());
      }
    }
  }

  void resetAccount() {
    _generation++;
    _catalog = null;
    _products = {};
    isBusy = false;
    outcome = null;
    if (!_disposed) notifyListeners();
  }

  void _setOutcome(PaymentOutcome value) {
    if (_disposed) return;
    outcome = value;
    isBusy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_updates.cancel());
    super.dispose();
  }
}
