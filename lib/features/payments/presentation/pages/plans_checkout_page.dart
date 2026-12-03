import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_payments/gymsas_payments.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/checkout_controller.dart';

class PlansCheckoutPage extends StatefulWidget {
  const PlansCheckoutPage({
    super.key,
    required this.controller,
    this.initialEmail,
  });

  static const routeName = '/plans';
  final CheckoutController controller;
  final String? initialEmail;

  @override
  State<PlansCheckoutPage> createState() => _PlansCheckoutPageState();
}

class _PlansCheckoutPageState extends State<PlansCheckoutPage> {
  late final _email = TextEditingController(text: widget.initialEmail?.trim());
  late Future<List<PlanOffer>> _plans;
  String? _language;
  bool _invalidEmail = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_language == language) return;
    _language = language;
    _plans = widget.controller.loadPlans(language);
  }

  @override
  void dispose() {
    widget.controller.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final plans = widget.controller.loadPlans(_language!);
    setState(() {
      _plans = plans;
    });
    try {
      await plans;
    } on Object {
      // FutureBuilder muestra el estado de error.
    }
  }

  Future<void> _pay(PlanOffer plan) async {
    final email = _email.text.trim();
    final valid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
    setState(() => _invalidEmail = !valid);
    if (!valid) return;
    await widget.controller.pay(plan, email);
    if (mounted && widget.controller.outcome == PaymentOutcome.submitted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personalPlansTitle)),
      body: FutureBuilder<List<PlanOffer>>(
        future: _plans,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Center(child: GymLoadingStatus(label: l10n.loadingData));
          }
          final plans = snapshot.data ?? const <PlanOffer>[];
          if (snapshot.hasError || plans.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.hasError
                          ? l10n.personalPlansError
                          : l10n.personalPlansEmpty,
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: _reload,
                      child: Text(l10n.personalPlansRetry),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => _buildCatalog(l10n, plans),
          );
        },
      ),
    );
  }

  Widget _buildCatalog(AppLocalizations l10n, List<PlanOffer> plans) {
    final controller = widget.controller;
    final offersCheckout = plans.any((plan) => plan.isPurchasable);
    final message = switch (controller.outcome) {
      PaymentOutcome.submitted => l10n.personalPlansPaymentSubmitted,
      PaymentOutcome.cancelled => l10n.personalPlansPaymentCancelled,
      PaymentOutcome.failed => l10n.personalPlansPaymentFailed,
      null => null,
    };

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          if (controller.outcome == PaymentOutcome.submitted)
            TextButton.icon(
              onPressed: _reload,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.personalPlansRefresh),
            ),
          if (message != null)
            Semantics(liveRegion: true, child: Text(message)),
          if (offersCheckout && controller.checkoutEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
              child: TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                enabled: !controller.isPaying,
                onChanged: (_) {
                  if (_invalidEmail) setState(() => _invalidEmail = false);
                },
                decoration: InputDecoration(
                  labelText: l10n.personalPlansPayerEmail,
                  errorText: _invalidEmail
                      ? l10n.personalPlansInvalidEmail
                      : null,
                ),
              ),
            ),
          for (final plan in plans)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.medium),
              child: _PlanCard(
                plan: plan,
                onPay: controller.canPay(plan) ? () => _pay(plan) : null,
              ),
            ),
          if (offersCheckout && !controller.checkoutEnabled)
            Text(l10n.personalPlansCheckoutUnavailable),
          if (controller.isPaying)
            GymLoadingStatus(label: l10n.personalPlansOpeningCheckout),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, this.onPay});

  final PlanOffer plan;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final amount = NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toLanguageTag(),
      name: plan.currency,
    ).format(plan.amountMinor / 100);
    return GymSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plan.isCurrent)
            Text(
              l10n.personalPlansCurrent,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          Text(plan.name, style: theme.textTheme.titleLarge),
          Text(plan.description),
          const SizedBox(height: AppSpacing.medium),
          Text(
            plan.amountMinor == 0
                ? l10n.personalPlansFree
                : '$amount ${plan.currency}',
            style: theme.textTheme.titleMedium,
          ),
          if (plan.taxIncluded && plan.amountMinor > 0)
            Text(
              l10n.personalPlansTaxIncluded,
              style: theme.textTheme.bodySmall,
            ),
          if (plan.maxWorkouts case final count?)
            Text(
              count < 0
                  ? l10n.personalPlansUnlimitedRoutines
                  : l10n.personalPlansRoutines(count),
            ),
          if (plan.historyMonths case final count?)
            Text(
              count < 0
                  ? l10n.personalPlansUnlimitedHistory
                  : l10n.personalPlansHistory(count),
            ),
          if (plan.isPurchasable) ...[
            const SizedBox(height: AppSpacing.medium),
            FilledButton.icon(
              onPressed: onPay,
              icon: const Icon(Icons.credit_card),
              label: Text(l10n.personalPlansPay),
            ),
          ],
        ],
      ),
    );
  }
}
