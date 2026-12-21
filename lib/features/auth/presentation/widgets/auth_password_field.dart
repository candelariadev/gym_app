import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    this.controller,
    this.enabled = true,
    this.autofillHint = AutofillHints.newPassword,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    required this.decoration,
    required this.validator,
  });

  final TextEditingController? controller;
  final bool enabled;
  final String autofillHint;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final InputDecoration decoration;
  final FormFieldValidator<String> validator;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: !_visible,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: [widget.autofillHint],
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      validator: widget.validator,
      decoration: widget.decoration.copyWith(
        suffixIcon: IconButton(
          tooltip: _visible ? l10n.hidePassword : l10n.showPassword,
          icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
          onPressed: widget.enabled
              ? () => setState(() => _visible = !_visible)
              : null,
        ),
      ),
    );
  }
}
