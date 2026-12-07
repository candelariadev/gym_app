import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../../l10n/app_localizations.dart';

class RequiredPasswordChangeForm extends StatefulWidget {
  const RequiredPasswordChangeForm({
    super.key,
    required Future<bool> Function(String) save,
    required this.onDone,
  }) : _saveRequired = save,
       _saveOwn = null;

  const RequiredPasswordChangeForm.own({
    super.key,
    required Future<bool> Function(String, String) save,
    required this.onDone,
  }) : _saveRequired = null,
       _saveOwn = save;

  final Future<bool> Function(String)? _saveRequired;
  final Future<bool> Function(String, String)? _saveOwn;
  final ValueChanged<String?> onDone;

  bool get _isOwnChange => _saveOwn != null;

  @override
  State<RequiredPasswordChangeForm> createState() =>
      _RequiredPasswordChangeFormState();
}

class _RequiredPasswordChangeFormState
    extends State<RequiredPasswordChangeForm> {
  final _form = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  String? _error;

  @override
  void dispose() {
    _currentPassword.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
      _showCurrentPassword = false;
      _showNewPassword = false;
    });
    try {
      final saveOwn = widget._saveOwn;
      final saved = await (saveOwn != null
          ? saveOwn(_currentPassword.text, _password.text)
          : widget._saveRequired!(_password.text));
      if (!mounted) return;
      if (saved) {
        widget.onDone(l10n.requiredPasswordSaved);
      } else {
        setState(() => _error = l10n.requiredPasswordSaveError);
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      if (error.code == AuthErrorCode.invalidCredentials ||
          error.code == AuthErrorCode.invalidSession) {
        widget.onDone(
          widget._isOwnChange
              ? l10n.ownPasswordSessionExpired
              : l10n.requiredPasswordExpired,
        );
      } else {
        setState(
          () => _error = error.code == AuthErrorCode.invalidResponse
              ? (widget._isOwnChange
                    ? l10n.ownPasswordInvalid
                    : l10n.requiredPasswordInvalid)
              : l10n.requiredPasswordSaveError,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _validatePassword(String? value, AppLocalizations l10n) {
    final password = value ?? '';
    if (password.length < 8 ||
        utf8.encode(password).length > 72 ||
        !RegExp(r'\p{Nd}', unicode: true).hasMatch(password) ||
        !RegExp(r'[^a-zA-Z0-9]').hasMatch(password) ||
        RegExp(r'[\r\n\u0085\u2028\u2029]').hasMatch(password)) {
      return l10n.requiredPasswordPolicy;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget._isOwnChange
                            ? l10n.ownPasswordTitle
                            : l10n.requiredPasswordTitle,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.small),
                      Text(
                        widget._isOwnChange
                            ? l10n.ownPasswordIntro
                            : l10n.requiredPasswordIntro,
                      ),
                      const SizedBox(height: AppSpacing.large),
                      if (widget._isOwnChange) ...[
                        TextFormField(
                          controller: _currentPassword,
                          enabled: !_saving,
                          obscureText: !_showCurrentPassword,
                          autofillHints: const [AutofillHints.password],
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.ownPasswordCurrent,
                            suffixIcon: _passwordVisibility(
                              _showCurrentPassword,
                              () => setState(
                                () => _showCurrentPassword =
                                    !_showCurrentPassword,
                              ),
                            ),
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? l10n.validationPasswordRequired
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.medium),
                      ],
                      Text(l10n.requiredPasswordPolicy),
                      const SizedBox(height: AppSpacing.small),
                      TextFormField(
                        controller: _password,
                        enabled: !_saving,
                        obscureText: !_showNewPassword,
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.requiredPasswordNew,
                          errorMaxLines: 3,
                          suffixIcon: _passwordVisibility(
                            _showNewPassword,
                            () => setState(
                              () => _showNewPassword = !_showNewPassword,
                            ),
                          ),
                        ),
                        validator: (value) => _validatePassword(value, l10n),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      TextFormField(
                        enabled: !_saving,
                        obscureText: !_showNewPassword,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: l10n.requiredPasswordConfirm,
                        ),
                        validator: (value) => value == _password.text
                            ? null
                            : l10n.requiredPasswordMismatch,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (_error case final error?) ...[
                        const SizedBox(height: AppSpacing.small),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.large),
                      GymPrimaryButton(
                        label: l10n.requiredPasswordSave,
                        isLoading: _saving,
                        onPressed: _saving ? null : _submit,
                      ),
                      TextButton(
                        onPressed: _saving ? null : () => widget.onDone(null),
                        child: Text(
                          widget._isOwnChange
                              ? MaterialLocalizations.of(
                                  context,
                                ).cancelButtonLabel
                              : l10n.requiredPasswordBack,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passwordVisibility(bool visible, VoidCallback toggle) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      onPressed: _saving ? null : toggle,
      tooltip: visible ? l10n.hidePassword : l10n.showPassword,
      icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
    );
  }
}
