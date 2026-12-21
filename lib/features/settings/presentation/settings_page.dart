import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../core/appearance/appearance_scope.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/presentation/pages/privacy_notice_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onLogout,
    this.nickname,
    this.roleLabel,
    this.plan,
    this.onOpenPlans,
    this.onOpenGym,
    this.onRequestAccountDeletion,
    this.onOpenPushPreferences,
    this.onOpenPasswordChange,
  });

  final VoidCallback onLogout;
  final String? nickname;
  final String? roleLabel;
  final String? plan;
  final VoidCallback? onOpenPlans;
  final VoidCallback? onOpenGym;
  final Future<String> Function()? onRequestAccountDeletion;
  final VoidCallback? onOpenPushPreferences;
  final VoidCallback? onOpenPasswordChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appearance = AppearanceScope.maybeOf(context);
    final name = nickname?.trim();
    final hasName = name != null && name.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTabLabel)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          children: [
            if (hasName || roleLabel != null)
              GymSurface(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(
                      context,
                    ).colorScheme.onPrimaryContainer,
                    child: hasName
                        ? Text(name.characters.first.toUpperCase())
                        : const Icon(Icons.person_outline),
                  ),
                  title: Text(
                    hasName ? name : roleLabel!,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  subtitle: hasName && roleLabel != null ? Text(roleLabel!) : null,
                ),
              ),
            const SizedBox(height: AppSpacing.medium),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (onOpenGym != null)
                    ListTile(
                      leading: const Icon(Icons.storefront_outlined),
                      title: Text(l10n.myGymTabLabel),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: onOpenGym,
                    ),
                  if (onOpenPlans != null || plan?.isNotEmpty == true)
                    ListTile(
                      leading: const Icon(Icons.workspace_premium_outlined),
                      title: Text(l10n.plansTabLabel),
                      subtitle: plan?.isNotEmpty == true ? Text(plan!) : null,
                      trailing: onOpenPlans == null
                          ? null
                          : const Icon(Icons.chevron_right),
                      onTap: onOpenPlans,
                    ),
                  if (appearance != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: DropdownButtonFormField<ThemeMode>(
                        key: ValueKey(appearance.mode),
                        initialValue: appearance.mode,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.appearanceTitle,
                          prefixIcon: const Icon(Icons.contrast_rounded),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: ThemeMode.system,
                            child: Text(l10n.appearanceSystem),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.light,
                            child: Text(l10n.appearanceLight),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.dark,
                            child: Text(l10n.appearanceDark),
                          ),
                        ],
                        onChanged: (mode) {
                          if (mode != null) appearance.onChanged(mode);
                        },
                      ),
                    ),
                  ListTile(
                    leading: const Icon(Icons.monitor_weight_outlined),
                    title: Text(l10n.weightUnitLabel),
                    trailing: Text(l10n.kilogramSymbol),
                  ),
                  if (onOpenPushPreferences != null)
                    ListTile(
                      title: Text(l10n.pushSettingsTitle),
                      subtitle: Text(l10n.notificationsDescription),
                      leading: const Icon(Icons.tune_rounded),
                      onTap: onOpenPushPreferences!,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (onOpenPasswordChange case final openPasswordChange?)
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: Text(l10n.ownPasswordTitle),
                      onTap: openPasswordChange,
                    ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(l10n.privacyPolicy),
                    onTap: () => PrivacyNoticePage.open(context),
                  ),
                  if (onRequestAccountDeletion case final request?)
                    ListTile(
                      leading: const Icon(Icons.delete_outline_rounded),
                      title: Text(l10n.accountDeletionTitle),
                      onTap: () => _confirmDeletion(context, request),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.logoutTooltip),
              onPressed: onLogout,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeletion(
    BuildContext context,
    Future<String> Function() request,
  ) async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool submitting = false;
        String? message;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(l10n.accountDeletionTitle),
            content: Text(message ?? l10n.accountDeletionExplanation),
            actions: [
              TextButton(
                onPressed: submitting ? null : () => Navigator.pop(context),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
              if (message == null)
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          setState(() => submitting = true);
                          try {
                            final reference = await request();
                            if (context.mounted) {
                              setState(() {
                                message = l10n.accountDeletionSent(reference);
                                submitting = false;
                              });
                            }
                          } on Object {
                            if (context.mounted) {
                              setState(() {
                                message = l10n.accountDeletionError;
                                submitting = false;
                              });
                            }
                          }
                        },
                  child: Text(l10n.accountDeletionConfirm),
                ),
            ],
          ),
        );
      },
    );
  }
}
