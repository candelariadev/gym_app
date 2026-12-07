import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../../l10n/app_localizations.dart';
import '../controllers/login_form_controller.dart';
import '../controllers/federated_auth_controller.dart';
import '../localization/auth_localizations.dart';
import 'required_password_change_form.dart';
import 'email_account_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.controller,
    required this.onAuthenticated,
    this.federatedController,
    this.completeRequiredPasswordChange,
  });

  final LoginFormController controller;
  final ValueChanged<AuthSession> onAuthenticated;
  final FederatedAuthController? federatedController;
  final Future<bool> Function(String, String)? completeRequiredPasswordChange;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _usesGoogle = false;
  bool _showEmailForm = false;
  String? _pendingPasswordToken;
  String? _passwordChangeNotice;

  bool get _isLoading =>
      widget.controller.isLoading ||
      (widget.federatedController?.isLoading ?? false);

  @override
  void dispose() {
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _usesGoogle = false;
      _passwordChangeNotice = null;
    });
    final session = await widget.controller.submit(
      user: _userController.text,
      password: _passwordController.text,
    );
    if (session == null || !mounted) return;
    _passwordController.clear();
    if (session.mustChangePassword) {
      setState(() => _pendingPasswordToken = session.accessToken);
      return;
    }
    widget.onAuthenticated(session);
  }

  Future<void> _googleSignIn() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    setState(() => _usesGoogle = true);
    final session = await widget.federatedController?.signInWithGoogle();
    if (session != null && mounted) widget.onAuthenticated(session);
  }

  String? _validateUser(String? value, AppLocalizations l10n) {
    final user = value?.trim() ?? '';
    if (user.isEmpty) return l10n.validationUserRequired;
    if (user.length < 3) return l10n.validationUserMinLength(3);
    return null;
  }

  String? _validatePassword(String? value, AppLocalizations l10n) {
    final password = value ?? '';
    if (password.isEmpty) return l10n.validationPasswordRequired;
    if (password.length < 6) return l10n.validationPasswordMinLength(6);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final token = _pendingPasswordToken;
    if (token != null) {
      return RequiredPasswordChangeForm(
        save: (password) =>
            widget.completeRequiredPasswordChange?.call(token, password) ??
            Future.value(false),
        onDone: (notice) => setState(() {
          _pendingPasswordToken = null;
          _passwordChangeNotice = notice;
        }),
      );
    }
    final federatedController = widget.federatedController;
    if (_showEmailForm && federatedController != null) {
      return EmailAccountPage(
        controller: federatedController,
        onAuthenticated: widget.onAuthenticated,
        onBack: () => setState(() => _showEmailForm = false),
      );
    }
    final supportsGoogle = federatedController?.supportsGoogle == true;
    final supportsEmail = federatedController?.supportsEmail == true;
    final subtitle = supportsGoogle
        ? l10n.loginSubtitleWithGoogle
        : supportsEmail
        ? l10n.loginSubtitleWithEmail
        : l10n.loginSubtitle;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.controller,
        widget.federatedController,
      ]),
      builder: (context, _) => GymLoadingOverlay(
        isLoading: _isLoading,
        label: _usesGoogle ? l10n.loginGoogleLoading : l10n.loginLoading,
        message: l10n.authLoadingMessage,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Form(
                    key: _formKey,
                    child: Builder(
                      builder: (context) {
                        final errorCode = _usesGoogle
                            ? widget.federatedController?.errorCode
                            : widget.controller.errorCode;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(
                              child: Image(
                                image: AssetImage('web/icons/Icon-192.png'),
                                width: 96,
                                height: 96,
                                excludeFromSemantics: true,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.large),
                            Text(
                              l10n.appTitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineLarge,
                            ),
                            const SizedBox(height: AppSpacing.small),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 40),
                            CredentialsFields(
                              userController: _userController,
                              passwordController: _passwordController,
                              userLabel: l10n.usernameLabel,
                              userHint: l10n.usernameHint,
                              passwordLabel: l10n.passwordLabel,
                              passwordHint: l10n.passwordHint,
                              userValidator: (value) =>
                                  _validateUser(value, l10n),
                              passwordValidator: (value) =>
                                  _validatePassword(value, l10n),
                              onPasswordSubmitted: _submit,
                            ),
                            if (_passwordChangeNotice case final notice?) ...[
                              const SizedBox(height: AppSpacing.medium),
                              Semantics(liveRegion: true, child: Text(notice)),
                            ],
                            if (errorCode != null) ...[
                              const SizedBox(height: AppSpacing.medium),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  l10n.errorMessage(errorCode),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: colorScheme.error),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xLarge),
                            GymPrimaryButton(
                              label: l10n.loginButton,
                              isLoading: widget.controller.isLoading,
                              onPressed: _isLoading ? null : _submit,
                            ),
                            if (supportsGoogle) ...[
                              const SizedBox(height: AppSpacing.medium),
                              OutlinedButton.icon(
                                onPressed: _isLoading ? null : _googleSignIn,
                                icon: const Icon(Icons.login),
                                label: Text(l10n.loginGoogleButton),
                              ),
                            ],
                            if (supportsEmail) ...[
                              const SizedBox(height: AppSpacing.medium),
                              OutlinedButton.icon(
                                onPressed: _isLoading
                                    ? null
                                    : () {
                                        federatedController?.clearError();
                                        _passwordController.clear();
                                        setState(() => _showEmailForm = true);
                                      },
                                icon: const Icon(Icons.mail_outline),
                                label: Text(l10n.emailAccountOpen),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.large),
                            Text(
                              l10n.roleAutoDetected,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
