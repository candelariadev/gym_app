import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

class SessionController extends ChangeNotifier {
  SessionController({
    required SessionRepository sessionRepository,
    required LogoutUseCase logoutUseCase,
    required RefreshSessionUseCase refreshSessionUseCase,
    ApiTrace trace = const DeveloperApiTrace(),
    Future<void> Function()? beforeLogout,
    Future<AuthSession?> Function(AuthSession)? recoverFederatedSession,
    DateTime Function()? now,
  }) : _sessionRepository = sessionRepository,
       _logoutUseCase = logoutUseCase,
       _refreshSessionUseCase = refreshSessionUseCase,
       _trace = trace,
       _beforeLogout = beforeLogout,
       _recoverFederatedSession = recoverFederatedSession,
       _now = now ?? DateTime.now;

  final SessionRepository _sessionRepository;
  final LogoutUseCase _logoutUseCase;
  final RefreshSessionUseCase _refreshSessionUseCase;
  final ApiTrace _trace;
  final Future<void> Function()? _beforeLogout;
  final Future<AuthSession?> Function(AuthSession)? _recoverFederatedSession;
  final DateTime Function() _now;

  AuthSession? _session;
  bool _isRestoring = true;
  bool _isDisposed = false;
  bool _isLoggingOut = false;
  Timer? _tenantExpiryTimer;
  ({AuthSession session, Future<AuthSession?> result})? _refreshInFlight;

  static const _refreshSkew = Duration(seconds: 30);

  AuthSession? get session => _session;
  bool get isRestoring => _isRestoring;

  Future<void>? _initialRestore;

  Future<void> restore() => _initialRestore ??= _restoreStoredSession();

  Future<void> _restoreStoredSession() async {
    final elapsed = Stopwatch()..start();
    try {
      final stored = await _sessionRepository.read();
      if (_isDisposed || stored == null) return;
      _session = stored;
      if (stored.hasExpiredTenantAccess(_now())) {
        await _invalidateSession('tenant_access_expired');
        return;
      }
      await _restoreFederatedIdentity(stored);
      checkTenantAccess();
      final current = _session;
      final token = resolveAccessToken(false, null);
      // A local session can open the cached dashboard while API callers
      // wait for the shared refresh. An expired refresh stays on the guard.
      if (current != null && _now().isBefore(current.refreshTokenExpiresAt)) {
        _finishRestore(elapsed);
      }
      await token;
    } on Object {
      _session = null;
      _trace.record('session_restore_failed', const {});
    } finally {
      _finishRestore(elapsed);
    }
  }

  void _finishRestore(Stopwatch elapsed) {
    if (!_isRestoring) return;
    _isRestoring = false;
    _trace.record('session_restore_completed', {
      'has_session': _session != null,
      'role': _session?.role.backendValue,
      'elapsed_ms': elapsed.elapsedMilliseconds,
    });
    _notifyListeners();
  }

  Future<void> _restoreFederatedIdentity(AuthSession current) async {
    try {
      final recovered = await _recoverFederatedSession?.call(current);
      if (recovered != null && identical(_session, current)) {
        await _sessionRepository.save(recovered);
        if (identical(_session, current)) _session = recovered;
      }
    } on Object {
      // La sesión normal conserva su flujo si Firebase aún no está disponible.
      _trace.record('federated_session_restore_deferred', const {});
    }
  }

  void authenticated(AuthSession session) {
    _session = session;
    checkTenantAccess();
    if (_session == null) return;
    _trace.record('session_authenticated', {
      'role': session.role.backendValue,
      'destination': session.role == UserRole.trainer ? '/trainer' : '/advised',
    });
    _notifyListeners();
  }

