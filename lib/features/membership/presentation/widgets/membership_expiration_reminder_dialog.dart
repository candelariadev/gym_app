import 'package:flutter/material.dart';
import 'package:gymsas_membership/gymsas_membership.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';

Future<bool> showMembershipExpirationReminder({
  required BuildContext context,
  required GymMembership membership,
  required String brandName,
  required DateTime now,
}) async {
  final expiresOn = membership.expiresOn;
  final days = membership.daysUntilExpirationAt(now);
  if (expiresOn == null || days == null) return false;
  final l10n = AppLocalizations.of(context);
  final date = DateFormat.yMMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(expiresOn);

  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.event_outlined),
          title: Text(l10n.gymMembershipReminderTitle),
          content: Text(l10n.gymMembershipReminderBody(days, date, brandName)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.gymMembershipReminderDismiss),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.gymMembershipReminderViewGym),
            ),
          ],
        ),
      ) ??
      false;
}
