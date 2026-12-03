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
  }) : _sessionRepository = sessionRepository,
       _logoutUseCase = logoutUseCase,
       _refreshSessionUseCase = refreshSessionUseCase,
       _trace = trace,
       _beforeLogout = beforeLogout,
       _recoverFederatedSession = recoverFederatedSession;

  final SessionRepository _sessionRepository;
  final LogoutUseCase _logoutUseCase;
  final RefreshSessionUseCase _refreshSessionUseCase;
  final ApiTrace _trace;
  final Future<void> Function()? _beforeLogout;
  final Future<AuthSession?> Function(AuthSession)? _recoverFederatedSession;

  AuthSession? _session;
  bool _isRestoring = true;
  bool _isDisposed = false;
  bool _isLoggingOut = false;
  Future<AuthSession?>? _refreshInFlight;

  static const _refreshSkew = Duration(seconds: 30);

  AuthSession? get session => _session;
  bool get isRestoring => _isRestoring;

  Future<void> restore() async {
    try {
      _session = await _sessionRepository.read();
      if (_session != null) {
        await _restoreFederatedIdentity(_session!);
        await resolveAccessToken(false, null);
      }
      _trace.record('session_restore_completed', {
        'has_session': _session != null,
        'role': _session?.role.backendValue,
      });
    } on Object {
      _session = null;
      _trace.record('session_restore_failed', const {});
    } finally {
      _isRestoring = false;
      _notifyListeners();
    }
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
    if (current == null || _isLoggingOut) return null;

    if (forceRefresh &&
        rejectedToken != null &&
        current.accessToken != rejectedToken) {
      return current.accessToken;
    }

    final refreshAt = DateTime.now().add(_refreshSkew);
    if (!forceRefresh && refreshAt.isBefore(current.accessTokenExpiresAt)) {
      return current.accessToken;
    }
    if (!DateTime.now().isBefore(current.refreshTokenExpiresAt)) {
      await _invalidateSession('refresh_token_expired');
      return null;
    }

    final activeRefresh = _refreshInFlight;
    if (activeRefresh != null) {
      return (await activeRefresh)?.accessToken;
    }

    final nextRefresh = _refresh(current);
    _refreshInFlight = nextRefresh;
    try {
      return (await nextRefresh)?.accessToken;
    } finally {
      if (identical(_refreshInFlight, nextRefresh)) {
        _refreshInFlight = null;
      }
    }
  }

  Future<AuthSession?> _refresh(AuthSession current) async {
    try {
      final refreshed = await _refreshSessionUseCase(current);
      if (!identical(_session, current)) return _session;
      _session = refreshed;
      _trace.record('session_refresh_completed', {
        'role': refreshed.role.backendValue,
      });
      _notifyListeners();
      return refreshed;
    } on AuthException catch (error) {
      _trace.record('session_refresh_failed', {'code': error.code.name});
      if (error.code == AuthErrorCode.invalidSession ||
          error.code == AuthErrorCode.invalidCredentials) {
        await _invalidateSession('refresh_rejected');
      }
      return null;
    } on Object {
      _trace.record('session_refresh_failed', {'code': 'unexpected'});
      return null;
    }
  }

  Future<void> _invalidateSession(String reason) async {
    await _sessionRepository.clear();
    _session = null;
    _trace.record('session_invalidated', {'reason': reason});
    _notifyListeners();
  }

  Future<void> logout() async {
    final previous = _session;
    _isLoggingOut = true;
    try {
      try {
        await _beforeLogout?.call();
      } on Object {
        _trace.record('push_cleanup_deferred', const {});
      }
      await _logoutUseCase();
    } finally {
      final current = _session;
      if (identical(previous, current) ||
          previous != null &&
              current != null &&
              previous.ownerId == current.ownerId &&
              previous.user == current.user) {
        _session = null;
      }
      _isLoggingOut = false;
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
    super.dispose();
  }
}
