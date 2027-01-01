import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/auth/presentation/controllers/session_controller.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

void main() {
  test('un cierre pendiente conserva el nuevo login de la misma cuenta', () async {
    final previous = _session('first');
    final next = _session('second');
    final sessions = _MemorySessions(previous);
    final entered = Completer<void>(), acknowledged = Completer<void>();
    final controller = SessionController(
      sessionRepository: sessions,
      logoutUseCase: LogoutUseCase(sessions, null, (outgoing) async {
        expect(outgoing, same(previous));
        entered.complete();
        await acknowledged.future;
      }),
      refreshSessionUseCase: RefreshSessionUseCase(
        authRepository: _RefreshAuthRepository(), sessionRepository: sessions,
      ),
      trace: const NoopApiTrace(),
    );
    addTearDown(controller.dispose);
    controller.authenticated(previous);
    final logout = controller.logout();
    await entered.future;
    await sessions.save(next);
    controller.authenticated(next);
    acknowledged.complete();
    await logout;
    expect(controller.session, same(next));
    expect(sessions.value, same(next));
  });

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

  test(
    'restaura la sesión local mientras las consultas esperan la renovación',
    () async {
      final current = _session('expired-token', expired: true);
      final sessions = _MemorySessions(current);
      final auth = _RefreshAuthRepository();
      final controller = _controller(sessions, auth);
      addTearDown(controller.dispose);

      final ready = Completer<void>();
      controller.addListener(() {
        if (!controller.isRestoring && !ready.isCompleted) ready.complete();
      });
      final restoration = controller.restore();
      await Future<void>.delayed(Duration.zero);

      expect(ready.isCompleted, isTrue);
      expect(controller.session, same(current));
      expect(auth.refreshCalls, 1);
      expect(auth.result.isCompleted, isFalse);

      final request = controller.resolveAccessToken(false, null);
      auth.result.complete(_session('fresh-token'));
      expect(await request, 'fresh-token');
      await restoration;
      expect(auth.refreshCalls, 1);
      expect(sessions.value?.accessToken, 'fresh-token');
    },
  );

  test('al volver cinco días después renueva sin pedir contraseña', () async {
    final now = DateTime.now();
    final sessions = _MemorySessions(
      _session(
        'expired-token',
        accessExpiresAt: now.subtract(const Duration(days: 4)),
        refreshExpiresAt: now.add(const Duration(days: 25)),
      ),
    );
    final auth = _RefreshAuthRepository();
    final controller = _controller(sessions, auth, now: () => now);
    addTearDown(controller.dispose);
    auth.result.complete(_session('fresh-token'));

    await controller.restore();

    expect(auth.refreshCalls, 1);
    expect(controller.session?.accessToken, 'fresh-token');
  });

  test('una falla de red al renovar conserva la sesión', () async {
    final sessions = _MemorySessions(_session('expired-token', expired: true));
    final auth = _RefreshAuthRepository();
    final controller = _controller(sessions, auth);
    addTearDown(controller.dispose);

    final restoration = controller.restore();
    await Future<void>.delayed(Duration.zero);
    auth.result.completeError(const AuthException(AuthErrorCode.server));
    await restoration;

    expect(controller.session, isNotNull);
    expect(sessions.value, isNotNull);
  });

  test('un rechazo definitivo devuelve al inicio de sesión', () async {
    final sessions = _MemorySessions(_session('expired-token', expired: true));
    final auth = _RefreshAuthRepository();
    final controller = _controller(sessions, auth);
    addTearDown(controller.dispose);

    final restoration = controller.restore();
    await Future<void>.delayed(Duration.zero);
    auth.result.completeError(
      const AuthException(AuthErrorCode.invalidSession),
    );
    await restoration;

    expect(controller.session, isNull);
    expect(sessions.value, isNull);
  });

  test('no restaura tokens si se cerró sesión durante la renovación', () async {
    final sessions = _MemorySessions(_session('expired-token', expired: true));
    final auth = _RefreshAuthRepository();
    final controller = _controller(sessions, auth);
    addTearDown(controller.dispose);

    final restoration = controller.restore();
    await Future<void>.delayed(Duration.zero);
    await controller.logout();
    auth.result.complete(_session('fresh-token'));
    await restoration;

    expect(controller.session, isNull);
    expect(sessions.value, isNull);
  });

  test('no abre el panel si vencieron ambos tokens', () async {
    final sessions = _MemorySessions(
      _session('expired-token', expired: true, refreshExpired: true),
    );
    final auth = _RefreshAuthRepository();
    final controller = _controller(sessions, auth);
    addTearDown(controller.dispose);
    controller.addListener(() {
      if (!controller.isRestoring) expect(controller.session, isNull);
    });

    await controller.restore();

    expect(auth.refreshCalls, 0);
    expect(controller.isRestoring, isFalse);
    expect(sessions.value, isNull);
  });

  test('bloquea un contrato vencido al restaurar la sesión local', () async {
    final now = DateTime.now();
    final sessions = _MemorySessions(
      _session('access-token', tenantAccessEndsAt: now),
    );
    final auth = _RefreshAuthRepository();
    final controller = _controller(sessions, auth, now: () => now);
    addTearDown(controller.dispose);

    await controller.restore();

    expect(controller.session, isNull);
    expect(sessions.value, isNull);
    expect(auth.refreshCalls, 0);
  });

  testWidgets('cierra la sesión justo al vencer, incluso sin consultas', (
    tester,
  ) async {
    var now = DateTime.now();
    final deadline = now.add(const Duration(seconds: 5));
    final current = _session('access-token', tenantAccessEndsAt: deadline);
    final sessions = _MemorySessions(current);
    final auth = _RefreshAuthRepository();
    final controller = _controller(sessions, auth, now: () => now);
    addTearDown(controller.dispose);
    controller.authenticated(current);

    now = deadline.subtract(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 4));
    expect(controller.session, same(current));

    now = deadline;
    await tester.pump(const Duration(seconds: 1));

    expect(controller.session, isNull);
    expect(sessions.value, isNull);
    expect(auth.refreshCalls, 0);
  });

  test(
    'cierra una sesión anterior si el Core reporta el contrato vencido',
    () async {
      final current = _session('access-token');
      final sessions = _MemorySessions(current);
      final auth = _RefreshAuthRepository();
      final controller = _controller(sessions, auth);
      addTearDown(controller.dispose);
      controller.authenticated(current);

      final refresh = controller.resolveAccessToken(true, current.accessToken);
      auth.result.completeError(
        const AuthException(AuthErrorCode.tenantAccessExpired),
      );

      expect(await refresh, isNull);
      expect(controller.session, isNull);
      expect(sessions.value, isNull);
    },
  );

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

SessionController _controller(
  _MemorySessions sessions,
  _RefreshAuthRepository auth, {
  DateTime Function()? now,
}) => SessionController(
  now: now,
  sessionRepository: sessions,
  logoutUseCase: LogoutUseCase(sessions),
  refreshSessionUseCase: RefreshSessionUseCase(
    authRepository: auth,
    sessionRepository: sessions,
  ),
  trace: const NoopApiTrace(),
);

AuthSession _session(
  String accessToken, {
  bool expired = false,
  bool refreshExpired = false,
  DateTime? tenantAccessEndsAt,
  DateTime? accessExpiresAt,
  DateTime? refreshExpiresAt,
}) => AuthSession(
  tenantAccessEndsAt: tenantAccessEndsAt,
  accessToken: accessToken,
  accessTokenExpiresAt:
      accessExpiresAt ??
      DateTime.now().add(Duration(hours: expired ? -1 : 1)),
  refreshToken: 'refresh-token',
  refreshTokenExpiresAt:
      refreshExpiresAt ??
      DateTime.now().add(Duration(days: refreshExpired ? -1 : 1)),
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
