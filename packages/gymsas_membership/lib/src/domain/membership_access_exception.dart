class MembershipAccessException implements Exception {
  const MembershipAccessException();

  @override
  String toString() => 'A tenant client session is required';
}
