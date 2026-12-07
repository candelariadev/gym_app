import 'dart:convert';

import '../../domain/auth_error.dart';
import '../../domain/user_role.dart';
import '../../domain/user_source.dart';

class AuthTokenClaims {
  const AuthTokenClaims({
    required this.ownerId,
    required this.user,
    required this.role,
    required this.source,
    this.nickname,
    this.firebaseUid,
    this.authProvider,
    this.accountType,
    this.plan,
    this.tenantAccessEndsAt,
    this.mustChangePassword = false,
  });

  final String ownerId;
  final String user;
  final UserRole role;
  final UserSource source;
  final String? nickname;
  final String? firebaseUid;
  final String? authProvider;
  final String? accountType;
  final String? plan;
  final DateTime? tenantAccessEndsAt;
  final bool mustChangePassword;
}

class JwtClaimsMapper {
  const JwtClaimsMapper();

  AuthTokenClaims fromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) throw const FormatException();
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final json = jsonDecode(payload) as Map<String, dynamic>;
      return AuthTokenClaims(
        ownerId: json['sub'] as String,
        user: json['user'] as String,
        role: UserRole.fromBackend(json['role'] as String),
        source: UserSource.fromBackend(json['source'] as String),
        nickname: json['nickname'] as String?,
        firebaseUid: json['firebaseUid'] as String?,
        authProvider: json['authProvider'] as String?,
        accountType: json['accountType'] as String?,
        plan: json['plan'] as String?,
        tenantAccessEndsAt: DateTime.tryParse(
          json['tenantAccessEndsAt'] as String? ?? '',
        ),
        mustChangePassword: json['tokenType'] == 'PASSWORD_CHANGE_TOKEN',
      );
    } on FormatException {
      throw const AuthException(AuthErrorCode.invalidSession);
    } on TypeError {
      throw const AuthException(AuthErrorCode.incompleteSession);
    }
  }
}
