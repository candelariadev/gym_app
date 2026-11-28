class GymMembership {
  const GymMembership({required this.expiresOn, required this.userStatus});

  final DateTime? expiresOn;
  final String userStatus;

  bool isExpiredAt(DateTime now) {
    final expiration = expiresOn;
    if (expiration == null) return false;
    final today = DateTime(now.year, now.month, now.day);
    return expiration.isBefore(today);
  }

  int? daysUntilExpirationAt(DateTime now) {
    final expiration = expiresOn;
    if (expiration == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    final expirationDay = DateTime(
      expiration.year,
      expiration.month,
      expiration.day,
    );
    return expirationDay.difference(today).inDays;
  }

  bool shouldRemindAt(DateTime now, {int daysBefore = 5}) {
    if (userStatus != 'ACTIVE' || daysBefore < 0) return false;
    final days = daysUntilExpirationAt(now);
    return days != null && days >= 0 && days <= daysBefore;
  }
}
