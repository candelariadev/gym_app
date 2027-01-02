import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

void main() {
  Future<AuthErrorCode> failure(Map<String, dynamic> extensions) async {
    final emails = AccountEmailGraphQlDataSource(
      _Client(
        GraphQlException([
          GraphQlError(message: 'Puede cambiar', extensions: extensions),
        ]),
      ),
    );
    try {
      await emails.sendPasswordReset('ana@gmail.com');
    } on AuthException catch (error) {
      return error.code;
    }
    fail('Se esperaba un error');
  }

  test('pide el restablecimiento al servidor', () async {
    final client = _Client();
    await AccountEmailGraphQlDataSource(
      client,
    ).sendPasswordReset('ana@gmail.com');
    expect(client.document, contains('requestPasswordResetEmail'));
    expect(client.variables, {'email': 'ana@gmail.com'});
  });

  test('distingue el límite, el correo rechazado y la falla', () async {
    expect(
      await failure({'httpStatus': 429, 'code': 'RATE_LIMITED'}),
      AuthErrorCode.emailLimitReached,
    );
    expect(
      await failure({
        'httpStatus': 400,
        'validationErrors': [
          {'field': 'email', 'code': 'undeliverable_domain'},
        ],
      }),
      AuthErrorCode.emailNotAccepted,
    );
    expect(await failure({'httpStatus': 502}), AuthErrorCode.authUnavailable);
  });
}

class _Client implements GraphQlClient {
  _Client([this.error]);

  final Object? error;
  String? document;
  Map<String, dynamic>? variables;

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    this.document = document;
    this.variables = variables;
    if (error case final error?) throw error;
    return {'requestPasswordResetEmail': true};
  }

  @override
  void close() {}
}
