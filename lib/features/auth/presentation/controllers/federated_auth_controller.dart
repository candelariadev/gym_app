import 'package:flutter/foundation.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

class FederatedAuthController extends ChangeNotifier {
  FederatedAuthController(
    this._googleSignIn,
    this._complete,
    this._trace, {
    SignInWithEmailUseCase? emailSignIn,
  }) : _emailSignIn = emailSignIn;

  final SignInWithGoogleUseCase? _googleSignIn;
  final SignInWithEmailUseCase? _emailSignIn;
  final CompleteIndividualOnboardingUseCase _complete;
  final ApiTrace _trace;

  FederatedAuthFlow? _flow;
  bool _loading = false;
  bool _isDisposed = false;
  AuthErrorCode? _errorCode;

  FederatedAuthFlow? get flow => _flow;
  bool get needsOnboarding =>
      _flow?.state == FederatedAuthState.onboardingRequired;
  bool get isLoading => _loading;
  AuthErrorCode? get errorCode => _errorCode;
  bool get supportsGoogle => _googleSignIn != null;
  bool get supportsEmail => _emailSignIn != null;

  void clearError() {
    if (_errorCode == null || _loading) return;
    _errorCode = null;
    _notifyListeners();
  }

  Future<AuthSession?> signInWithGoogle() async {
    final signIn = _googleSignIn;
    if (signIn == null) return null;
    return _resolve('firebase_sign_in', signIn.call);
  }

  Future<AuthSession?> signInWithEmail({
    required String email,
    required String password,
    required bool createAccount,
  }) async {
    final signIn = _emailSignIn;
    if (signIn == null) return null;
    return _resolve(
      'firebase_email_sign_in',
      () => signIn(
        email: email,
        password: password,
        createAccount: createAccount,
      ),
    );
  }

  Future<bool> resendVerification(String email, String password) =>
      _runEmailAction('firebase_resend_verification', (signIn) {
        return signIn.resendVerification(email, password);
      });

  Future<bool> resetPassword(String email) =>
      _runEmailAction('firebase_reset_password', (signIn) {
        return signIn.resetPassword(email);
      });

  Future<bool> deleteUnverifiedAccount(String email, String password) =>
      _runEmailAction('firebase_delete_unverified_account', (signIn) {
        return signIn.deleteUnverifiedAccount(email, password);
      });

  Future<void> exitIndividualOnboarding() async {
    await _runEmailAction('firebase_leave_onboarding', (signIn) async {
      await signIn.signOut();
      _flow = null;
    });
  }

  Future<bool> _runEmailAction(
    String operation,
    Future<void> Function(SignInWithEmailUseCase) action,
  ) async {
    final signIn = _emailSignIn;
    if (signIn == null) return false;
    return await _run(operation, () async {
          await action(signIn);
          return true;
        }) ??
        false;
  }

  Future<AuthSession?> complete(IndividualOnboarding onboarding) =>
      _resolve('complete_individual_onboarding', () => _complete(onboarding));

  Future<AuthSession?> _resolve(
    String operation,
    Future<FederatedAuthFlow> Function() action,
  ) => _run<AuthSession?>(operation, () async {
    final flow = await action();
    final session = flow.sessionForContinuation();
    _flow = flow;
    _trace.record('federated_auth_resolved', {
      'operation': operation,
      'state': flow.state.name,
      'role': session?.role.backendValue,
    });
    return session;
  });

  Future<T?> _run<T>(String operation, Future<T> Function() action) async {
    if (_loading || _isDisposed) return null;
    _loading = true;
    _errorCode = null;
    _trace.record('federated_auth_started', {'operation': operation});
    _notifyListeners();
    try {
      return await action();
    } on AuthException catch (error) {
      _errorCode = error.code;
      _trace.record('federated_auth_failed', {
        'operation': operation,
        'error_code': error.code.name,
      });
      return null;
    } on Object {
      _errorCode = AuthErrorCode.unexpected;
      _trace.record('federated_auth_failed', {
        'operation': operation,
        'error_code': AuthErrorCode.unexpected.name,
      });
      return null;
    } finally {
      _loading = false;
      _notifyListeners();
    }
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
