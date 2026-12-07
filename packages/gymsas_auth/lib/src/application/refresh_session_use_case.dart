import '../domain/auth_error.dart';
import '../domain/entities/auth_session.dart';
import '../domain/ports/auth_repository.dart';
import '../domain/ports/session_repository.dart';

typedef RefreshDelay = Future<void> Function(Duration duration);

class RefreshSessionUseCase {
  RefreshSessionUseCase({
    required AuthRepository authRepository,
    required SessionRepository sessionRepository,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 200),
      Duration(milliseconds: 400),
      Duration(milliseconds: 800),
    ],
    RefreshDelay? delay,
  }) : _authRepository = authRepository,
       _sessionRepository = sessionRepository,
       _retryDelays = List.unmodifiable(retryDelays),
       _delay = delay ?? Future<void>.delayed;

  final AuthRepository _authRepository;
  final SessionRepository _sessionRepository;
  final List<Duration> _retryDelays;
  final RefreshDelay _delay;

  Future<AuthSession> call(
    AuthSession current, {
    bool Function()? canPersist,
  }) async {
    final refreshed = await _refreshWithBackoff(current.refreshToken);
    if (refreshed.ownerId != current.ownerId ||
        refreshed.user != current.user) {
      throw const AuthException(AuthErrorCode.invalidSession);
    }
    final merged = AuthSession(
      accessToken: refreshed.accessToken,
      accessTokenExpiresAt: refreshed.accessTokenExpiresAt,
      refreshToken: refreshed.refreshToken,
      refreshTokenExpiresAt: refreshed.refreshTokenExpiresAt,
      ownerId: refreshed.ownerId,
      user: refreshed.user,
      role: refreshed.role,
      source: refreshed.source,
      nickname: refreshed.nickname ?? current.nickname,
      firebaseUid: refreshed.firebaseUid ?? current.firebaseUid,
      firebaseEmail:
          refreshed.authProvider == 'FIREBASE' &&
              refreshed.firebaseUid != null &&
              refreshed.firebaseUid == current.firebaseUid
          ? current.firebaseEmail
          : null,
      authProvider: refreshed.authProvider,
      accountType: refreshed.accountType ?? current.accountType,
      plan: refreshed.plan ?? current.plan,
      tenantAccessEndsAt:
          refreshed.tenantAccessEndsAt ?? current.tenantAccessEndsAt,
    );
    if (canPersist?.call() != false) await _sessionRepository.save(merged);
    return merged;
  }

  Future<AuthSession> _refreshWithBackoff(String refreshToken) async {
    var attempt = 0;
    while (true) {
      try {
        return await _authRepository.refresh(refreshToken);
      } on AuthException catch (error) {
        if (!_isRetryable(error.code) || attempt >= _retryDelays.length) {
          rethrow;
        }
        await _delay(_retryDelays[attempt]);
        attempt++;
      }
    }
  }

  bool _isRetryable(AuthErrorCode code) => switch (code) {
    AuthErrorCode.network ||
    AuthErrorCode.timeout ||
    AuthErrorCode.authUnavailable ||
    AuthErrorCode.server => true,
    _ => false,
  };
}
