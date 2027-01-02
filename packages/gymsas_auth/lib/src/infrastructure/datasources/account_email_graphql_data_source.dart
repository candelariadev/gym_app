import 'package:gymsas_api_client/gymsas_api_client.dart';

import '../../domain/auth_error.dart';
import '../../domain/ports/account_email_sender.dart';
import '../mappers/auth_api_error_mapper.dart';

class AccountEmailGraphQlDataSource implements AccountEmailSender {
  const AccountEmailGraphQlDataSource(this._client);

  final GraphQlClient _client;

  @override
  Future<void> checkAddress(String email) => _request(
    r'mutation CheckAccountEmail($email: String!) { checkAccountEmail(email: $email) }',
    {'email': email},
  );

  @override
  Future<void> sendPasswordReset(String email) => _request(
    r'mutation RequestPasswordResetEmail($email: String!) { requestPasswordResetEmail(email: $email) }',
    {'email': email},
  );

  @override
  Future<void> sendVerification(String idToken) => _request(
    r'mutation RequestVerificationEmail($idToken: String!) { requestVerificationEmail(idToken: $idToken) }',
    {'idToken': idToken},
  );

  Future<void> _request(String document, Map<String, dynamic> variables) async {
    try {
      await _client.execute(document: document, variables: variables);
    } on GraphQlException catch (error) {
      final extensions = error.errors.firstOrNull?.extensions ?? const {};
      if (extensions['code'] == 'RATE_LIMITED') {
        throw const AuthException(AuthErrorCode.emailLimitReached);
      }
      final violations = extensions['validationErrors'];
      if (violations is List &&
          violations.any(
            (entry) => entry is Map && entry['field'] == 'email',
          )) {
        throw const AuthException(AuthErrorCode.emailNotAccepted);
      }
      throw const AuthApiErrorMapper().from(error);
    } on Object catch (error) {
      throw const AuthApiErrorMapper().from(error);
    }
  }
}
