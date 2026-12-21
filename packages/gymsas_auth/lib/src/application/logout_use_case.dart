import '../domain/entities/auth_session.dart';
import '../domain/ports/session_repository.dart';
import '../domain/ports/external_identity_provider.dart';

class LogoutUseCase {
  const LogoutUseCase(
    this._sessionRepository, [
    this._identityProvider,
    this._revoke,
  ]);

  final SessionRepository _sessionRepository;
  final ExternalIdentitySession? _identityProvider;

  final Future<void> Function(AuthSession)? _revoke;

  Future<void> call({AuthSession? session, bool Function()? isCurrent}) async {
    try {
      if (session != null) await _revoke?.call(session);
    } finally {
      try {
        if (isCurrent?.call() != false) await _sessionRepository.clear();
      } finally {
        if (isCurrent?.call() != false) await _identityProvider?.signOut();
      }
    }
  }
}