  Future<String?> resolveAccessToken(
    bool forceRefresh,
    String? rejectedToken,
  ) async {
    final current = _session;
    if (current == null || _isLoggingOut || _isDisposed) return null;
    final now = _now();
    if (current.hasExpiredTenantAccess(now)) {
      await _invalidateSession('tenant_access_expired');
      return null;
    }

    if (forceRefresh &&
        rejectedToken != null &&
        current.accessToken != rejectedToken) {
      return current.accessToken;
    }

    final refreshAt = now.add(_refreshSkew);
    if (!forceRefresh && refreshAt.isBefore(current.accessTokenExpiresAt)) {
      return current.accessToken;
    }
    if (!now.isBefore(current.refreshTokenExpiresAt)) {
      await _invalidateSession('refresh_token_expired');
      return null;
    }

    final activeRefresh = _refreshInFlight;
    if (activeRefresh != null && identical(activeRefresh.session, current)) {
      return (await activeRefresh.result)?.accessToken;
    }

    final nextRefresh = (session: current, result: _refresh(current));
    _refreshInFlight = nextRefresh;
    try {
      return (await nextRefresh.result)?.accessToken;
    } finally {
      if (identical(_refreshInFlight?.result, nextRefresh.result)) {
        _refreshInFlight = null;
      }
    }
  }

  Future<AuthSession?> _refresh(AuthSession current) async {
    bool isCurrent() =>
        !_isDisposed && !_isLoggingOut && identical(_session, current);
    try {
      final refreshed = await _refreshSessionUseCase(
        current,
        canPersist: isCurrent,
      );
      if (!isCurrent()) return null;
      _session = refreshed;
      checkTenantAccess();
      if (_session == null) return null;
      _trace.record('session_refresh_completed', {
        'role': refreshed.role.backendValue,
      });
      _notifyListeners();
      return refreshed;
    } on AuthException catch (error) {
      _trace.record('session_refresh_failed', {'code': error.code.name});
      if (isCurrent()) {
        if (error.code == AuthErrorCode.tenantAccessExpired) {
          await _invalidateSession('tenant_access_expired');
        } else if (error.code == AuthErrorCode.invalidSession ||
            error.code == AuthErrorCode.invalidCredentials) {
          await _invalidateSession('refresh_rejected');
        }
      }
      return null;
    } on Object {
      _trace.record('session_refresh_failed', {'code': 'unexpected'});
      return null;
    }
  }

  void checkTenantAccess() {
    _tenantExpiryTimer?.cancel();
    final deadline = _session?.tenantAccessEndsAt;
    if (deadline == null || _isLoggingOut || _isDisposed) return;
    final remaining = deadline.difference(_now());
    if (remaining <= Duration.zero) {
      unawaited(_invalidateSession('tenant_access_expired'));
      return;
    }
    const maxDelay = Duration(days: 1);
    _tenantExpiryTimer = Timer(
      remaining > maxDelay ? maxDelay : remaining,
      checkTenantAccess,
    );
  }

  Future<void> _invalidateSession(String reason) async {
    _tenantExpiryTimer?.cancel();
    _session = null;
    _trace.record('session_invalidated', {'reason': reason});
    try {
      final clear = _sessionRepository.clear();
      _notifyListeners();
      await clear;
    } on Object {
      _trace.record('session_clear_failed', const {});
      _notifyListeners();
    }
  }

  Future<void>? _logoutInFlight;
  Future<void> logout() =>
      _logoutInFlight ??= _logout().whenComplete(() => _logoutInFlight = null);

  Future<void> _logout() async {
    final previous = _session;
    _isLoggingOut = true;
    _tenantExpiryTimer?.cancel();
    try {
      try {
        await _beforeLogout?.call();
      } on Object {
        _trace.record('push_cleanup_deferred', const {});
      }
      await _logoutUseCase(session: previous, isCurrent: () => identical(previous, _session));
    } finally {
      if (identical(previous, _session)) _session = null;
      _isLoggingOut = false;
      if (_session != null) checkTenantAccess();
      _trace.record('session_logout_completed', const {});
      _notifyListeners();
    }
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _tenantExpiryTimer?.cancel();
    super.dispose();
  }
}
