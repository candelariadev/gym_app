import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onLogout,
    this.onOpenPushPreferences,
  });

  final VoidCallback onLogout;
  final VoidCallback? onOpenPushPreferences;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTabLabel)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          children: [
            if (onOpenPushPreferences != null)
              DashboardActionTile(
                title: l10n.pushSettingsTitle,
                subtitle: l10n.notificationsDescription,
                icon: Icons.tune_rounded,
                onTap: onOpenPushPreferences!,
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
}
