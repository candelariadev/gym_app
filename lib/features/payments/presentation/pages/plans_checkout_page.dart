import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_payments/gymsas_payments.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/presentation/pages/privacy_notice_page.dart';
import '../../application/checkout_controller.dart';

class PlansCheckoutPage extends StatefulWidget {
  const PlansCheckoutPage({
    super.key,
    required this.controller,
    this.initialEmail,
    this.lookupEmail,
  });

  static const routeName = '/plans';
  final CheckoutController controller;
  final String? initialEmail;
  final Future<String?> Function()? lookupEmail;

  @override
  State<PlansCheckoutPage> createState() => _PlansCheckoutPageState();
}

class _PlansCheckoutPageState extends State<PlansCheckoutPage> {
  late final _email = TextEditingController(text: widget.initialEmail?.trim());
  late Future<List<PlanOffer>> _plans;
  String? _language;
  bool _emailEdited = false;
  bool _invalidEmail = false;
  int _verifiedPurchases = 0;

  @override
  void initState() {
    super.initState();
    _verifiedPurchases = widget.controller.verifiedPurchases;
    widget.controller.addListener(_refreshAfterPurchase);
    if (widget.initialEmail == null &&
        !widget.controller.usesStore &&
        widget.lookupEmail != null) {
      _prefillEmail(widget.lookupEmail!);
    }
  }

  Future<void> _prefillEmail(Future<String?> Function() lookup) async {
    try {
      final email = await lookup();
      if (mounted && !_emailEdited && email != null) _email.text = email.trim();
    } on Object {
      // The payer can still enter an address if the identity SDK is offline.
    }
  }

  void _refreshAfterPurchase() {
    final verified = widget.controller.verifiedPurchases;
    if (verified == _verifiedPurchases || !mounted || _language == null) return;
    _verifiedPurchases = verified;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reload();
    });
  }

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
    widget.controller.removeListener(_refreshAfterPurchase);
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
    if (widget.controller.usesStore) {
      await widget.controller.pay(plan, '');
      return;
    }
    final email = _email.text.trim();
    final valid = EmailAddress.isValid(email);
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
      PaymentOutcome.submitted =>
        controller.usesStore
            ? l10n.personalPlansStoreSubmitted
            : l10n.personalPlansPaymentSubmitted,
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
          if (offersCheckout &&
              controller.checkoutEnabled &&
              !controller.usesStore)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
              child: TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                enabled: !controller.isPaying,
                onChanged: (_) {
                  _emailEdited = true;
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
                usesStore: controller.usesStore,
                storePrice: controller.storePrice(plan),
                onPay: controller.canPay(plan) ? () => _pay(plan) : null,
              ),
            ),
          if (offersCheckout && !controller.checkoutEnabled)
            Text(l10n.personalPlansCheckoutUnavailable),
          if (controller.usesStore) ...[
            TextButton(
              onPressed: controller.canRestore
                  ? controller.restorePurchases
                  : null,
              child: Text(l10n.personalPlansRestore),
            ),
            TextButton(
              onPressed: () => PrivacyNoticePage.open(context),
              child: Text(l10n.privacyPolicy),
            ),
            if (controller.usesAppStore)
              TextButton(
                onPressed: () => launchUrl(
                  Uri.https(
                    'www.apple.com',
                    '/legal/internet-services/itunes/dev/stdeula/',
                  ),
                ),
                child: Text(l10n.personalPlansAppleTerms),
              ),
          ],
          if (controller.isPaying)
            GymLoadingStatus(label: l10n.personalPlansOpeningCheckout),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.usesStore,
    this.storePrice,
    this.onPay,
  });

  final PlanOffer plan;
  final bool usesStore;
  final String? storePrice;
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
          if (plan.amountMinor == 0 || !usesStore || storePrice != null)
            Text(
              plan.amountMinor == 0
                  ? l10n.personalPlansFree
                  : usesStore
                  ? l10n.personalPlansMonthlyPrice(storePrice!)
                  : '$amount ${plan.currency}',
              style: theme.textTheme.titleMedium,
            ),
          if (!usesStore && plan.taxIncluded && plan.amountMinor > 0)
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
          if (plan.maxDaysPerWorkout case final count?)
            Text(l10n.personalPlansWeeklyDays(count)),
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
              label: Text(
                usesStore ? l10n.personalPlansSubscribe : l10n.personalPlansPay,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
