abstract interface class ExternalIdentitySession {
  Future<String> refreshIdToken();
  Future<void> signOut();
}

abstract interface class ExternalIdentityProvider
    implements ExternalIdentitySession {
  Future<String> signInWithGoogle();
}

abstract interface class EmailPasswordIdentityProvider
    implements ExternalIdentitySession {
  Future<String> authenticate({
    required String email,
    required String password,
    required bool createAccount,
  });

  Future<void> resendVerification(String email, String password);
  Future<void> resetPassword(String email);
  Future<void> deleteUnverifiedAccount(String email, String password);
}
