import '../user_role.dart';
import '../user_source.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
    required this.refreshTokenExpiresAt,
    required this.ownerId,
    required this.user,
    required this.role,
    this.source = UserSource.mobileApp,
    this.nickname,
    this.firebaseUid,
    this.firebaseEmail,
    this.authProvider,
    this.accountType,
    this.plan,
    this.tenantAccessEndsAt,
    this.mustChangePassword = false,
  });

  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;
  final DateTime refreshTokenExpiresAt;
  final String ownerId;
  final String user;
  final UserRole role;
  final UserSource source;
  final String? nickname;
  final String? firebaseUid;
  final String? firebaseEmail;
  final String? authProvider;
  final String? accountType;
  final String? plan;
  final DateTime? tenantAccessEndsAt;
  final bool mustChangePassword;

  bool hasExpiredTenantAccess(DateTime now) =>
      tenantAccessEndsAt?.isAfter(now) == false;

  bool get canManageSubscription =>
      authProvider == 'FIREBASE' &&
      firebaseUid?.trim().isNotEmpty == true &&
      accountType == 'INDIVIDUAL' &&
      role == UserRole.advised &&
      source == UserSource.mobileApp;

  bool get isIndividualAccount =>
      accountType?.trim().toUpperCase() == 'INDIVIDUAL' ||
      firebaseUid?.trim().isNotEmpty == true;

  bool get canUsePersonalWorkouts =>
      role == UserRole.advised ||
      (role == UserRole.trainer && isIndividualAccount);

  String get displayName =>
      nickname?.trim().isNotEmpty == true ? nickname! : user;

  bool get isExpired => DateTime.now().isAfter(accessTokenExpiresAt);
}
