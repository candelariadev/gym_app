import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/payments/application/checkout_controller.dart';
import 'package:gym_app/features/payments/presentation/pages/plans_checkout_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_payments/gymsas_payments.dart';

void main() {
  testWidgets('muestra el plan actual sin ofrecer otro cobro', (tester) async {
    final payments = PaymentsModule.custom(
      plans: _CurrentPlanCatalog(),
      sessions: _UnusedCheckoutSessions(),
      gateway: _UnusedGateway(),
      idempotencyKeyFactory: () => 'idem-1',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlansCheckoutPage(
          controller: CheckoutController(payments: payments),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Plan actual'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('abre el checkout y confirma el cambio al recargar el catálogo', (
    tester,
  ) async {
    final catalog = _UpgradableCatalog();
    final sessions = _RecordingCheckoutSessions();
    var confirmations = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlansCheckoutPage(
          initialEmail: 'signed-in@example.test',
          controller: CheckoutController(
            payments: PaymentsModule.custom(
              plans: catalog,
              sessions: sessions,
              gateway: _SubmittedGateway(),
              confirmCheckout: (id) async {
                expect(id, 'checkout-test');
                confirmations++;
                return catalog.individualIsCurrent ? 'APPROVED' : 'PROCESSING';
              },
              idempotencyKeyFactory: () => 'idem-plans-test',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(catalog.language, 'es');
    expect(find.text('5 rutinas personales'), findsOneWidget);
    expect(find.text('Hasta 6 días semanales por rutina'), findsOneWidget);
    final emailField = find.byType(TextField);
    expect(
      tester.widget<TextField>(emailField).controller?.text,
      'signed-in@example.test',
    );
    await tester.enterText(emailField, '');
    await tester.ensureVisible(find.text('Pagar con Mercado Pago'));
    await tester.tap(find.text('Pagar con Mercado Pago'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un correo válido.'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'plan@example.test');
    await tester.ensureVisible(find.text('Pagar con Mercado Pago'));
    await tester.tap(find.text('Pagar con Mercado Pago'));
    await tester.pumpAndSettle();
    expect(sessions.request?.payerEmail, 'plan@example.test');
    expect(sessions.request?.planId, 'individual');
    expect(confirmations, 1);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    catalog.individualIsCurrent = true;
    final check = find.text('Consultar plan vigente');
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(confirmations, 2);
    expect(find.text('Plan actual'), findsOneWidget);
    expect(find.text('Pagar con Mercado Pago'), findsNothing);
  });

  testWidgets('puede pagar Premium con el correo recuperado de Firebase', (
    tester,
  ) async {
    final sessions = _RecordingCheckoutSessions();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlansCheckoutPage(
          lookupEmail: () async => 'signed-in@example.test',
          controller: CheckoutController(
            payments: PaymentsModule.custom(
              plans: _UpgradableCatalog(planId: 'premium'),
              sessions: sessions,
              gateway: _SubmittedGateway(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final pay = find.text('Pagar con Mercado Pago');
    await tester.ensureVisible(pay);
    await tester.tap(pay);
    await tester.pumpAndSettle();
    expect(sessions.request?.payerEmail, 'signed-in@example.test');
    expect(sessions.request?.planId, 'premium');
  });
}

class _UpgradableCatalog implements PlanCatalog {
  _UpgradableCatalog({this.planId = 'individual'});

  final String planId;
  String? language;
  bool individualIsCurrent = false;

  @override
  Future<List<PlanOffer>> list({
    String country = 'MX',
    String currency = 'MXN',
    String language = 'es',
  }) async {
    this.language = language;
    return [
      PlanOffer(
        id: 'free',
        name: 'Gratis',
        description: 'Plan inicial',
        amountMinor: 0,
        currency: 'MXN',
        taxIncluded: true,
        isCurrent: !individualIsCurrent,
      ),
      PlanOffer(
        id: planId,
        name: planId == 'premium' ? 'Premium' : 'Individual',
        description: 'Entrena a tu ritmo',
        amountMinor: 9900,
        currency: 'MXN',
        taxIncluded: true,
        isCurrent: individualIsCurrent,
        maxWorkouts: planId == 'premium' ? 30 : 5,
        maxDaysPerWorkout: planId == 'premium' ? 7 : 6,
        historyMonths: 1,
      ),
    ];
  }
}

class _RecordingCheckoutSessions implements CheckoutSessionRepository {
  CheckoutRequest? request;

  @override
  Future<CheckoutSession> create(
    CheckoutRequest request, {
    required String idempotencyKey,
  }) async {
    this.request = request;
    return const CheckoutSession(
      id: 'checkout-test',
      provider: 'test',
      status: 'created',
      clientPayload: {},
    );
  }
}

class _SubmittedGateway implements PaymentGateway {
  @override
  Future<PaymentResult> checkout(CheckoutSession session) async =>
      const PaymentResult(outcome: PaymentOutcome.submitted);
}

class _CurrentPlanCatalog implements PlanCatalog {
  @override
  Future<List<PlanOffer>> list({
    String country = 'MX',
    String currency = 'MXN',
    String language = 'es',
  }) async => const [
    PlanOffer(
      id: 'individual',
      name: 'Individual',
      description: 'Plan vigente',
      amountMinor: 0,
      currency: 'MXN',
      taxIncluded: true,
      isCurrent: true,
    ),
  ];
}

class _UnusedCheckoutSessions implements CheckoutSessionRepository {
  @override
  Future<CheckoutSession> create(
    CheckoutRequest request, {
    required String idempotencyKey,
  }) {
    throw UnimplementedError();
  }
}

class _UnusedGateway implements PaymentGateway {
  @override
  Future<PaymentResult> checkout(CheckoutSession session) {
    throw UnimplementedError();
  }
}
