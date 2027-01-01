import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/ports/session_repository.dart';
import '../../domain/user_role.dart';
import '../mappers/jwt_claims_mapper.dart';

class SecureSessionRepository implements SessionRepository {
  const SecureSessionRepository(this._storage);

  static const _sessionKey = 'auth_session';
  final FlutterSecureStorage _storage;

  /// The keychain filters deletions by accessibility, so a session saved by a
  /// previous version is only removed when no accessibility is requested.
  @override
  Future<void> clear() => _storage.delete(
    key: _sessionKey,
    iOptions: const IOSOptions(accessibility: null),
  );

  @override
  Future<AuthSession?> read() async {
    final encoded = await _storage.read(key: _sessionKey);
    if (encoded == null) return null;
    try {
      final json = jsonDecode(encoded) as Map<String, dynamic>;
      final claims = const JwtClaimsMapper().fromToken(
        json['accessToken'] as String,
      );
      if (claims.mustChangePassword) {
        await clear();
        return null;
      }
      final session = AuthSession(
        accessToken: json['accessToken'] as String,
        accessTokenExpiresAt: DateTime.parse(
          json['accessTokenExpiresAt'] as String,
        ),
        refreshToken: json['refreshToken'] as String,
        refreshTokenExpiresAt: DateTime.parse(
          json['refreshTokenExpiresAt'] as String,
        ),
        ownerId: json['ownerId'] as String,
        user: json['user'] as String,
        role: UserRole.fromBackend(json['role'] as String),
        source: claims.source,
        nickname: json['nickname'] as String?,
        firebaseUid: json['firebaseUid'] as String? ?? claims.firebaseUid,
        firebaseEmail:
            claims.authProvider == 'FIREBASE' &&
                claims.firebaseUid != null &&
                claims.firebaseUid == json['firebaseUid']
            ? json['firebaseEmail'] as String?
            : null,
        authProvider: claims.authProvider,
        accountType: json['accountType'] as String? ?? claims.accountType,
        plan: json['plan'] as String? ?? claims.plan,
        tenantAccessEndsAt: claims.tenantAccessEndsAt,
      );
      // An expired access token cannot authorize the API, but the protected
      // identity can still open this account's local data. Synchronization
      // requires reauthentication; logout explicitly clears this identity.
      return session;
    } on Object {
      await clear();
      return null;
    }
  }

  @override
  Future<void> save(AuthSession session) {
    return _storage.write(
      key: _sessionKey,
      value: jsonEncode({
        'accessToken': session.accessToken,
        'accessTokenExpiresAt': session.accessTokenExpiresAt.toIso8601String(),
        'refreshToken': session.refreshToken,
        'refreshTokenExpiresAt': session.refreshTokenExpiresAt
            .toIso8601String(),
        'ownerId': session.ownerId,
        'user': session.user,
        'role': session.role.backendValue,
        'source': session.source.backendValue,
        'nickname': session.nickname,
        'firebaseUid': session.firebaseUid,
        if (session.firebaseEmail != null)
          'firebaseEmail': session.firebaseEmail,
        'accountType': session.accountType,
        'plan': session.plan,
      }),
    );
  }
}
