enum AuthErrorCode {
  configurationMissing,
  invalidCredentials,
  emailAlreadyInUse,
  emailVerificationRequired,
  weakPassword,
  authUnavailable,
  server,
  invalidResponse,
  timeout,
  network,
  invalidSession,
  tenantAccessExpired,
  incompleteSession,
  unexpected,
}

class AuthException implements Exception {
  const AuthException(this.code);

  final AuthErrorCode code;

  @override
  String toString() => 'AuthException(${code.name})';
}
