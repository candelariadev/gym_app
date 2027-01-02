import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

void main() {
  test('acepta correos completos, no solo los que terminan en .com', () {
    for (final email in [
      'ana@gmail.com',
      ' Ana.Lopez+gym@Empresa.com.mx ',
      'a@itoaxaca.edu.mx',
      'x@dominio.fit',
    ]) {
      expect(EmailAddress.isValid(email), isTrue, reason: email);
    }
  });

  test('rechaza correos incompletos o mal formados', () {
    for (final email in [
      '',
      'ana',
      'ana@gmail',
      'ana@gmail.',
      'ana@.com',
      'ana@@gmail.com',
      '.ana@gmail.com',
      'ana..b@gmail.com',
      'ana@-x.com',
      'ana@127.0.0.1',
      'a na@gmail.com',
    ]) {
      expect(EmailAddress.isValid(email), isFalse, reason: email);
    }
  });

  test('sugiere el proveedor cuando hay un error común', () {
    expect(EmailAddress.suggestion('Ana@GMIAL.com '), 'Ana@gmail.com');
    expect(EmailAddress.suggestion('ana@hotmail.con'), 'ana@hotmail.com');
    expect(EmailAddress.suggestion('ana@gmail.com'), isNull);
  });
}
