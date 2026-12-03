import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/auth/presentation/controllers/session_controller.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

void main() {
  test('comparte un solo refresh entre solicitudes concurrentes', () async {
    final current = _session('expired-token');
    final sessions = _MemorySessions(current);
    final auth = _RefreshAuthRepository();
    final controller = SessionController(
      sessionRepository: sessions,
      logoutUseCase: LogoutUseCase(sessions),
      refreshSessionUseCase: RefreshSessionUseCase(
        authRepository: auth,
        sessionRepository: sessions,
      ),
      trace: const NoopApiTrace(),
    );
    addTearDown(controller.dispose);
    controller.authenticated(current);

    final first = controller.resolveAccessToken(true, 'expired-token');
    final second = controller.resolveAccessToken(true, 'expired-token');
    await Future<void>.delayed(Duration.zero);
    expect(auth.refreshCalls, 1);

    auth.result.complete(_session('new-token'));

    expect(await first, 'new-token');
    expect(await second, 'new-token');
    expect(sessions.value?.accessToken, 'new-token');
  });

  test('no vuelve a refrescar si otro request ya renovó el token', () async {
    final current = _session('old-token');
    final sessions = _MemorySessions(current);
    final auth = _RefreshAuthRepository();
    final controller = SessionController(
      sessionRepository: sessions,
      logoutUseCase: LogoutUseCase(sessions),
      refreshSessionUseCase: RefreshSessionUseCase(
        authRepository: auth,
        sessionRepository: sessions,
      ),
      trace: const NoopApiTrace(),
    );
    addTearDown(controller.dispose);
    controller.authenticated(_session('new-token'));

    expect(await controller.resolveAccessToken(true, 'old-token'), 'new-token');
    expect(auth.refreshCalls, 0);
  });
}

AuthSession _session(String accessToken) => AuthSession(
  accessToken: accessToken,
  accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
  refreshToken: 'refresh-token',
  refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
  ownerId: 'tenant-1',
  user: 'client-1',
  role: UserRole.advised,
);

class _RefreshAuthRepository implements AuthRepository {
  final result = Completer<AuthSession>();
  int refreshCalls = 0;

  @override
  Future<AuthSession> refresh(String refreshToken) {
    refreshCalls++;
    return result.future;
  }

  @override
  Future<AuthSession> login(AuthCredentials credentials) =>
      throw UnimplementedError();
}

class _MemorySessions implements SessionRepository {
  _MemorySessions(this.value);
  AuthSession? value;

  @override
  Future<void> clear() async => value = null;

  @override
  Future<AuthSession?> read() async => value;

  @override
  Future<void> save(AuthSession session) async => value = session;
}
