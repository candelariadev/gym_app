import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/presentation/pages/privacy_notice_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onLogout,
    this.username,
    this.onRequestAccountDeletion,
    this.onOpenPushPreferences,
    this.onOpenPasswordChange,
  });

  final VoidCallback onLogout;
  final String? username;
  final Future<String> Function()? onRequestAccountDeletion;
  final VoidCallback? onOpenPushPreferences;
  final VoidCallback? onOpenPasswordChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTabLabel)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          children: [
            if (username case final user?)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(l10n.accountUsername),
                subtitle: SelectableText(user),
              ),
            if (onOpenPushPreferences != null)
              DashboardActionTile(
                title: l10n.pushSettingsTitle,
                subtitle: l10n.notificationsDescription,
                icon: Icons.tune_rounded,
                onTap: onOpenPushPreferences!,
              ),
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
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: Text(l10n.logoutTooltip),
              onTap: onLogout,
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
