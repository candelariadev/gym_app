import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../../l10n/app_localizations.dart';
import '../controllers/federated_auth_controller.dart';
import '../localization/auth_localizations.dart';
import '../widgets/auth_password_field.dart';
import '../widgets/password_confirmation_field.dart';

class EmailAccountPage extends StatefulWidget {
  const EmailAccountPage({
    super.key,
    required this.controller,
    required this.onAuthenticated,
    required this.onBack,
  });

  final FederatedAuthController controller;
  final ValueChanged<AuthSession> onAuthenticated;
  final VoidCallback onBack;

  @override
  State<EmailAccountPage> createState() => _EmailAccountPageState();
}

class _EmailAccountPageState extends State<EmailAccountPage> {
  final _form = GlobalKey<FormState>();
  final _emailField = GlobalKey<FormFieldState<String>>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _createAccount = false;
  bool _awaitingVerification = false;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggleMode() {
    widget.controller.clearError();
    _password.clear();
    setState(() {
      _createAccount = !_createAccount;
      _awaitingVerification = false;
      _notice = null;
    });
  }

  Future<void> _submit() async {
    if (widget.controller.isLoading || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _notice = null);
    final session = await widget.controller.signInWithEmail(
      email: _email.text,
      password: _password.text,
      createAccount: _createAccount,
    );
    if (!mounted) return;
    if (session != null) {
      _password.clear();
      widget.onAuthenticated(session);
      return;
    }
    if (widget.controller.errorCode ==
        AuthErrorCode.emailVerificationRequired) {
      setState(() {
        _createAccount = false;
        _awaitingVerification = true;
      });
    }
  }

  Future<void> _resetPassword() async {
    if (!_emailField.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _notice = null);
    final sent = await widget.controller.resetPassword(_email.text);
    if (sent && mounted) setState(() => _notice = l10n.emailAccountResetSent);
  }

  Future<void> _resendVerification() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _notice = null);
    final sent = await widget.controller.resendVerification(
      _email.text,
      _password.text,
    );
    if (sent && mounted) {
      setState(() => _notice = l10n.emailAccountVerificationSent);
    }
  }

  Future<void> _deleteUnverifiedAccount() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.emailAccountDeletePending),
        content: Text(l10n.emailAccountDeletePendingConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.emailAccountDeletePending),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _notice = null);
    final deleted = await widget.controller.deleteUnverifiedAccount(
      _email.text,
      _password.text,
    );
    if (!deleted || !mounted) return;
    _password.clear();
    setState(() {
      _awaitingVerification = false;
      _notice = l10n.emailAccountPendingDeleted;
    });
  }

  String? _validateEmail(AppLocalizations l10n, String value) {
    if (!EmailAddress.isValid(value)) return l10n.emailAccountInvalidAddress;
    final suggestion = _createAccount ? EmailAddress.suggestion(value) : null;
    return suggestion == null ? null : l10n.emailAccountSuggestion(suggestion);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final busy = widget.controller.isLoading;
        final error = widget.controller.errorCode;
        final feedback = error != null
            ? l10n.errorMessage(error)
            : _notice ??
                  (_awaitingVerification ? l10n.emailAccountVerify : null);
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (!popped && !busy) widget.onBack();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: busy
                  ? const SizedBox.shrink()
                  : BackButton(onPressed: widget.onBack),
              title: Text(l10n.emailAccountOpen),
            ),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.large),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: AutofillGroup(
                      onDisposeAction: AutofillContextAction.cancel,
                      child: Form(
                        key: _form,
                        autovalidateMode:
                            AutovalidateMode.onUserInteractionIfError,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              key: _emailField,
                              controller: _email,
                              enabled: !busy,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.emailAccountAddress,
                              ),
                              validator: (value) =>
                                  _validateEmail(l10n, value ?? ''),
                            ),
                            const SizedBox(height: AppSpacing.medium),
                            AuthPasswordField(
                              key: ValueKey(_createAccount),
                              controller: _password,
                              enabled: !busy,
                              textInputAction: _createAccount
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              autofillHint: _createAccount
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                              onFieldSubmitted: _createAccount
                                  ? null
                                  : (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: l10n.passwordLabel,
                                helperText: _createAccount
                                    ? l10n.emailAccountPasswordHint
                                    : null,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return l10n.validationPasswordRequired;
                                }
                                return _createAccount && value.length < 8
                                    ? l10n.validationPasswordMinLength(8)
                                    : null;
                              },
                            ),
                            if (_createAccount) ...[
                              const SizedBox(height: AppSpacing.medium),
                              PasswordConfirmationField(
                                password: _password,
                                enabled: !busy,
                                onSubmitted: _submit,
                              ),
                            ],
                            if (feedback != null) ...[
                              const SizedBox(height: AppSpacing.medium),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  feedback,
                                  style:
                                      error != null &&
                                          error !=
                                              AuthErrorCode
                                                  .emailVerificationRequired
                                      ? TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.error,
                                        )
                                      : null,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.large),
                            GymPrimaryButton(
                              label: _createAccount
                                  ? l10n.emailAccountCreate
                                  : _awaitingVerification
                                  ? l10n.emailAccountVerifyContinue
                                  : l10n.loginButton,
                              isLoading: busy,
                              onPressed: busy ? null : _submit,
                            ),
                            if (_awaitingVerification) ...[
                              TextButton(
                                onPressed: busy ? null : _resendVerification,
                                child: Text(
                                  l10n.emailAccountResendVerification,
                                ),
                              ),
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : _deleteUnverifiedAccount,
                                child: Text(l10n.emailAccountDeletePending),
                              ),
                            ] else if (!_createAccount)
                              TextButton(
                                onPressed: busy ? null : _resetPassword,
                                child: Text(l10n.emailAccountForgotPassword),
                              ),
                            TextButton(
                              onPressed: busy ? null : _toggleMode,
                              child: Text(
                                _createAccount
                                    ? l10n.emailAccountHaveAccount
                                    : l10n.emailAccountCreate,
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
          ),
        );
      },
    );
  }
}
