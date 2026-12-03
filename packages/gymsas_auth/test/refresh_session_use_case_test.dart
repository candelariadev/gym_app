import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

void main() {
  test(
    'rota tokens y conserva metadata individual no incluida por Java',
    () async {
      final current = _session(
        accessToken: 'old-access',
        nickname: 'Kevin',
        firebaseUid: 'firebase-1',
        accountType: 'INDIVIDUAL',
      );
      final repository = _AuthRepository(_session(accessToken: 'new-access'));
      final sessions = _Sessions();
      final useCase = RefreshSessionUseCase(
        authRepository: repository,
        sessionRepository: sessions,
      );

      final refreshed = await useCase(current);

      expect(refreshed.accessToken, 'new-access');
      expect(refreshed.nickname, 'Kevin');
      expect(refreshed.firebaseUid, 'firebase-1');
      expect(refreshed.accountType, 'INDIVIDUAL');
      expect(sessions.value, same(refreshed));
    },
  );

  test(
    'conserva el correo solo cuando se renueva la misma cuenta Firebase',
    () async {
      final current = _session(
        accessToken: 'old-access',
        firebaseUid: 'firebase-1',
        authProvider: 'FIREBASE',
        firebaseEmail: 'signed-in@example.test',
      );
      for (final uid in ['firebase-1', 'firebase-2']) {
        final useCase = RefreshSessionUseCase(
          authRepository: _AuthRepository(
            _session(
              accessToken: 'new-access',
              firebaseUid: uid,
              authProvider: 'FIREBASE',
            ),
          ),
          sessionRepository: _Sessions(),
        );
        final refreshed = await useCase(current);
        expect(
          refreshed.firebaseEmail,
          uid == 'firebase-1' ? 'signed-in@example.test' : isNull,
        );
      }
    },
  );

  test('rechaza si el refresh intenta cambiar de cuenta', () async {
    final repository = _AuthRepository(
      AuthSession(
        accessToken: 'new-access',
        accessTokenExpiresAt: DateTime.utc(2030),
        refreshToken: 'new-refresh',
        refreshTokenExpiresAt: DateTime.utc(2031),
        ownerId: 'other-tenant',
        user: 'client-1',
        role: UserRole.advised,
      ),
    );
    final useCase = RefreshSessionUseCase(
      authRepository: repository,
      sessionRepository: _Sessions(),
    );

    await expectLater(
      useCase(_session(accessToken: 'old-access')),
      throwsA(
        isA<AuthException>().having(
          (error) => error.code,
          'code',
          AuthErrorCode.invalidSession,
        ),
      ),
    );
  });

  test('aplica backoff exponencial solo a fallos transitorios', () async {
    final repository = _SequenceAuthRepository([
      const AuthException(AuthErrorCode.network),
      const AuthException(AuthErrorCode.authUnavailable),
      _session(accessToken: 'new-access'),
    ]);
    final delays = <Duration>[];
    final useCase = RefreshSessionUseCase(
      authRepository: repository,
      sessionRepository: _Sessions(),
      retryDelays: const [
        Duration(milliseconds: 100),
        Duration(milliseconds: 200),
        Duration(milliseconds: 400),
      ],
      delay: (duration) async => delays.add(duration),
    );

    final refreshed = await useCase(_session(accessToken: 'old-access'));

    expect(refreshed.accessToken, 'new-access');
    expect(repository.calls, 3);
    expect(delays, const [
      Duration(milliseconds: 100),
      Duration(milliseconds: 200),
    ]);
  });

  test('no reintenta un refresh rechazado con 401', () async {
    final repository = _SequenceAuthRepository([
      const AuthException(AuthErrorCode.invalidSession),
    ]);
    final delays = <Duration>[];
    final useCase = RefreshSessionUseCase(
      authRepository: repository,
      sessionRepository: _Sessions(),
      delay: (duration) async => delays.add(duration),
    );

    await expectLater(
      useCase(_session(accessToken: 'old-access')),
      throwsA(isA<AuthException>()),
    );
    expect(repository.calls, 1);
    expect(delays, isEmpty);
  });
}

AuthSession _session({
  required String accessToken,
  String? nickname,
  String? firebaseUid,
  String? authProvider,
  String? firebaseEmail,
  String? accountType,
}) => AuthSession(
  accessToken: accessToken,
  accessTokenExpiresAt: DateTime.utc(2030),
  refreshToken: 'refresh',
  refreshTokenExpiresAt: DateTime.utc(2031),
  ownerId: 'tenant-1',
  user: 'client-1',
  role: UserRole.advised,
  nickname: nickname,
  firebaseUid: firebaseUid,
  authProvider: authProvider,
  firebaseEmail: firebaseEmail,
  accountType: accountType,
);

class _AuthRepository implements AuthRepository {
  _AuthRepository(this.result);
  final AuthSession result;

  @override
  Future<AuthSession> refresh(String refreshToken) async => result;

  @override
  Future<AuthSession> login(AuthCredentials credentials) =>
      throw UnimplementedError();
}

class _SequenceAuthRepository implements AuthRepository {
  _SequenceAuthRepository(this.results);
  final List<Object> results;
  int calls = 0;

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    final result = results[calls++];
    if (result is AuthSession) return result;
    throw result;
  }

  @override
  Future<AuthSession> login(AuthCredentials credentials) =>
      throw UnimplementedError();
}

class _Sessions implements SessionRepository {
  AuthSession? value;

  @override
  Future<void> clear() async => value = null;

  @override
  Future<AuthSession?> read() async => value;

  @override
  Future<void> save(AuthSession session) async => value = session;
}
