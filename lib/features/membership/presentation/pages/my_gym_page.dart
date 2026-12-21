import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:intl/intl.dart';

import '../../../../core/branding/tenant_branding_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/gym_membership_controller.dart';

class MyGymPage extends StatelessWidget {
  const MyGymPage({super.key, this.controller});

  final GymMembershipController? controller;

  static void open(
    BuildContext context, {
    GymMembershipController? membership,
  }) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => MyGymPage(controller: membership)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final branding = TenantBrandingScope.of(context);
    final membership = controller;
    final list = ListView(
      key: const Key('my-gym-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.large),
      children: [
        Text(l10n.myGymTitle, style: Theme.of(context).textTheme.headlineSmall),
        if (membership != null) ...[
          const SizedBox(height: AppSpacing.small),
          Text(
            l10n.myGymDescription,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: AppSpacing.large),
        GymSurface(
          child: Row(
            children: [
              _GymLogo(branding: branding),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      identical(branding, TenantBranding.defaults)
                          ? l10n.valueNotAvailable
                          : branding.brandName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.gymMembershipTenantLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (membership != null) ...[
          const SizedBox(height: AppSpacing.medium),
          ListenableBuilder(
            listenable: membership,
            builder: (_, _) => _MembershipCard(controller: membership),
          ),
        ],
      ],
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myGymTabLabel)),
      body: SafeArea(
        child: membership == null
            ? list
            : RefreshIndicator(onRefresh: membership.load, child: list),
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  const _MembershipCard({required this.controller});
  final GymMembershipController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final membership = controller.membership;
    final expiresOn = membership?.expiresOn;
    final expired = membership?.isExpiredAt(DateTime.now()) ?? false;
    final dateLabel = expiresOn == null
        ? l10n.gymMembershipNotConfigured
        : DateFormat.yMMMd(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(expiresOn);
    final colors = Theme.of(context).colorScheme;

    return GymSectionCard(
      title: l10n.gymMembershipTitle,
      subtitle: l10n.gymMembershipDescription,
      child: controller.loading && membership == null
          ? GymStatusMessage(label: l10n.gymMembershipLoading, busy: true)
          : controller.failed && membership == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GymStatusMessage(
                  label: l10n.gymMembershipLoadError,
                  warning: true,
                ),
                const SizedBox(height: AppSpacing.medium),
                GymPrimaryButton(
                  label: l10n.gymMembershipRetry,
                  onPressed: controller.load,
                ),
              ],
            )
          : Row(
              children: [
                CircleAvatar(
                  backgroundColor: expired
                      ? colors.errorContainer
                      : colors.primaryContainer,
                  foregroundColor: expired
                      ? colors.onErrorContainer
                      : colors.onPrimaryContainer,
                  child: Icon(
                    expired
                        ? Icons.event_busy_rounded
                        : Icons.event_available_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateLabel,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        expiresOn == null
                            ? l10n.gymMembershipAskGym
                            : expired
                            ? l10n.gymMembershipExpired
                            : l10n.gymMembershipActive,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: expired
                              ? colors.error
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _GymLogo extends StatelessWidget {
  const _GymLogo({required this.branding});

  final TenantBranding branding;

  @override
  Widget build(BuildContext context) {
    final url = branding.assets.logoUrl?.trim();
    if (url == null || url.isEmpty) {
      return CircleAvatar(
        radius: 30,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        child: const Icon(Icons.fitness_center_rounded, size: 28),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        url,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.square(
          dimension: 60,
          child: Icon(Icons.fitness_center_rounded),
        ),
      ),
    );
  }
}
