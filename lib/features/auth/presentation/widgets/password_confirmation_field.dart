import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class PasswordConfirmationField extends StatelessWidget {
  const PasswordConfirmationField({
    super.key,
    required this.password,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController password;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      enabled: enabled,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: const [AutofillHints.newPassword],
      textInputAction: onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) => onSubmitted?.call(),
      decoration: InputDecoration(labelText: l10n.requiredPasswordConfirm),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return l10n.validationPasswordRequired;
        }
        return value == password.text ? null : l10n.requiredPasswordMismatch;
      },
    );
  }
}
