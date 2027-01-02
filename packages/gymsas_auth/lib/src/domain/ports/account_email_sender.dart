/// Pide los correos de la cuenta al servidor, que aplica los límites de envío.
abstract interface class AccountEmailSender {
  Future<void> checkAddress(String email);
  Future<void> sendPasswordReset(String email);
  Future<void> sendVerification(String idToken);
}
