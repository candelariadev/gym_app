import 'package:intl/intl.dart';

/// Products are priced in Mexican pesos in every language.
String productPrice(int minor, {bool cents = true}) => NumberFormat.currency(
  locale: 'es_MX',
  symbol: r'$',
  decimalDigits: cents ? 2 : 0,
).format(minor / 100);
