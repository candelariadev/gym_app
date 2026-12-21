import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_auth/src/infrastructure/repositories/pending_session_revocations.dart';

class _Client implements GraphQlClient {
  bool online = false;
  final received = <Object?>[];
  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    expect(accessToken, isNull);
    received.add(variables['proof']);
    if (!online) throw StateError('offline');
    return {'revokeDeviceSession': true};
  }

  @override
  void close() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'offline conserva sólo el comprobante y reintenta en el mismo backend',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      final client = _Client();
      final payload = base64Url.encode(
        utf8.encode(jsonEncode({'sid': 'phone', 'logoutProof': 'proof-only'})),
      );
      final token = 'header.$payload.signature';
      final session = AuthSession(
        accessToken: 'access',
        accessTokenExpiresAt: DateTime.now(),
        refreshToken: token,
        refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
        ownerId: 'gym',
        user: 'client',
        role: UserRole.advised,
      );
      await PendingSessionRevocations(storage, client, 'local').revoke(session);
      expect((await storage.readAll()).values.single, isNot(contains(token)));
      client.online = true;
      await PendingSessionRevocations(storage, client, 'other').retry();
      expect(client.received, ['proof-only']);
      await PendingSessionRevocations(storage, client, 'local').retry();
      expect(client.received, ['proof-only', 'proof-only']);
      expect(await storage.readAll(), isEmpty);
    },
  );
}
