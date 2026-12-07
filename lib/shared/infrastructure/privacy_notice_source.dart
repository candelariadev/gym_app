import 'dart:convert';

import 'package:http/http.dart' as http;

Future<String?> loadPublishedPrivacyNotice(
  Uri uri, {
  http.Client? client,
}) async {
  final response = await (client?.get(uri) ?? http.get(uri)).timeout(
    const Duration(seconds: 5),
  );
  return response.statusCode == 200 ? utf8.decode(response.bodyBytes) : null;
}
