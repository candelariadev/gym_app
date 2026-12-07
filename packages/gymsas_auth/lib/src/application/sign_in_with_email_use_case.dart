import '../domain/entities/federated_auth_flow.dart';
import '../domain/ports/external_identity_provider.dart';
import '../domain/ports/federated_auth_repository.dart';
import '../domain/ports/session_repository.dart';

class SignInWithEmailUseCase {
  const SignInWithEmailUseCase(this._provider, this._auth, this._sessions);

  final EmailPasswordIdentityProvider _provider;
  final FederatedAuthRepository _auth;
  final SessionRepository _sessions;

  Future<FederatedAuthFlow> call({
    required String email,
    required String password,
    required bool createAccount,
  }) async {
    final token = await _provider.authenticate(
      email: email.trim(),
      password: password,
      createAccount: createAccount,
    );
    final result = await _auth.signIn(token);
    final session = result.sessionForContinuation();
    if (session != null) await _sessions.save(session);
    return result;
  }

  Future<void> resendVerification(String email, String password) =>
      _provider.resendVerification(email.trim(), password);

  Future<void> resetPassword(String email) =>
      _provider.resetPassword(email.trim());

  Future<void> deleteUnverifiedAccount(String email, String password) =>
      _provider.deleteUnverifiedAccount(email.trim(), password);

  Future<void> signOut() => _provider.signOut();
}
