import '../../domain/auth_error.dart';
import '../../domain/entities/auth_credentials.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/ports/auth_repository.dart';
import '../datasources/auth_graphql_data_source.dart';
import '../dto/token_dto.dart';
import '../mappers/auth_api_error_mapper.dart';
import '../mappers/jwt_claims_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthGraphQlDataSource dataSource,
    required JwtClaimsMapper claimsMapper,
    required AuthApiErrorMapper errorMapper,
  }) : _dataSource = dataSource,
       _claimsMapper = claimsMapper,
       _errorMapper = errorMapper;

  final AuthGraphQlDataSource _dataSource;
  final JwtClaimsMapper _claimsMapper;
  final AuthApiErrorMapper _errorMapper;

  @override
  Future<AuthSession> login(AuthCredentials credentials) async {
    try {
      final token = await _dataSource.login(
        user: credentials.user,
        password: credentials.password,
      );
      return _toSession(token);
    } on AuthException {
      rethrow;
    } on Object catch (error) {
      throw _errorMapper.from(error);
    }
  }

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    try {
      return _toSession(await _dataSource.refresh(refreshToken));
    } on AuthException catch (error) {
      if (error.code == AuthErrorCode.invalidCredentials) {
        throw const AuthException(AuthErrorCode.invalidSession);
      }
      rethrow;
    } on Object catch (error) {
      final mapped = _errorMapper.from(error);
      if (mapped.code == AuthErrorCode.invalidCredentials) {
        throw const AuthException(AuthErrorCode.invalidSession);
      }
      throw mapped;
    }
  }

  Future<bool> completeRequiredPasswordChange(
    String challengeToken,
    String newPassword,
  ) async {
    try {
      return await _dataSource.completeRequiredPasswordChange(
        challengeToken,
        newPassword,
      );
    } on Object catch (error) {
      throw _errorMapper.from(error);
    }
  }

  Future<bool> changeMyPassword(
    String accessToken,
    String currentPassword,
    String newPassword,
  ) async {
    try {
      return await _dataSource.changeMyPassword(
        accessToken,
        currentPassword,
        newPassword,
      );
    } on Object catch (error) {
      throw _errorMapper.from(error);
    }
  }

  AuthSession _toSession(TokenDto token) {
    final claims = _claimsMapper.fromToken(token.token);
    return AuthSession(
      accessToken: token.token,
      accessTokenExpiresAt: token.expiresAt,
      refreshToken: token.refreshToken,
      refreshTokenExpiresAt: token.refreshExpiresAt,
      ownerId: claims.ownerId,
      user: claims.user,
      role: claims.role,
      source: claims.source,
      nickname: claims.nickname,
      firebaseUid: claims.firebaseUid,
      authProvider: claims.authProvider,
      accountType: claims.accountType,
      plan: claims.plan,
      tenantAccessEndsAt: claims.tenantAccessEndsAt,
      mustChangePassword: claims.mustChangePassword,
    );
  }
}
