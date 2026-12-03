import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_auth/src/infrastructure/datasources/auth_graphql_data_source.dart';
import 'package:gymsas_auth/src/infrastructure/datasources/federated_auth_graphql_data_source.dart';
import 'package:gymsas_auth/src/infrastructure/mappers/auth_api_error_mapper.dart';
import 'package:gymsas_auth/src/infrastructure/mappers/jwt_claims_mapper.dart';
import 'package:gymsas_auth/src/infrastructure/repositories/federated_auth_repository_impl.dart';

void main() {
  test('declara MOBILE_APP como source al iniciar sesión', () async {
    final client = _RecordingGraphQlClient();

    await AuthGraphQlDataSource(
      client,
    ).login(user: 'cliente', password: 'Password1!');

    expect(client.variables['input'], {
      'user': 'cliente',
      'password': 'Password1!',
      'source': 'MOBILE_APP',
    });
  });

  test('envia el refresh token sin authorization', () async {
    final client = _RecordingGraphQlClient();

    await AuthGraphQlDataSource(client).refresh('refresh-secret');

    expect(client.accessToken, isNull);
    expect(client.variables['input'], {'refreshToken': 'refresh-secret'});
  });

  test('usa el correo de la identidad autenticada con Google', () async {
    final payload = base64Url.encode(
      utf8.encode(
        jsonEncode({
          'sub': 'individual-1',
          'user': 'client',
          'role': 'ADVISED',
          'source': 'MOBILE_APP',
          'accountType': 'INDIVIDUAL',
          'firebaseUid': 'firebase-1',
          'authProvider': 'FIREBASE',
        }),
      ),
    );
    for (final uid in ['firebase-1', 'firebase-2']) {
      final client = _RecordingGraphQlClient({
        'firebaseSignIn': {
          'state': 'AUTHENTICATED',
          'identity': {
            'uid': uid,
            'name': 'Cliente',
            'email': 'google@example.test',
            'role': 'ADVISED',
            'onboardingCompleted': true,
          },
          'session': {
            'token': 'header.$payload.synthetic',
            'expiresAt': '2030-01-01T00:00:00.000Z',
            'refreshToken': 'refresh',
            'refreshExpiresAt': '2030-02-01T00:00:00.000Z',
          },
        },
      });
      final repository = FederatedAuthRepositoryImpl(
        FederatedAuthGraphQlDataSource(client),
        const JwtClaimsMapper(),
        const AuthApiErrorMapper(),
      );
      final flow = await repository.signIn('synthetic-firebase-token');
      expect(
        flow.session?.firebaseEmail,
        uid == 'firebase-1' ? 'google@example.test' : isNull,
      );
    }
  });
}

class _RecordingGraphQlClient implements GraphQlClient {
  _RecordingGraphQlClient([this.response]);

  final Map<String, dynamic>? response;
  Map<String, dynamic> variables = const {};
  String? accessToken;

  @override
  void close() {}

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    this.variables = variables;
    this.accessToken = accessToken;
    if (response case final data?) return data;
    final key = document.contains('refreshSession')
        ? 'refreshSession'
        : 'login';
    return {
      key: {
        'token': 'token',
        'expiresAt': '2030-01-01T00:00:00.000Z',
        'refreshToken': 'refresh',
        'refreshExpiresAt': '2030-02-01T00:00:00.000Z',
      },
    };
  }
}
