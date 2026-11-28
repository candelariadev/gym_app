import 'package:gymsas_membership/gymsas_membership.dart';
import 'package:test/test.dart';

void main() {
  test('expiration remains valid through the expiration date', () {
    final membership = GymMembership(
      expiresOn: DateTime(2026, 11, 22),
      userStatus: 'ACTIVE',
    );

    expect(membership.isExpiredAt(DateTime(2026, 11, 22, 23, 59)), isFalse);
    expect(membership.isExpiredAt(DateTime(2026, 11, 23)), isTrue);
  });

  test('reminds active members during the five-day expiration window', () {
    final membership = GymMembership(
      expiresOn: DateTime(2026, 11, 28),
      userStatus: 'ACTIVE',
    );

    expect(membership.daysUntilExpirationAt(DateTime(2026, 11, 23, 18)), 5);
    expect(membership.shouldRemindAt(DateTime(2026, 11, 23, 18)), isTrue);
    expect(membership.shouldRemindAt(DateTime(2026, 11, 22)), isFalse);
    expect(membership.shouldRemindAt(DateTime(2026, 11, 29)), isFalse);
  });

  test('does not remind inactive members or memberships without a date', () {
    expect(
      GymMembership(
        expiresOn: DateTime(2026, 11, 28),
        userStatus: 'INACTIVE',
      ).shouldRemindAt(DateTime(2026, 11, 23)),
      isFalse,
    );
    expect(
      const GymMembership(
        expiresOn: null,
        userStatus: 'ACTIVE',
      ).shouldRemindAt(DateTime(2026, 11, 23)),
      isFalse,
    );
  });
}
