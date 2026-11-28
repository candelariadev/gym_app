import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

void main() {
  AuthSession session({
    String? accountType,
    String? firebaseUid,
    UserRole role = UserRole.advised,
  }) {
    return AuthSession(
      accessToken: 'access',
      accessTokenExpiresAt: DateTime(2030),
      refreshToken: 'refresh',
      refreshTokenExpiresAt: DateTime(2031),
      ownerId: 'owner',
      user: 'user',
      role: role,
      accountType: accountType,
      firebaseUid: firebaseUid,
    );
  }

  test('habilita autoservicio solo para una cuenta individual', () {
    expect(session(accountType: 'INDIVIDUAL').isIndividualAccount, isTrue);
    expect(session(accountType: 'TENANT').isIndividualAccount, isFalse);
  });

  test('conserva compatibilidad con sesiones Google anteriores', () {
    expect(session(firebaseUid: 'firebase-uid').isIndividualAccount, isTrue);
  });

  test('limita rutinas personales por rol y tipo de cuenta', () {
    expect(session().canUsePersonalWorkouts, isTrue);
    expect(session(role: UserRole.trainer).canUsePersonalWorkouts, isFalse);
    expect(
      session(
        role: UserRole.trainer,
        accountType: 'INDIVIDUAL',
      ).canUsePersonalWorkouts,
      isTrue,
    );
  });
}
