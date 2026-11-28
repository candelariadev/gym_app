import 'dart:convert';

import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test(
    'conserva HTTP 401 con cuerpo vacio para detener sync y pedir acceso',
    () async {
      final client = HttpGraphQlClient(
        endpoint: 'https://api.example/graphql',
        httpClient: MockClient((_) async => http.Response('', 401)),
      );
      await expectLater(
        client.execute(document: 'query Mine { mine }'),
        throwsA(
          isA<ApiClientException>().having(
            (e) => e.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
    },
  );
  test(
    'propaga correlation id y registra una traza sin payload sensible',
    () async {
      final trace = _RecordingTrace();
      late String correlationId;
      final client = HttpGraphQlClient(
        endpoint: 'https://api.example/graphql',
        trace: trace,
        httpClient: MockClient((request) async {
          correlationId = request.headers['x-correlation-id']!;
          expect(correlationId, isNotEmpty);
          return http.Response(
            '{"data":{"firebaseSignIn":{"state":"AUTHENTICATED"}}}',
            200,
            headers: {'x-correlation-id': correlationId},
          );
        }),
      );

      await client.execute(
        document:
            'mutation FirebaseSignIn(\$input: Input!) { firebaseSignIn(input: \$input) { state } }',
        variables: const {
          'input': {'idToken': 'must-not-be-logged'},
        },
      );

      expect(trace.events.map((event) => event.$1), [
        'graphql_request_started',
        'graphql_request_completed',
      ]);
      expect(trace.events.last.$2['correlation_id'], correlationId);
      expect(trace.events.toString(), isNot(contains('must-not-be-logged')));
    },
  );

  test('envia variables y bearer token y retorna data', () async {
    final httpClient = MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer access-token');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['variables'], {'page': 1});
      return http.Response('{"data":{"items":[1]}}', 200);
    });
    final client = HttpGraphQlClient(
      endpoint: 'https://api.example/graphql',
      httpClient: httpClient,
    );

    final data = await client.execute(
      document: 'query Items { items }',
      variables: const {'page': 1},
      accessToken: 'access-token',
    );

    expect(data['items'], [1]);
  });

  test('describe una respuesta no JSON sin registrar su contenido', () async {
    final trace = _RecordingTrace();
    final client = HttpGraphQlClient(
      endpoint: 'https://api.example/graphql',
      trace: trace,
      httpClient: MockClient(
        (_) async => http.Response(
          '<html>proxy error</html>',
          200,
          headers: {'content-type': 'text/html'},
        ),
      ),
    );

    await expectLater(
      client.execute(document: 'mutation Login { login }'),
      throwsA(
        isA<ApiClientException>().having(
          (error) => error.code,
          'code',
          ApiClientErrorCode.invalidResponse,
        ),
      ),
    );

    final invalid = trace.events.singleWhere(
      (event) => event.$1 == 'graphql_invalid_response',
    );
    expect(invalid.$2['status'], 200);
    expect(invalid.$2['content_type'], 'text/html');
    expect(invalid.$2['body_bytes'], 24);
    expect(trace.events.toString(), isNot(contains('proxy error')));
  });

  test(
    'conserva los errores GraphQL para mapearlos en la aplicacion',
    () async {
      final client = HttpGraphQlClient(
        endpoint: 'https://api.example/graphql',
        httpClient: MockClient(
          (_) async => http.Response(
            '{"errors":[{"message":"Invalid credentials"}]}',
            200,
          ),
        ),
      );

      await expectLater(
        client.execute(document: 'mutation Login { login }'),
        throwsA(
          isA<GraphQlException>().having(
            (error) => error.errors.first.message,
            'message',
            'Invalid credentials',
          ),
        ),
      );
    },
  );

  test('close es idempotente y termina el lifecycle del cliente', () {
    final client = HttpGraphQlClient(endpoint: 'https://api.example/graphql');

    client.close();
    client.close();

    expect(client.isClosed, isTrue);
  });
}

class _RecordingTrace implements ApiTrace {
  final events = <(String, Map<String, Object?>)>[];

  @override
  void record(String event, Map<String, Object?> fields) {
    events.add((event, fields));
  }
}
