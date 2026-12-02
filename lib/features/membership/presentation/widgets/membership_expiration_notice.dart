import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';

class MembershipExpirationNotice extends StatelessWidget {
  const MembershipExpirationNotice({
    super.key,
    required this.expiresOn,
    required this.days,
    required this.brandName,
    required this.onOpenGym,
  });

  final DateTime expiresOn;
  final int days;
  final String brandName;
  final VoidCallback onOpenGym;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(expiresOn);

    return Semantics(
      hint: l10n.gymMembershipReminderViewGym,
      child: DashboardActionTile(
        title: l10n.gymMembershipReminderTitle,
        subtitle: l10n.gymMembershipReminderBody(days, date, brandName),
        icon: Icons.event_outlined,
        onTap: onOpenGym,
      ),
    );
  }
}
