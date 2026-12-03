import 'package:flutter/foundation.dart';
import 'package:gymsas_payments/gymsas_payments.dart';

class CheckoutController extends ChangeNotifier {
  CheckoutController({
    required PaymentsModule payments,
    this.checkoutEnabled = true,
  }) : _payments = payments;

  final PaymentsModule _payments;
  final bool checkoutEnabled;
  bool isPaying = false;
  PaymentOutcome? outcome;
  String? _submittedPlan;
  String? _checkoutId;
  bool _disposed = false;

  Future<List<PlanOffer>> loadPlans(String language) async {
    if (_checkoutId case final id?) {
      try {
        final status = await _payments.confirmCheckout?.call(id);
        if (status == 'REJECTED' ||
            status == 'CANCELLED' ||
            status == 'REFUNDED') {
          _checkoutId = null;
          _submittedPlan = null;
          outcome = PaymentOutcome.failed;
        }
      } on Object {
        // La consulta del catálogo permite ver si el webhook ya activó el plan.
      }
    }
    final plans = await _payments.listPlans(language: language);
    if (plans.any((plan) => plan.isCurrent && plan.id == _submittedPlan)) {
      _submittedPlan = null;
      _checkoutId = null;
      outcome = null;
    }
    return plans;
  }

  bool canPay(PlanOffer plan) =>
      checkoutEnabled &&
      !isPaying &&
      plan.isPurchasable &&
      _submittedPlan != plan.id;

  Future<void> pay(PlanOffer plan, String payerEmail) async {
    if (_disposed || !canPay(plan)) return;
    isPaying = true;
    outcome = null;
    notifyListeners();
    try {
      final result = await _payments.checkoutPayment(
        CheckoutRequest(
          planId: plan.id,
          currency: plan.currency,
          payerEmail: payerEmail.trim(),
        ),
      );
      outcome = result.outcome;
      if (outcome == PaymentOutcome.submitted) {
        _submittedPlan = plan.id;
        _checkoutId = result.checkoutId;
      }
    } on Object {
      outcome = PaymentOutcome.failed;
    } finally {
      isPaying = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
