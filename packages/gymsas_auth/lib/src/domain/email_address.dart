/// Revisión local, antes de pedir un correo. El servidor repite estas reglas y
/// comprueba además que el dominio reciba mensajes.
abstract final class EmailAddress {
  static final _format = RegExp(
    r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*"
    r'@([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+'
    r'([A-Za-z]{2,63}|[Xx][Nn]--[A-Za-z0-9-]{1,59})$',
  );

  static const _misspelled = {
    'gmial.com': 'gmail.com',
    'gmai.com': 'gmail.com',
    'gmal.com': 'gmail.com',
    'gmil.com': 'gmail.com',
    'gamil.com': 'gmail.com',
    'gnail.com': 'gmail.com',
    'gmaill.com': 'gmail.com',
    'gmail.co': 'gmail.com',
    'gmail.con': 'gmail.com',
    'gmail.cm': 'gmail.com',
    'gmail.om': 'gmail.com',
    'gmail.comm': 'gmail.com',
    'hotmial.com': 'hotmail.com',
    'hotmal.com': 'hotmail.com',
    'hotmai.com': 'hotmail.com',
    'hotmil.com': 'hotmail.com',
    'homail.com': 'hotmail.com',
    'hotmail.co': 'hotmail.com',
    'hotmail.con': 'hotmail.com',
    'outlok.com': 'outlook.com',
    'outloo.com': 'outlook.com',
    'outlook.co': 'outlook.com',
    'outlook.con': 'outlook.com',
    'yaho.com': 'yahoo.com',
    'yahooo.com': 'yahoo.com',
    'yahoo.co': 'yahoo.com',
    'yahoo.con': 'yahoo.com',
    'iclod.com': 'icloud.com',
    'icloud.co': 'icloud.com',
    'icloud.con': 'icloud.com',
  };

  static bool isValid(String value) {
    final address = value.trim();
    return address.length <= 254 &&
        address.indexOf('@') <= 64 &&
        _format.hasMatch(address);
  }

  /// El correo corregido cuando el dominio es un error común de escritura.
  static String? suggestion(String value) {
    final address = value.trim();
    final at = address.lastIndexOf('@');
    if (at < 1) return null;
    final domain = _misspelled[address.substring(at + 1).toLowerCase()];
    return domain == null ? null : '${address.substring(0, at)}@$domain';
  }
}
