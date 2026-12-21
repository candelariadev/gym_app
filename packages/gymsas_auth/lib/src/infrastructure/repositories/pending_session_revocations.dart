import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';

import '../../domain/entities/auth_session.dart';

/// Each logout has its own entry, so a delayed acknowledgement cannot remove
/// a more recent logout or use credentials from a subsequent sign-in.
class PendingSessionRevocations {
  PendingSessionRevocations(
    this.storage,
    this.client,
    String endpoint, {
    this.installationId,
  }) : prefix = 'logout.${base64Url.encode(utf8.encode(endpoint))}.';

  final FlutterSecureStorage storage;
  final GraphQlClient client;
  final String prefix;
  final Future<String> Function()? installationId;
  Future<void>? _retry;

  Future<void> revoke(AuthSession session) async {
    final token = session.refreshToken;
    if (token.isEmpty) return;
    final payload =
        jsonDecode(
              utf8.decode(
                base64Url.decode(base64Url.normalize(token.split('.')[1])),
              ),
            )
            as Map<String, dynamic>;
    final id = (payload['sid'] ?? payload['jti']) as String;
    final key = '$prefix$id';
    final proof = payload['logoutProof'] as String?;
    // New sessions retain only the logout proof. Legacy refresh credentials
    // can identify a session for revocation even after their login authority expires.
    String? device;
    try {
      device = await installationId?.call().timeout(const Duration(seconds: 2));
    } on Object {
      // Session revocation still applies to all push bindings carrying its sid.
    }
    final value = jsonEncode({
      if (device != null) 'installationId': device,
      'proof': proof ?? token,
    });
    try {
      await storage.write(key: key, value: value);
    } finally {
      await _send(key, value);
    }
  }

  Future<void> retry() => _retry ??= _drain().whenComplete(() => _retry = null);

  Future<void> _drain() async {
    try {
      final entries = await storage.readAll();
      for (final entry in entries.entries) {
        if (entry.key.startsWith(prefix)) await _send(entry.key, entry.value);
      }
    } on Object {
      // Keychain may be locked until the device is unlocked.
    }
  }

  Future<void> _send(String key, String value) async {
    try {
      final entry = jsonDecode(value) as Map<String, dynamic>;
      final data = await client
          .execute(
            document:
                r'mutation RevokeDeviceSession($proof: String!, $installationId: ID) { revokeDeviceSession(proof: $proof, installationId: $installationId) }',
            variables: {
              'proof': entry['proof'],
              'installationId': entry['installationId'],
            },
          )
          .timeout(const Duration(seconds: 3));
      if (data['revokeDeviceSession'] != true) return;
      await storage.delete(key: key);
    } on Object {
      // Retry on startup and on the next connected/resumed event.
    }
  }
}
